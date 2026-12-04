//! Lifted GBA PPU/OAM shadow register, palette fade, and VRAM bulk-copy helpers.

const std = @import("std");
const rt = @import("runtime");
const state = @import("state.zig");
const state_mod = @import("state.zig");
const save_flash = @import("save_flash.zig");
const proc = @import("proc.zig");
const sprite_anim = @import("sprite_anim.zig");
const menu = @import("menu.zig");
const map = @import("map.zig");
const dispatch = @import("dispatch.zig");
const legacy_clusters = @import("legacy_clusters.zig");
const ui = @import("ui.zig");
const abi = @import("abi.zig");
const bios = @import("bios.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const sound = @import("sound.zig");
const types = @import("types.zig");

/// Decode active-low GBA `KEYINPUT` halfword into active-high 10-bit button mask.
pub inline fn decodeActiveLowKeys(raw_keyinput: u16) u16 {
    return hal.input.decodeActiveLow(raw_keyinput);
}

/// Typed cross-module bridge calling indirect draw dispatch `func_0801B888` with exact ABI state.
pub inline fn drawDispatchCall(comptime ret_addr: u32) bool {
    return abi.call(func_0801B888, ret_addr);
}

/// Typed cross-module bridge calling 2D tilemap rectangle fill `func_08010C70` with exact ABI state.
pub inline fn fillTileRectCall(comptime ret_addr: u32) bool {
    return abi.call(func_08010C70, ret_addr);
}

/// Typed cross-module bridge syncing GBA display control shadow registers (`func_0800FE18`).
pub inline fn syncDisplayRegCall(comptime ret_addr: u32) bool {
    return abi.call(func_0800FE18, ret_addr);
}

/// Typed cross-module bridge marking the active display state dirty (`proc.func_08011804`).
pub inline fn markDisplayDirtyCall(comptime ret_addr: u32) bool {
    return abi.call(proc.func_08011804, ret_addr);
}

/// Typed cross-module bridge copying/clearing a tilemap rectangle (`proc.func_08010C18`).
pub inline fn copyTileRectCall(comptime ret_addr: u32) bool {
    return abi.call(proc.func_08010C18, ret_addr);
}

/// Typed cross-module bridge marking the BG layer dirty (`proc.func_08011814`).
pub inline fn markBgDirtyCall(comptime ret_addr: u32) bool {
    return abi.call(proc.func_08011814, ret_addr);
}

/// Poll GBA `KEYINPUT` (or replay stream when `battle_ui_state+0x32 != 0`) and update `key_state` (`0x0801122C`).
pub fn pollKeypadInput() callconv(.c) void {
    if (!abi.enter(0x0801122C)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(4);

    const mode = mem.readU8(types.addr.battle_ui_state +% 0x32);
    rt.r[0] = mode;
    rt.cpuSub(null, mode, 0, true);

    var poll_hw = (mode == 0);
    if (!poll_hw) {
        abi.fetches(4);
        if (!abi.call(state_mod.link.isLinkReplayInputActive, 0x0801123D)) return;
        abi.fetches(6);
        const is_replay: u8 = @truncate(rt.r[0]);
        abi.setRegNz(&rt.r[0], is_replay);
        rt.cpuSub(null, is_replay, 1, true);
        if (is_replay == 1) {
            abi.fetches(4);
            if (!abi.call(state_mod.link.pollAndSyncLinkInputFrame, 0x08011249)) return;
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            if (!abi.call(state_mod.link.applyLinkInputFrameToPlayers, 0x08011251)) return;
            abi.fetches(3);
            poll_hw = false;
        } else {
            poll_hw = true;
        }
    }

    if (poll_hw) {
        abi.fetches(8);
        const raw_keys = hal.input.readRaw();
        const pressed = decodeActiveLowKeys(raw_keys);
        rt.r[0] = types.key_mask_all;
        rt.r[1] = raw_keys;
        rt.r[2] = types.key_mask_all;
        abi.setRegNz(&rt.r[4], pressed);
    }

    abi.fetches(7);
    rt.r[0] = types.addr.key_state;
    const keys_s16: i16 = @bitCast(@as(u16, @truncate(rt.r[4])));
    abi.setRegNz(&rt.r[1], @bitCast(@as(i32, keys_s16)));
    if (!abi.call(proc.func_080111A8, 0x0801126F)) return;

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Sync shadow palette buffer (`0x0300_1EF0`) into Palette RAM when `[0x0300_0048] == 1` (`0x0801129C`).
pub fn syncShadowPaletteIfDirty() callconv(.c) void {
    if (!abi.enter(0x0801129C)) return;
    abi.fetches(7);
    abi.pushLr();

    const synced = hal.video.readPaletteSyncedFlag();
    rt.r[0] = synced;
    rt.cpuSub(null, synced, 1, true);

    if (synced == 1) {
        abi.fetches(9);
        if (!dma.copyAutoCall(hal.video.pal_shadow_addr, hal.video.pal_ram_addr, hal.video.pal_ram_size, 0x080112B5)) return;
    }

    abi.fetches(4);
    abi.popReturn();
}

/// Clear all 32 palette dirty flags at `0x0201_04B4` (`0x080113D0`).
pub fn clearPaletteDirtyFlags() callconv(.c) void {
    if (!abi.enter(0x080113D0)) return;
    abi.fetches(5);
    var i: i32 = @intCast(hal.video.pal_dirty_count - 1);
    while (i >= 0) : (i -= 1) {
        abi.fetches(7);
        hal.video.writePaletteDirtyFlag(@intCast(i), 0);
    }
    abi.fetches(3);
    rt.r[0] = types.addr.palette_dirty_flags;
    rt.r[1] = 0xFFFF_FFFF;
    rt.r[2] = 0;
    rt.r[3] = types.addr.palette_dirty_flags;
    rt.cpuSub(null, 0xFFFF_FFFF, 0, true);
    abi.retLr();
}

/// Flush shadow palette buffer (`0x0300_1EF0`) into GBA Palette RAM (`0x0500_0000`) (`0x080112C0`).
pub fn flushShadowPalette() callconv(.c) void {
    if (!abi.enter(0x080112C0)) return;
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(4);

    const dispcnt_lo = hal.video.readDispcntLow();
    const forced_blank: u32 = @as(u32, dispcnt_lo) & hal.video.dispcnt_forced_blank;
    rt.r[1] = dispcnt_lo;
    rt.r[0] = forced_blank;
    rt.cpuSub(null, forced_blank, 0, true);

    if (forced_blank != 0) {
        abi.fetches(9);
        if (!dma.copyAutoCall(hal.video.pal_shadow_addr, hal.video.pal_ram_addr, hal.video.pal_ram_size, 0x080112DD)) return;
        abi.fetches(3);
    } else {
        abi.fetches(6);
        rt.r[4] = types.addr.palette_synced_flag;
        const synced = hal.video.readPaletteSyncedFlag();
        rt.r[0] = synced;
        rt.cpuSub(null, synced, 0, true);
        if (synced == 0) {
            abi.fetches(9);
            if (!dma.enqueueOrCopyCall(hal.video.pal_shadow_addr, hal.video.pal_ram_addr, hal.video.pal_ram_size, 0x080112FF)) return;
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 1);
            hal.video.writePaletteSyncedFlag(1);
        }
    }

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

const bg_scroll_ptr_addrs = [_]u32{
    0x0801047C, 0x08010480, 0x08010484, 0x08010488, 0x0801048C,
    0x08010490, 0x08010494, 0x08010498, 0x0801049C, 0x080104A0,
    0x080104A4, 0x080104A8, 0x080104AC,
};

const window_reg_ptr_addrs = [_]u32{
    0x080104C4, 0x080104C8, 0x080104CC, 0x080104D0,
};

fn zeroHalfwordPtrTable(comptime pool_addrs: []const u32, comptime fetches_n: u32) void {
    abi.fetches(fetches_n);
    var last_ptr: u32 = 0;
    for (pool_addrs) |pool_addr| {
        last_ptr = abi.read32(pool_addr);
        abi.write16(last_ptr, 0);
    }
    abi.setRegNz(&rt.r[1], 0);
    rt.r[0] = last_ptr;
    abi.retLr();
}

/// Shared no-op frame callback (`0x0800F094`).
pub fn noopFrameCallback() callconv(.c) void {
    if (!abi.enter(0x0800F094)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Initialize display window / blend shadow registers (`0x0800F170`).
pub fn initDisplayWindowShadow() callconv(.c) void {
    if (!abi.enter(0x0800F170)) return;
    abi.fetches(26);
    const win_ctl_ptr = abi.read32(0x0800F1A0);
    abi.write16(win_ctl_ptr, 0);
    const enabled_mask: u32 = @as(u32, abi.read8(win_ctl_ptr)) | 0x3F;
    abi.write8(win_ctl_ptr, @truncate(enabled_mask));

    abi.write16(abi.read32(0x0800F1A4), 0);
    abi.write16(abi.read32(0x0800F1A8), 0);
    const last_ptr = abi.read32(0x0800F1AC);
    abi.write16(last_ptr, 0);

    rt.r[2] = win_ctl_ptr;
    rt.r[3] = 0;
    rt.r[1] = 0x20;
    abi.setRegNz(&rt.r[0], last_ptr);
    abi.retLr();
}

/// Copy 16-bit shadow display control register from `[0x0800F588]` to `[0x0800F584]` (`0x0800F578`).
pub fn copyDispcntShadow() callconv(.c) void {
    if (!abi.enter(0x0800F578)) return;
    abi.fetches(7);
    const dst = abi.read32(0x0800F584);
    const src = abi.read32(0x0800F588);
    const val = abi.read16(src);
    abi.write16(dst, val);
    rt.r[0] = dst;
    rt.r[1] = val;
    abi.retLr();
}

/// Clear all 13 BG scroll/control shadow registers (`0x08010444`).
pub fn clearBgScrollShadows() callconv(.c) void {
    if (!abi.enter(0x08010444)) return;
    zeroHalfwordPtrTable(&bg_scroll_ptr_addrs, 30);
}

/// Clear all 4 window shadow registers (`0x080104B0`).
pub fn clearWindowShadows() callconv(.c) void {
    if (!abi.enter(0x080104B0)) return;
    zeroHalfwordPtrTable(&window_reg_ptr_addrs, 12);
}

/// OAM queue flush wrapper A (`0x080134E0` -> `0x0801A61C`).
pub fn flushOamQueueA() callconv(.c) void {
    if (!abi.enter(0x080134E0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.legacy_wrap.func_0801A61C, 0x080134E7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// OAM queue flush wrapper B (`0x080134EC` -> `0x0801A660`).
pub fn flushOamQueueB() callconv(.c) void {
    if (!abi.enter(0x080134EC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.legacy_wrap.func_0801A660, 0x080134F3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset palette fade state (`0x08015A08`: calls `0x08014B14(0, 16)` and zeroes `[0x08015A1C]`).
pub fn resetPaletteFadeState() callconv(.c) void {
    if (!abi.enter(0x08015A08)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0x10);
    if (!abi.call(sprite_anim.func_08014B14, 0x08015A13)) return;
    abi.fetches(7);
    abi.write16(abi.read32(0x08015A1C), 0);
    abi.popReturn();
}

/// Copy `0x380` bytes of BG tilemap/tile data using `cpuFastCopy32` (`0x08015A38`).
pub fn func_08015A38() callconv(.c) void {
    if (!abi.enter(0x08015A38)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08015A4C);
    rt.r[1] = abi.read32(0x08015A50);
    abi.setRegNz(&rt.r[2], @as(u32, 0xE0) << 2);
    if (!abi.call(dma.fastCopy32Abi, 0x08015A47)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Copy `0x80` bytes from `[0x08015A68]` into `0x0700_0000` (OAM) using `cpuFastCopy32` (`0x08015A54`).
pub fn func_08015A54() callconv(.c) void {
    if (!abi.enter(0x08015A54)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08015A68);
    abi.setRegNz(&rt.r[1], @as(u32, 0xE0) << 19);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!abi.call(dma.fastCopy32Abi, 0x08015A63)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Initialize 4 system timer/counter bytes `[+0x72..+0x75] = 0x32` on `*(0x0201_00B0)` (`0x08002E88`).
pub fn func_08002E88() callconv(.c) void {
    if (!abi.enter(0x08002E88)) return;
    abi.fetches(17);
    const ptr_loc = abi.read32(0x08002EA8);
    const sys_base = abi.read32(ptr_loc);
    var off: u32 = 0x72;
    while (off <= 0x75) : (off += 1) {
        abi.write8(sys_base +% off, 0x32);
    }
    rt.r[2] = ptr_loc;
    abi.setRegNz(&rt.r[1], 0x32);
    rt.r[0] = sys_base +% 0x75;
    abi.retLr();
}

/// System predicate returning `0` (`0x080045A8`).
pub fn func_080045A8() callconv(.c) void {
    if (!abi.enter(0x080045A8)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Clear system byte `[*(0x0201_00B0) + 0x9C] = 0` (`0x08004F34`).
pub fn func_08004F34() callconv(.c) void {
    if (!abi.enter(0x08004F34)) return;
    abi.fetches(8);
    const dst = abi.read32(abi.read32(0x08004F40)) +% 0x9C;
    abi.write8(dst, 0);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 0);
    abi.retLr();
}

/// Reset system hardware/timing halfwords `+0x6E = 0x0780`, `+0x70 = 0x0970`, `+0x6C = 0` on `*(0x0201_00B0)` (`0x080076FC`).
pub fn func_080076FC() callconv(.c) void {
    if (!abi.enter(0x080076FC)) return;
    abi.fetches(18);
    const sys_base = abi.read32(abi.read32(0x0800771C));
    abi.write16(sys_base +% 0x6E, 0x0780);
    abi.write16(sys_base +% 0x70, 0x0970);
    abi.write8(sys_base +% 0x6C, 0);
    rt.r[3] = sys_base;
    rt.r[2] = 0;
    rt.r[1] = sys_base +% 0x70;
    rt.r[0] = sys_base +% 0x6C;
    abi.retLr();
}

/// Clear hardware init flag `[0x0300_2F24] = 0` (`u8`) (`0x08012BAC`).
pub fn func_08012BAC() callconv(.c) void {
    if (!abi.enter(0x08012BAC)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08012BB4);
    abi.write8(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Reset SIO registers (`RCNT`, `SIOCNT=0x2003`, `SIODATA8=0`) and link-state fields on `[r0]` (`0x08069B1C`).
pub fn func_08069B1C() callconv(.c) void {
    if (!abi.enter(0x08069B1C)) return;
    abi.fetches(24);
    const link = rt.r[0];
    abi.write8(link +% 0x1E, 0);
    abi.write8(link +% 0x18, 0);
    abi.write8(link +% 0x1D, 0);
    abi.write8(link +% 0x4A, 0xF);
    abi.write8(link +% 0x48, 0);
    abi.write16(link +% 0x16, 0);

    const rcnt = abi.read32(0x08069B48);
    abi.write16(rcnt, 0);
    const siocnt = abi.read32(0x08069B4C);
    const siocnt_val = abi.read32(0x08069B50);
    abi.write16(siocnt, @truncate(siocnt_val));
    const siodata = abi.read32(0x08069B54);
    abi.write16(siodata, 0);

    rt.r[2] = siocnt;
    rt.r[3] = siocnt_val;
    rt.r[1] = 0;
    rt.r[0] = siodata;
    abi.retLr();
}

/// Arm hardware timer `u8(r0)` IRQ and configure reload/control registers (`0x08079958`).
pub fn func_08079958() callconv(.c) void {
    if (!abi.enter(0x08079958)) return;
    abi.fetches(69);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;
    const frame = rt.r[13];

    const slot_idx: u8 = @truncate(rt.r[0]);
    abi.write8(frame, slot_idx);
    const slot_ptr = abi.read32(abi.read32(0x080799E0)) +% (@as(u32, slot_idx) *% 6);
    abi.write32(frame +% 4, slot_ptr);

    const ime_addr = abi.read32(0x080799E8);
    abi.write16(abi.read32(0x080799E4), abi.read16(ime_addr));
    abi.write16(ime_addr, 1);

    const ie_addr = abi.read32(0x080799EC);
    const timer_shift: u5 = @truncate(abi.read8(abi.read32(0x080799F0)));
    const irq_mask: u32 = @as(u32, 8) << timer_shift;
    abi.write16(ie_addr, @truncate(abi.read16(ie_addr) | irq_mask));
    abi.write8(abi.read32(0x080799F4), 0);

    var cur = slot_ptr;
    const reload_val = abi.read16(cur);
    abi.write16(abi.read32(0x080799F8), reload_val);
    cur +%= 2;

    const timer_reg_ptr = abi.read32(0x080799FC);
    const mmio_base = abi.read32(timer_reg_ptr);
    abi.write16(mmio_base, abi.read16(cur));
    cur +%= 2;
    const last_val = abi.read16(cur);
    abi.write16(mmio_base +% 2, last_val);
    cur +%= 2;
    abi.write32(frame +% 4, cur);
    abi.write32(timer_reg_ptr, mmio_base);

    rt.r[1] = mmio_base;
    rt.r[2] = frame +% 4;
    rt.r[3] = cur;
    rt.updateNz(mmio_base);

    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Disarm hardware timer IRQ and restore `IME` (`0x08079A00`).
pub fn func_08079A00() callconv(.c) void {
    if (!abi.enter(0x08079A00)) return;
    abi.fetches(37);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const timer_reg_ptr = abi.read32(0x08079A48);
    const mmio_base = abi.read32(timer_reg_ptr);
    abi.write16(mmio_base, 0);
    abi.write16(mmio_base +% 2, 0);
    abi.write32(timer_reg_ptr, mmio_base);

    const ie_addr = abi.read32(0x08079A4C);
    const timer_shift: u5 = @truncate(abi.read8(abi.read32(0x08079A50)));
    const inv_mask: u32 = ~(@as(u32, 8) << timer_shift);
    abi.write16(ie_addr, @truncate(abi.read16(ie_addr) & inv_mask));

    const ime_addr = abi.read32(0x08079A54);
    const saved_ime_addr = abi.read32(0x08079A58);
    const saved_ime = abi.read16(saved_ime_addr);
    abi.write16(ime_addr, saved_ime);

    rt.r[1] = saved_ime_addr;
    rt.r[2] = saved_ime;
    rt.r[3] = inv_mask;

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Hardware runtime no-op stub (`0x0807AE10`).
pub fn func_0807AE10() callconv(.c) void {
    if (!abi.enter(0x0807AE10)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Register IRQ handler `r1` at vector index `r0` (`0x0300_6630[r0]`) (`0x0807AE50`).
pub fn registerIrqHandler() callconv(.c) void {
    if (!abi.enter(0x0807AE50)) return;
    abi.fetches(7);
    const table = abi.read32(0x0807AE5C);
    const slot = (rt.r[0] << 2) +% table;
    abi.write32(slot, rt.r[1]);
    rt.r[2] = table;
    rt.r[0] = slot;
    abi.retLr();
}

/// Trigger immediate DMA3 copy `(src=r0, dst=r1, count=u16(r2))` (`0x0807B2DC`).
pub fn triggerImmediateDma3() callconv(.c) void {
    if (!abi.enter(0x0807B2DC)) return;
    abi.fetches(22);
    const sad: u32 = abi.read32(0x0807B304);
    abi.write16(sad, @truncate(rt.r[0]));
    abi.write16(sad +% 2, @truncate(rt.asrConst(rt.r[0], 16)));
    const dad = abi.read32(0x0807B308);
    abi.write16(dad, @truncate(rt.r[1]));
    abi.write16(dad +% 2, @truncate(rt.asrConst(rt.r[1], 16)));
    abi.write16(dad +% 4, @truncate(rt.r[2]));
    const cnt_hi = abi.read32(0x0807B30C);
    abi.write16(cnt_hi, 0x8000);

    rt.r[3] = sad +% 2;
    rt.r[2] = 0x8000;
    rt.r[1] = cnt_hi;
    abi.setRegNz(&rt.r[0], 0x8000);
    abi.retLr();
}

/// Configure arbitrary GBA DMA channel `r0` (`sad=r2, dad=r1, cnt_lo=r3, cnt_hi=sp[0]`) (`0x0807B310`).
pub fn configureDmaChannel() callconv(.c) void {
    if (!abi.enter(0x0807B310)) return;
    abi.fetches(20);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const cnt_hi_arg: u16 = @truncate(abi.read32(rt.r[13] +% 0x10));
    const ch_off = rt.r[0] *% 12;
    const sad_base = abi.read32(0x0807B334);
    abi.write32(ch_off +% sad_base, rt.r[2]);
    const dad_base = abi.read32(0x0807B338);
    abi.write32(ch_off +% dad_base, rt.r[1]);
    abi.write16(ch_off +% (sad_base +% 8), @truncate(rt.r[3]));
    const cnt_hi_base = abi.read32(0x0807B33C);
    const dst_hi = ch_off +% cnt_hi_base;
    abi.write16(dst_hi, cnt_hi_arg);

    rt.r[0] = dst_hi;
    rt.r[1] = cnt_hi_base;
    rt.r[2] = dad_base;
    rt.r[3] = sad_base +% 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Runtime library no-op stub (`0x0807B51C`).
pub fn func_0807B51C() callconv(.c) void {
    if (!abi.enter(0x0807B51C)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Indirect call via `r1` to IWRAM handler `0x0300_6A0D` (`0x0801B850`).
pub fn func_0801B850() callconv(.c) void {
    if (!abi.enter(0x0801B850)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[1] = abi.read32(0x0801B85C);
    if (!abi.call(math.callViaR1, 0x0801B859)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Indirect call via `r1` to IWRAM handler `0x0300_6CCD` (`0x0801B860`).
pub fn func_0801B860() callconv(.c) void {
    if (!abi.enter(0x0801B860)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[1] = abi.read32(0x0801B86C);
    if (!abi.call(math.callViaR1, 0x0801B869)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Indirect call via `r3` to IWRAM handler `0x0300_680D` with `u16(r1, r2)` (`0x0801B870`).
pub fn func_0801B870() callconv(.c) void {
    if (!abi.enter(0x0801B870)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[1] &= 0xFFFF;
    rt.r[2] &= 0xFFFF;
    rt.updateNz(rt.r[2]);
    rt.r[3] = abi.read32(0x0801B884);
    if (!abi.call(math.callViaR3, 0x0801B881)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Indirect call via `r4` to IWRAM handler `0x0300_6725` with `(i16(r0), i16(r1), r2, u16(r3))` (`0x0801B888`).
pub fn func_0801B888() callconv(.c) void {
    if (!abi.enter(0x0801B888)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[3] &= 0xFFFF;
    rt.r[4] = abi.read32(0x0801B8A4);
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    rt.updateNz(rt.r[1]);
    if (!legacy_clusters.callViaR4Call(0x0801B89D)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Indirect call via `r3` to IWRAM handler `0x0300_666D` with `u16(r2)` (`0x0801B8A8`).
pub fn func_0801B8A8() callconv(.c) void {
    if (!abi.enter(0x0801B8A8)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[2] &= 0xFFFF;
    rt.updateNz(rt.r[2]);
    rt.r[3] = abi.read32(0x0801B8B8);
    if (!abi.call(math.callViaR3, 0x0801B8B5)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/initialize hardware buffers via `0x0800FE24` (`0x0800FE18`).
pub fn func_0800FE18() callconv(.c) void {
    if (!abi.enter(0x0800FE18)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!dma.copyVramCheckedCall(0x0800FE1F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set fade/window mask `(0x14, 6)`, sync display shadow, and zero scroll registers (`0x0801036C`).
pub fn func_0801036C() callconv(.c) void {
    if (!abi.enter(0x0801036C)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0x14);
    abi.setRegNz(&rt.r[1], 6);
    if (!abi.call(proc.func_080103AC, 0x08010377)) return;
    abi.fetches(17);
    abi.write16(abi.read32(0x08010394), abi.read16(abi.read32(0x08010398)));
    inline for ([_]u32{ 0x0801039C, 0x080103A0, 0x080103A4, 0x080103A8 }) |ref| {
        abi.write16(abi.read32(ref), 0);
    }
    abi.popReturn();
}

/// Disable display/VBlank IRQ flags (`0x11`) and mask DMA channel flags via `0x0807AE60` (`0x08010AD8`).
pub fn func_08010AD8() callconv(.c) void {
    if (!abi.enter(0x08010AD8)) return;
    abi.fetches(14);
    abi.pushLr();
    const ctrl = abi.read32(0x08010AF4);
    abi.write8(ctrl, abi.read8(ctrl) & ~@as(u8, 0x11));
    abi.setRegNz(&rt.r[0], 1);
    rt.r[1] = @bitCast(@as(i32, -3));
    if (!abi.call(math.testHwFlagMaskAbi, 0x08010AF1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/flush hardware state block `0x08010B24` via `0x0800FBEC` (`0x08010B18`).
pub fn func_08010B18() callconv(.c) void {
    if (!abi.enter(0x08010B18)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08010B24);
    if (!abi.call(func_0800FBEC, 0x08010B21)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Forward to `func_08010AD8` (`0x08010B44`).
pub fn func_08010B44() callconv(.c) void {
    if (!abi.enter(0x08010B44)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_08010AD8, 0x08010B4B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Enable IRQ flag bit `0x08`, sync shadow register, and configure timer/IRQ via `0x0807AE60` (`0x08010B50`).
pub fn func_08010B50() callconv(.c) void {
    if (!abi.enter(0x08010B50)) return;
    abi.fetches(15);
    abi.pushLr();
    const ctrl = abi.read32(0x08010B70);
    abi.write8(ctrl, abi.read8(ctrl) | 0x08);
    abi.write16(abi.read32(0x08010B74), abi.read16(ctrl));
    abi.setRegNz(&rt.r[0], 2);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(math.testHwFlagMaskAbi, 0x08010B6B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear IRQ bits `0x09`, sync shadow register, and mask via `0x0807AE60` (`0x08010B78`).
pub fn func_08010B78() callconv(.c) void {
    if (!abi.enter(0x08010B78)) return;
    abi.fetches(17);
    abi.pushLr();
    const ctrl = abi.read32(0x08010B9C);
    abi.write8(ctrl, abi.read8(ctrl) & ~@as(u8, 0x09));
    abi.write16(abi.read32(0x08010BA0), abi.read16(ctrl));
    abi.setRegNz(&rt.r[0], 1);
    rt.r[1] = @bitCast(@as(i32, -2));
    if (!abi.call(math.testHwFlagMaskAbi, 0x08010B97)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch 5-arg `(i16 r0, i16 r1, 0x080422E8, packed (arg4<<12 | r3))` via IWRAM trampoline (`0x080422C4`).
pub fn func_080422C4() callconv(.c) void {
    if (!abi.enter(0x080422C4)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const arg3_hi = rt.r[3] << 16;
    const arg4 = abi.read32(rt.r[13] +% 8);
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    rt.r[2] = abi.read32(0x080422E8);
    rt.r[3] = ((arg4 << 28) | arg3_hi) >> 16;
    if (!abi.call(func_0801B888, 0x080422E1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Transfer `0x4000`-strided BG/OBJ block from bits `[3:2]` of `[0x08043854]` via `0x0801B850` (`0x0804383C`).
pub fn func_0804383C() callconv(.c) void {
    if (!abi.enter(0x0804383C)) return;
    abi.fetches(12);
    abi.pushLr();
    const bank = (abi.read32(abi.read32(0x08043854)) << 28) >> 30;
    rt.r[1] = abi.read32(0x08043858);
    rt.r[0] = (bank << 14) +% rt.r[1];
    if (!abi.call(func_0801B850, 0x08043851)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Transfer `0x4000`-strided BG/OBJ block from bits `[3:2]` of `[0x08043884]` via `0x0801B860` and clear `*(0x0804388C)+0x8D0` (`0x0804385C`).
pub fn func_0804385C() callconv(.c) void {
    if (!abi.enter(0x0804385C)) return;
    abi.fetches(12);
    abi.pushLr();
    const bank = (abi.read32(abi.read32(0x08043884)) << 28) >> 30;
    rt.r[1] = abi.read32(0x08043888);
    rt.r[0] = (bank << 14) +% rt.r[1];
    if (!abi.call(func_0801B860, 0x08043871)) return;

    abi.fetches(11);
    const dst = abi.read32(abi.read32(0x0804388C)) +% (0x8D << 4);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 0);
    abi.write8(dst, 0);
    abi.popReturn();
}

/// Upload masked `[0..0xF0)` BG/sprite table slice via `0x0801B888` (`0x0804890C`).
pub fn func_0804890C() callconv(.c) void {
    if (!abi.enter(0x0804890C)) return;
    abi.fetches(16);
    abi.pushLr();
    const cur = abi.read16(abi.read32(abi.read32(0x0804892C)) +% 0x2A);
    const mask = abi.read32(0x08048930);
    rt.r[0] = (0xF0 -% cur) & mask;
    rt.r[2] = abi.read32(0x08048934);
    rt.r[3] = abi.read32(0x08048938);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(func_0801B888, 0x08048929)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn uploadBgTileSliceFFA8(
    comptime r2_shift: u5,
    comptime count_shift: u5,
    comptime src_tbl_ref: u32,
    comptime dst_base_ref: u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(21);
    abi.pushLr();
    const idx = rt.r[0] & 0xFFFF;
    const dst_off = (rt.r[2] << r2_shift) >> 16;
    const src_off = (idx << 29) >> 16;
    const tbl = abi.read32(src_tbl_ref) +% 0x18;
    rt.r[3] = tbl;
    rt.r[0] = abi.read32(tbl +% (idx << 5)) +% dst_off;
    rt.r[1] = src_off +% abi.read32(dst_base_ref);
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << count_shift);
    if (!abi.call(dma.enqueueOrCopyVblank, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn drawWrappedObj1B888(comptime mask_ref: u32, comptime data_ref: u32, comptime attr_or_ref: u32, comptime is_imm_attr: bool, comptime ret_addr: u32) void {
    abi.fetches(if (is_imm_attr) 19 else 18);
    abi.pushLr();
    rt.r[0] = (rt.r[0] +% 0x200) & abi.read32(mask_ref);
    rt.r[1] = (rt.r[1] +% 0x100) & 0xFF;
    rt.r[2] = abi.read32(data_ref);
    if (is_imm_attr) {
        abi.setRegNz(&rt.r[3], attr_or_ref);
    } else {
        rt.r[3] = abi.read32(attr_or_ref);
    }
    if (!abi.call(func_0801B888, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Decompress LZ77 resource from `0x18`-strided table `[0x08052AB0]+4[r0]` (`0x08052A98`).
pub fn func_08052A98() callconv(.c) void {
    if (!abi.enter(0x08052A98)) return;
    abi.fetches(12);
    abi.pushLr();
    const base = abi.read32(0x08052AB0) +% 4;
    rt.r[3] = base;
    rt.r[2] = (((rt.r[0] << 1) +% rt.r[0]) << 3) +% base;
    rt.r[0] = abi.read32(rt.r[2]);
    if (!abi.call(bios.lz77UnCompVramAbi, 0x08052AAD)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// CpuFastSet upload from `0x18`-strided table `[0x08052ADC]+0xC[r0]` indexed by `[0x08052AE0]` (`0x08052AB4`).
pub fn func_08052AB4() callconv(.c) void {
    if (!abi.enter(0x08052AB4)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tbl = abi.read32(0x08052ADC) +% 0xC;
    const sub: u32 = @as(u32, abi.read16(abi.read32(0x08052AE0))) << 2;
    const slot = ((rt.r[0] << 1) +% rt.r[0]) << 3;
    rt.r[5] = tbl;
    rt.r[3] = slot;
    rt.r[4] = tbl +% (sub +% slot);
    rt.r[0] = abi.read32(rt.r[4]);
    rt.r[2] = (rt.r[2] << 9) >> 11;
    if (!abi.call(bios.cpuFastSetAbi, 0x08052AD5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA tile slice (`0x200` bytes) via `0x0800FFA8` (`0x08054194`).
pub fn func_08054194() callconv(.c) void {
    if (!abi.enter(0x08054194)) return;
    uploadBgTileSliceFFA8(25, 2, 0x080541C0, 0x080541C4, 0x080541BB);
}

/// DMA tile slice (`0x400` bytes) via `0x0800FFA8` (`0x08054610`).
pub fn func_08054610() callconv(.c) void {
    if (!abi.enter(0x08054610)) return;
    uploadBgTileSliceFFA8(26, 3, 0x0805463C, 0x08054640, 0x08054637);
}

/// DMA tile slice (`0x800` bytes) via `0x0800FFA8` (`0x0805505C`).
pub fn func_0805505C() callconv(.c) void {
    if (!abi.enter(0x0805505C)) return;
    uploadBgTileSliceFFA8(27, 4, 0x08055088, 0x0805508C, 0x08055083);
}

/// Set display/blend IRQ flags at `0x08059E3C`/`0x08059E40` and refresh via `0x08010574` (`0x08059E14`).
pub fn func_08059E14() callconv(.c) void {
    if (!abi.enter(0x08059E14)) return;
    abi.fetches(19);
    abi.pushLr();
    const r_a = abi.read32(0x08059E3C);
    abi.write8(r_a, abi.read8(r_a) | 0x08);
    const r_b = abi.read32(0x08059E40);
    abi.write8(r_b, abi.read8(r_b) | 0x01);
    rt.r[1] = r_b;
    rt.r[2] = abi.read8(r_b +% 1);
    rt.r[0] = 0x80 | rt.r[2];
    abi.write8(r_b +% 1, @truncate(rt.r[0]));
    if (!abi.call(proc.func_08010574, 0x08059E37)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw masked sprite from descriptor `[r0+0x24/+0x28/+0x3C/+0x40]` via `0x0801B888` (`0x0806A638`).
pub fn func_0806A638() callconv(.c) void {
    if (!abi.enter(0x0806A638)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const mask = abi.read32(0x0806A664);
    rt.r[4] = (abi.read32(rt.r[0] +% 0x24) +% 0x200) & mask;
    rt.r[1] = (abi.read32(rt.r[0] +% 0x28) +% (mask -% 0xFF)) & 0xFF;
    rt.r[2] = abi.read32(rt.r[0] +% 0x3C);
    rt.r[3] = abi.read16(rt.r[0] +% 0x40);
    rt.r[0] = rt.r[4];
    if (!abi.call(func_0801B888, 0x0806A65F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Sync parent `(r0+0x20)` coordinates `+0x24/+0x28` and render via `0x0801B888` (`0x0806BB20`).
pub fn func_0806BB20() callconv(.c) void {
    if (!abi.enter(0x0806BB20)) return;
    abi.fetches(17);
    abi.pushLr();
    const parent = abi.read32(rt.r[0] +% 0x20);
    const x = abi.read32(parent +% 0x24);
    const y = abi.read32(parent +% 0x28);
    abi.write32(rt.r[0] +% 0x24, x);
    abi.write32(rt.r[0] +% 0x28, y);
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(x)));
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(y)));
    rt.r[2] = abi.read32(0x0806BB44);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(func_0801B888, 0x0806BB3F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload 32-byte OBJ palette bank `(r0 & 0xF) + 0x10` from `0x0806CB4C` via `0x08011330` (`0x0806CB34`).
pub fn func_0806CB34() callconv(.c) void {
    if (!abi.enter(0x0806CB34)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[1] = (((rt.r[0] & 0xF) +% 0x10) << 5);
    rt.r[0] = abi.read32(0x0806CB4C);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0806CB47)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload `0x100`-byte OBJ tiles into `0x0601_0000 + ((r1 & [0x0806CC44]) << 5)` via `0x0800FFA8` (`0x0806CC18`).
pub fn func_0806CC18() callconv(.c) void {
    if (!abi.enter(0x0806CC18)) return;
    abi.fetches(21);
    abi.pushLr();
    const slot = (rt.r[1] & abi.read32(0x0806CC44)) << 5;
    rt.r[0] = ((rt.r[0] +% 6) << 8) +% abi.read32(0x0806CC48);
    rt.r[3] = (slot | 0x10000) +% 0x0600_0000;
    rt.r[1] = rt.r[3];
    abi.setRegNz(&rt.r[2], 0x100);
    if (!dma.enqueueOrCopyAbiCall(0x0806CC3F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Select tile descriptor `0x0806CC70[r0]` and upload via `0x0800FE18` (`0x0806CC4C`).
pub fn func_0806CC4C() callconv(.c) void {
    if (!abi.enter(0x0806CC4C)) return;
    abi.fetches(15);
    abi.pushLr();
    const slot = (rt.r[1] & abi.read32(0x0806CC6C)) << 5;
    rt.r[0] = abi.read32(abi.read32(0x0806CC70) +% (rt.r[0] << 2));
    rt.r[2] = slot +% abi.read32(0x0806CC74);
    rt.r[1] = rt.r[2];
    if (!abi.call(func_0800FE18, 0x0806CC67)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload `0x580` bytes from `0x0806CCA0` into `0x0601_0000 + ((r0 & [0x0806CC9C]) << 5)` via `0x0800FFA8` (`0x0806CC78`).
pub fn func_0806CC78() callconv(.c) void {
    if (!abi.enter(0x0806CC78)) return;
    abi.fetches(17);
    abi.pushLr();
    const slot = (rt.r[0] & abi.read32(0x0806CC9C)) << 5;
    rt.r[0] = abi.read32(0x0806CCA0);
    rt.r[1] = (slot | 0x10000) +% 0x0600_0000;
    abi.setRegNz(&rt.r[2], 0x580);
    if (!dma.enqueueOrCopyAbiCall(0x0806CC97)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload 32-byte palette slot `(r0 & 0x7FF) << 5` from `0x0806CEB8` via `0x08011330` (`0x0806CEA4`).
pub fn func_0806CEA4() callconv(.c) void {
    if (!abi.enter(0x0806CEA4)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[1] = (rt.r[0] << 21) >> 16;
    rt.r[0] = abi.read32(0x0806CEB8);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0806CEB5)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw wrapped `(x+0x200, y+0x100)` OBJ with `attr=0xD000` via `0x0801B888` (`0x0806D7AC`).
pub fn func_0806D7AC() callconv(.c) void {
    if (!abi.enter(0x0806D7AC)) return;
    drawWrappedObj1B888(0x0806D7D4, 0x0806D7D8, 0xD000, true, 0x0806D7CF);
}

/// Draw wrapped `(x+0x200, y+0x100)` OBJ with `[0x0806D808]` attr via `0x0801B888` (`0x0806D7DC`).
pub fn func_0806D7DC() callconv(.c) void {
    if (!abi.enter(0x0806D7DC)) return;
    drawWrappedObj1B888(0x0806D800, 0x0806D804, 0x0806D808, false, 0x0806D7FD);
}

fn popPcReturn() void {
    rt.r[15] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.recompReturn(rt.r[15]);
}

fn clearFlashCmdZero(comptime ret_addr: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0807B51C, ret_addr)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0);
    popPcReturn();
}

/// Draw masked OBJ at `(r0+[0x0806E0D0], r1+[0x0806E0D8])` with attr from `[*(0x0806E0CC)+0xD+r2]` (`0x0806E098`).
pub fn func_0806E098() callconv(.c) void {
    if (!abi.enter(0x0806E098)) return;
    abi.fetches(24);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const st = abi.read32(abi.read32(0x0806E0CC));
    const attr_hi = @as(u32, abi.read8(st +% 0xD +% rt.r[2])) << 18;
    const mask = abi.read32(0x0806E0D4);
    rt.r[4] = abi.read32(0x0806E0E0);
    rt.r[0] = (rt.r[0] +% abi.read32(0x0806E0D0)) & mask;
    rt.r[1] = (rt.r[1] +% abi.read32(0x0806E0D8)) & 0xFF;
    rt.r[2] = abi.read32(0x0806E0DC);
    rt.r[3] = (attr_hi +% rt.r[4]) >> 16;
    if (!abi.call(func_0801B888, 0x0806E0C5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw wrapped OBJ from `[r0+0x28, r0+0x2A]` with `0x0806F594` via `0x0801B888` (`0x0806F56C`).
pub fn func_0806F56C() callconv(.c) void {
    if (!abi.enter(0x0806F56C)) return;
    abi.fetches(20);
    abi.pushLr();
    const obj = rt.r[0];
    rt.r[0] = (abi.read16(obj +% 0x28) +% 0x200) & 0x1FF;
    rt.r[1] = (abi.read16(obj +% 0x2A) +% 0x100) & 0xFF;
    rt.r[2] = abi.read32(0x0806F594);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(func_0801B888, 0x0806F591)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw wrapped OBJ at `([0x08073D6C], [0x08073D78])` with `attr=0x1000` via `0x0801B888` (`0x08073D40`).
pub fn func_08073D40() callconv(.c) void {
    if (!abi.enter(0x08073D40)) return;
    abi.fetches(21);
    abi.pushLr();
    const mask = abi.read32(0x08073D74);
    rt.r[0] = (abi.read16(abi.read32(0x08073D6C)) +% abi.read32(0x08073D70)) & mask;
    rt.r[1] = (abi.read16(abi.read32(0x08073D78)) +% (mask -% 0xFB)) & 0xFF;
    rt.r[2] = abi.read32(0x08073D7C);
    abi.setRegNz(&rt.r[3], 0x80 << 5);
    if (!abi.call(func_0801B888, 0x08073D67)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw fixed-position OBJ at `(0x38, 0x8C)` with data `0x08075B28` and `attr=0x2200` (`0x08075B14`).
pub fn func_08075B14() callconv(.c) void {
    if (!abi.enter(0x08075B14)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[2] = abi.read32(0x08075B28);
    abi.setRegNz(&rt.r[3], 0x88 << 6);
    abi.setRegNz(&rt.r[0], 0x38);
    abi.setRegNz(&rt.r[1], 0x8C);
    if (!abi.call(func_0801B888, 0x08075B25)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Copy `16`-byte block `0x0807ACF8 -> 0x0807ACFC` via `0x0807AFF4` (`0x0807ACE8`).
pub fn func_0807ACE8() callconv(.c) void {
    if (!abi.enter(0x0807ACE8)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0807ACF8);
    rt.r[1] = abi.read32(0x0807ACFC);
    abi.setRegNz(&rt.r[2], 0x10);
    if (!abi.call(math.initSlotPoolAbi, 0x0807ACF5)) return;
    abi.fetches(3);
    popPcReturn();
}

/// Dispatch serial/hardware link callback `0x0807B090(0x0807AD70, r0)` (`0x0807AD64`).
pub fn func_0807AD64() callconv(.c) void {
    if (!abi.enter(0x0807AD64)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[1] = rt.r[0];
    rt.r[0] = abi.read32(0x0807AD70);
    if (!abi.call(math.allocSlotEntryAbi, 0x0807AD6F)) return;
    abi.fetches(3);
    popPcReturn();
}

/// Forward `r0 + 0x400` to SRAM/Flash sector accessor `0x0807B340` (`0x0807B37C`).
pub fn func_0807B37C() callconv(.c) void {
    if (!abi.enter(0x0807B37C)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    abi.setRegNz(&rt.r[4], 0x80 << 4);
    rt.r[0] +%= rt.r[4];
    if (!abi.call(math.blitTileRowsAbi, 0x0807B389)) return;
    abi.fetches(3);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popPcReturn();
}

/// Clear Flash command state via `0x0807B51C` and return `0` (`0x0807B628`).
pub fn func_0807B628() callconv(.c) void {
    if (!abi.enter(0x0807B628)) return;
    clearFlashCmdZero(0x0807B62F);
}

/// Clear Flash command state via `0x0807B51C` and return `0` (`0x0807B6A2`).
pub fn func_0807B6A2() callconv(.c) void {
    if (!abi.enter(0x0807B6A2)) return;
    clearFlashCmdZero(0x0807B6A9);
}

/// Clear Flash command state via `0x0807B51C` and return `0` (`0x0807B762`).
pub fn func_0807B762() callconv(.c) void {
    if (!abi.enter(0x0807B762)) return;
    clearFlashCmdZero(0x0807B769);
}

/// Spill `{r0..r3}` on stack and invoke `0x0807C508(sp)` (`0x0807CE10`).
pub fn func_0807CE10() callconv(.c) void {
    if (!abi.enter(0x0807CE10)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 0x10;
    abi.write32(rt.r[13], rt.r[0]);
    abi.write32(rt.r[13] +% 4, rt.r[1]);
    abi.write32(rt.r[13] +% 8, rt.r[2]);
    abi.write32(rt.r[13] +% 12, rt.r[3]);
    rt.r[0] = rt.r[13];
    if (!abi.call(math.fpcmpPartsDoubleAbi, 0x0807CE23)) return;
    abi.fetches(4);
    rt.r[13] +%= 0x10;
    popPcReturn();
}

/// Set `[0x08010568] = 0x80`, zero `[0x0801056C]` and `[0x08010570]`, and run display init sequence (`0x08010544`).
pub fn func_08010544() callconv(.c) void {
    if (!abi.enter(0x08010544)) return;
    abi.fetches(13);
    abi.pushLr();
    abi.write16(abi.read32(0x08010568), 0x80);
    abi.write16(abi.read32(0x0801056C), 0);
    abi.setRegNz(&rt.r[1], 0);
    abi.write16(abi.read32(0x08010570), 0);
    if (!abi.call(clearBgScrollShadows, 0x0801055B)) return;

    abi.fetches(4);
    if (!abi.call(clearWindowShadows, 0x0801055F)) return;

    abi.fetches(4);
    if (!abi.call(proc.func_080104D4, 0x08010563)) return;

    abi.fetches(4);
    abi.popReturn();
}

fn setupIrqMasksAndTail(
    comptime call_tail: fn () callconv(.c) void,
    comptime tail_arg_ref: ?u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[1] = rt.r[0];
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(registerIrqHandler, ret1)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 2);
    abi.setRegNz(&rt.r[1], 2);
    if (!abi.call(math.testHwFlagMaskAbi, ret2)) return;

    abi.fetches(if (tail_arg_ref != null) 5 else 4);
    if (tail_arg_ref) |ref| {
        rt.r[0] = abi.read32(ref);
    }
    if (!abi.call(call_tail, ret3)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Register IRQ handlers `(1, r0)` / `(2, 2)` and flush `[0x08010B14]` (`0x08010AF8`).
pub fn func_08010AF8() callconv(.c) void {
    if (!abi.enter(0x08010AF8)) return;
    setupIrqMasksAndTail(func_0800FBEC, 0x08010B14, 0x08010B03, 0x08010B0B, 0x08010B11);
}

/// Register IRQ handlers `(1, r0)` / `(2, 2)` and reset hardware state (`0x08010B28`).
pub fn func_08010B28() callconv(.c) void {
    if (!abi.enter(0x08010B28)) return;
    setupIrqMasksAndTail(dma.setVramFlushFlag, null, 0x08010B33, 0x08010B3B, 0x08010B3F);
}

/// Select IRQ vector `0x08017854[i16([0x08017858])]` via `0x08010AF8` and init audio (`0x08017838`).
pub fn func_08017838() callconv(.c) void {
    if (!abi.enter(0x08017838)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x08017854);
    const idx = @as(u32, @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08017858))) << 2));
    rt.r[0] = abi.read32(idx +% tbl);
    if (!abi.call(func_08010AF8, 0x0801784D)) return;

    abi.fetches(4);
    if (!abi.call(sound.triggerSongStopAbi, 0x08017851)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Reset display/IRQ via `0x08010B18` and reset audio mixer via `0x0803D790` (`0x0801785C`).
pub fn func_0801785C() callconv(.c) void {
    if (!abi.enter(0x0801785C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_08010B18, 0x08017863)) return;

    abi.fetches(4);
    if (!abi.call(sound.updateM4aFrameAbi, 0x08017867)) return;

    abi.fetches(4);
    abi.popReturn();
}

fn popReturnPcHw() void {
    const pc_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[15] = pc_val;
    rt.recompReturn(pc_val);
}

/// Clear IRQ mask via `0x0807AE60(0, 0)` and flush `0x0807ACE8` (`0x0807AD00`).
pub fn func_0807AD00() callconv(.c) void {
    if (!abi.enter(0x0807AD00)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(math.testHwFlagMaskAbi, 0x0807AD0B)) return;
    abi.fetches(4);
    if (!abi.call(func_0807ACE8, 0x0807AD0F)) return;
    abi.fetches(3);
    popReturnPcHw();
}

/// Reset hardware via `0x0807AD00` and sync audio/state `0x080386E4` (`0x0807AD10`).
pub fn func_0807AD10() callconv(.c) void {
    if (!abi.enter(0x0807AD10)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0807AD00, 0x0807AD17)) return;
    abi.fetches(4);
    if (!abi.call(state.loop.gbaEntryPointMain, 0x0807AD1B)) return;
    abi.fetches(3);
    popReturnPcHw();
}

/// Configure Flash timing `0x0807B13C([0x0807AD84])` and finish `0x0807AD64` (`0x0807AD74`).
pub fn func_0807AD74() callconv(.c) void {
    if (!abi.enter(0x0807AD74)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0807AD84);
    if (!abi.call(math.freeSlotEntryAbi, 0x0807AD7D)) return;
    abi.fetches(4);
    if (!abi.call(func_0807AD64, 0x0807AD81)) return;
    abi.fetches(3);
    popReturnPcHw();
}

/// Poll hardware ready `0x0807AD88` then commit `0x0807ADF0` (`0x0807AE04`).
pub fn func_0807AE04() callconv(.c) void {
    if (!abi.enter(0x0807AE04)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(math.readHwStatusFlagAbi, 0x0807AE0B)) return;
    abi.fetches(4);
    if (!abi.call(math.waitVCountLowZeroAbi, 0x0807AE0F)) return;
    abi.fetches(3);
    popReturnPcHw();
}

/// Fill a `(width, height)` BG tilemap rectangle at `base + x*2 + y*0x40` with `fill_val` (`0x08010C70`).
pub fn func_08010C70() callconv(.c) void {
    if (!abi.enter(0x08010C70)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const base = rt.r[0];
    const tx = rt.r[1] & 0xFFFF;
    const ty = rt.r[2] & 0xFFFF;
    const width = rt.r[3] & 0xFFFF;
    const height = abi.read32(rt.r[13] +% 0x14) & 0xFFFF;
    const fill_val: u16 = @truncate(abi.read32(rt.r[13] +% 0x18));
    const start_addr = base +% (tx << 1) +% (ty << 6);

    var out_r0 = base +% (tx << 1);
    var out_r1 = tx << 1;
    var row: u32 = 0;
    var row_tiles: u32 = 0;
    while (row < height) {
        abi.fetches(9);
        out_r1 = start_addr +% (row_tiles << 1);
        out_r0 = 0;
        row_tiles +%= 0x20;
        row +%= 1;
        while (out_r0 < width) {
            abi.fetches(9);
            abi.write16(out_r1, fill_val);
            out_r1 +%= 2;
            out_r0 = (out_r0 +% 1) & 0xFFFF;
        }
        abi.fetches(8);
        row_tiles &= 0xFFFF;
        row &= 0xFFFF;
    }

    rt.r[0] = out_r0;
    rt.r[1] = out_r1;
    rt.r[2] = row;
    rt.r[3] = row_tiles;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset display/OAM buffers and clear two VRAM/buffer regions via `0x0807AE60`/`0x0807B2DC` (`0x0807AE14`).
pub fn func_0807AE14() callconv(.c) void {
    if (!abi.enter(0x0807AE14)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] = 0;
    rt.r[1] = 0;
    if (!abi.call(math.testHwFlagMaskAbi, 0x0807AE1F)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x0807AE3C);
    rt.r[1] = abi.read32(0x0807AE40);
    rt.r[2] = 0x1E;
    if (!abi.call(triggerImmediateDma3, 0x0807AE29)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(0x0807AE44);
    rt.r[4] = abi.read32(0x0807AE48);
    rt.r[1] = rt.r[4];
    rt.r[2] = 0x100;
    if (!abi.call(triggerImmediateDma3, 0x0807AE37)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0807AE4C);
    abi.write32(rt.r[0], rt.r[4]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnPcHw();
}

/// Decompress/transfer `(src -> temp -> dst)` via SRAM/WRAM staging buffer (`0x0800FDDC`).
pub fn func_0800FDDC() callconv(.c) void {
    if (!abi.enter(0x0800FDDC)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(8);
    const dst = rt.r[0];
    const src = rt.r[1];
    const len = rt.r[2];
    rt.r[6] = dst;
    rt.r[8] = src;
    rt.r[4] = len;
    rt.r[0] = len;
    if (!abi.call(proc.func_08012D8C, 0x0800FDEF)) return;

    abi.fetches(7);
    const tmp = rt.r[0];
    rt.r[5] = tmp;
    rt.r[0] = dst;
    rt.r[1] = tmp;
    if (!dma.copyVramCheckedCall(0x0800FDF9)) return;

    abi.fetches(9);
    const len16 = len & 0xFFFF;
    rt.r[4] = len16;
    rt.r[0] = tmp;
    rt.r[1] = src;
    rt.r[2] = len16;
    rt.updateNz(len16);
    if (!dma.copyAutoAbiCall(0x0800FE07)) return;

    abi.fetches(5);
    rt.r[0] = tmp;
    if (!abi.call(proc.func_08012E14, 0x0800FE0D)) return;

    abi.fetches(7);
    rt.r[8] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

fn enableDisplayLayersMask(reg_addr: u32, set_b0: u8) void {
    abi.write8(reg_addr +% 0, (abi.read8(reg_addr +% 0) | set_b0));
    const b1 = abi.read8(reg_addr +% 1);
    abi.write8(reg_addr +% 1, b1 & 0xE0);
}

/// Enable display mode flags with `0x42` phase tag (`0x080702FC`).
pub fn func_080702FC() callconv(.c) void {
    if (!abi.enter(0x080702FC)) return;
    abi.fetches(4);
    abi.pushLr();
    abi.pushReg(4);
    const disp_state = rt.r[0];
    rt.r[4] = disp_state;
    abi.fetches(3);
    if (!abi.call(clearWindowShadows, 0x08070305)) return;
    abi.fetches(3);
    abi.fetches(50);
    const disp_ptr = abi.read32(0x08070364);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0x3F) | 0x9F);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) & 0xE0);
    const p1 = abi.read32(0x08070368);
    abi.write8(p1, abi.read8(p1) | 0x20);
    const p2 = abi.read32(0x0807036C);
    abi.write8(p2, abi.read8(p2) & 0xDF);
    rt.r[0] = 0x42;
    rt.updateNz(0x42);
    abi.write16(disp_state +% 0x42, 0x42);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Reset BG window/blend shadow registers and clear `state+0x44` (`0x080703B0`).
pub fn func_080703B0() callconv(.c) void {
    if (!abi.enter(0x080703B0)) return;
    abi.fetches(41);
    abi.write8(abi.read32(0x08070410), 0);
    abi.write8(abi.read32(0x08070414), 0);
    abi.write8(abi.read32(0x08070418), 0xF0);
    abi.write8(abi.read32(0x0807041C), 0);
    const p20 = abi.read32(0x08070420);
    abi.write8(p20 +% 1, abi.read8(p20 +% 1) | 0x20);
    const p24 = abi.read32(0x08070424);
    abi.write8(p24, (abi.read8(p24) | 0x0F) & 0xEF);
    const p28 = abi.read32(0x08070428);
    abi.fetches(3 + 3 + 3 + 8);
    abi.write8(p28, (abi.read8(p28) & 0xF0) | 0x10);
    abi.write16(rt.r[0] +% 0x44, 0);
    rt.r[1] = 0;
    rt.updateNz(0);
    abi.retLr();
}

/// Enable BG/OBJ layers and window bits, clearing `state+0x44` (`0x08070AF0`).
pub fn func_08070AF0() callconv(.c) void {
    if (!abi.enter(0x08070AF0)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.pushReg(4);
    const disp_state = rt.r[0];
    rt.r[4] = disp_state;
    if (!abi.call(clearWindowShadows, 0x08070AF9)) return;
    abi.fetches(12 + 36);
    enableDisplayLayersMask(abi.read32(0x08070B50), 0xDF);
    const p54 = abi.read32(0x08070B54);
    abi.write8(p54, abi.read8(p54) | 0x20);
    const p58 = abi.read32(0x08070B58);
    const prev58 = abi.read8(p58);
    abi.write8(p58, prev58 | 0x20);
    rt.r[1] = p58;
    rt.r[2] = prev58;
    rt.r[0] = 0;
    rt.updateNz(0);
    abi.write16(disp_state +% 0x44, 0);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Convert RGB555 components `(r, g, b)` to greyscale RGB555 luminance (`(3r + 6g + b) / 10`) (`0x08074430`).
pub fn func_08074430() callconv(.c) void {
    if (!abi.enter(0x08074430)) return;
    abi.fetches(11);
    abi.pushLr();
    const r = rt.r[0] & 0xFFFF;
    const g = rt.r[1] & 0xFFFF;
    const b = rt.r[2] & 0xFFFF;
    abi.fetches(11);
    rt.r[0] = r *% 3 +% g *% 6 +% b;
    rt.r[1] = 0xA;
    rt.updateNz(0xA);
    if (!math.divSigned32Call(0x08074455)) return;

    abi.fetches(14);
    const luma = rt.r[0] & 0xFFFF;
    const grey = (((luma >> 1) << 10) +% (luma << 5) +% luma) & 0xFFFF;
    rt.r[0] = grey;
    rt.r[1] = grey;
    rt.updateNz(grey);
    const lr = abi.popReg();
    rt.r[1] = lr;
    rt.r[15] = lr;
    rt.recompReturn(lr);
}

/// Dereference `*(u8*)ptr` via stack home slot and return via shared Flash helper epilogue (`0x08079A5C`).
pub fn func_08079A5C() callconv(.c) void {
    if (!abi.enter(0x08079A5C)) return;
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(7);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[0]);
    const byte = abi.read8(abi.read32(rt.r[13]));
    rt.r[0] = byte;
    rt.r[1] = byte;
    rt.updateNz(byte);
    // Inlined tail epilogue enter_08078238(50)
    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[7] = abi.popReg();
    const lr = abi.popReg();
    rt.r[1] = lr;
    rt.r[15] = lr;
    rt.recompReturn(lr);
}

const FlashOpCfg = struct {
    frame_size: u32,
    buf_off: u32,
    save_off: u32,
    info_off: u16,
    pre_setup: bool,
    pool_io: u32,
    pool_mask: u32,
    pool_info: u32,
    pool_cmd_aa: u32,
    pool_cmd_55: u32,
    pool_timer: u32,
    ret_setup: u32,
    ret_verify: u32,
};

fn writeFlashChipUnlock(cmd_aa_addr: u32, cmd_55_addr: u32, opcode: u8) void {
    const a5 = abi.read32(cmd_aa_addr);
    const a2 = abi.read32(cmd_55_addr);
    hal.save.writeFlashUnlockCmd(a5, a2, opcode);
}

fn runFlashEraseAndVerify(comptime cfg: FlashOpCfg) void {
    abi.pushLr();
    abi.pushReg(7);
    rt.r[13] -%= cfg.frame_size;
    const fp = rt.r[13];
    rt.r[7] = fp;

    if (!cfg.pre_setup) {
        rt.r[0] = fp +% cfg.buf_off;
        if (!abi.call(save_flash.copyFlashFnToRam, cfg.ret_setup)) return;
        abi.fetches(39);
    }

    const io_ptr = abi.read32(cfg.pool_io);
    const mask = abi.read32(cfg.pool_mask);
    const info = abi.read16(abi.read32(abi.read32(cfg.pool_info)) +% cfg.info_off);
    abi.write16(io_ptr, @truncate((abi.read16(io_ptr) & mask) | info));
    writeFlashChipUnlock(cfg.pool_cmd_aa, cfg.pool_cmd_55, hal.save.flash_cmd_erase_chip);

    if (cfg.pre_setup) {
        rt.r[0] = fp +% cfg.buf_off;
        if (!abi.call(save_flash.copyFlashFnToRam, cfg.ret_setup)) return;
    }

    abi.fetches(10);
    rt.r[3] = abi.read32(abi.read32(cfg.pool_timer));
    rt.r[0] = 3;
    rt.r[1] = 0xE0 << 20;
    rt.r[2] = 0xFF;
    rt.updateNz(0xFF);
    if (!abi.call(math.callViaR3, cfg.ret_verify)) return;

    abi.fetches(22);
    abi.write16(fp +% cfg.save_off, @truncate(rt.r[0]));
    const post_io = abi.read32(cfg.pool_io);
    abi.write16(post_io, @truncate((abi.read16(post_io) & mask) | 3));
    const status = abi.read16(fp +% cfg.save_off);
    rt.r[0] = status;
    rt.r[1] = status;
    rt.updateNz(status);

    // Inlined epilogue from enter_080779F0(76/82)
    abi.fetches(6);
    rt.r[13] +%= cfg.frame_size;
    rt.r[7] = abi.popReg();
    const lr = abi.popReg();
    rt.r[1] = lr;
    rt.r[15] = lr;
    rt.recompReturn(lr);
}

/// Erase full Flash save chip and verify timeout using timing table `+0x10` (`0x08079E78`).
pub fn eraseFlashChipFast() callconv(.c) void {
    if (!abi.enter(0x08079E78)) return;
    abi.fetches(39);
    runFlashEraseAndVerify(.{
        .frame_size = 0x48,
        .buf_off = 0x4,
        .save_off = 0x44,
        .info_off = 0x10,
        .pre_setup = true,
        .pool_io = 0x08079EFC,
        .pool_mask = 0x08079F00,
        .pool_info = 0x08079F04,
        .pool_cmd_aa = 0x08079F08,
        .pool_cmd_55 = 0x08079F0C,
        .pool_timer = 0x08079F10,
        .ret_setup = 0x08079EC3,
        .ret_verify = 0x08079ED3,
    });
}

/// Erase full Flash save chip and verify timeout using timing table `+0x24` (`0x0807A3BC`).
pub fn eraseFlashChipSlow() callconv(.c) void {
    if (!abi.enter(0x0807A3BC)) return;
    abi.fetches(10);
    runFlashEraseAndVerify(.{
        .frame_size = 0x4C,
        .buf_off = 0xC,
        .save_off = 0x8,
        .info_off = 0x24,
        .pre_setup = false,
        .pool_io = 0x0807A440,
        .pool_mask = 0x0807A444,
        .pool_info = 0x0807A448,
        .pool_cmd_aa = 0x0807A44C,
        .pool_cmd_55 = 0x0807A450,
        .pool_timer = 0x0807A454,
        .ret_setup = 0x0807A3CD,
        .ret_verify = 0x0807A417,
    });
}


test "decodeActiveLowKeys maps active-low KEYINPUT bits to active-high mask" {
    try std.testing.expectEqual(@as(u16, 0x0000), decodeActiveLowKeys(0x03FF));
    try std.testing.expectEqual(@as(u16, 0x000F), decodeActiveLowKeys(0x03F0));
    try std.testing.expectEqual(@as(u16, 0x03FF), decodeActiveLowKeys(0x0000));
    try std.testing.expectEqual(@as(u16, 0x0000), decodeActiveLowKeys(0xFFFF));
}

test "register literal pool tables are sorted and contiguous in ROM" {
    try std.testing.expectEqual(@as(usize, 13), bg_scroll_ptr_addrs.len);
    try std.testing.expectEqual(@as(usize, 4), window_reg_ptr_addrs.len);
    for (1..bg_scroll_ptr_addrs.len) |i| {
        try std.testing.expectEqual(bg_scroll_ptr_addrs[i - 1] + 4, bg_scroll_ptr_addrs[i]);
    }
    for (1..window_reg_ptr_addrs.len) |i| {
        try std.testing.expectEqual(window_reg_ptr_addrs[i - 1] + 4, window_reg_ptr_addrs[i]);
    }
}

test "hw typed call bridges have expected inline signatures" {
    inline for (.{ drawDispatchCall, fillTileRectCall, syncDisplayRegCall, markDisplayDirtyCall, copyTileRectCall, markBgDirtyCall }) |bridge| {
        const info = @typeInfo(@TypeOf(bridge)).@"fn";
        try std.testing.expectEqual(@as(usize, 1), info.param_types.len);
        try std.testing.expect(info.param_types[0].? == u32);
        try std.testing.expect(info.return_type.? == bool);
    }
}

pub fn func_0800F8FC() callconv(.c) void {
    if (!abi.enter(0x0800F8FC)) return;
    run0800F8FC(0);
}

pub fn func_0800F902() callconv(.c) void {
    if (!abi.enter(0x0800F902)) return;
    run0800F8FC(1);
}

pub fn func_0800FB9C() callconv(.c) void {
    if (!abi.enter(0x0800FB9C)) return;
    run0800FB9C(0);
}

pub fn func_0800FBBC() callconv(.c) void {
    if (!abi.enter(0x0800FBBC)) return;
    run0800FB9C(3);
}

pub fn func_0800FDF8() callconv(.c) void {
    if (!abi.enter(0x0800FDF8)) return;
    abi.fetches(9);
    legacy_clusters.zeroExt16(4);
    abi.copyRegFlags(&rt.r[0], rt.r[5]);
    rt.r[1] = rt.r[8];
    abi.copyRegFlags(&rt.r[2], rt.r[4]);
    if (!dma.copyAutoAbiCall(0x0800FE07)) return;
    abi.fetches(5);
    abi.copyRegFlags(&rt.r[0], rt.r[5]);
    if (!abi.call(proc.func_08012E14, 0x0800FE0D)) return;
    abi.fetches(7);
    rt.r[3] = abi.popReg();
    rt.r[8] = rt.r[3];
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
    legacy_clusters.popReturnTo(0);
}

pub fn func_0800F164() callconv(.c) void {
    if (!abi.enter(0x0800F164)) return;
    legacy_clusters.clusterHwDisplaySetup(0);
}

pub fn func_0800FBC4() callconv(.c) void {
    if (!abi.enter(0x0800FBC4)) return;
    legacy_clusters.clusterHwBgSync(0);
}

pub fn func_0800FC58() callconv(.c) void {
    if (!abi.enter(0x0800FC58)) return;
    legacy_clusters.clusterHwPaletteFlush(0);
}

pub fn func_0800FD54() callconv(.c) void {
    if (!abi.enter(0x0800FD54)) return;
    legacy_clusters.clusterHwOamDmaFlush(0);
}

pub fn func_0800E38E() callconv(.c) void {
    if (!abi.enter(0x0800E38E)) return;
    abi.fetches(10);
    abi.setRegNz(&rt.r[0], 0x0);
    legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
    legacy_clusters.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
}

pub fn func_0800E5B0() callconv(.c) void {
    if (!abi.enter(0x0800E5B0)) return;
    abi.fetches(5);
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
    legacy_clusters.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
}

pub fn func_0800F1B0() callconv(.c) void {
    if (!abi.enter(0x0800F1B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(initDisplayWindowShadow, 0x0800F1B7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0800F1D0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F1D4);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.func_08010974, 0x0800F1CB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F4E4() callconv(.c) void {
    if (!abi.enter(0x0800F4E4)) return;
    abi.fetches(14);
    rt.r[0] = abi.read32(0x0800F4FC);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x0800F500);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[1] = abi.read32(0x0800F504);
    abi.setRegNz(&rt.r[0], 0xF0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x0800F508);
    abi.setRegNz(&rt.r[0], 0xA0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn func_0800F5FA() callconv(.c) void {
    if (!abi.enter(0x0800F5FA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F614);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F5FC() callconv(.c) void {
    if (!abi.enter(0x0800F5FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F614);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F600() callconv(.c) void {
    if (!abi.enter(0x0800F600)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F61A() callconv(.c) void {
    if (!abi.enter(0x0800F61A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!abi.call(func_0800FBEC, 0x0800F61F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F802() callconv(.c) void {
    if (!abi.enter(0x0800F802)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F814);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F80D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F8F0() callconv(.c) void {
    if (!abi.enter(0x0800F8F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FB06() callconv(.c) void {
    if (!abi.enter(0x0800FB06)) return;
    abi.fetches(4);
    legacy_clusters.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
}

pub fn func_0800FBF8() callconv(.c) void {
    if (!abi.enter(0x0800FBF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0800FC14);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FBFA() callconv(.c) void {
    if (!abi.enter(0x0800FBFA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FBFC() callconv(.c) void {
    if (!abi.enter(0x0800FBFC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800E3A0() callconv(.c) void {
    if (!abi.enter(0x0800E3A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0800E4AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[7] = abi.read32(0x0800E4B0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x0800E4B4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0800E4AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[7] = abi.read32(0x0800E4B0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x0800E4B4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(18);
            rt.r[7] = abi.read32(0x0800E4AC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0800E4B0);
            rt.r[9] = rt.r[3];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x0800E4B4);
            rt.r[8] = rt.r[2];
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(menu.func_08000DAC, 0x0800E3DB)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(menu.func_08000DAC, 0x0800E409)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(menu.func_08000DAC, 0x0800E437)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[0] << 4);
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 4;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 8;
        },
        12 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.r[7] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800E4AC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(menu.func_08000DAC, 0x0800E469)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800E4B0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.r[7] = abi.read32(0x0800E4B4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 13;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(menu.func_08000DAC, 0x0800E49D)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 16;
        },
        else => unreachable,
    }
}

pub fn func_0800E4B8() callconv(.c) void {
    if (!abi.enter(0x0800E4B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(0x0800E4F0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.r[4] = abi.read32(0x0800E4F4);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800E4F8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(3);
            continue :blk 1;
        },
        12 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x3);
            continue :blk 1;
        },
        15 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 1;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x2);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800E698() callconv(.c) void {
    if (!abi.enter(0x0800E698)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0800E72C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x0800E730);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800E734);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800E6C9)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x45);
            if (!menu.refreshTileCellCall(0x0800E6D5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x2, true);
            rt.r[8] = rt.r[3];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800E6E3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x26);
            if (!map.terrain.writeTileGridCall(0x0800E6EF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800E6FB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x46);
            if (!map.terrain.writeTileGridCall(0x0800E705)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x47);
            if (!map.terrain.writeTileGridCall(0x0800E70F)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x66);
            if (!map.terrain.writeTileGridCall(0x0800E719)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800E723)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0800EF54() callconv(.c) void {
    if (!abi.enter(0x0800EF54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[7], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_0800EEA4, 0x0800EF69)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EE54, 0x0800EF8F)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EE1C, 0x0800EF9B)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[6], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x0800F004);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 4;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[7] = abi.read32(0x0800F004);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_0800EE1C, 0x0800EF7F)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EE54, 0x0800EFB3)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 1;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 10;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800F008);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        15 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EE1C, 0x0800EFCF)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EEA4, 0x0800EFDB)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 16;
        },
        18 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EE1C, 0x0800EFF1)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 14;
        },
        else => unreachable,
    }
}

pub fn func_0800F00C() callconv(.c) void {
    if (!abi.enter(0x0800F00C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(menu.func_08000DAC, 0x0800F019)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(menu.func_08000DAC, 0x0800F027)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.func_08008E28, 0x0800F033)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 4;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!map.terrain.readTileGridCall(0x0800F03F)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EF54, 0x0800F047)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800F051)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_080012D0, 0x0800F059)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800F063)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.func_0800A100, 0x0800F06B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.func_0800A6F8, 0x0800F073)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_08007CC4, 0x0800F07B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.func_0800B9DC, 0x0800F083)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800E75C, 0x0800F08B)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0800F90C() callconv(.c) void {
    if (!abi.enter(0x0800F90C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[0] = abi.read32(0x0800F934);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800F938);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800FA74 => continue :blk 10,
                0x0800FA92 => { continue :blk 14; },
                0x0800FA84 => continue :blk 12,
                0x0800FA5C => continue :blk 7,
                0x0800FA64 => continue :blk 8,
                0x0800FA3C => continue :blk 3,
                0x0800FA42 => continue :blk 4,
                0x0800FA7C => continue :blk 11,
                0x0800FA6C => continue :blk 9,
                0x0800FA4C => continue :blk 5,
                0x0800FA8C => continue :blk 13,
                0x0800FA54 => continue :blk 6,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 14;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            continue :blk 15;
        },
        4 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA48);
            continue :blk 15;
        },
        5 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA50);
            continue :blk 15;
        },
        6 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA58);
            continue :blk 15;
        },
        7 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA60);
            continue :blk 15;
        },
        8 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA68);
            continue :blk 15;
        },
        9 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA70);
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA78);
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA80);
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800FA88);
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xF7);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x61, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0800F8B0, 0x0800FAC1)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0800FAA4);
            continue :blk 19;
        },
        17 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x41, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            continue :blk 15;
        },
        20 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0800FAC4);
            continue :blk 19;
        },
        21 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0xE8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0800F8B0, 0x0800FAD7)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800E75C() callconv(.c) void {
    if (!abi.enter(0x0800E75C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(0x0800E780);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuSub(null, rt.r[0], 0x43, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800E784);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800EB50 => continue :blk 7,
                0x0800ED8C => continue :blk 11,
                0x0800EABE => continue :blk 6,
                0x0800EDFC => { continue :blk 12; },
                0x0800EC12 => continue :blk 8,
                0x0800E898 => continue :blk 3,
                0x0800EC90 => continue :blk 9,
                0x0800E9DA => continue :blk 5,
                0x0800ED0C => continue :blk 10,
                0x0800E8EE => continue :blk 4,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 12;
        },
        3 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[6], rt.r[7], 0x1, true);
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E8A9)) return;
            continue :blk 13;
        },
        4 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0800E96C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[0] +%= rt.r[8];
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0800E970);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800E974);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x46, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        5 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0800EA58);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.r[3] +%= rt.r[8];
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[3] = abi.read32(0x0800EA5C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800EA60);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x46, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        6 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0800EB20);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x0800EB24);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800EB28);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x46, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        7 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0800EB90);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = rt.r[8];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x0800EB94);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800EB98);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        8 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800EC84);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[3] = abi.read32(0x0800EC88);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800EC8C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        9 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800ED00);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[3] = abi.read32(0x0800ED04);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800ED08);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        10 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800ED80);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = rt.r[8];
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x0800ED84);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800ED88);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x46, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 26;
        },
        11 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800EE10);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = rt.r[8];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x0800EE14);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800EE18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x46, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 27;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.func_0800C9D4, 0x0800EE05)) return;
            continue :blk 28;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E8B3)) return;
            continue :blk 29;
        },
        14 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x2, true);
            rt.r[5] = rt.r[8];
            rt.cpuSub(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800E927)) return;
            continue :blk 30;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x44, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        16 => {
            abi.fetches(9);
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EA11)) return;
            continue :blk 33;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x47, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        18 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800EAEF)) return;
            continue :blk 36;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        20 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EB81)) return;
            continue :blk 39;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x47, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        22 => {
            abi.fetches(3);
            continue :blk 12;
        },
        23 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800EC47)) return;
            continue :blk 42;
        },
        24 => {
            abi.fetches(3);
            continue :blk 12;
        },
        25 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[5], rt.r[7], 0x1, true);
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800ECC5)) return;
            continue :blk 43;
        },
        26 => {
            abi.fetches(9);
            rt.r[5] = rt.r[8];
            rt.cpuSub(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800ED3D)) return;
            continue :blk 44;
        },
        27 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800EDBB)) return;
            continue :blk 45;
        },
        28 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        29 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E8BF)) return;
            continue :blk 46;
        },
        30 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800E933)) return;
            continue :blk 47;
        },
        31 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[5], rt.r[7], 0x1, true);
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800E991)) return;
            continue :blk 48;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800EA1D)) return;
            continue :blk 51;
        },
        34 => {
            abi.fetches(9);
            rt.r[5] = rt.r[8];
            rt.cpuSub(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800EA77)) return;
            continue :blk 52;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        36 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800EAF9)) return;
            continue :blk 55;
        },
        37 => {
            abi.fetches(3);
            continue :blk 12;
        },
        38 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EB43)) return;
            continue :blk 56;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EB8B)) return;
            continue :blk 57;
        },
        40 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EBAD)) return;
            continue :blk 58;
        },
        41 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800EC51)) return;
            continue :blk 61;
        },
        43 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800ECCF)) return;
            continue :blk 62;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800ED47)) return;
            continue :blk 63;
        },
        45 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800EDC5)) return;
            continue :blk 64;
        },
        46 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E8C9)) return;
            continue :blk 65;
        },
        47 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E93D)) return;
            continue :blk 66;
        },
        48 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800E99B)) return;
            continue :blk 67;
        },
        49 => {
            abi.fetches(3);
            continue :blk 12;
        },
        50 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E9CB)) return;
            continue :blk 68;
        },
        51 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800EA29)) return;
            continue :blk 69;
        },
        52 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800EA83)) return;
            continue :blk 70;
        },
        53 => {
            abi.fetches(3);
            continue :blk 12;
        },
        54 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EAAD)) return;
            continue :blk 71;
        },
        55 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[6], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800EB05)) return;
            continue :blk 72;
        },
        56 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EB4D)) return;
            continue :blk 73;
        },
        57 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 74;
        },
        58 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800EBB7)) return;
            continue :blk 75;
        },
        59 => {
            abi.fetches(3);
            continue :blk 12;
        },
        60 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EBD3)) return;
            continue :blk 76;
        },
        61 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800EC5D)) return;
            continue :blk 77;
        },
        62 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[6], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800ECDB)) return;
            continue :blk 78;
        },
        63 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800ED53)) return;
            continue :blk 79;
        },
        64 => {
            abi.fetches(9);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800EDD3)) return;
            continue :blk 80;
        },
        65 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E8D3)) return;
            continue :blk 81;
        },
        66 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800E947)) return;
            continue :blk 82;
        },
        67 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800E9A5)) return;
            continue :blk 83;
        },
        68 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E9D5)) return;
            continue :blk 84;
        },
        69 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EA33)) return;
            continue :blk 85;
        },
        70 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800EA8D)) return;
            continue :blk 86;
        },
        71 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EAB9)) return;
            continue :blk 87;
        },
        72 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EB0F)) return;
            continue :blk 88;
        },
        73 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 89;
        },
        74 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED7D)) return;
            continue :blk 90;
        },
        75 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800EBC1)) return;
            continue :blk 91;
        },
        76 => {
            abi.fetches(9);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EBE1)) return;
            continue :blk 92;
        },
        77 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EC67)) return;
            continue :blk 93;
        },
        78 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ECE5)) return;
            continue :blk 94;
        },
        79 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED5D)) return;
            continue :blk 95;
        },
        80 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EDDD)) return;
            continue :blk 96;
        },
        81 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E8DF)) return;
            continue :blk 97;
        },
        82 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800E951)) return;
            continue :blk 98;
        },
        83 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800E9AF)) return;
            continue :blk 99;
        },
        84 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            continue :blk 74;
        },
        85 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800EA3D)) return;
            continue :blk 100;
        },
        86 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800EA97)) return;
            continue :blk 101;
        },
        87 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            continue :blk 74;
        },
        88 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 102;
        },
        89 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 74;
        },
        90 => {
            abi.fetches(3);
            continue :blk 12;
        },
        91 => {
            abi.fetches(3);
            continue :blk 12;
        },
        92 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800EBED)) return;
            continue :blk 103;
        },
        93 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EC73)) return;
            continue :blk 104;
        },
        94 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ECF1)) return;
            continue :blk 105;
        },
        95 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED69)) return;
            continue :blk 106;
        },
        96 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EDE9)) return;
            continue :blk 107;
        },
        97 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E8E9)) return;
            continue :blk 108;
        },
        98 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E95B)) return;
            continue :blk 109;
        },
        99 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            continue :blk 74;
        },
        100 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800EA47)) return;
            continue :blk 110;
        },
        101 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            continue :blk 74;
        },
        102 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EB1B)) return;
            continue :blk 111;
        },
        103 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800EBF7)) return;
            continue :blk 112;
        },
        104 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EC7D)) return;
            continue :blk 113;
        },
        105 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ECFB)) return;
            continue :blk 114;
        },
        106 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 115;
        },
        107 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EDF3)) return;
            continue :blk 116;
        },
        108 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 117;
        },
        109 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800E965)) return;
            continue :blk 118;
        },
        110 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EA51)) return;
            continue :blk 119;
        },
        111 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 115;
        },
        112 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 120;
        },
        113 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 74;
        },
        114 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 74;
        },
        115 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED73)) return;
            continue :blk 121;
        },
        116 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 122;
        },
        117 => {
            abi.fetches(3);
            continue :blk 74;
        },
        118 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[8];
            continue :blk 74;
        },
        119 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            continue :blk 74;
        },
        120 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EC01)) return;
            continue :blk 123;
        },
        121 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 89;
        },
        122 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EDFD)) return;
            continue :blk 12;
        },
        123 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800EC0D)) return;
            continue :blk 124;
        },
        124 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 74;
        },
        else => unreachable,
    }
}

pub fn func_0800E8EC() callconv(.c) void {
    if (!abi.enter(0x0800E8EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED7D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.func_0800C9D4, 0x0800EE05)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800EB10() callconv(.c) void {
    if (!abi.enter(0x0800EB10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EB1B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED73)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED7D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.func_0800C9D4, 0x0800EE05)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800EBFA() callconv(.c) void {
    if (!abi.enter(0x0800EBFA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EC01)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x67);
            if (!abi.call(map.terrain.setMapTerrainTile, 0x0800EC0D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED7D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.func_0800C9D4, 0x0800EE05)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800EDF4() callconv(.c) void {
    if (!abi.enter(0x0800EDF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EDFD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.func_0800C9D4, 0x0800EE05)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800EE1C() callconv(.c) void {
    if (!abi.enter(0x0800EE1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x0800EE48);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0800EE4C);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x0800EE50);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F1F6() callconv(.c) void {
    if (!abi.enter(0x0800F1F6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(initDisplayWindowShadow, 0x0800F201)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(29);
            rt.r[1] = abi.read32(0x0800F23C);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F240);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0800F244);
            rt.r[2] = abi.read32(0x0800F248);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[3]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F1FA() callconv(.c) void {
    if (!abi.enter(0x0800F1FA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(initDisplayWindowShadow, 0x0800F201)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(29);
            rt.r[1] = abi.read32(0x0800F23C);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F240);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0800F244);
            rt.r[2] = abi.read32(0x0800F248);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[3]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F300() callconv(.c) void {
    if (!abi.enter(0x0800F300)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F444() callconv(.c) void {
    if (!abi.enter(0x0800F444)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0800F458);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0800F484);
            rt.r[1] = abi.read32(0x0800F488);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[3] +% 0x1E, @truncate(rt.r[0]));
            if (!abi.call(func_0800F490, 0x0800F475)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(proc.func_080132D8, 0x0800F457)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(func_0800F4E4, 0x0800F479)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800F48C);
            if (!abi.call(func_08010B28, 0x0800F47F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F490() callconv(.c) void {
    if (!abi.enter(0x0800F490)) return;
    abi.fetches(37);
    rt.r[1] = abi.read32(0x0800F4D8);
    abi.setRegNz(&rt.r[3], 0x20);
    rt.r[0] = abi.read8(rt.r[1] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
    abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
    rt.r[2] = abi.read32(0x0800F4DC);
    abi.setRegNz(&rt.r[0], 0x2);
    rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
    rt.r[1] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x3);
    rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    rt.r[2] = abi.read32(0x0800F4E0);
    abi.setRegNz(&rt.r[0], 0x1);
    rt.r[1] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x2);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x4);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x8);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn func_0800F5E4() callconv(.c) void {
    if (!abi.enter(0x0800F5E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0800F610);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0800F624);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F614);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(func_0800FBEC, 0x0800F61F)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F5EA() callconv(.c) void {
    if (!abi.enter(0x0800F5EA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0800F624);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F614);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(func_0800FBEC, 0x0800F61F)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F7B0() callconv(.c) void {
    if (!abi.enter(0x0800F7B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0800F7C8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(initDisplayWindowShadow, 0x0800F7D9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F7CC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F7C5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0800F7F0);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F7F4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F7F8() callconv(.c) void {
    if (!abi.enter(0x0800F7F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.pushLr();
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0800F810);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F814);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F80D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F7FA() callconv(.c) void {
    if (!abi.enter(0x0800F7FA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0800F810);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F814);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F80D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F824() callconv(.c) void {
    if (!abi.enter(0x0800F824)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0800F83C);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(initDisplayWindowShadow, 0x0800F84D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F840);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F839)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0800F864);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F868);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F86C() callconv(.c) void {
    if (!abi.enter(0x0800F86C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0800F88C);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F890);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F887)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800FAF4() callconv(.c) void {
    if (!abi.enter(0x0800FAF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800F90C, 0x0800FAF7)) return;
            continue :blk 0;
        },
        5 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FAF6() callconv(.c) void {
    if (!abi.enter(0x0800FAF6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800F90C, 0x0800FAF7)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 0;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FAFA() callconv(.c) void {
    if (!abi.enter(0x0800FAFA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800F90C, 0x0800FAF7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn func_0800FBEC() callconv(.c) void {
    if (!abi.enter(0x0800FBEC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x0800FC10);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0800FC14);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0800FBF4() callconv(.c) void {
    if (!abi.enter(0x0800FBF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0800FC14);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(3);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0800FC74() callconv(.c) void {
    if (!abi.enter(0x0800FC74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0800FC80);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x0800FC98);
            continue :blk 1;
        },
        5 => {
            abi.fetches(3);
            abi.write32(rt.r[1] +% 0x0, rt.r[2]);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0800FC9C() callconv(.c) void {
    if (!abi.enter(0x0800FC9C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(0x0800FCB0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.write32(rt.r[4] +% 0x0, rt.r[2]);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0800FCD4() callconv(.c) void {
    if (!abi.enter(0x0800FCD4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0800FCFC);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.callViaR0, 0x0800FCEB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FD10() callconv(.c) void {
    if (!abi.enter(0x0800FD10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0800FD20);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        4 => {
            abi.fetches(3);
            rt.r[3] = abi.read32(0x0800FD50);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        6 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0800FE24() callconv(.c) void {
    if (!abi.enter(0x0800FE24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(0x0800FE5C);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0800FE60);
            abi.setRegNz(&rt.r[1], 0xF0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 3);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR2, 0x0800FE55)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FEF8() callconv(.c) void {
    if (!abi.enter(0x0800FEF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[5]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            continue :blk 3;
        },
        3 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FEFE() callconv(.c) void {
    if (!abi.enter(0x0800FEFE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[5]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FF02() callconv(.c) void {
    if (!abi.enter(0x0800FF02)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FF06() callconv(.c) void {
    if (!abi.enter(0x0800FF06)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FFFE() callconv(.c) void {
    if (!abi.enter(0x0800FFFE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[6]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(19);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800E208() callconv(.c) void {
    if (!abi.enter(0x0800E208)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            func_0800E38E(); return;
        },
        2 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            func_0800E38E(); return;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            func_0800E38E(); return;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            func_0800E38E(); return;
        },
        8 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E26B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            func_0800E38E(); return;
        },
        else => unreachable,
    }
}

pub fn func_0800E5B8() callconv(.c) void {
    if (!abi.enter(0x0800E5B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0800E614);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x0800E618);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800E61C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800E5ED)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800E5F9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800E605)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800E60F)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800E620() callconv(.c) void {
    if (!abi.enter(0x0800E620)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0800E68C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x0800E690);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800E694);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800E64D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x45);
            if (!menu.refreshTileCellCall(0x0800E659)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800E665)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800E671)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x47);
            if (!map.terrain.writeTileGridCall(0x0800E67B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800E685)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800E69C() callconv(.c) void {
    if (!abi.enter(0x0800E69C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0800E72C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x0800E730);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800E734);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800E6C9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x45);
            if (!menu.refreshTileCellCall(0x0800E6D5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x2, true);
            rt.r[8] = rt.r[3];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800E6E3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x26);
            if (!map.terrain.writeTileGridCall(0x0800E6EF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800E6FB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x46);
            if (!map.terrain.writeTileGridCall(0x0800E705)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x47);
            if (!map.terrain.writeTileGridCall(0x0800E70F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x66);
            if (!map.terrain.writeTileGridCall(0x0800E719)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800E723)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0800EA02() callconv(.c) void {
    if (!abi.enter(0x0800EA02)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EA11)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x25);
            if (!menu.refreshTileCellCall(0x0800EA1D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            if (!map.terrain.writeTileGridCall(0x0800EA29)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EA33)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x65);
            if (!menu.refreshTileCellCall(0x0800EA3D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x67);
            if (!map.terrain.writeTileGridCall(0x0800EA47)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800EA51)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!menu.refreshTileCellCall(0x0800ED7D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.func_0800C9D4, 0x0800EE05)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800EE54() callconv(.c) void {
    if (!abi.enter(0x0800EE54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x0800EE94);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0800EE98);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read32(0x0800EE9C);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800EEA0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x13, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800EEA4() callconv(.c) void {
    if (!abi.enter(0x0800EEA4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x0800EEE4);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0800EEE8);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read32(0x0800EEEC);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800EEF0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x16, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x36, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800EEF4() callconv(.c) void {
    if (!abi.enter(0x0800EEF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[4], 0x1, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0800EF50);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(func_0800EEA4, 0x0800EF07)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(func_0800EE54, 0x0800EF15)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0800EE54, 0x0800EF2D)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[0] << 7);
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 4;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 8;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EEA4, 0x0800EF43)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_0800EF02() callconv(.c) void {
    if (!abi.enter(0x0800EF02)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!abi.call(func_0800EEA4, 0x0800EF07)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[0] << 7);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0800EF50);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(func_0800EE54, 0x0800EF15)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0800EE54, 0x0800EF2D)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 4;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 7;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EEA4, 0x0800EF43)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0800EF10() callconv(.c) void {
    if (!abi.enter(0x0800EF10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!abi.call(func_0800EE54, 0x0800EF15)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0800EF50);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0800EE54, 0x0800EF2D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 4;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EEA4, 0x0800EF43)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0800F016() callconv(.c) void {
    if (!abi.enter(0x0800F016)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(menu.func_08000DAC, 0x0800F027)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.func_08008E28, 0x0800F033)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 3;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!map.terrain.readTileGridCall(0x0800F03F)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800EF54, 0x0800F047)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800F051)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_080012D0, 0x0800F059)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800F063)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.func_0800A100, 0x0800F06B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.func_0800A6F8, 0x0800F073)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_08007CC4, 0x0800F07B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.func_0800B9DC, 0x0800F083)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800E75C, 0x0800F08B)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0800F0CC() callconv(.c) void {
    if (!abi.enter(0x0800F0CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[6] = abi.read32(0x0800F104);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x0800F0E7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x0800F0F7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F108() callconv(.c) void {
    if (!abi.enter(0x0800F108)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 11);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x0800F13C);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[4] = abi.read16(rt.r[1] +% 0x2);
            rt.r[5] = abi.read32(0x0800F140);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.r[5] = abi.read16(rt.r[1] +% 0x0);
            rt.r[4] = abi.read32(0x0800F160);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.r[5] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800F1D8() callconv(.c) void {
    if (!abi.enter(0x0800F1D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x0800F1F0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F1F4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F1ED)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(initDisplayWindowShadow, 0x0800F201)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(29);
            rt.r[1] = abi.read32(0x0800F23C);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F240);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0800F244);
            rt.r[2] = abi.read32(0x0800F248);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[3]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F1F4() callconv(.c) void {
    if (!abi.enter(0x0800F1F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(initDisplayWindowShadow, 0x0800F201)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(29);
            rt.r[1] = abi.read32(0x0800F23C);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F240);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0800F244);
            rt.r[2] = abi.read32(0x0800F248);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[3]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F24C() callconv(.c) void {
    if (!abi.enter(0x0800F24C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[5] = abi.read32(0x0800F264);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(25);
            rt.r[4] = abi.read32(0x0800F2B8);
            rt.r[3] = abi.read32(0x0800F2BC);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[6] = abi.read16(rt.r[0] +% 0x20);
            rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[0] = abi.read32(0x0800F2C0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F268);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F261)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F2C4() callconv(.c) void {
    if (!abi.enter(0x0800F2C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0800F2DC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(initDisplayWindowShadow, 0x0800F2ED)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F2E0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F2D9)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0800F328);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0800F32C);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x0800F330);
            rt.r[2] = abi.read32(0x0800F334);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F338() callconv(.c) void {
    if (!abi.enter(0x0800F338)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[4] = abi.read32(0x0800F398);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(24);
            rt.r[3] = abi.read32(0x0800F3A0);
            rt.r[2] = abi.read32(0x0800F39C);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[6] = abi.read16(rt.r[0] +% 0x20);
            rt.r[5] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(&rt.r[1], rt.r[6], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800F39C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.func_08013248, 0x0800F34D)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F50C() callconv(.c) void {
    if (!abi.enter(0x0800F50C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0800F520);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0800F550);
            rt.r[1] = abi.read32(0x0800F554);
            abi.setRegNz(&rt.r[4], 0xA0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[3] +% 0x1E, @truncate(rt.r[0]));
            if (!abi.call(func_0800F490, 0x0800F541)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(proc.func_080132D8, 0x0800F51F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(func_0800F4E4, 0x0800F545)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800F558);
            if (!abi.call(func_08010B28, 0x0800F54B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F58C() callconv(.c) void {
    if (!abi.enter(0x0800F58C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0800F5C0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[3], 0xA0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0800F5DC);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            if (!abi.call(func_0800F490, 0x0800F5B5)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800F5E0);
            if (!abi.call(func_0800FBEC, 0x0800F5D7)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(func_0800F4E4, 0x0800F5B9)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_0800F754() callconv(.c) void {
    if (!abi.enter(0x0800F754)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0800F798);
            if (!proc.allocProcSlotCall(0x0800F75D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800F79C);
            if (!proc.allocProcSlotCall(0x0800F76F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800F7A0);
            if (!proc.allocProcSlotCall(0x0800F77D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800F7A4);
            if (!proc.allocProcSlotCall(0x0800F78B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0800F8B0() callconv(.c) void {
    if (!abi.enter(0x0800F8B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            rt.r[3] = abi.read32(0x0800F8FC);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            continue :blk 3;
        },
        2 => {
            abi.fetches(22);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(0x0800F900);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x0800F904);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x0800F908);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.r[4] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800FADC() callconv(.c) void {
    if (!abi.enter(0x0800FADC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800F90C, 0x0800FAF7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800FB0C() callconv(.c) void {
    if (!abi.enter(0x0800FB0C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[5]);
            rt.cpuSub(null, rt.r[2], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0xF4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800F8B0, 0x0800FB31)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800FB54);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800F8B0, 0x0800FB3F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 4);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FB58() callconv(.c) void {
    if (!abi.enter(0x0800FB58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x0800FB6D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xF4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800F8B0, 0x0800FB81)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x0800FB91)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FC18() callconv(.c) void {
    if (!abi.enter(0x0800FC18)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x0800FC50);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(func_0800FBC4, 0x0800FC49)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x0800FC54);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(math.callViaR0, 0x0800FC35)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0800FE64() callconv(.c) void {
    if (!abi.enter(0x0800FE64)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[3] = abi.read32(0x0800FEBC);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(38);
            rt.r[2] = abi.read32(0x0800FEC0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800FED0() callconv(.c) void {
    if (!abi.enter(0x0800FED0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[3] = abi.read32(0x0800FF28);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x0800FF2C);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[5]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            continue :blk 7;
        },
        7 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0800FF3C() callconv(.c) void {
    if (!abi.enter(0x0800FF3C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[3] = abi.read32(0x0800FF94);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(38);
            rt.r[2] = abi.read32(0x0800FF98);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[5]));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0800F8FA() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0800F8FA, 0); }

pub fn func_0800FCF8() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0800FCF8, 0); }

pub fn func_0800F2C2() callconv(.c) void {
    if (!abi.enter(0x0800F2C2)) return;
    abi.fetches(3);
    rt.updateNz(rt.r[0]);
    func_0800F2C4();
}

pub fn func_0800F7F6() callconv(.c) void {
    if (!abi.enter(0x0800F7F6)) return;
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    func_0800F7F8();
}

pub fn func_0800FC10() callconv(.c) void {
    if (!abi.enter(0x0800FC10)) return;
    abi.fetches(6);
    rt.cpuAdd(&rt.r[3], rt.r[3], 0x90, true);
    rt.r[0] <<= 12;
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x90, true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    func_0800FC18();
}

pub fn func_0800EE12() callconv(.c) void {
    if (!abi.enter(0x0800EE12)) return;
    abi.fetches(7);
    rt.r[10] = 0;
    abi.setRegNz(&rt.r[2], rt.r[4] >> 8);
    abi.setRegNz(&rt.r[0], 0);
    func_0800EE1C();
}

pub fn func_0800F710() callconv(.c) void {
    if (!abi.enter(0x0800F710)) return;
    abi.fetches(8);
    abi.setRegNz(&rt.r[4], rt.r[0] >> 19);
    rt.r[0] = (rt.r[2] >> 24) << 12;
    rt.cpuAdd(&rt.r[3], rt.r[3], 0x88, true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    menu.func_0800F71C();
}



pub fn func_08077160() callconv(.c) void {
    if (!abi.enter(0x08077160)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x48, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080771F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080771B4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        9 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x49, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 18;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08077213)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        17 => {
            abi.fetches(3);
            continue :blk 14;
        },
        18 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_0807725C() callconv(.c) void {
    if (!abi.enter(0x0807725C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6 });
            rt.r[13] -%= 0x4;
            rt.r[4] = abi.read32(0x0807733C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!abi.call(func_080770E8, 0x08077273)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08077340);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(func_08077218, 0x080772A5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(func_08077160, 0x08077293)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x080772B5)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(func_08077080, 0x080772A1)) return;
            continue :blk 2;
        },
        6 => {
            abi.fetches(4);
            if (!math.sinDegCall(0x080772B9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 25));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080772CB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080772D5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.r[8] = rt.r[0];
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080772E5)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080772F1)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080772FD)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08077307)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08077313)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0807731D)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807732F)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807737C() callconv(.c) void {
    if (!abi.enter(0x0807737C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x080773A8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x08077410);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080773AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080773BC);
            rt.r[2] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x080773CF)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 3;
        },
        9 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08077414);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!fillTileRectCall(0x080773E7)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.func_080123A8, 0x080773FF)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x30, rt.r[6]);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_08077418() callconv(.c) void {
    if (!abi.enter(0x08077418)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            if (!abi.call(func_08077344, 0x0807741F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0807745C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08077460);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x08077464);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08077468);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807745B)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080774B0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 2;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x0807748D)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0806A8E4, 0x08077491)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x080774D3)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(func_0807725C, 0x08077503)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(func_0807737C, 0x08077507)) return;
            continue :blk 2;
        },
        19 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.legacy_wrap_1.func_0806A8C4, 0x0807749D)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0806A8E4, 0x080774D7)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076384, 0x080774A1)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.legacy_wrap_1.func_0806A8C4, 0x080774E3)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076688, 0x080774A5)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076778, 0x080774E7)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080762A0, 0x080774EB)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08077442() callconv(.c) void {
    if (!abi.enter(0x08077442)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080774B0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08077468);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807745B)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x0807748D)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0806A8E4, 0x08077491)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x080774D3)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(func_0807725C, 0x08077503)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(func_0807737C, 0x08077507)) return;
            continue :blk 10;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.legacy_wrap_1.func_0806A8C4, 0x0807749D)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0806A8E4, 0x080774D7)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076384, 0x080774A1)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.legacy_wrap_1.func_0806A8C4, 0x080774E3)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076688, 0x080774A5)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076778, 0x080774E7)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080762A0, 0x080774EB)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_080775B0() callconv(.c) void {
    if (!abi.enter(0x080775B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0807761C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08077620);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            func_080775C2(); return;
        },
        else => unreachable,
    }
}

pub fn func_08077A58() callconv(.c) void {
    if (!abi.enter(0x08077A58)) return;
    abi.fetches(3);
    rt.r[3] = abi.read8(rt.r[2] +% 0x0);
    func_08077A5A(); return;
}

pub fn func_08077A74() callconv(.c) void {
    if (!abi.enter(0x08077A74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(rt.r[1] +% 0x40);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x1, true);
            abi.write32(rt.r[1] +% 0x40, rt.r[3]);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            func_08077A5A(); return;
        },
        else => unreachable,
    }
}

pub fn func_08077A76() callconv(.c) void {
    if (!abi.enter(0x08077A76)) return;
    abi.fetches(6);
    rt.cpuAdd(&rt.r[3], rt.r[2], 0x1, true);
    abi.write32(rt.r[1] +% 0x40, rt.r[3]);
    rt.r[3] = abi.read8(rt.r[2] +% 0x0);
    func_08077A5A(); return;
}

pub fn func_08077AA0() callconv(.c) void {
    if (!abi.enter(0x08077AA0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            func_08077A10(); return;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            abi.write32(rt.r[3] +% 0x44, rt.r[2]);
            rt.r[2] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[2]));
            sound.decode24BitChannelOffsetAbi(); return;
        },
        else => unreachable,
    }
}

pub fn func_08077ABC() callconv(.c) void {
    if (!abi.enter(0x08077ABC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x44);
            abi.write32(rt.r[1] +% 0x40, rt.r[2]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08077034() callconv(.c) void {
    if (!abi.enter(0x08077034)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0807704C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076F1C, 0x08077055)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076E58, 0x0807704B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_08077058() callconv(.c) void {
    if (!abi.enter(0x08077058)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0807707C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076D2C, 0x0807706F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(func_08077034, 0x08077073)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076D94, 0x08077077)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08077344() callconv(.c) void {
    if (!abi.enter(0x08077344)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08077374);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08077378);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 10);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0xA4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(flushShadowPalette, 0x08077371)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[3], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807750C() callconv(.c) void {
    if (!abi.enter(0x0807750C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08077520);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0807752B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0807751D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076384, 0x0807752F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076778, 0x08077533)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08076934, 0x08077537)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080779F0() callconv(.c) void {
    if (!abi.enter(0x080779F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[0] +% 0x2C);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[0] +% 0x34);
            rt.r[2] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        3 => {
            abi.fetches(4);
            abi.write32(rt.r[2] +% 0x34, rt.r[1]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.write32(rt.r[3] +% 0x20, rt.r[1]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[1] +% 0x30, rt.r[2]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[0] +% 0x2C, rt.r[1]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08077A10() callconv(.c) void {
    if (!abi.enter(0x08077A10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_080779F0, 0x08077A2F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08077BC0() callconv(.c) void {
    if (!abi.enter(0x08077BC0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[12] = rt.r[14];
            if (!abi.call(func_08077A74, 0x08077BC7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            dispatch.awre_cpu_bx(rt.r[12]); return;
        },
        3 => {
            abi.fetches(7);
            abi.write8(rt.r[1] +% 0x18, @truncate(rt.r[3]));
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08077080() callconv(.c) void {
    if (!abi.enter(0x08077080)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x080770E4);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x10, true);
            if (!abi.call(ui.legacy_wrap_2.func_08075F84, 0x080770B3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1F, true);
            if (!abi.call(ui.legacy_wrap_2.func_08075FFC, 0x080770DF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080770E8() callconv(.c) void {
    if (!abi.enter(0x080770E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = abi.read32(0x08077114);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[1] = abi.read32(0x08077118);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[5] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[5], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 1;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 4;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x64, 0x08077155)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x6);
            continue :blk 1;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08077218() callconv(.c) void {
    if (!abi.enter(0x08077218)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[5] = abi.read32(0x08077258);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080775C2() callconv(.c) void {
    if (!abi.enter(0x080775C2)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[1] = rt.r[8];
            rt.r[2] = rt.r[9];
            rt.r[3] = rt.r[10];
            rt.r[4] = rt.r[11];
            legacy_clusters.pushRegs(&.{ 0, 1, 2, 3, 4 });
            rt.r[13] -%= 0x18;
            rt.r[1] = abi.read8(rt.r[0] +% 0xC);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.r[3] = abi.read32(rt.r[0] +% 0x20);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08077628);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0xA0, true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[0] +% 0x24);
            if (!abi.call(func_080779D2, 0x080775F1)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[0] +% 0x28);
            if (!abi.call(func_080779D2, 0x080775F9)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xE4, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            continue :blk 1;
        },
        7 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            continue :blk 4;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[3] = abi.read32(rt.r[0] +% 0x10);
            rt.r[8] = rt.r[3];
            rt.r[5] = abi.read32(0x0807762C);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x4);
            rt.cpuSub(&rt.r[7], rt.r[4], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[0] +% 0xB);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[1]);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[2], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0x8, rt.r[5]);
            rt.r[6] = abi.read32(0x08077630);
            rt.r[3] = abi.read32(0x08077624);
            dispatch.awre_cpu_bx(rt.r[3]); return;
        },
        else => unreachable,
    }
}

pub fn func_08077AD0() callconv(.c) void {
    if (!abi.enter(0x08077AD0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[2] = abi.read32(rt.r[1] +% 0x40);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[3]));
            rt.r[12] = rt.r[3];
            if (!abi.call(func_08077A74, 0x08077AED)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[1] +% 0x40, rt.r[2]);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[12], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(rt.r[1] +% 0x40);
            rt.r[0] = abi.read8(rt.r[2] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[3] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            if (!abi.call(func_08077A58, 0x08077A99)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5, true);
            abi.write32(rt.r[1] +% 0x40, rt.r[2]);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write32(rt.r[1] +% 0x40, rt.r[0]);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080779D2() callconv(.c) void { legacy_clusters.bxRegLegacy(0x080779D2, 3); }

pub fn func_080775A0() callconv(.c) void {
    if (!abi.enter(0x080775A0)) return;
    abi.fetches(4);
    rt.r[2] = 0x080775A4;
    dispatch.awre_cpu_bx(0x080775A4);
}

pub fn func_08077B00() callconv(.c) void { writeUnpackFieldByte(0x08077B00, 0x08077B07, 0x1D); }

pub fn func_08077BB4() callconv(.c) void { writeUnpackFieldByte(0x08077BB4, 0x08077BBB, 0x1B); }

pub fn func_08077B20() callconv(.c) void { writeUnpackFlagsByte(0x08077B20, 0x08077B27, false, 0xA, 0xC); }

pub fn func_08077B64() callconv(.c) void { writeUnpackFlagsByte(0x08077B64, 0x08077B6B, false, 0x12, 0x3); }

pub fn func_08077BA0() callconv(.c) void { writeUnpackFlagsByte(0x08077BA0, 0x08077BA7, false, 0xF, 0xC); }

pub fn func_08077B78() callconv(.c) void { writeUnpackFlagsByte(0x08077B78, 0x08077B7F, true, 0x14, 0x3); }

pub fn func_08077B8C() callconv(.c) void { writeUnpackFlagsByte(0x08077B8C, 0x08077B93, true, 0xE, 0xC); }

pub fn func_08077BD8() callconv(.c) void { writeUnpackFlagsByte(0x08077BD8, 0x08077BDF, true, 0xC, 0xC); }

pub fn func_08077B0C() callconv(.c) void {
    if (!abi.enter(0x08077B0C)) return;
    abi.fetches(5);
    rt.r[12] = rt.r[14];
    if (!abi.call(func_08077A74, 0x08077B13)) return;
    abi.fetches(9);
    const val = rt.r[3] << 1;
    abi.write16(rt.r[0] +% 0x1C, @truncate(val));
    rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
    var prod = val *% rt.r[2];
    rt.updateNz(prod);
    prod >>= 8;
    abi.setRegNz(&rt.r[3], prod);
    abi.write16(rt.r[0] +% 0x20, @truncate(prod));
    dispatch.awre_cpu_bx(rt.r[12]);
}

pub fn func_08077A40() callconv(.c) void {
    if (!abi.enter(0x08077A40)) return;
    abi.fetches(5);
    rt.r[12] = rt.r[14];
    abi.setRegNz(&rt.r[1], 0x24);
    rt.r[2] = abi.read32(0x08077A70);
    while (true) {
        abi.fetches(5);
        rt.r[3] = abi.read32(rt.r[2]);
        if (!abi.call(func_08077A5A, 0x08077A4D)) return;
        abi.fetches(6);
        abi.write32(rt.r[0], rt.r[3]);
        rt.r[0] +%= 4;
        rt.cpuAdd(&rt.r[2], rt.r[2], 4, true);
        rt.cpuSub(&rt.r[1], rt.r[1], 1, true);
        if (!(!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) break;
    }
    abi.fetches(3);
    dispatch.awre_cpu_bx(rt.r[12]);
}

pub fn func_08077A5A() callconv(.c) void {
    if (!abi.enter(0x08077A5A)) return;
    abi.fetches(5);
    legacy_clusters.pushRegs(&.{0});
    abi.setRegNz(&rt.r[0], rt.r[2] >> 25);
    if (rt.CPU_Z) {
        abi.fetches(5);
        rt.r[0] = abi.read32(0x08077A70);
        rt.cpuSub(null, rt.r[2], rt.r[0], true);
        if (!rt.CPU_C) {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0);
        } else {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 14);
            if (!rt.CPU_Z) {
                abi.fetches(3);
                abi.setRegNz(&rt.r[3], 0);
            }
        }
    }
    abi.fetches(4);
    rt.r[0] = abi.popReg();
    rt.recompReturn(rt.r[14]);
}

pub fn func_08077B34() callconv(.c) void {
    if (!abi.enter(0x08077B34)) return;
    abi.fetches(15);
    rt.r[12] = rt.r[14];
    var cur = abi.read32(rt.r[1] +% 0x40);
    const idx: u32 = abi.read8(cur);
    rt.cpuAdd(&cur, cur, 1, true);
    abi.write32(rt.r[1] +% 0x40, cur);
    var off = (idx << 1) +% idx;
    rt.updateNz(idx << 1);
    off <<= 2;
    const base = abi.read32(rt.r[0] +% 0x30);
    rt.cpuAdd(&rt.r[2], off, base, true);

    inline for (.{
        .{ 0x0, 0x24, @as(u32, 0x08077B4F) },
        .{ 0x4, 0x28, @as(u32, 0x08077B57) },
        .{ 0x8, 0x2C, @as(u32, 0x08077B5F) },
    }) |step| {
        rt.r[3] = abi.read32(rt.r[2] +% step[0]);
        if (!abi.call(func_08077A5A, step[2])) return;
        abi.fetches(if (step[0] == 0x8) @as(u32, 4) else 6);
        abi.write32(rt.r[1] +% step[1], rt.r[3]);
    }
    dispatch.awre_cpu_bx(rt.r[12]);
}


fn writeUnpackFieldByte(addr: u32, lr: u32, comptime field_off: u32) void {
    if (!abi.enter(addr)) return;
    abi.fetches(5);
    rt.r[12] = rt.r[14];
    if (!abi.call(func_08077A74, lr)) return;
    abi.fetches(4);
    abi.write8(rt.r[1] +% field_off, @truncate(rt.r[3]));
    dispatch.awre_cpu_bx(rt.r[12]);
}
fn writeUnpackFlagsByte(
    addr: u32,
    lr: u32,
    comptime sub40: bool,
    comptime field_off: u32,
    comptime flag_mask: u32,
) void {
    if (!abi.enter(addr)) return;
    abi.fetches(5);
    rt.r[12] = rt.r[14];
    if (!abi.call(func_08077A74, lr)) return;
    abi.fetches(if (sub40) @as(u32, 9) else 8);
    if (sub40) rt.cpuSub(&rt.r[3], rt.r[3], 0x40, true);
    abi.write8(rt.r[1] +% field_off, @truncate(rt.r[3]));
    const cur = abi.read8(rt.r[1]);
    abi.setRegNz(&rt.r[2], flag_mask);
    abi.setRegNz(&rt.r[3], cur | flag_mask);
    abi.write8(rt.r[1], @truncate(rt.r[3]));
    dispatch.awre_cpu_bx(rt.r[12]);
}

fn run0800F8FC(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(5);
        rt.cpuSub(null, rt.r[7], 0x60, true);
        abi.setRegNz(&rt.r[0], rt.r[0] << 12);
        rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[4], true);
    }
    abi.fetches(7);
    abi.setRegNz(&rt.r[1], rt.r[0] << 8);
    rt.cpu_undefined(0xED38);
    abi.setRegNz(&rt.r[7], 0);
    abi.setRegNz(&rt.r[7], rt.r[7] << 7);
    abi.setRegNz(&rt.r[0], rt.r[0]);
    func_0800F90C();
}

fn run0800FB9C(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(12);
        legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
        abi.copyRegFlags(&rt.r[4], rt.r[0]);
        abi.copyRegFlags(&rt.r[5], rt.r[1]);
        abi.copyRegFlags(&rt.r[6], rt.r[2]);
        legacy_clusters.zeroExt16(4);
        legacy_clusters.zeroExt16(5);
        if (!abi.call(sprite_anim.func_08014B3C, 0x0800FBB1)) return;
        abi.fetches(7);
        abi.copyRegFlags(&rt.r[0], rt.r[4]);
        abi.copyRegFlags(&rt.r[1], rt.r[5]);
        abi.copyRegFlags(&rt.r[2], rt.r[6]);
        if (!dma.copyOamOrTilesCall(0x0800FBBB)) return;
        abi.fetches(3);
        if (!abi.call(math.readHwStatusFlagAbi, 0x0800FBBF)) return;
    }
    abi.fetches(3);
    abi.fetches(4);
    if (!abi.call(math.waitVCountLowZeroAbi, 0x0800FBC3)) return;
    while (true) {
        abi.fetches(3);
    }
}


pub fn fadePaletteChannelsBody() callconv(.c) void {
    if (!abi.enter(0x080796A8)) return;
    abi.fetches(4);
    abi.fetches(6);
    {
        var addr: u32 = rt.r[13] +% 0xFFFFFFF0;
        rt.r[13] +%= 0xFFFFFFF0;
        inline for ([_]u5{ 4, 5, 6, 7 }) |reg| {
            abi.write32(addr, rt.r[reg]);
            addr +%= 4;
        }
    }
    rt.r[7] = 0x3E0;
    while (true) {
        abi.fetches(12);
        rt.r[15] = 0x08000110;
        rt.r[0] = abi.read32(rt.r[15] -% 0x14);
        rt.r[0] = rt.r[0] +% (rt.r[7] >> 5);
        rt.r[5] = rt.sext8(abi.read8(rt.r[0] +% 0x0));
        rt.updateNz(rt.r[5] & rt.r[5]);
        if (!rt.CPU_Z) {
            abi.fetches(14);
            rt.r[15] = 0x08000124;
            rt.r[4] = abi.read32(rt.r[15] -% 0x2C);
            rt.r[0] = rt.r[7] >> 1;
            rt.r[0] = rt.r[0] +% (rt.r[0] << 1);
            rt.r[0] = rt.r[0] +% 0x30;
            rt.r[4] = rt.r[4] +% rt.r[0];
            rt.r[6] = 0x1E;
            while (true) {
                abi.fetches(2); // extra 2 fetches for r4 -= 3 vs r1/r2 channel blocks (14 total)
                rt.r[4] = rt.r[4] -% 0x3;
                clampChannel(0, rt.r[4], 0x0);
                clampChannel(1, rt.r[4], 0x1);
                clampChannel(2, rt.r[4], 0x2);
                abi.fetches(16);
                rt.r[0] = rt.r[0] +% (rt.r[1] << 5);
                rt.r[0] = rt.r[0] +% (rt.r[2] << 10);
                rt.r[15] = 0x080001B4;
                rt.r[1] = abi.read32(rt.r[15] -% 0xC0);
                rt.r[1] = rt.r[1] +% rt.r[6];
                abi.write16(rt.r[1] +% rt.r[7], @truncate(rt.r[0]));
                rt.cpuSub(&rt.r[6], rt.r[6], 0x2, true);
                if (rt.CPU_N) break;
            }
        }
        abi.fetches(6);
        rt.cpuSub(&rt.r[7], rt.r[7], 0x20, true);
        if (rt.CPU_N) break;
    }
    abi.fetches(6);
    {
        var addr: u32 = rt.r[13];
        rt.r[13] +%= 0x10;
        inline for ([_]u5{ 4, 5, 6, 7 }, 0..) |reg, idx| {
            rt.r[reg] = if (idx == 0) rt.bus_read32(addr) else rt.bus_read32s(addr);
            addr +%= 4;
        }
    }
    abi.retLr();
}

pub fn fadePaletteChannels() callconv(.c) void { legacy_clusters.tailCall0(0x080796A4, fadePaletteChannelsBody); }

fn clampChannel(comptime reg: u5, addr: u32, off: u32) void {
    abi.fetches(12);
    rt.r[reg] = abi.read8(addr +% off);
    rt.r[reg] = rt.r[reg] +% rt.r[5];
    abi.write8(addr +% off, @truncate(rt.r[reg]));
    rt.cpuSub(&rt.r[reg], rt.r[reg], 0x20, true);
    if (rt.CPU_N) {
        abi.fetches(4);
        rt.r[reg] = 0x0;
    }
    abi.fetches(6);
    rt.cpuSub(null, rt.r[reg], 0x20, true);
    if (rt.CPU_C) {
        abi.fetches(4);
        rt.r[reg] = 0x1F;
    }
}

