//! Lifted GBA Flash save driver (`0x08079600..0x0807A82F`).

const rt = @import("runtime");
const math = @import("math.zig");
const dispatch = @import("dispatch.zig");
const clusters = @import("clusters.zig");
const abi = @import("abi.zig");
const bios = @import("bios.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const mem = @import("mem.zig");
const sound = @import("sound.zig");
const types = @import("types.zig");

pub fn readFlashChipIdNative() u16 {
    mem.writeU8(0x0E00_5555, 0xAA);
    mem.writeU8(0x0E00_2AAA, 0x55);
    mem.writeU8(0x0E00_5555, 0x90);
    const man_id: u16 = mem.readU8(0x0E00_0000);
    const dev_id: u16 = mem.readU8(0x0E00_0001);
    mem.writeU8(0x0E00_5555, 0xAA);
    mem.writeU8(0x0E00_2AAA, 0x55);
    mem.writeU8(0x0E00_5555, 0xF0);
    return (dev_id << 8) | man_id;
}

pub fn readFlashChipId() callconv(.c) void {
    if (!abi.enter(0x08079708)) return;
    rt.r[0] = readFlashChipIdNative();
    abi.retLr();
}

pub fn readFlashChipIdInner() callconv(.c) void {
    if (!abi.enter(0x08079716)) return;
    rt.r[0] = readFlashChipIdNative();
    rt.r[13] +%= 0x4C;
    abi.popRegsSeq(&.{ 4, 7 });
    const ret = abi.popReg();
    rt.r[15] = ret;
    rt.recompReturn(ret);
}

pub fn identifyFlashChipFromIdNative(chip_id: u16) u16 {
    var table_ptr = mem.readU32(0x08079844);
    var result: u16 = 1;
    while (true) {
        const entry = mem.readU32(table_ptr);
        const entry_id = mem.readU16(entry +% 0x28);
        if ((entry_id & 0xFF) == 0) break;
        if (chip_id == entry_id) {
            result = 0;
            break;
        }
        table_ptr +%= 4;
    }
    const matched = mem.readU32(table_ptr);
    mem.writeU32(mem.readU32(0x080798B0), mem.readU32(matched +% 0x0));
    mem.writeU32(mem.readU32(0x080798B4), mem.readU32(matched +% 0x4));
    mem.writeU32(mem.readU32(0x080798B8), mem.readU32(matched +% 0x8));
    mem.writeU32(mem.readU32(0x080798BC), mem.readU32(matched +% 0xC));
    mem.writeU32(mem.readU32(0x080798C0), mem.readU32(matched +% 0x10));
    mem.writeU32(mem.readU32(0x080798C4), matched +% 0x14);
    return result;
}

pub fn identifyFlashChipNative() u16 {
    const waitcnt_addr = mem.readU32(0x0807983C);
    const mask = mem.readU32(0x08079840);
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | 3));
    return identifyFlashChipFromIdNative(readFlashChipIdNative());
}

pub fn identifyFlashChip() callconv(.c) void {
    if (!abi.enter(0x080797FC)) return;
    rt.r[0] = identifyFlashChipNative();
    abi.retLr();
}

pub fn waitForFlashReadyNative(timer_num: u8, addr: u32, expected: u8) u16 {
    var result: u16 = 0;
    const saved_lr = rt.r[14];
    rt.r[0] = timer_num;
    _ = abi.call(hw.armHwTimerIrqAbi, 0x08079B0B);
    rt.r[14] = saved_lr;

    const read_fn_ptr = mem.readU32(0x08079B2C);
    const timeout_flag_addr = mem.readU32(0x08079B58);
    const info_ptr_addr = mem.readU32(0x08079B8C);
    const max_poll = mem.readU32(0x08079B90);
    const reset_addr = mem.readU32(0x08079B94);

    while (true) {
        rt.r[0] = addr;
        rt.r[2] = mem.readU32(read_fn_ptr);
        _ = abi.call(math.callViaR2, 0x08079B1B);
        rt.r[14] = saved_lr;
        if (@as(u8, @truncate(rt.r[0])) == expected) break;

        if (mem.readU8(timeout_flag_addr) != 0) {
            rt.r[0] = addr;
            rt.r[2] = mem.readU32(mem.readU32(0x08079B5C));
            _ = abi.call(math.callViaR2, 0x08079B45);
            rt.r[14] = saved_lr;
            if (@as(u8, @truncate(rt.r[0])) != expected) {
                const info = mem.readU32(info_ptr_addr);
                if (mem.readU16(info +% 0x14) == @as(u16, @truncate(max_poll))) {
                    mem.writeU8(reset_addr, 0xF0);
                }
                result = @as(u16, timer_num) | 0xC000;
            }
            break;
        }
    }

    _ = abi.call(hw.disarmHwTimerIrqAbi, 0x08079B9F);
    rt.r[14] = saved_lr;
    return result;
}

pub fn waitForFlashReady() callconv(.c) void {
    if (!abi.enter(0x08079AE0)) return;
    rt.r[0] = waitForFlashReadyNative(@truncate(rt.r[0]), rt.r[1], @truncate(rt.r[2]));
    abi.retLr();
}

pub fn selectFlashBankNative(sector: u16, offset: u32, dst: u32, size: u32) void {
    const waitcnt_addr = mem.readU32(0x08079C58);
    const mask = mem.readU32(0x08079C5C);
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | 3));
    const info = mem.readU32(0x08079CE0);
    const shift: u5 = @truncate(mem.readU8(info +% 0x1C));
    const src = 0x0E00_0000 +% (@as(u32, sector) << shift) +% offset;
    flashTimerIsrNative(src, dst, size);
}

pub fn selectFlashBank() callconv(.c) void {
    if (!abi.enter(0x08079BE8)) return;
    selectFlashBankNative(@truncate(rt.r[0]), rt.r[1], rt.r[2], rt.r[3]);
    abi.retLr();
}
pub fn eraseFlashSectorNative(sector: u16, ram_addr: u32) u32 {
    const waitcnt_addr = mem.readU32(0x08079DBC);
    const mask = mem.readU32(0x08079DC0);
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | 3));
    const info = mem.readU32(0x08079E6C);
    const shift: u5 = @truncate(mem.readU8(info +% 0x1C));
    const flash_addr = 0x0E00_0000 +% (@as(u32, sector) << shift);
    const sector_size: u16 = @truncate(mem.readU32(info +% 0x18));
    return eraseFlashChipNative(ram_addr, flash_addr, sector_size);
}

pub fn eraseFlashSector() callconv(.c) void {
    if (!abi.enter(0x08079D48)) return;
    rt.r[0] = eraseFlashSectorNative(@truncate(rt.r[0]), rt.r[1]);
    abi.retLr();
}
pub fn programFlashSectorBodyNative(sector: u16, src_addr: u32, flash_addr_in: u32, init_err: u16) u16 {
    var err: u16 = init_err;
    var retry_count: u8 = 0;
    const read_fn_ptr = mem.readU32(0x0807A098) ^ 1;
    _ = read_fn_ptr;
    // Note: original checks blank-ness via readFlashBlockViaRam(flash_addr, readFlashByte)
    while (true) {
        if (err == 0) {
            err = @truncate(readFlashBlockViaRamNative(flash_addr_in, 0x0807A249));
            if (err == 0) break;
        }
        retry_count +%= 1;
        if (retry_count == 0x51) return err;
        err = @truncate(programFlashByteNative(sector));
    }

    const max_erase_tries: u8 = if (retry_count == 0) 1 else 6;
    var t: u8 = 1;
    while (t <= max_erase_tries) : (t +%= 1) {
        _ = programFlashByteNative(sector);
    }

    const waitcnt_addr = mem.readU32(0x0807A1C8);
    const mask = mem.readU32(0x0807A1CC);
    const info = mem.readU32(mem.readU32(0x0807A1D0));
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | mem.readU16(info +% 0x10)));

    var rem: u16 = @truncate(mem.readU32(info +% 0x4));
    var src = src_addr;
    var dst = flash_addr_in;
    while (rem != 0) : (rem -%= 1) {
        err = pollFlashWriteStatusNative(src, dst);
        if (err != 0) break;
        src +%= 1;
        dst +%= 1;
    }

    const waitcnt_end = mem.readU32(0x0807A238);
    const mask_end = mem.readU32(0x0807A23C);
    mem.writeU16(waitcnt_end, @truncate((mem.readU16(waitcnt_end) & mask_end) | 3));
    return err;
}

pub fn programFlashSectorBody() callconv(.c) void {
    if (!abi.enter(0x0807A0E0)) return;
    const sector = mem.readU16(rt.r[7] +% 0x0);
    const src = mem.readU32(rt.r[7] +% 0x4);
    const flash_addr = mem.readU32(rt.r[7] +% 0x78);
    rt.r[0] = programFlashSectorBodyNative(sector, src, flash_addr, @truncate(rt.r[0]));
    rt.r[13] +%= 0x80;
    abi.popRegsSeq(&.{ 4, 7 });
    const ret = abi.popReg();
    rt.r[15] = ret;
    rt.recompReturn(ret);
}
pub fn programAndVerifyFlashSectorNative(sector: u16, src_addr: u32) u32 {
    if (sector > 0xF) return mem.readU32(0x0807A2CC);
    var err: u16 = @truncate(programFlashByteNative(sector));
    if (err != 0) return err;

    const waitcnt_addr = mem.readU32(0x0807A33C);
    const mask = mem.readU32(0x0807A340);
    const info = mem.readU32(mem.readU32(0x0807A344));
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | mem.readU16(info +% 0x10)));

    var rem: u16 = @truncate(mem.readU32(info +% 0x4));
    const shift: u5 = @truncate(mem.readU8(info +% 0x8));
    var dst = 0x0E00_0000 +% (@as(u32, sector) << shift);
    var src = src_addr;
    while (rem != 0) : (rem -%= 1) {
        err = pollFlashWriteStatusNative(src, dst);
        if (err != 0) break;
        src +%= 1;
        dst +%= 1;
    }

    const waitcnt_end = mem.readU32(0x0807A3AC);
    const mask_end = mem.readU32(0x0807A3B0);
    mem.writeU16(waitcnt_end, @truncate((mem.readU16(waitcnt_end) & mask_end) | 3));
    return err;
}

pub fn programAndVerifyFlashSector() callconv(.c) void {
    if (!abi.enter(0x0807A2B4)) return;
    rt.r[0] = programAndVerifyFlashSectorNative(@truncate(rt.r[0]), rt.r[1]);
    abi.retLr();
}

pub fn verifyFlashBytesNative(sub_sector: u16) u16 {
    const info = mem.readU32(0x0807A4AC);
    const shift: u5 = @truncate(mem.readU8(info +% 0x1C));
    var dst = 0x0E00_0000 +% (@as(u32, sub_sector) << shift);

    const ime_addr = mem.readU32(0x0807A4B0);
    const saved_ime = mem.readU16(ime_addr);
    mem.writeU16(ime_addr, 0);

    mem.writeU8(0x0E00_5555, 0xAA);
    mem.writeU8(0x0E00_2AAA, 0x55);
    mem.writeU8(0x0E00_5555, 0xA0);

    var rem = mem.readU32(info +% 0x18);
    while (rem != 0) : (rem -%= 1) {
        mem.writeU8(dst, 0xFF);
        dst +%= 1;
    }

    mem.writeU16(ime_addr, saved_ime);

    const saved_lr = rt.r[14];
    rt.r[0] = 1;
    rt.r[1] = dst -% 1;
    rt.r[2] = 0xFF;
    rt.r[3] = mem.readU32(mem.readU32(0x0807A52C));
    _ = abi.call(math.callViaR3, 0x0807A4F1);
    rt.r[14] = saved_lr;

    var res: u16 = @truncate(rt.r[0]);
    if (res != 0) res = (res & 0xFF00) | 2;
    return res;
}

pub fn verifyFlashBytes() callconv(.c) void {
    if (!abi.enter(0x0807A460)) return;
    rt.r[0] = verifyFlashBytesNative(@truncate(rt.r[0]));
    abi.retLr();
}

pub fn verifyFlashSectorNative(sector: u16) u16 {
    if (sector > 0xF) return @truncate(mem.readU32(0x0807A550));

    const waitcnt_addr = mem.readU32(0x0807A590);
    const mask = mem.readU32(0x0807A594);
    const info = mem.readU32(0x0807A598);
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | mem.readU16(info +% 0x24)));

    var sub_sector: u16 = sector << 5;
    var err: u16 = 0;
    var sub_idx: u16 = 0;
    while (sub_idx <= 0x1F) : (sub_idx +%= 1) {
        var retries: u16 = 2;
        while (retries != 0) : (retries -%= 1) {
            err = verifyFlashBytesNative(sub_sector);
            if (err == 0) break;
        }
        if (err != 0) break;
        sub_sector +%= 1;
    }

    const waitcnt_end = mem.readU32(0x0807A628);
    const mask_end = mem.readU32(0x0807A62C);
    mem.writeU16(waitcnt_end, @truncate((mem.readU16(waitcnt_end) & mask_end) | 3));
    return err;
}

pub fn verifyFlashSector() callconv(.c) void {
    if (!abi.enter(0x0807A538)) return;
    rt.r[0] = verifyFlashSectorNative(@truncate(rt.r[0]));
    abi.retLr();
}

pub fn verifyFlashChipNative(sector: u16, src_addr: u32) u16 {
    if (sector > 0xF) return @truncate(mem.readU32(0x0807A70C));

    const waitcnt_addr = mem.readU32(0x0807A754);
    const mask = mem.readU32(0x0807A758);
    const info = mem.readU32(0x0807A75C);
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | mem.readU16(info +% 0x24)));

    var sub_sector: u16 = sector << 5;
    var src = src_addr;
    const rem_addr = mem.readU32(0x0807A760);
    const step = mem.readU32(info +% 0x18);
    mem.writeU16(rem_addr, @truncate(mem.readU32(mem.readU32(0x0807A764) +% 0x18)));

    var err: u16 = 0;
    while (mem.readU16(rem_addr) != 0) {
        var retries: u16 = 2;
        while (retries != 0) : (retries -%= 1) {
            err = readFlashBytesNative(sub_sector, src);
            if (err == 0) break;
        }
        if (err != 0) break;
        mem.writeU16(rem_addr, mem.readU16(rem_addr) -% @as(u16, @truncate(step)));
        src +%= step;
        sub_sector +%= 1;
    }

    const waitcnt_end = mem.readU32(0x0807A820);
    const mask_end = mem.readU32(0x0807A824);
    mem.writeU16(waitcnt_end, @truncate((mem.readU16(waitcnt_end) & mask_end) | 3));
    return err;
}

pub fn verifyFlashChip() callconv(.c) void {
    if (!abi.enter(0x0807A6F4)) return;
    rt.r[0] = verifyFlashChipNative(@truncate(rt.r[0]), rt.r[1]);
    abi.retLr();
}

pub fn programFlashSectorNative(sector: u16, src_addr: u32) u32 {
    if (sector > 0xF) return mem.readU32(0x0807A050);
    const info = mem.readU32(mem.readU32(0x0807A094));
    const shift: u5 = @truncate(mem.readU8(info +% 0x8));
    const flash_addr = 0x0E00_0000 +% (@as(u32, sector) << shift);
    const init_err: u16 = @truncate(programFlashByteNative(sector));
    return programFlashSectorBodyNative(sector, src_addr, flash_addr, init_err);
}

pub fn programFlashSector() callconv(.c) void {
    if (!abi.enter(0x0807A038)) return;
    rt.r[0] = programFlashSectorNative(@truncate(rt.r[0]), rt.r[1]);
    abi.retLr();
}
pub fn setFlashTimerIntrNative() void {
    const cnt_addr = mem.readU32(0x08079900);
    const cnt = mem.readU16(cnt_addr);
    if (cnt == 0) return;
    const next = cnt -% 1;
    mem.writeU16(cnt_addr, next);
    if (next == 0) {
        mem.writeU8(mem.readU32(0x08079904), 1);
    }
}

pub fn setFlashTimerIntr() callconv(.c) void {
    if (!abi.enter(0x080798D0)) return;
    setFlashTimerIntrNative();
    abi.retLr();
}

pub fn initFlashTimerNative(timer_num: u8, intr_ptr: u32) u32 {
    if (timer_num > 3) return 1;
    const num_addr = mem.readU32(0x08079940);
    mem.writeU8(num_addr, timer_num);
    const reg_ptr = mem.readU32(0x08079944);
    const reg_base = mem.readU32(0x08079948);
    mem.writeU32(reg_ptr, reg_base +% (@as(u32, timer_num) << 2));
    mem.writeU32(intr_ptr, mem.readU32(0x0807994C));
    return 0;
}

pub fn initFlashTimer() callconv(.c) void {
    if (!abi.enter(0x08079908)) return;
    rt.r[0] = initFlashTimerNative(@truncate(rt.r[0]), rt.r[1]);
    abi.retLr();
}

pub fn flashTimerIsrNative(src: u32, dst: u32, size: u32) void {
    var s = src;
    var d = dst;
    var rem = size;
    while (rem != 0) : (rem -%= 1) {
        mem.writeU8(d, mem.readU8(s));
        s +%= 1;
        d +%= 1;
    }
}

pub fn flashTimerIsr() callconv(.c) void {
    if (!abi.enter(0x08079BB0)) return;
    flashTimerIsrNative(rt.r[0], rt.r[1], rt.r[2]);
    abi.retLr();
}
pub fn programFlashByteInner() callconv(.c) void {
    if (!abi.enter(0x08079F92)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = 2;
    rt.r[1] = mem.readU32(rt.r[7] +% 0x8);
    rt.r[2] = 0xFF;
    rt.r[3] = mem.readU32(mem.readU32(0x08079FDC));
    _ = abi.call(math.callViaR3, 0x08079FA1);
    rt.r[14] = saved_lr;
    const res: u16 = @truncate(rt.r[0]);
    const waitcnt_addr = mem.readU32(0x08079FC8);
    const mask = mem.readU32(0x08079FCC);
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | 3));
    rt.r[0] = res;
    rt.r[13] +%= 0x50;
    abi.popRegsSeq(&.{7});
    const ret = abi.popReg();
    rt.r[15] = ret;
    rt.recompReturn(ret);
}
pub fn pollFlashWriteStatusNative(src_byte_ptr: u32, flash_dst: u32) u16 {
    mem.writeU8(0x0E00_5555, 0xAA);
    mem.writeU8(0x0E00_2AAA, 0x55);
    mem.writeU8(0x0E00_5555, 0xA0);
    const val = mem.readU8(src_byte_ptr);
    mem.writeU8(flash_dst, val);
    const saved_lr = rt.r[14];
    rt.r[0] = 1;
    rt.r[1] = flash_dst;
    rt.r[2] = val;
    rt.r[3] = mem.readU32(mem.readU32(0x0807A02C));
    _ = abi.call(math.callViaR3, 0x0807A01D);
    rt.r[14] = saved_lr;
    return @truncate(rt.r[0]);
}

pub fn pollFlashWriteStatus() callconv(.c) void {
    if (!abi.enter(0x08079FE8)) return;
    rt.r[0] = pollFlashWriteStatusNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

pub fn readFlashByteNative(flash_addr: u32) u32 {
    const info = mem.readU32(mem.readU32(0x0807A260));
    var rem = mem.readU32(info +% 0x4);
    var addr = flash_addr;
    while (rem != 0) : (rem -%= 1) {
        if (mem.readU8(addr) != 0xFF) break;
        addr +%= 1;
    }
    return rem;
}

pub fn readFlashByte() callconv(.c) void {
    if (!abi.enter(0x0807A248)) return;
    rt.r[0] = readFlashByteNative(rt.r[0]);
    abi.retLr();
}

pub fn readFlashBlockViaRamNative(sector: u32, fn_addr: u32) u32 {
    const saved_lr = rt.r[14];
    rt.r[0] = sector;
    rt.r[1] = fn_addr;
    _ = abi.call(math.callViaR1, 0x0807A29B);
    rt.r[14] = saved_lr;
    return if (rt.r[0] == 0) 0 else mem.readU32(0x0807A2A4);
}

pub fn readFlashBlockViaRam() callconv(.c) void {
    if (!abi.enter(0x0807A288)) return;
    rt.r[0] = readFlashBlockViaRamNative(rt.r[0], rt.r[1]);
    abi.retLr();
}
pub fn identifyFlashChipFallback() callconv(.c) void {
    if (!abi.enter(0x0807981E)) return;
    rt.r[0] = identifyFlashChipFromIdNative(@truncate(rt.r[0]));
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{7});
    const ret = abi.popReg();
    rt.r[15] = ret;
    rt.recompReturn(ret);
}

pub fn copyFlashFnToRamNative(dst_buf: u32) void {
    mem.writeU32(mem.readU32(0x08079AA8), dst_buf +% 1);
    var src = mem.readU32(0x08079AAC) ^ 1;
    const end = mem.readU32(0x08079AB0);
    var count: u16 = @truncate((end -% mem.readU32(0x08079AAC)) >> 1);
    var dst = dst_buf;
    while (count != 0) : (count -%= 1) {
        mem.writeU16(dst, mem.readU16(src));
        src +%= 2;
        dst +%= 2;
    }
}

pub fn copyFlashFnToRam() callconv(.c) void {
    if (!abi.enter(0x08079A74)) return;
    copyFlashFnToRamNative(rt.r[0]);
    abi.retLr();
}
pub fn eraseFlashChipNative(ram_addr: u32, flash_addr: u32, size: u16) u32 {
    var r = ram_addr;
    var f = flash_addr;
    var rem = size;
    while (rem != 0) : (rem -%= 1) {
        if (mem.readU8(f) != mem.readU8(r)) return f;
        f +%= 1;
        r +%= 1;
    }
    return 0;
}

pub fn eraseFlashChip() callconv(.c) void {
    if (!abi.enter(0x08079CE4)) return;
    rt.r[0] = eraseFlashChipNative(rt.r[0], rt.r[1], @truncate(rt.r[2]));
    abi.retLr();
}
pub fn programFlashByteNative(sector: u16) u32 {
    if (sector > 0xF) return mem.readU32(0x08079F34);
    const waitcnt_addr = mem.readU32(0x08079FC8);
    const mask = mem.readU32(0x08079FCC);
    const info = mem.readU32(mem.readU32(0x08079FD0));
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | mem.readU16(info +% 0x10)));

    const shift: u5 = @truncate(mem.readU8(info +% 0x8));
    const flash_addr = 0x0E00_0000 +% (@as(u32, sector) << shift);
    mem.writeU8(0x0E00_5555, 0xAA);
    mem.writeU8(0x0E00_2AAA, 0x55);
    mem.writeU8(0x0E00_5555, 0x80);
    mem.writeU8(0x0E00_5555, 0xAA);
    mem.writeU8(0x0E00_2AAA, 0x55);
    mem.writeU8(flash_addr, 0x30);

    const saved_lr = rt.r[14];
    rt.r[0] = 2;
    rt.r[1] = flash_addr;
    rt.r[2] = 0xFF;
    rt.r[3] = mem.readU32(mem.readU32(0x08079FDC));
    _ = abi.call(math.callViaR3, 0x08079FA1);
    rt.r[14] = saved_lr;
    const res: u16 = @truncate(rt.r[0]);
    mem.writeU16(waitcnt_addr, @truncate((mem.readU16(waitcnt_addr) & mask) | 3));
    return res;
}

pub fn programFlashByte() callconv(.c) void {
    if (!abi.enter(0x08079F1C)) return;
    rt.r[0] = programFlashByteNative(@truncate(rt.r[0]));
    abi.retLr();
}

pub fn readFlashBytesNative(sector: u16, src_addr: u32) u16 {
    const info = mem.readU32(0x0807A688);
    const shift: u5 = @truncate(mem.readU8(info +% 0x1C));
    var flash_dst = 0x0E00_0000 +% (@as(u32, sector) << shift);
    var src = src_addr;

    const ime_addr = mem.readU32(0x0807A68C);
    const saved_ime = mem.readU16(ime_addr);
    mem.writeU16(ime_addr, 0);

    mem.writeU8(0x0E00_5555, 0xAA);
    mem.writeU8(0x0E00_2AAA, 0x55);
    mem.writeU8(0x0E00_5555, 0xA0);

    var rem = mem.readU32(info +% 0x18);
    while (rem != 0) : (rem -%= 1) {
        mem.writeU8(flash_dst, mem.readU8(src));
        src +%= 1;
        flash_dst +%= 1;
    }

    mem.writeU16(ime_addr, saved_ime);

    const saved_lr = rt.r[14];
    rt.r[0] = 1;
    rt.r[1] = flash_dst -% 1;
    rt.r[2] = mem.readU8(src -% 1);
    rt.r[3] = mem.readU32(mem.readU32(0x0807A6E8));
    _ = abi.call(math.callViaR3, 0x0807A6DD);
    rt.r[14] = saved_lr;
    return @truncate(rt.r[0]);
}

pub fn readFlashBytes() callconv(.c) void {
    if (!abi.enter(0x0807A638)) return;
    rt.r[0] = readFlashBytesNative(@truncate(rt.r[0]), rt.r[1]);
    abi.retLr();
}
