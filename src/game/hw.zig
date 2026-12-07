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
const clusters = @import("clusters.zig");
const ui = @import("ui.zig");
const lz77 = @import("lz77.zig");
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

/// Typed cross-module bridge calling indirect draw dispatch `callIwramHandler6725Abi` with exact ABI state.
pub inline fn drawDispatchCall(comptime ret_addr: u32) bool {
    return abi.call(callIwramHandler6725Abi, ret_addr);
}

/// Typed cross-module bridge calling 2D tilemap rectangle fill `fillBgTilemapRectAbi` with exact ABI state.
pub inline fn fillTileRectCall(comptime ret_addr: u32) bool {
    return abi.call(fillBgTilemapRectAbi, ret_addr);
}

/// Typed cross-module bridge syncing GBA display control shadow registers (`clearHwBuffersAbi`).
pub inline fn syncDisplayRegCall(comptime ret_addr: u32) bool {
    return abi.call(clearHwBuffersAbi, ret_addr);
}

/// Typed cross-module bridge marking the active display state dirty (`proc.bg0OffsetShadowSetAbi`).
pub inline fn markDisplayDirtyCall(comptime ret_addr: u32) bool {
    return abi.call(proc.bg0OffsetShadowSetAbi, ret_addr);
}

/// Typed cross-module bridge copying/clearing a tilemap rectangle (`proc.fadeWindowRangeConfigAbi`).
pub inline fn copyTileRectCall(comptime ret_addr: u32) bool {
    return abi.call(proc.fadeWindowRangeConfigAbi, ret_addr);
}

/// Typed cross-module bridge marking the BG layer dirty (`proc.bg1OffsetShadowSetAbi`).
pub inline fn markBgDirtyCall(comptime ret_addr: u32) bool {
    return abi.call(proc.bg1OffsetShadowSetAbi, ret_addr);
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
    if (!abi.call(proc.fadeOamRangeConfigAbi, 0x0801126F)) return;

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
    if (!abi.call(state.init.stateStepTrigAndEnqueueOamAbi, 0x080134E7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// OAM queue flush wrapper B (`0x080134EC` -> `0x0801A660`).
pub fn flushOamQueueB() callconv(.c) void {
    if (!abi.enter(0x080134EC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.init.stateEnqueueAnimOamWrapAbi, 0x080134F3)) return;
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
    if (!abi.call(sprite_anim.oamSlotRangeClearAbi, 0x08015A13)) return;
    abi.fetches(7);
    abi.write16(abi.read32(0x08015A1C), 0);
    abi.popReturn();
}

/// Copy `0x380` bytes of BG tilemap/tile data using `cpuFastCopy32` (`0x08015A38`).
pub fn copyBgTilemap380Abi() callconv(.c) void {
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
pub fn copyOamDefault80Abi() callconv(.c) void {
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
pub fn initSystemTimerCountersAbi() callconv(.c) void {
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
pub fn returnZeroPredicateAbi() callconv(.c) void {
    if (!abi.enter(0x080045A8)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Clear system byte `[*(0x0201_00B0) + 0x9C] = 0` (`0x08004F34`).
pub fn clearSystemState9CAbi() callconv(.c) void {
    if (!abi.enter(0x08004F34)) return;
    abi.fetches(8);
    const dst = abi.read32(abi.read32(0x08004F40)) +% 0x9C;
    abi.write8(dst, 0);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 0);
    abi.retLr();
}

/// Reset system hardware/timing halfwords `+0x6E = 0x0780`, `+0x70 = 0x0970`, `+0x6C = 0` on `*(0x0201_00B0)` (`0x080076FC`).
pub fn resetSystemTimingHalfwordsAbi() callconv(.c) void {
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
pub fn clearHwInitFlagAbi() callconv(.c) void {
    if (!abi.enter(0x08012BAC)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08012BB4);
    abi.write8(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Reset SIO registers (`RCNT`, `SIOCNT=0x2003`, `SIODATA8=0`) and link-state fields on `[r0]` (`0x08069B1C`).
pub fn resetSioRegistersAbi() callconv(.c) void {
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
pub fn armHwTimerIrqAbi() callconv(.c) void {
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
pub fn disarmHwTimerIrqAbi() callconv(.c) void {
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
pub fn hwRuntimeNoopAbi() callconv(.c) void {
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
pub fn runtimeLibNoopAbi() callconv(.c) void {
    if (!abi.enter(0x0807B51C)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Indirect call via `r1` to IWRAM handler `0x0300_6A0D` (`0x0801B850`).
pub fn callIwramHandler6A0DAbi() callconv(.c) void {
    if (!abi.enter(0x0801B850)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[1] = abi.read32(0x0801B85C);
    if (!abi.call(math.callViaR1, 0x0801B859)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Indirect call via `r1` to IWRAM handler `0x0300_6CCD` (`0x0801B860`).
pub fn callIwramHandler6CCDAbi() callconv(.c) void {
    if (!abi.enter(0x0801B860)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[1] = abi.read32(0x0801B86C);
    if (!abi.call(math.callViaR1, 0x0801B869)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Indirect call via `r3` to IWRAM handler `0x0300_680D` with `u16(r1, r2)` (`0x0801B870`).
pub fn callIwramHandler680DAbi() callconv(.c) void {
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
pub fn callIwramHandler6725Abi() callconv(.c) void {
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
    if (!clusters.callViaR4Call(0x0801B89D)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Indirect call via `r3` to IWRAM handler `0x0300_666D` with `u16(r2)` (`0x0801B8A8`).
pub fn callIwramHandler666DAbi() callconv(.c) void {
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
pub fn clearHwBuffersAbi() callconv(.c) void {
    if (!abi.enter(0x0800FE18)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!dma.copyVramCheckedCall(0x0800FE1F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set fade/window mask `(0x14, 6)`, sync display shadow, and zero scroll registers (`0x0801036C`).
pub fn setFadeWindowMaskAndZeroScrollAbi() callconv(.c) void {
    if (!abi.enter(0x0801036C)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0x14);
    abi.setRegNz(&rt.r[1], 6);
    if (!abi.call(proc.fadeStatePtrWriteAbi, 0x08010377)) return;
    abi.fetches(17);
    abi.write16(abi.read32(0x08010394), abi.read16(abi.read32(0x08010398)));
    inline for ([_]u32{ 0x0801039C, 0x080103A0, 0x080103A4, 0x080103A8 }) |ref| {
        abi.write16(abi.read32(ref), 0);
    }
    abi.popReturn();
}

/// Disable display/VBlank IRQ flags (`0x11`) and mask DMA channel flags via `0x0807AE60` (`0x08010AD8`).
pub fn disableDisplayVBlankIrqAbi() callconv(.c) void {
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
pub fn flushHwStateBlockAbi() callconv(.c) void {
    if (!abi.enter(0x08010B18)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08010B24);
    if (!abi.call(resetWindowAndBlendShadowAbi, 0x08010B21)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Forward to `disableDisplayVBlankIrqAbi` (`0x08010B44`).
pub fn disableDisplayVBlankIrqAltAbi() callconv(.c) void {
    if (!abi.enter(0x08010B44)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(disableDisplayVBlankIrqAbi, 0x08010B4B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Enable IRQ flag bit `0x08`, sync shadow register, and configure timer/IRQ via `0x0807AE60` (`0x08010B50`).
pub fn enableIrqBit08AndTimerAbi() callconv(.c) void {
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
pub fn clearIrqBits09Abi() callconv(.c) void {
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
pub fn drawPackedObj5ArgAbi() callconv(.c) void {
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
    if (!abi.call(callIwramHandler6725Abi, 0x080422E1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Transfer `0x4000`-strided BG/OBJ block from bits `[3:2]` of `[0x08043854]` via `0x0801B850` (`0x0804383C`).
pub fn transferBgObjBlockA0Abi() callconv(.c) void {
    if (!abi.enter(0x0804383C)) return;
    abi.fetches(12);
    abi.pushLr();
    const bank = (abi.read32(abi.read32(0x08043854)) << 28) >> 30;
    rt.r[1] = abi.read32(0x08043858);
    rt.r[0] = (bank << 14) +% rt.r[1];
    if (!abi.call(callIwramHandler6A0DAbi, 0x08043851)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Transfer `0x4000`-strided BG/OBJ block from bits `[3:2]` of `[0x08043884]` via `0x0801B860` and clear `*(0x0804388C)+0x8D0` (`0x0804385C`).
pub fn transferBgObjBlockA1Abi() callconv(.c) void {
    if (!abi.enter(0x0804385C)) return;
    abi.fetches(12);
    abi.pushLr();
    const bank = (abi.read32(abi.read32(0x08043884)) << 28) >> 30;
    rt.r[1] = abi.read32(0x08043888);
    rt.r[0] = (bank << 14) +% rt.r[1];
    if (!abi.call(callIwramHandler6CCDAbi, 0x08043871)) return;

    abi.fetches(11);
    const dst = abi.read32(abi.read32(0x0804388C)) +% (0x8D << 4);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 0);
    abi.write8(dst, 0);
    abi.popReturn();
}

/// Upload masked `[0..0xF0)` BG/sprite table slice via `0x0801B888` (`0x0804890C`).
pub fn uploadMaskedBgSpriteSliceAbi() callconv(.c) void {
    if (!abi.enter(0x0804890C)) return;
    abi.fetches(16);
    abi.pushLr();
    const cur = abi.read16(abi.read32(abi.read32(0x0804892C)) +% 0x2A);
    const mask = abi.read32(0x08048930);
    rt.r[0] = (0xF0 -% cur) & mask;
    rt.r[2] = abi.read32(0x08048934);
    rt.r[3] = abi.read32(0x08048938);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(callIwramHandler6725Abi, 0x08048929)) return;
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
    if (!abi.call(callIwramHandler6725Abi, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Decompress LZ77 resource from `0x18`-strided table `[0x08052AB0]+4[r0]` (`0x08052A98`).
pub fn decompressTableEntryLz77Abi() callconv(.c) void {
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
pub fn uploadTableEntryFastSetAbi() callconv(.c) void {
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
pub fn dmaTileSlice200Abi() callconv(.c) void {
    if (!abi.enter(0x08054194)) return;
    uploadBgTileSliceFFA8(25, 2, 0x080541C0, 0x080541C4, 0x080541BB);
}

/// DMA tile slice (`0x400` bytes) via `0x0800FFA8` (`0x08054610`).
pub fn dmaTileSlice400Abi() callconv(.c) void {
    if (!abi.enter(0x08054610)) return;
    uploadBgTileSliceFFA8(26, 3, 0x0805463C, 0x08054640, 0x08054637);
}

/// DMA tile slice (`0x800` bytes) via `0x0800FFA8` (`0x0805505C`).
pub fn dmaTileSlice800Abi() callconv(.c) void {
    if (!abi.enter(0x0805505C)) return;
    uploadBgTileSliceFFA8(27, 4, 0x08055088, 0x0805508C, 0x08055083);
}

/// Set display/blend IRQ flags at `0x08059E3C`/`0x08059E40` and refresh via `0x08010574` (`0x08059E14`).
pub fn setDisplayBlendIrqFlagsAbi() callconv(.c) void {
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
    if (!abi.call(proc.fadeTargetMaskSetAbi, 0x08059E37)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw masked sprite from descriptor `[r0+0x24/+0x28/+0x3C/+0x40]` via `0x0801B888` (`0x0806A638`).
pub fn drawMaskedSpriteDescAbi() callconv(.c) void {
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
    if (!abi.call(callIwramHandler6725Abi, 0x0806A65F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Sync parent `(r0+0x20)` coordinates `+0x24/+0x28` and render via `0x0801B888` (`0x0806BB20`).
pub fn syncParentCoordsAndDrawObjAbi() callconv(.c) void {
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
    if (!abi.call(callIwramHandler6725Abi, 0x0806BB3F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload 32-byte OBJ palette bank `(r0 & 0xF) + 0x10` from `0x0806CB4C` via `0x08011330` (`0x0806CB34`).
pub fn uploadObjPaletteBankAbi() callconv(.c) void {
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
pub fn uploadObjTiles100Abi() callconv(.c) void {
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
pub fn selectAndUploadTileDescAbi() callconv(.c) void {
    if (!abi.enter(0x0806CC4C)) return;
    abi.fetches(15);
    abi.pushLr();
    const slot = (rt.r[1] & abi.read32(0x0806CC6C)) << 5;
    rt.r[0] = abi.read32(abi.read32(0x0806CC70) +% (rt.r[0] << 2));
    rt.r[2] = slot +% abi.read32(0x0806CC74);
    rt.r[1] = rt.r[2];
    if (!abi.call(clearHwBuffersAbi, 0x0806CC67)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload `0x580` bytes from `0x0806CCA0` into `0x0601_0000 + ((r0 & [0x0806CC9C]) << 5)` via `0x0800FFA8` (`0x0806CC78`).
pub fn uploadObjTiles580Abi() callconv(.c) void {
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
pub fn uploadPaletteSlot32Abi() callconv(.c) void {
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
pub fn drawWrappedObjD000Abi() callconv(.c) void {
    if (!abi.enter(0x0806D7AC)) return;
    drawWrappedObj1B888(0x0806D7D4, 0x0806D7D8, 0xD000, true, 0x0806D7CF);
}

/// Draw wrapped `(x+0x200, y+0x100)` OBJ with `[0x0806D808]` attr via `0x0801B888` (`0x0806D7DC`).
pub fn drawWrappedObjAttrAbi() callconv(.c) void {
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
    if (!abi.call(runtimeLibNoopAbi, ret_addr)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0);
    popPcReturn();
}

/// Draw masked OBJ at `(r0+[0x0806E0D0], r1+[0x0806E0D8])` with attr from `[*(0x0806E0CC)+0xD+r2]` (`0x0806E098`).
pub fn drawMaskedObjOffsetAbi() callconv(.c) void {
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
    if (!abi.call(callIwramHandler6725Abi, 0x0806E0C5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw wrapped OBJ from `[r0+0x28, r0+0x2A]` with `0x0806F594` via `0x0801B888` (`0x0806F56C`).
pub fn drawWrappedObjFromStructAbi() callconv(.c) void {
    if (!abi.enter(0x0806F56C)) return;
    abi.fetches(20);
    abi.pushLr();
    const obj = rt.r[0];
    rt.r[0] = (abi.read16(obj +% 0x28) +% 0x200) & 0x1FF;
    rt.r[1] = (abi.read16(obj +% 0x2A) +% 0x100) & 0xFF;
    rt.r[2] = abi.read32(0x0806F594);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(callIwramHandler6725Abi, 0x0806F591)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw wrapped OBJ at `([0x08073D6C], [0x08073D78])` with `attr=0x1000` via `0x0801B888` (`0x08073D40`).
pub fn drawWrappedObjFixedAddrAbi() callconv(.c) void {
    if (!abi.enter(0x08073D40)) return;
    abi.fetches(21);
    abi.pushLr();
    const mask = abi.read32(0x08073D74);
    rt.r[0] = (abi.read16(abi.read32(0x08073D6C)) +% abi.read32(0x08073D70)) & mask;
    rt.r[1] = (abi.read16(abi.read32(0x08073D78)) +% (mask -% 0xFB)) & 0xFF;
    rt.r[2] = abi.read32(0x08073D7C);
    abi.setRegNz(&rt.r[3], 0x80 << 5);
    if (!abi.call(callIwramHandler6725Abi, 0x08073D67)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw fixed-position OBJ at `(0x38, 0x8C)` with data `0x08075B28` and `attr=0x2200` (`0x08075B14`).
pub fn drawFixedPosObj388CAbi() callconv(.c) void {
    if (!abi.enter(0x08075B14)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[2] = abi.read32(0x08075B28);
    abi.setRegNz(&rt.r[3], 0x88 << 6);
    abi.setRegNz(&rt.r[0], 0x38);
    abi.setRegNz(&rt.r[1], 0x8C);
    if (!abi.call(callIwramHandler6725Abi, 0x08075B25)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Copy `16`-byte block `0x0807ACF8 -> 0x0807ACFC` via `0x0807AFF4` (`0x0807ACE8`).
pub fn copyHwSlotPool16Abi() callconv(.c) void {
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
pub fn dispatchSerialHwCallbackAbi() callconv(.c) void {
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
pub fn forwardFlashSectorOffset400Abi() callconv(.c) void {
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
pub fn clearFlashCmdStateA0Abi() callconv(.c) void {
    if (!abi.enter(0x0807B628)) return;
    clearFlashCmdZero(0x0807B62F);
}

/// Clear Flash command state via `0x0807B51C` and return `0` (`0x0807B6A2`).
pub fn clearFlashCmdStateA1Abi() callconv(.c) void {
    if (!abi.enter(0x0807B6A2)) return;
    clearFlashCmdZero(0x0807B6A9);
}

/// Clear Flash command state via `0x0807B51C` and return `0` (`0x0807B762`).
pub fn clearFlashCmdStateA2Abi() callconv(.c) void {
    if (!abi.enter(0x0807B762)) return;
    clearFlashCmdZero(0x0807B769);
}

/// Spill `{r0..r3}` on stack and invoke `0x0807C508(sp)` (`0x0807CE10`).
pub fn spillRegsAndCmpDoubleAbi() callconv(.c) void {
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
pub fn initFadeBlendRegsAbi() callconv(.c) void {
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
    if (!abi.call(proc.fadeChannelInitAbi, 0x08010563)) return;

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
pub fn registerIrqHandlers12Abi() callconv(.c) void {
    if (!abi.enter(0x08010AF8)) return;
    setupIrqMasksAndTail(resetWindowAndBlendShadowAbi, 0x08010B14, 0x08010B03, 0x08010B0B, 0x08010B11);
}

/// Register IRQ handlers `(1, r0)` / `(2, 2)` and reset hardware state (`0x08010B28`).
pub fn registerIrqHandlersAndResetAbi() callconv(.c) void {
    if (!abi.enter(0x08010B28)) return;
    setupIrqMasksAndTail(dma.setVramFlushFlag, null, 0x08010B33, 0x08010B3B, 0x08010B3F);
}

/// Select IRQ vector `0x08017854[i16([0x08017858])]` via `0x08010AF8` and init audio (`0x08017838`).
pub fn selectIrqVectorFromTableAbi() callconv(.c) void {
    if (!abi.enter(0x08017838)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x08017854);
    const idx = @as(u32, @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08017858))) << 2));
    rt.r[0] = abi.read32(idx +% tbl);
    if (!abi.call(registerIrqHandlers12Abi, 0x0801784D)) return;

    abi.fetches(4);
    if (!abi.call(sound.triggerSongStopAbi, 0x08017851)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Reset display/IRQ via `0x08010B18` and reset audio mixer via `0x0803D790` (`0x0801785C`).
pub fn resetDisplayIrqAndMixerAbi() callconv(.c) void {
    if (!abi.enter(0x0801785C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(flushHwStateBlockAbi, 0x08017863)) return;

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
pub fn clearIrqMaskAndFlushPoolAbi() callconv(.c) void {
    if (!abi.enter(0x0807AD00)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(math.testHwFlagMaskAbi, 0x0807AD0B)) return;
    abi.fetches(4);
    if (!abi.call(copyHwSlotPool16Abi, 0x0807AD0F)) return;
    abi.fetches(3);
    popReturnPcHw();
}

/// Reset hardware via `0x0807AD00` and sync audio/state `0x080386E4` (`0x0807AD10`).
pub fn resetHwAndSyncAudioAbi() callconv(.c) void {
    if (!abi.enter(0x0807AD10)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(clearIrqMaskAndFlushPoolAbi, 0x0807AD17)) return;
    abi.fetches(4);
    if (!abi.call(state.loop.gbaEntryPointMain, 0x0807AD1B)) return;
    abi.fetches(3);
    popReturnPcHw();
}

/// Configure Flash timing `0x0807B13C([0x0807AD84])` and finish `0x0807AD64` (`0x0807AD74`).
pub fn configureFlashTimingAbi() callconv(.c) void {
    if (!abi.enter(0x0807AD74)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0807AD84);
    if (!abi.call(math.freeSlotEntryAbi, 0x0807AD7D)) return;
    abi.fetches(4);
    if (!abi.call(dispatchSerialHwCallbackAbi, 0x0807AD81)) return;
    abi.fetches(3);
    popReturnPcHw();
}

/// Poll hardware ready `0x0807AD88` then commit `0x0807ADF0` (`0x0807AE04`).
pub fn pollHwReadyAndCommitAbi() callconv(.c) void {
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
pub fn fillBgTilemapRectAbi() callconv(.c) void {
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
pub fn resetDisplayOamAndClearVramAbi() callconv(.c) void {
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
pub fn decompressViaStagingBufAbi() callconv(.c) void {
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
    if (!abi.call(proc.winFrameTileApplyAbi, 0x0800FDEF)) return;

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
    if (!abi.call(proc.winFrameAttrApplyAbi, 0x0800FE0D)) return;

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
pub fn enableDisplayModePhase42Abi() callconv(.c) void {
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
pub fn resetBgWindowBlendShadowsAbi() callconv(.c) void {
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
pub fn enableBgObjLayersAndWindowAbi() callconv(.c) void {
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
pub fn rgb555ToGreyscaleAbi() callconv(.c) void {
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
pub fn derefU8ViaStackSlotAbi() callconv(.c) void {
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

pub fn blendPaletteRangeA0Abi() callconv(.c) void {
    if (!abi.enter(0x0800F8FC)) return;
    hwBgSyncHelper(0);
}

pub fn blendPaletteRangeA1Abi() callconv(.c) void {
    if (!abi.enter(0x0800F902)) return;
    hwBgSyncHelper(1);
}

pub fn syncDispCntShadowA0Abi() callconv(.c) void {
    if (!abi.enter(0x0800FB9C)) return;
    hwDispCntSyncHelper(0);
}

pub fn syncDispCntShadowA1Abi() callconv(.c) void {
    if (!abi.enter(0x0800FBBC)) return;
    hwDispCntSyncHelper(3);
}

pub fn waitVBlankAndFlushProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800FDF8)) return;
    abi.fetches(9);
    abi.zeroExt16(4);
    abi.copyRegFlags(&rt.r[0], rt.r[5]);
    rt.r[1] = rt.r[8];
    abi.copyRegFlags(&rt.r[2], rt.r[4]);
    if (!dma.copyAutoAbiCall(0x0800FE07)) return;
    abi.fetches(5);
    abi.copyRegFlags(&rt.r[0], rt.r[5]);
    if (!abi.call(proc.winFrameAttrApplyAbi, 0x0800FE0D)) return;
    abi.fetches(7);
    rt.r[3] = abi.popReg();
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn fadeDisplayFromBlackAbi() callconv(.c) void {
    if (!abi.enter(0x0800F164)) return;
    clusters.clusterHwDisplaySetup(0);
}

pub fn flushDisplayPaletteAndOamAbi() callconv(.c) void {
    if (!abi.enter(0x0800FBC4)) return;
    clusters.clusterHwBgSync(0);
}

pub fn flushPaletteShadowToHwAbi() callconv(.c) void {
    if (!abi.enter(0x0800FC58)) return;
    clusters.clusterHwPaletteFlush(0);
}

pub fn dmaTransferWithConfigAbi() callconv(.c) void {
    if (!abi.enter(0x0800FD54)) return;
    clusters.clusterHwOamDmaFlush(0);
}

pub fn drawMapTilePairReturnAbi() callconv(.c) void {
    if (!abi.enter(0x0800E38E)) return;
    abi.fetches(10);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
    return;
}

pub fn drawMapTileCellDoneAbi() callconv(.c) void {
    if (!abi.enter(0x0800E5B0)) return;
    abi.fetches(5);
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
    return;
}

pub fn startDisplayFadeAndProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F1B0)) return;
    const saved_lr = rt.r[14];
    _ = abi.call(initDisplayWindowShadow, 0x0800F1B7);
    const mask_ptr = mem.readU32(0x0800F1D0);
    mem.writeU8(mask_ptr, 0xC0 | mem.readU8(mask_ptr));
    mem.writeU16(mem.readU32(0x0800F1D4), 0x1F);
    _ = abi.call(proc.fadeCommitAndStepAbi, 0x0800F1CB);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn clearDisplayMosaicShadowAbi() callconv(.c) void {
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
    rt.recompReturn(rt.r[14]);
    return;
}

fn finishPoppedBlendTail(ptr: u32, extra_ptr: u32) void {
    const mask: u8 = @truncate(0 -% @as(u32, 0x21));
    mem.writeU8(ptr +% 1, mem.readU8(ptr +% 1) & mask);
    mem.writeU32(extra_ptr +% 8, 0);
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn clearBlendRegsShadowAbi() callconv(.c) void {
    if (!abi.enter(0x0800F5FA)) return;
    mem.writeU16(rt.r[1], 0);
    finishPoppedBlendTail(mem.readU32(0x0800F614), rt.r[2]);
}

pub fn setBlendAlphaRegsAbi() callconv(.c) void {
    if (!abi.enter(0x0800F5FC)) return;
    mem.writeU16(rt.r[1], @truncate(rt.r[0]));
    finishPoppedBlendTail(mem.readU32(0x0800F614), rt.r[2]);
}

pub fn setBlendBrightnessRegAbi() callconv(.c) void {
    if (!abi.enter(0x0800F600)) return;
    finishPoppedBlendTail(rt.r[1], rt.r[2]);
}

pub fn flushBlendAndWindowAbi() callconv(.c) void {
    if (!abi.enter(0x0800F61A)) return;
    _ = abi.call(resetWindowAndBlendShadowAbi, 0x0800F61F);
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn spawnPaletteFadeProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F802)) return;
    const slot: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F814)));
    rt.r[0] = @bitCast(@as(i32, slot));
    _ = abi.call(proc.procSlotReleaseAbi, 0x0800F80D);
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn syncPaletteFadeDoneAbi() callconv(.c) void {
    if (!abi.enter(0x0800F8F0)) return;
    mem.writeU16(rt.r[3], mem.readU16(rt.r[3]) +% 1);
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn clearPaletteBufferZeroAbi() callconv(.c) void {
    if (!abi.enter(0x0800FB06)) return;
    abi.fetches(4);
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
    return;
}

fn finishPoppedBgLayerTail(table_base: u32, idx_raw: u32, count_ptr: u32, val: u32) void {
    const idx: i16 = @bitCast(@as(u16, @truncate(idx_raw)));
    mem.writeU16(count_ptr, @bitCast(idx +% 1));
    const slot_off: u32 = @bitCast(@as(i32, idx) << 2);
    mem.writeU32(table_base +% slot_off, val);
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn enableBgLayerMaskAbi() callconv(.c) void {
    if (!abi.enter(0x0800FBF8)) return;
    finishPoppedBgLayerTail(mem.readU32(0x0800FC14), mem.readU16(rt.r[3]), rt.r[3], rt.r[4]);
}

pub fn disableBgLayerMaskAbi() callconv(.c) void {
    if (!abi.enter(0x0800FBFA)) return;
    finishPoppedBgLayerTail(rt.r[0], mem.readU16(rt.r[3]), rt.r[3], rt.r[4]);
}

pub fn setDispCntModeAbi() callconv(.c) void {
    if (!abi.enter(0x0800FBFC)) return;
    finishPoppedBgLayerTail(rt.r[0], rt.r[1], rt.r[3], rt.r[4]);
}

fn mapTileTypeAt(hdr: u32, row_off_field: u32, tile_field: u32, x: u32, y: u32) u8 {
    const row_off = mem.readU16(hdr +% row_off_field +% (y << 1));
    return mem.readU8(hdr +% tile_field +% row_off +% x);
}

fn dispatchTileRowBit(x: u32, y: u32, shift: u5, ret_addr: u32) u32 {
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 4;
    _ = abi.call(map.tile_grid.menuTileGridDispatchCoreAbi, ret_addr);
    return rt.r[0] << shift;
}

pub fn drawMapTileRowAbi() callconv(.c) void {
    if (!abi.enter(0x0800E3A0)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const hdr_ptr = mem.readU32(0x0800E4AC);
    const row_off_field = mem.readU32(0x0800E4B0);
    const tile_field = mem.readU32(0x0800E4B4);
    var mask: u32 = 0;

    if (@as(i32, @bitCast(y)) > 2) {
        if (mapTileTypeAt(mem.readU32(hdr_ptr), row_off_field, tile_field, x, y -% 2) == 4) {
            mask |= dispatchTileRowBit(x, y -% 2, 4, 0x0800E3DB);
        }
    }
    if (@as(i32, @bitCast(y)) > 1) {
        if (mapTileTypeAt(mem.readU32(hdr_ptr), row_off_field, tile_field, x, y -% 1) == 4) {
            mask |= dispatchTileRowBit(x, y -% 1, 3, 0x0800E409);
        }
    }
    if (mapTileTypeAt(mem.readU32(hdr_ptr), row_off_field, tile_field, x, y) == 4) {
        mask |= dispatchTileRowBit(x, y, 2, 0x0800E437);
    }
    const hdr_cur = mem.readU32(hdr_ptr);
    const h: i32 = mem.readU16(hdr_cur +% 2);
    if (@as(i32, @bitCast(y)) < h - 1) {
        if (mapTileTypeAt(hdr_cur, row_off_field, tile_field, x, y +% 1) == 4) {
            mask |= dispatchTileRowBit(x, y +% 1, 1, 0x0800E469);
        }
    }
    const hdr_cur2 = mem.readU32(hdr_ptr);
    const h2: i32 = mem.readU16(hdr_cur2 +% 2);
    if (@as(i32, @bitCast(y)) < h2 - 2) {
        if (mapTileTypeAt(hdr_cur2, row_off_field, tile_field, x, y +% 2) == 4) {
            mask |= dispatchTileRowBit(x, y +% 2, 0, 0x0800E49D);
        }
    }

    rt.r[0] = mask;
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn drawMapTileColumnAbi() callconv(.c) void {
    if (!abi.enter(0x0800E4B8)) return;
    const x = rt.r[0];
    const y = rt.r[1];
    const hdr = mem.readU32(mem.readU32(0x0800E4F0));
    const row_tbl = hdr +% mem.readU32(0x0800E4F4);
    const tile_tbl = hdr +% mem.readU32(0x0800E4F8);

    const row0 = mem.readU16(row_tbl +% (y << 1));
    const t0 = mem.readU16(tile_tbl +% ((row0 +% x) << 1));
    var result: u32 = 0;

    if (t0 <= 0x65) {
        if (t0 >= 0x64) {
            const row_prev = mem.readU16(row_tbl +% ((y -% 1) << 1));
            const t_up = mem.readU16(tile_tbl +% ((row_prev +% x) << 1));
            if ((t_up -% 0x24) <= 1 and
                mem.readU16(tile_tbl +% ((row_prev +% 1 +% x) << 1)) == 0x27 and
                mem.readU16(tile_tbl +% ((row0 +% 1 +% x) << 1)) == 0x67)
            {
                result = 3;
            }
        } else if (t0 >= 0x24) {
            if (t0 <= 0x25) {
                if (mem.readU16(tile_tbl +% ((row0 +% 1 +% x) << 1)) == 0x27) {
                    const row_next = mem.readU16(row_tbl +% ((y +% 1) << 1));
                    const t_down = mem.readU16(tile_tbl +% ((row_next +% x) << 1));
                    if ((t_down -% 0x64) <= 1 and
                        mem.readU16(tile_tbl +% ((row_next +% 1 +% x) << 1)) == 0x67)
                    {
                        result = 1;
                    }
                }
            } else if (t0 == 0x27) {
                const t_left = mem.readU16(tile_tbl +% ((row0 -% 1 +% x) << 1));
                if ((t_left -% 0x24) <= 1) {
                    const row_next = mem.readU16(row_tbl +% ((y +% 1) << 1));
                    const t_dl = mem.readU16(tile_tbl +% ((row_next -% 1 +% x) << 1));
                    if ((t_dl -% 0x64) <= 1 and
                        mem.readU16(tile_tbl +% ((row_next +% x) << 1)) == 0x67)
                    {
                        result = 2;
                    }
                }
            }
        }
    }

    rt.r[0] = result;
    abi.retLr();
}

pub fn drawMapTileGridRowAbi() callconv(.c) void {
    if (!abi.enter(0x0800E698)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const hdr = mem.readU32(mem.readU32(0x0800E72C));
    if (mapTileTypeAt(hdr, mem.readU32(0x0800E730), mem.readU32(0x0800E734), x, y) == 4) {
        const left_tiles = [_]struct { dy: u32, val: u32, ret: u32 }{
            .{ .dy = 0, .val = 0x25, .ret = 0x0800E6C9 },
            .{ .dy = 1, .val = 0x45, .ret = 0x0800E6D5 },
            .{ .dy = 2, .val = 0x65, .ret = 0x0800E6E3 },
        };
        inline for (left_tiles) |t| {
            rt.r[0] = x;
            rt.r[1] = y +% t.dy;
            rt.r[2] = t.val;
            _ = map.tile_grid.refreshTileCellCall(t.ret);
        }
        const right_tiles = [_]struct { dx: u32, dy: u32, val: u32, ret: u32 }{
            .{ .dx = 1, .dy = 0, .val = 0x26, .ret = 0x0800E6EF },
            .{ .dx = 2, .dy = 0, .val = 0x27, .ret = 0x0800E6FB },
            .{ .dx = 1, .dy = 1, .val = 0x46, .ret = 0x0800E705 },
            .{ .dx = 2, .dy = 1, .val = 0x47, .ret = 0x0800E70F },
            .{ .dx = 1, .dy = 2, .val = 0x66, .ret = 0x0800E719 },
            .{ .dx = 2, .dy = 2, .val = 0x67, .ret = 0x0800E723 },
        };
        inline for (right_tiles) |t| {
            rt.r[0] = x +% t.dx;
            rt.r[1] = y +% t.dy;
            rt.r[2] = t.val;
            _ = map.terrain.writeTileGridCall(t.ret);
        }
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn callTileShift(func: anytype, x: u32, y: u32, shift: u5, ret_addr: u32) u32 {
    rt.r[0] = x;
    rt.r[1] = y;
    _ = abi.call(func, ret_addr);
    return rt.r[0] << shift;
}

pub fn drawBgTileWindowAbi() callconv(.c) void {
    if (!abi.enter(0x0800EF54)) return;
    const saved_lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const map_hdr_ptr = mem.readU32(0x0800F004);
    var mask: u32 = 0;

    if (y > 0) {
        const y_prev: u32 = @bitCast(y - 1);
        mask |= callTileShift(writeBgTileAttrCellAbi, @bitCast(x), y_prev, 7, 0x0800EF69);
        const w: i32 = mem.readU16(mem.readU32(map_hdr_ptr) +% 0);
        if (x < w - 1) {
            mask |= callTileShift(fillMapOverlayRowAbi, @bitCast(x + 1), y_prev, 6, 0x0800EF7F);
        }
    }
    if (x > 0) {
        mask |= callTileShift(writeBgTileAttrSpanAbi, @bitCast(x - 1), @bitCast(y), 5, 0x0800EF8F);
    }
    mask |= callTileShift(fillMapOverlayRowAbi, @bitCast(x), @bitCast(y), 4, 0x0800EF9B);
    const w2: i32 = mem.readU16(mem.readU32(map_hdr_ptr) +% 0);
    if (x < w2 - 1) {
        mask |= callTileShift(writeBgTileAttrSpanAbi, @bitCast(x + 1), @bitCast(y), 3, 0x0800EFB3);
    }
    const h: i32 = mem.readU16(mem.readU32(map_hdr_ptr) +% 2);
    if (y < h - 1) {
        const y_next: u32 = @bitCast(y + 1);
        if (x > 0) {
            mask |= callTileShift(fillMapOverlayRowAbi, @bitCast(x - 1), y_next, 2, 0x0800EFCF);
        }
        mask |= callTileShift(writeBgTileAttrCellAbi, @bitCast(x), y_next, 1, 0x0800EFDB);
        const w3: i32 = mem.readU16(mem.readU32(map_hdr_ptr) +% 0);
        if (x < w3 - 1) {
            mask |= callTileShift(fillMapOverlayRowAbi, @bitCast(x + 1), y_next, 0, 0x0800EFF1);
        }
    }

    const tbl = mem.readU32(0x0800F008);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(tbl +% (mask << 1))))));
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn syncMapCameraScrollAbi() callconv(.c) void {
    if (!abi.enter(0x0800F00C)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 2;
    _ = abi.call(map.tile_grid.menuTileGridDispatchCoreAbi, 0x0800F019);
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        _ = abi.call(map.viewport.mapRenderFogOverlayBandBAbi, 0x0800F033);
        rt.r[14] = saved_lr;
        abi.retLr();
        return;
    }

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 0xC;
    _ = abi.call(map.tile_grid.menuTileGridDispatchCoreAbi, 0x0800F027);
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        _ = abi.call(map.viewport.mapRenderFogOverlayBandBAbi, 0x0800F033);
        rt.r[14] = saved_lr;
        abi.retLr();
        return;
    }

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 5;
    _ = map.terrain.readTileGridCall(0x0800F03F);

    rt.r[0] = x;
    rt.r[1] = y;
    _ = abi.call(drawBgTileWindowAbi, 0x0800F047);
    rt.r[2] = rt.r[0];
    rt.r[0] = x;
    rt.r[1] = y;
    _ = map.terrain.writeTileGridCall(0x0800F051);

    rt.r[0] = x;
    rt.r[1] = y;
    _ = abi.call(map.tile_grid.menuTileTableLookupDispatchAbi, 0x0800F059);
    rt.r[2] = rt.r[0];
    rt.r[0] = x;
    rt.r[1] = y;
    _ = map.terrain.writeTileGridCall(0x0800F063);

    rt.r[0] = x;
    rt.r[1] = y;
    _ = abi.call(map.viewport.mapGridFullLayerRefreshAbi, 0x0800F06B);
    rt.r[0] = x;
    rt.r[1] = y;
    _ = abi.call(map.viewport.mapTileLayerPassAAbi, 0x0800F073);
    rt.r[0] = x;
    rt.r[1] = y;
    _ = abi.call(map.tile_grid.menuTileGridCommitWriteAbi, 0x0800F07B);
    rt.r[0] = x;
    rt.r[1] = y;
    _ = abi.call(map.minimap.mapMinimapFogTileStepAbi, 0x0800F083);
    rt.r[0] = x;
    rt.r[1] = y;
    _ = abi.call(renderMapTerrainOverlayAbi, 0x0800F08B);

    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn blendPaletteBufferAbi() callconv(.c) void {
    if (!abi.enter(0x0800F90C)) return;
    const saved_lr = rt.r[14];
    const x: u32 = rt.r[0] & 0xFFFF;
    const y: u32 = rt.r[1] & 0xFFFF;
    const ch: u8 = @truncate(rt.r[2]);
    const idx: u32 = ch -% 0x20;

    var glyph_off: u32 = undefined;
    const use_alpha_fallback = if (idx <= 0x3F) blk: {
        const target = mem.readU32(mem.readU32(0x0800F938) +% (idx << 2)) & ~@as(u32, 1);
        switch (target) {
            0x0800FA3C => glyph_off = 0xFF << 2,
            0x0800FA42 => glyph_off = mem.readU32(0x0800FA48),
            0x0800FA4C => glyph_off = mem.readU32(0x0800FA50),
            0x0800FA54 => glyph_off = mem.readU32(0x0800FA58),
            0x0800FA5C => glyph_off = mem.readU32(0x0800FA60),
            0x0800FA64 => glyph_off = mem.readU32(0x0800FA68),
            0x0800FA6C => glyph_off = mem.readU32(0x0800FA70),
            0x0800FA74 => glyph_off = mem.readU32(0x0800FA78),
            0x0800FA7C => glyph_off = mem.readU32(0x0800FA80),
            0x0800FA84 => glyph_off = mem.readU32(0x0800FA88),
            0x0800FA8C => glyph_off = 0xF7 << 2,
            0x0800FA92 => break :blk true,
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
        break :blk false;
    } else true;

    if (use_alpha_fallback) {
        if (@as(u8, ch -% 0x61) <= 0x19) {
            glyph_off = @as(u32, ch) +% mem.readU32(0x0800FAA4);
        } else if (@as(u8, ch -% 0x41) <= 0x19) {
            glyph_off = @as(u32, ch) +% mem.readU32(0x0800FAC4);
        } else {
            glyph_off = @as(u32, ch) +% (0xE8 << 2);
        }
    }

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = glyph_off;
    _ = abi.call(lerpPaletteEntryAbi, 0x0800FAC1);
    rt.r[14] = saved_lr;
    abi.retLr();
}

const OverlayOp = struct {
    dx: i8,
    dy: i8,
    val: u8,
    is_grid: bool,
    ret_addr: u32,
};

fn readOverlayTile(ptr_addr: u32, row_off_addr: u32, tile_off_addr: u32, x: u32, y: u32) u16 {
    const base = mem.readU32(mem.readU32(ptr_addr));
    const row_off = mem.readU16(base +% mem.readU32(row_off_addr) +% (y << 1));
    return mem.readU16(base +% mem.readU32(tile_off_addr) +% ((row_off +% x) << 1));
}

fn runOverlayOps(comptime ops: []const OverlayOp, x0: u32, y0: u32) bool {
    inline for (ops) |op| {
        const dx_u: u32 = @bitCast(@as(i32, op.dx));
        const dy_u: u32 = @bitCast(@as(i32, op.dy));
        rt.r[0] = x0 +% dx_u;
        rt.r[1] = y0 +% dy_u;
        rt.r[2] = op.val;
        if (op.is_grid) {
            if (!map.terrain.writeTileGridCall(op.ret_addr)) return false;
        } else {
            if (!map.tile_grid.refreshTileCellCall(op.ret_addr)) return false;
        }
    }
    return true;
}

pub fn renderMapTerrainOverlayAbi() callconv(.c) void {
    if (!abi.enter(0x0800E75C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    const x0 = rt.r[0];
    const y0 = rt.r[1];
    const tile_id = mem.readU16(mem.readU32(mem.readU32(0x0800E780)) +% 0x20) -% 0x24;
    if (tile_id <= 0x43) {
        const jump_table = mem.readU32(0x0800E784);
        const target = mem.readU32(jump_table +% (tile_id << 2)) & ~@as(u32, 1);
        switch (target) {
            0x0800EDFC => {},
            0x0800E898 => {
                const ops = [_]OverlayOp{
                    .{ .dx = -1, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E8A9 },
                    .{ .dx = 0, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E8B3 },
                    .{ .dx = 1, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E8BF },
                    .{ .dx = -1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E8C9 },
                    .{ .dx = 1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E8D3 },
                    .{ .dx = -1, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E8DF },
                    .{ .dx = 0, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E8E9 },
                    .{ .dx = 1, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                };
                if (!runOverlayOps(&ops, x0, y0)) return;
            },
            0x0800E8EE => {
                const t = readOverlayTile(0x0800E96C, 0x0800E970, 0x0800E974, x0 -% 1, y0 -% 1);
                if (t == 0x46) {
                    const ops = [_]OverlayOp{
                        .{ .dx = -2, .dy = -2, .val = 0x25, .is_grid = false, .ret_addr = 0x0800E927 },
                        .{ .dx = -1, .dy = -2, .val = 0x27, .is_grid = true, .ret_addr = 0x0800E933 },
                        .{ .dx = 0, .dy = -2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E93D },
                        .{ .dx = -2, .dy = -1, .val = 0x65, .is_grid = false, .ret_addr = 0x0800E947 },
                        .{ .dx = -1, .dy = -1, .val = 0x67, .is_grid = true, .ret_addr = 0x0800E951 },
                        .{ .dx = 0, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E95B },
                        .{ .dx = -2, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E965 },
                        .{ .dx = -1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                } else if (@as(u16, @truncate(t -% 0x44)) <= 1) {
                    const ops = [_]OverlayOp{
                        .{ .dx = -1, .dy = -2, .val = 0x25, .is_grid = false, .ret_addr = 0x0800E991 },
                        .{ .dx = 0, .dy = -2, .val = 0x27, .is_grid = true, .ret_addr = 0x0800E99B },
                        .{ .dx = -1, .dy = -1, .val = 0x65, .is_grid = false, .ret_addr = 0x0800E9A5 },
                        .{ .dx = 0, .dy = -1, .val = 0x67, .is_grid = true, .ret_addr = 0x0800E9AF },
                        .{ .dx = -1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                } else if (@as(u16, @truncate(t -% 0x24)) <= 1) {
                    const ops = [_]OverlayOp{
                        .{ .dx = -1, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E9CB },
                        .{ .dx = 0, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800E9D5 },
                        .{ .dx = -1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                }
            },
            0x0800E9DA => {
                const t = readOverlayTile(0x0800EA58, 0x0800EA5C, 0x0800EA60, x0 +% 1, y0 -% 1);
                if (t == 0x46) {
                    const ops = [_]OverlayOp{
                        .{ .dx = 0, .dy = -2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EA11 },
                        .{ .dx = 1, .dy = -2, .val = 0x25, .is_grid = false, .ret_addr = 0x0800EA1D },
                        .{ .dx = 2, .dy = -2, .val = 0x27, .is_grid = true, .ret_addr = 0x0800EA29 },
                        .{ .dx = 0, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EA33 },
                        .{ .dx = 1, .dy = -1, .val = 0x65, .is_grid = false, .ret_addr = 0x0800EA3D },
                        .{ .dx = 2, .dy = -1, .val = 0x67, .is_grid = true, .ret_addr = 0x0800EA47 },
                        .{ .dx = 1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EA51 },
                        .{ .dx = 2, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                } else if (t == 0x47) {
                    const ops = [_]OverlayOp{
                        .{ .dx = 0, .dy = -2, .val = 0x25, .is_grid = false, .ret_addr = 0x0800EA77 },
                        .{ .dx = 1, .dy = -2, .val = 0x27, .is_grid = true, .ret_addr = 0x0800EA83 },
                        .{ .dx = 0, .dy = -1, .val = 0x65, .is_grid = false, .ret_addr = 0x0800EA8D },
                        .{ .dx = 1, .dy = -1, .val = 0x67, .is_grid = true, .ret_addr = 0x0800EA97 },
                        .{ .dx = 1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                } else if (t == 0x27) {
                    const ops = [_]OverlayOp{
                        .{ .dx = 0, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EAAD },
                        .{ .dx = 1, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EAB9 },
                        .{ .dx = 1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                }
            },
            0x0800EABE => {
                const t = readOverlayTile(0x0800EB20, 0x0800EB24, 0x0800EB28, x0 -% 1, y0 +% 1);
                if (t == 0x46) {
                    const ops = [_]OverlayOp{
                        .{ .dx = -1, .dy = 0, .val = 0x27, .is_grid = true, .ret_addr = 0x0800EAEF },
                        .{ .dx = -1, .dy = 1, .val = 0x67, .is_grid = true, .ret_addr = 0x0800EAF9 },
                        .{ .dx = -2, .dy = 1, .val = 0x65, .is_grid = false, .ret_addr = 0x0800EB05 },
                        .{ .dx = 0, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EB0F },
                        .{ .dx = 0, .dy = 2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EB1B },
                        .{ .dx = -2, .dy = 2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED73 },
                        .{ .dx = -1, .dy = 2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                } else if (@as(u16, @truncate(t -% 0x64)) <= 1) {
                    const ops = [_]OverlayOp{
                        .{ .dx = -1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EB43 },
                        .{ .dx = -1, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EB4D },
                        .{ .dx = 0, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                }
            },
            0x0800EB50 => {
                const t = readOverlayTile(0x0800EB90, 0x0800EB94, 0x0800EB98, x0 +% 1, y0 +% 1);
                if (t == 0x67) {
                    const ops = [_]OverlayOp{
                        .{ .dx = 1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EB81 },
                        .{ .dx = 0, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EB8B },
                        .{ .dx = 1, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                } else if (t == 0x47) {
                    const ops = [_]OverlayOp{
                        .{ .dx = 1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EBAD },
                        .{ .dx = 0, .dy = 1, .val = 0x25, .is_grid = false, .ret_addr = 0x0800EBB7 },
                        .{ .dx = 1, .dy = 1, .val = 0x27, .is_grid = true, .ret_addr = 0x0800EBC1 },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                } else if (t == 0x46) {
                    const ops = [_]OverlayOp{
                        .{ .dx = 0, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EBD3 },
                        .{ .dx = 0, .dy = 2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EBE1 },
                        .{ .dx = 1, .dy = 0, .val = 0x25, .is_grid = false, .ret_addr = 0x0800EBED },
                        .{ .dx = 1, .dy = 1, .val = 0x65, .is_grid = false, .ret_addr = 0x0800EBF7 },
                        .{ .dx = 1, .dy = 2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EC01 },
                        .{ .dx = 2, .dy = 1, .val = 0x67, .is_grid = true, .ret_addr = 0x0800EC0D },
                        .{ .dx = 2, .dy = 2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                }
            },
            0x0800EC12 => {
                if (readOverlayTile(0x0800EC84, 0x0800EC88, 0x0800EC8C, x0 +% 1, y0) == 0x46) {
                    const ops = [_]OverlayOp{
                        .{ .dx = 1, .dy = -1, .val = 0x25, .is_grid = false, .ret_addr = 0x0800EC47 },
                        .{ .dx = 1, .dy = 0, .val = 0x65, .is_grid = false, .ret_addr = 0x0800EC51 },
                        .{ .dx = 2, .dy = 0, .val = 0x67, .is_grid = true, .ret_addr = 0x0800EC5D },
                        .{ .dx = 0, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EC67 },
                        .{ .dx = 0, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EC73 },
                        .{ .dx = 1, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EC7D },
                        .{ .dx = 2, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                }
            },
            0x0800EC90 => {
                if (readOverlayTile(0x0800ED00, 0x0800ED04, 0x0800ED08, x0 -% 1, y0) == 0x46) {
                    const ops = [_]OverlayOp{
                        .{ .dx = -1, .dy = -1, .val = 0x27, .is_grid = true, .ret_addr = 0x0800ECC5 },
                        .{ .dx = -1, .dy = 0, .val = 0x67, .is_grid = true, .ret_addr = 0x0800ECCF },
                        .{ .dx = -2, .dy = 0, .val = 0x65, .is_grid = false, .ret_addr = 0x0800ECDB },
                        .{ .dx = 0, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ECE5 },
                        .{ .dx = 0, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ECF1 },
                        .{ .dx = -1, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ECFB },
                        .{ .dx = -2, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                }
            },
            0x0800ED0C => {
                if (readOverlayTile(0x0800ED80, 0x0800ED84, 0x0800ED88, x0, y0 -% 1) == 0x46) {
                    const ops = [_]OverlayOp{
                        .{ .dx = 0, .dy = -2, .val = 0x27, .is_grid = true, .ret_addr = 0x0800ED3D },
                        .{ .dx = 0, .dy = -1, .val = 0x67, .is_grid = true, .ret_addr = 0x0800ED47 },
                        .{ .dx = -1, .dy = -1, .val = 0x65, .is_grid = false, .ret_addr = 0x0800ED53 },
                        .{ .dx = -1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED5D },
                        .{ .dx = 1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED69 },
                        .{ .dx = 1, .dy = -1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED73 },
                        .{ .dx = 1, .dy = -2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                }
            },
            0x0800ED8C => {
                if (readOverlayTile(0x0800EE10, 0x0800EE14, 0x0800EE18, x0, y0 +% 1) == 0x46) {
                    const ops = [_]OverlayOp{
                        .{ .dx = -1, .dy = 1, .val = 0x25, .is_grid = false, .ret_addr = 0x0800EDBB },
                        .{ .dx = 0, .dy = 1, .val = 0x27, .is_grid = true, .ret_addr = 0x0800EDC5 },
                        .{ .dx = 0, .dy = 2, .val = 0x67, .is_grid = true, .ret_addr = 0x0800EDD3 },
                        .{ .dx = -1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EDDD },
                        .{ .dx = 1, .dy = 0, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EDE9 },
                        .{ .dx = 1, .dy = 1, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EDF3 },
                        .{ .dx = 1, .dy = 2, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EDFD },
                    };
                    if (!runOverlayOps(&ops, x0, y0)) return;
                }
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }
    finishMapOverlayTail(x0, y0);
}

fn finishMapOverlayTail(r7_x: u32, r8_y: u32) void {
    rt.r[0] = r7_x;
    rt.r[1] = r8_y;
    _ = abi.call(map.minimap.mapMinimapTerrainTileSetBAbi, 0x0800EE05);
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn renderMapFogOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800E8EC)) return;
    rt.r[2] = 0x87;
    _ = map.tile_grid.refreshTileCellCall(0x0800ED7D);
    finishMapOverlayTail(rt.r[7], rt.r[8]);
}

pub fn renderMapCursorOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800EB10)) return;
    rt.r[0] = rt.r[7];
    rt.r[1] = rt.r[5];
    rt.r[2] = 0x87;
    _ = map.tile_grid.refreshTileCellCall(0x0800EB1B);

    rt.r[0] = rt.r[6];
    rt.r[1] = rt.r[5];
    rt.r[2] = 0x87;
    _ = map.tile_grid.refreshTileCellCall(0x0800ED73);

    rt.r[0] = rt.r[4];
    rt.r[1] = rt.r[5];
    rt.r[2] = 0x87;
    _ = map.tile_grid.refreshTileCellCall(0x0800ED7D);
    finishMapOverlayTail(rt.r[7], rt.r[8]);
}

pub fn setMapTerrainTileAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x0800EBFA)) return;
    rt.r[2] = 0x87;
    _ = map.tile_grid.refreshTileCellCall(0x0800EC01);

    const x_next = rt.r[7] +% 2;
    rt.r[0] = x_next;
    rt.r[1] = rt.r[6];
    rt.r[2] = 0x67;
    _ = abi.call(map.terrain.setMapTerrainTile, 0x0800EC0D);

    rt.r[0] = x_next;
    rt.r[1] = rt.r[4];
    rt.r[2] = 0x87;
    _ = map.tile_grid.refreshTileCellCall(0x0800ED7D);
    finishMapOverlayTail(rt.r[7], rt.r[8]);
}

pub fn refreshMapOverlayTailAbi() callconv(.c) void {
    if (!abi.enter(0x0800EDF4)) return;
    rt.r[1] = rt.r[5];
    rt.r[2] = 0x87;
    _ = map.tile_grid.refreshTileCellCall(0x0800EDFD);
    finishMapOverlayTail(rt.r[7], rt.r[8]);
}

pub fn fillMapOverlayRowAbi() callconv(.c) void {
    if (!abi.enter(0x0800EE1C)) return;
    const hdr = mem.readU32(mem.readU32(0x0800EE48));
    const t = mapTileTypeAt(hdr, mem.readU32(0x0800EE4C), mem.readU32(0x0800EE50), rt.r[0], rt.r[1]);
    rt.r[0] = if (t == 5 or t == 0xC) 1 else 0;
    abi.retLr();
}

fn finishFadeSlowTail(ptr: u32, val: u16) void {
    mem.writeU16(ptr, val);
    _ = abi.call(initDisplayWindowShadow, 0x0800F201);
    const mask_ptr = mem.readU32(0x0800F23C);
    mem.writeU8(mask_ptr, 0xC0 | mem.readU8(mask_ptr));
    mem.writeU16(mem.readU32(0x0800F240), 0);

    const pool_base = mem.readU32(0x0800F244);
    const slot_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F248)));
    const slot_addr = pool_base +% (@as(u32, @bitCast(@as(i32, slot_idx) *% 3)) << 5);
    mem.writeU16(slot_addr +% 0x1E, 0x100);
    mem.writeU16(slot_addr +% 0x20, 0);

    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn fadeDisplayFromBlackSlowAbi() callconv(.c) void {
    if (!abi.enter(0x0800F1F6)) return;
    finishFadeSlowTail(rt.r[1], 1);
}

pub fn fadeDisplayFromWhiteSlowAbi() callconv(.c) void {
    if (!abi.enter(0x0800F1FA)) return;
    finishFadeSlowTail(rt.r[1], @truncate(rt.r[0]));
}

pub fn stepDisplayFadeProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F300)) return;
    const slot_idx: i16 = @bitCast(mem.readU16(rt.r[2]));
    const slot_addr = rt.r[3] +% (@as(u32, @bitCast(@as(i32, slot_idx) *% 3)) << 5);
    mem.writeU16(slot_addr +% 0x1E, 0x100);
    mem.writeU16(slot_addr +% 0x20, 0xF8 << 5);
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn spawnMosaicEffectProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F444)) return;
    const saved_lr = rt.r[14];
    const arg = rt.r[0];
    const flag_ptr = mem.readU32(0x0800F458);
    if (mem.readU16(flag_ptr) == 1) {
        rt.r[0] = arg;
        _ = abi.call(proc.procWakeByScriptDefAbi, 0x0800F457);
    } else {
        mem.writeU16(flag_ptr, 1);
        const zero_ptr = mem.readU32(0x0800F488);
        mem.writeU16(zero_ptr, 0);
        mem.writeU16(mem.readU32(0x0800F484), mem.readU16(zero_ptr));
        mem.writeU16(arg +% 0x1E, 1);
        _ = abi.call(setDisplayMosaicShadowAbi, 0x0800F475);
        _ = abi.call(clearDisplayMosaicShadowAbi, 0x0800F479);
        rt.r[0] = mem.readU32(0x0800F48C);
        _ = abi.call(registerIrqHandlersAndResetAbi, 0x0800F47F);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn setDisplayMosaicShadowAbi() callconv(.c) void {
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
    rt.recompReturn(rt.r[14]);
    return;
}

fn resetMosaicAndBlendTail(cnt_ptr: u32, proc_ptr: u32) void {
    const new_val: i16 = @as(i16, @bitCast(mem.readU16(cnt_ptr))) -% @as(i16, @bitCast(mem.readU16(proc_ptr +% 0x1E)));
    mem.writeU16(cnt_ptr, @bitCast(new_val));
    if (@as(i16, @bitCast(mem.readU16(cnt_ptr))) > 0) {
        rt.r[0] = mem.readU32(0x0800F624);
        _ = abi.call(resetWindowAndBlendShadowAbi, 0x0800F61F);
        abi.popRegsSeq(&.{0});
        rt.r[15] = rt.r[0];
        rt.recompReturn(rt.r[0]);
        return;
    }
    mem.writeU16(cnt_ptr, 0);
    finishPoppedBlendTail(mem.readU32(0x0800F614), proc_ptr);
}

pub fn resetMosaicAndBlendAbi() callconv(.c) void {
    if (!abi.enter(0x0800F5E4)) return;
    abi.pushLr();
    resetMosaicAndBlendTail(mem.readU32(0x0800F610), rt.r[0]);
}

pub fn resetMosaicAndBlendAltAbi() callconv(.c) void {
    if (!abi.enter(0x0800F5EA)) return;
    resetMosaicAndBlendTail(rt.r[1], rt.r[2]);
}

fn fadeBgInitTail(
    flag_ptr_addr: u32,
    proc_slot_ptr_addr: u32,
    mask_ptr_addr: u32,
    val_ptr_addr: u32,
    expected_flag: u16,
    new_flag: u16,
    new_val: u16,
    release_ret: u32,
    init_ret: u32,
) void {
    const saved_lr = rt.r[14];
    const flag_ptr = mem.readU32(flag_ptr_addr);
    if (mem.readU16(flag_ptr) == expected_flag) {
        const slot: i16 = @bitCast(mem.readU16(mem.readU32(proc_slot_ptr_addr)));
        rt.r[0] = @bitCast(@as(i32, slot));
        _ = abi.call(proc.procSlotReleaseAbi, release_ret);
    } else {
        mem.writeU16(flag_ptr, new_flag);
        _ = abi.call(initDisplayWindowShadow, init_ret);
        const mask_ptr = mem.readU32(mask_ptr_addr);
        mem.writeU8(mask_ptr, (mem.readU8(mask_ptr) & 0x3F) | 0x80);
        mem.writeU16(mem.readU32(val_ptr_addr), new_val);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn fadeBgToBlackProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F7B0)) return;
    fadeBgInitTail(0x0800F7C8, 0x0800F7CC, 0x0800F7F0, 0x0800F7F4, 1, 1, 0, 0x0800F7C5, 0x0800F7D9);
}

fn fadeBgStepToLimitTail() void {
    const val_ptr = mem.readU32(0x0800F810);
    const cur = mem.readU16(val_ptr);
    if (cur == 0x1F) {
        const slot: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F814)));
        rt.r[0] = @bitCast(@as(i32, slot));
        _ = abi.call(proc.procSlotReleaseAbi, 0x0800F80D);
    } else {
        mem.writeU16(val_ptr, cur +% 1);
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn fadeBgFromBlackProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F7F8)) return;
    abi.pushLr();
    fadeBgStepToLimitTail();
}

pub fn fadeBgToWhiteProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F7FA)) return;
    fadeBgStepToLimitTail();
}

pub fn fadeBgFromWhiteProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F824)) return;
    fadeBgInitTail(0x0800F83C, 0x0800F840, 0x0800F864, 0x0800F868, 0, 0, 0x1F, 0x0800F839, 0x0800F84D);
}

pub fn fadeBgCustomProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F86C)) return;
    const saved_lr = rt.r[14];
    const cnt_ptr = mem.readU32(0x0800F88C);
    const next_cnt = mem.readU16(cnt_ptr) -% 1;
    mem.writeU16(cnt_ptr, next_cnt);
    if (next_cnt == 0) {
        const slot: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F890)));
        rt.r[0] = @bitCast(@as(i32, slot));
        _ = abi.call(proc.procSlotReleaseAbi, 0x0800F887);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn popPcR0() void {
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn applyPaletteBrightnessLoop() bool {
    while (true) {
        const idx = mem.readU8(rt.r[4]);
        if (idx == 0) break;
        rt.r[4] +%= 1;
        rt.r[0] = rt.r[5];
        rt.r[1] = rt.r[6];
        rt.r[2] = idx;
        if (!abi.call(blendPaletteBufferAbi, 0x0800FAF7)) return false;
        rt.r[5] = @as(u16, @truncate(rt.r[5] +% 8));
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
    return true;
}

pub fn applyPaletteBrightnessRowAbi() callconv(.c) void {
    if (!abi.enter(0x0800FAF4)) return;
    rt.r[5] = @as(u16, @truncate(rt.r[5] +% 8));
    _ = applyPaletteBrightnessLoop();
}

pub fn applyPaletteBrightnessBgAbi() callconv(.c) void {
    if (!abi.enter(0x0800FAF6)) return;
    rt.r[5] = @as(u16, @truncate(rt.r[5] +% 8));
    _ = applyPaletteBrightnessLoop();
}

pub fn applyPaletteBrightnessObjAbi() callconv(.c) void {
    if (!abi.enter(0x0800FAFA)) return;
    rt.r[5] = @as(u16, @truncate(rt.r[0]));
    _ = applyPaletteBrightnessLoop();
}

fn finishDispCntLayerPush(val: u32, count_addr: u32, initial_count: u32) void {
    if (initial_count != 0x10) {
        const base = mem.readU32(0x0800FC14);
        const idx: i16 = @bitCast(mem.readU16(count_addr));
        mem.writeU16(count_addr, @truncate(@as(u32, @bitCast(@as(i32, idx))) +% 1));
        const byte_off: u32 = @bitCast(@as(i32, idx) * 4);
        mem.writeU32(base +% byte_off, val);
    }
    abi.popRegsSeq(&.{4});
    popPcR0();
}

pub fn resetWindowAndBlendShadowAbi() callconv(.c) void {
    if (!abi.enter(0x0800FBEC)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    rt.r[3] = mem.readU32(0x0800FC10);
    const initial_count: u32 = mem.readU16(rt.r[3]);
    finishDispCntLayerPush(rt.r[4], rt.r[3], initial_count);
}

pub fn setDispCntLayersAbi() callconv(.c) void {
    if (!abi.enter(0x0800FBF4)) return;
    finishDispCntLayerPush(rt.r[4], rt.r[3], rt.r[0]);
}

pub fn setVBlankHookAbi() callconv(.c) void {
    if (!abi.enter(0x0800FC74)) return;
    const cb = rt.r[0];
    var slot = mem.readU32(0x0800FC80);
    const end = mem.readU32(0x0800FC98);
    while (slot < end) : (slot +%= 4) {
        if (mem.readU32(slot) == 0) {
            mem.writeU32(slot, cb);
            break;
        }
    }
    abi.retLr();
}

pub fn setHBlankHookAbi() callconv(.c) void {
    if (!abi.enter(0x0800FC9C)) return;
    abi.pushRegs(&.{ 4, 14 });
    const target = rt.r[0];
    const base = mem.readU32(0x0800FCB0);
    var i: u32 = 0;
    while (i <= 0xF) : (i += 1) {
        const slot = base +% (i << 2);
        if (mem.readU32(slot) == target) {
            mem.writeU32(slot, 0);
            break;
        }
    }
    abi.popRegsSeq(&.{4});
    popPcR0();
}

pub fn dispatchHBlankCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x0800FCD4)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const base = mem.readU32(0x0800FCFC);
    var i: u32 = 0;
    while (i <= 0xF) : (i += 1) {
        const cb = mem.readU32(base +% (i << 2));
        if (cb != 0) {
            rt.r[0] = cb;
            if (!abi.call(math.callViaR0, 0x0800FCEB)) return;
        }
    }
    abi.popRegsSeq(&.{ 4, 5 });
    popPcR0();
}

pub fn setBgControlShadowAbi() callconv(.c) void {
    if (!abi.enter(0x0800FD10)) return;
    const count_addr = mem.readU32(0x0800FD20);
    var sum: u16 = 0;
    const count = mem.readU16(count_addr);
    if (count != 0) {
        var idx: i16 = @bitCast(count -% 1);
        if (idx >= 0) {
            const table = mem.readU32(0x0800FD50);
            while (idx >= 0) : (idx -= 1) {
                const entry_off: u32 = @bitCast(@as(i32, idx) * 12);
                sum +%= mem.readU16(table +% entry_off +% 8);
            }
        }
    }
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(sum))));
    abi.retLr();
}

pub fn dispatchDmaCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x0800FE24)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const arg0 = rt.r[0];
    const arg1 = rt.r[1];
    const limit = mem.readU32(0x0800FE5C);
    const cond_idx: u32 = if ((arg1 +% 0xFA00_0000) > limit) 1 else 0;
    const table = mem.readU32(0x0800FE60);
    const flags = mem.readU8(arg0);
    const idx = cond_idx +% ((flags & 0xF0) >> 3);
    rt.r[2] = mem.readU32(table +% (idx << 2));
    rt.r[0] = arg0;
    rt.r[1] = arg1;
    if (!abi.call(math.callViaR2, 0x0800FE55)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    popPcR0();
}

fn finishOamShadowSlot(cursor_addr: u32, base: u32, idx: i16, flag: u8, pop_r6: bool) void {
    const byte_off: u32 = @bitCast(@as(i32, idx) * 12);
    mem.writeU8(base +% byte_off +% 0xA, flag);
    const cur = mem.readU16(cursor_addr);
    mem.writeU16(cursor_addr, cur +% 1);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(cur))));
    if (pop_r6) {
        abi.popRegsSeq(&.{ 4, 5, 6 });
    } else {
        abi.popRegsSeq(&.{ 4, 5 });
    }
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn clearOamShadowBufferAbi() callconv(.c) void {
    if (!abi.enter(0x0800FEF8)) return;
    const slot = ((rt.r[0] +% rt.r[1]) << 2) +% rt.r[2];
    mem.writeU16(slot +% 0x8, @truncate(rt.r[5]));
    const idx: i16 = @bitCast(mem.readU16(rt.r[3]));
    finishOamShadowSlot(rt.r[3], rt.r[2], idx, 4, false);
}

pub fn resetOamShadowCursorAbi() callconv(.c) void {
    if (!abi.enter(0x0800FEFE)) return;
    mem.writeU16(rt.r[0] +% 0x8, @truncate(rt.r[5]));
    const idx: i16 = @bitCast(mem.readU16(rt.r[3]));
    finishOamShadowSlot(rt.r[3], rt.r[2], idx, 4, false);
}

pub fn hideOamSpriteRangeAbi() callconv(.c) void {
    if (!abi.enter(0x0800FF02)) return;
    const idx: i16 = @bitCast(mem.readU16(rt.r[3]));
    finishOamShadowSlot(rt.r[3], rt.r[2], idx, 4, false);
}

pub fn hideRemainingOamSpritesAbi() callconv(.c) void {
    if (!abi.enter(0x0800FF06)) return;
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[1] >> 16)));
    finishOamShadowSlot(rt.r[3], rt.r[2], idx, 4, false);
}

pub fn dmaCopyShadowSliceAbi() callconv(.c) void {
    if (!abi.enter(0x0800FFFE)) return;
    const slot = (rt.r[1] *% 12) +% rt.r[2];
    mem.writeU16(slot +% 0x8, @truncate(rt.r[6]));
    const idx: i16 = @bitCast(mem.readU16(rt.r[4]));
    finishOamShadowSlot(rt.r[4], rt.r[2], idx, 0, true);
}

pub fn drawMapTileOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800E208)) return;
    const row_off = mem.readU16(rt.r[3] +% (rt.r[2] << 1));
    const offsets = [_]u32{ row_off -% 2, row_off -% 1, row_off, rt.r[7] };
    for (offsets) |base| {
        const tile = mem.readU16(rt.r[1] +% ((base +% rt.r[5]) << 1));
        if (@as(u16, @truncate(tile -% 0x86)) > 1) {
            drawMapTilePairReturnAbi();
            return;
        }
    }
    rt.r[0] = rt.r[5] -% 2;
    rt.r[1] = rt.r[2];
    if (!map.terrain.updateTileOverlayCall(0x0800E26B)) return;
    drawMapTilePairReturnAbi();
}

const TileWriteStep = struct {
    dx: u32,
    dy: u32,
    val: u32,
    is_grid: bool,
    ret_addr: u32,
};

fn runTileWriteSteps(comptime steps: []const TileWriteStep, base_x: u32, base_y: u32) bool {
    inline for (steps) |s| {
        rt.r[0] = base_x +% s.dx;
        rt.r[1] = base_y +% s.dy;
        rt.r[2] = s.val;
        if (s.is_grid) {
            if (!map.terrain.writeTileGridCall(s.ret_addr)) return false;
        } else {
            if (!map.tile_grid.refreshTileCellCall(s.ret_addr)) return false;
        }
    }
    return true;
}

pub fn writeMapBgTileEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0800E5B8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[4] = rt.r[0];
    rt.r[6] = rt.r[1];
    const map_base = mem.readU32(mem.readU32(0x0800E614));
    const row_off = mem.readU16(map_base +% mem.readU32(0x0800E618) +% (rt.r[6] << 1));
    const tile = mem.readU16(map_base +% mem.readU32(0x0800E61C) +% ((row_off +% rt.r[4]) << 1));
    if (@as(u16, @truncate(tile -% 0x86)) <= 1) {
        const steps = [_]TileWriteStep{
            .{ .dx = 0, .dy = 0, .val = 0x25, .is_grid = false, .ret_addr = 0x0800E5ED },
            .{ .dx = 0, .dy = 1, .val = 0x65, .is_grid = false, .ret_addr = 0x0800E5F9 },
            .{ .dx = 1, .dy = 0, .val = 0x27, .is_grid = true, .ret_addr = 0x0800E605 },
            .{ .dx = 1, .dy = 1, .val = 0x67, .is_grid = true, .ret_addr = 0x0800E60F },
        };
        if (!runTileWriteSteps(&steps, rt.r[4], rt.r[6])) return;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn writeMapBgTilePairAbi() callconv(.c) void {
    if (!abi.enter(0x0800E620)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[4] = rt.r[0];
    rt.r[7] = rt.r[1];
    const map_base = mem.readU32(mem.readU32(0x0800E68C));
    const row_off = mem.readU16(map_base +% mem.readU32(0x0800E690) +% (rt.r[7] << 1));
    const attr = mem.readU8(map_base +% mem.readU32(0x0800E694) +% (row_off +% rt.r[4]));
    if (attr == 4) {
        const steps = [_]TileWriteStep{
            .{ .dx = 0, .dy = 0, .val = 0x25, .is_grid = false, .ret_addr = 0x0800E64D },
            .{ .dx = 0, .dy = 1, .val = 0x45, .is_grid = false, .ret_addr = 0x0800E659 },
            .{ .dx = 0, .dy = 2, .val = 0x65, .is_grid = false, .ret_addr = 0x0800E665 },
            .{ .dx = 1, .dy = 0, .val = 0x27, .is_grid = true, .ret_addr = 0x0800E671 },
            .{ .dx = 1, .dy = 1, .val = 0x47, .is_grid = true, .ret_addr = 0x0800E67B },
            .{ .dx = 1, .dy = 2, .val = 0x67, .is_grid = true, .ret_addr = 0x0800E685 },
        };
        if (!runTileWriteSteps(&steps, rt.r[4], rt.r[7])) return;
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

pub fn drawMapTileGridCellAbi() callconv(.c) void {
    if (!abi.enter(0x0800E69C)) return;
    abi.pushRegs(&.{7});
    rt.r[4] = rt.r[0];
    rt.r[7] = rt.r[1];
    const map_base = mem.readU32(mem.readU32(0x0800E72C));
    const row_off = mem.readU16(map_base +% mem.readU32(0x0800E730) +% (rt.r[7] << 1));
    const attr = mem.readU8(map_base +% mem.readU32(0x0800E734) +% (row_off +% rt.r[4]));
    if (attr == 4) {
        const steps = [_]TileWriteStep{
            .{ .dx = 0, .dy = 0, .val = 0x25, .is_grid = false, .ret_addr = 0x0800E6C9 },
            .{ .dx = 0, .dy = 1, .val = 0x45, .is_grid = false, .ret_addr = 0x0800E6D5 },
            .{ .dx = 0, .dy = 2, .val = 0x65, .is_grid = false, .ret_addr = 0x0800E6E3 },
            .{ .dx = 1, .dy = 0, .val = 0x26, .is_grid = true, .ret_addr = 0x0800E6EF },
            .{ .dx = 2, .dy = 0, .val = 0x27, .is_grid = true, .ret_addr = 0x0800E6FB },
            .{ .dx = 1, .dy = 1, .val = 0x46, .is_grid = true, .ret_addr = 0x0800E705 },
            .{ .dx = 2, .dy = 1, .val = 0x47, .is_grid = true, .ret_addr = 0x0800E70F },
            .{ .dx = 1, .dy = 2, .val = 0x66, .is_grid = true, .ret_addr = 0x0800E719 },
            .{ .dx = 2, .dy = 2, .val = 0x67, .is_grid = true, .ret_addr = 0x0800E723 },
        };
        if (!runTileWriteSteps(&steps, rt.r[4], rt.r[7])) return;
    }
    abi.popRegsSeq(&.{3});
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

pub fn renderMapUnitOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800EA02)) return;
    const x0 = rt.r[7];
    const y0 = rt.r[8];
    const y_top = y0 -% 2;
    const y_mid = rt.r[9];
    const steps = [_]struct {
        dx: u32,
        y_sel: enum { top, mid, cur },
        val: u32,
        is_grid: bool,
        ret_addr: u32,
    }{
        .{ .dx = 0, .y_sel = .top, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EA11 },
        .{ .dx = 1, .y_sel = .top, .val = 0x25, .is_grid = false, .ret_addr = 0x0800EA1D },
        .{ .dx = 2, .y_sel = .top, .val = 0x27, .is_grid = true, .ret_addr = 0x0800EA29 },
        .{ .dx = 0, .y_sel = .mid, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EA33 },
        .{ .dx = 1, .y_sel = .mid, .val = 0x65, .is_grid = false, .ret_addr = 0x0800EA3D },
        .{ .dx = 2, .y_sel = .mid, .val = 0x67, .is_grid = true, .ret_addr = 0x0800EA47 },
        .{ .dx = 1, .y_sel = .cur, .val = 0x87, .is_grid = false, .ret_addr = 0x0800EA51 },
        .{ .dx = 2, .y_sel = .cur, .val = 0x87, .is_grid = false, .ret_addr = 0x0800ED7D },
    };
    inline for (steps) |s| {
        rt.r[0] = x0 +% s.dx;
        rt.r[1] = switch (s.y_sel) {
            .top => y_top,
            .mid => y_mid,
            .cur => y0,
        };
        rt.r[2] = s.val;
        if (s.is_grid) {
            if (!map.terrain.writeTileGridCall(s.ret_addr)) return;
        } else {
            if (!map.tile_grid.refreshTileCellCall(s.ret_addr)) return;
        }
    }
    rt.r[0] = x0;
    rt.r[1] = y0;
    if (!abi.call(map.minimap.mapMinimapTerrainTileSetBAbi, 0x0800EE05)) return;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

fn checkBgTileAttrMatch(ptr_slot: u32, row_off_slot: u32, attr_off_slot: u32, tile_off_slot: u32, comptime is_span: bool) u32 {
    const map_base = mem.readU32(mem.readU32(ptr_slot));
    const row_off = mem.readU16(map_base +% mem.readU32(row_off_slot) +% (rt.r[1] << 1));
    const idx = row_off +% rt.r[0];
    const attr = mem.readU8(map_base +% mem.readU32(attr_off_slot) +% idx);
    const tile = mem.readU16(map_base +% mem.readU32(tile_off_slot) +% (idx << 1));
    if (attr == 5) return 1;
    if (attr == 0xC) {
        if (is_span) {
            if ((tile -% 0x13) <= 1) return 1;
        } else {
            if (tile == 0x16 or tile == 0x36) return 1;
        }
    }
    return 0;
}

pub fn writeBgTileAttrSpanAbi() callconv(.c) void {
    if (!abi.enter(0x0800EE54)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[0] = checkBgTileAttrMatch(0x0800EE94, 0x0800EE98, 0x0800EE9C, 0x0800EEA0, true);
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn writeBgTileAttrCellAbi() callconv(.c) void {
    if (!abi.enter(0x0800EEA4)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[0] = checkBgTileAttrMatch(0x0800EEE4, 0x0800EEE8, 0x0800EEEC, 0x0800EEF0, false);
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

fn drawBgTileBoxTail(comptime stage: enum { full, after_top, after_left }) void {
    if (stage == .full) {
        rt.r[6] = 0;
        if (@as(i32, @bitCast(rt.r[4])) > 0) {
            rt.r[1] = rt.r[4] -% 1;
            if (!abi.call(writeBgTileAttrCellAbi, 0x0800EF07)) return;
            rt.r[6] = rt.r[0] << 7;
        }
    }
    if (stage == .full or stage == .after_top) {
        if (stage == .after_top) {
            rt.r[6] = rt.r[0] << 7;
        }
        if (@as(i32, @bitCast(rt.r[5])) > 0) {
            rt.r[0] = rt.r[5] -% 1;
            rt.r[1] = rt.r[4];
            if (!abi.call(writeBgTileAttrSpanAbi, 0x0800EF15)) return;
            rt.r[6] |= rt.r[0] << 5;
        }
    } else {
        rt.r[6] |= rt.r[0] << 5;
    }

    const bounds = mem.readU32(mem.readU32(0x0800EF50));
    const max_x: i32 = @as(i32, mem.readU16(bounds)) - 1;
    if (@as(i32, @bitCast(rt.r[5])) < max_x) {
        rt.r[0] = rt.r[5] +% 1;
        rt.r[1] = rt.r[4];
        if (!abi.call(writeBgTileAttrSpanAbi, 0x0800EF2D)) return;
        rt.r[6] |= rt.r[0] << 3;
    }
    const max_y: i32 = @as(i32, mem.readU16(bounds +% 2)) - 1;
    if (@as(i32, @bitCast(rt.r[4])) < max_y) {
        rt.r[1] = rt.r[4] +% 1;
        rt.r[0] = rt.r[5];
        if (!abi.call(writeBgTileAttrCellAbi, 0x0800EF43)) return;
        rt.r[6] |= rt.r[0] << 1;
    }
    rt.r[0] = rt.r[6];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn drawBgTileBoxAbi() callconv(.c) void {
    if (!abi.enter(0x0800EEF4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[5] = rt.r[0];
    rt.r[4] = rt.r[1];
    drawBgTileBoxTail(.full);
}

pub fn drawBgTileBoxInnerAbi() callconv(.c) void {
    if (!abi.enter(0x0800EF02)) return;
    if (!abi.call(writeBgTileAttrCellAbi, 0x0800EF07)) return;
    drawBgTileBoxTail(.after_top);
}

pub fn drawBgTileFrameAbi() callconv(.c) void {
    if (!abi.enter(0x0800EF10)) return;
    if (!abi.call(writeBgTileAttrSpanAbi, 0x0800EF15)) return;
    drawBgTileBoxTail(.after_left);
}

pub fn syncMapCameraScrollStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800F016)) return;
    var ok = (rt.r[0] == 0);
    if (ok) {
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        rt.r[2] = 0xC;
        if (!abi.call(map.tile_grid.menuTileGridDispatchCoreAbi, 0x0800F027)) return;
        ok = (rt.r[0] == 0);
    }
    if (!ok) {
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(map.viewport.mapRenderFogOverlayBandBAbi, 0x0800F033)) return;
    } else {
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        rt.r[2] = 5;
        if (!map.terrain.readTileGridCall(0x0800F03F)) return;
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(drawBgTileWindowAbi, 0x0800F047)) return;
        rt.r[2] = rt.r[0];
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!map.terrain.writeTileGridCall(0x0800F051)) return;
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(map.tile_grid.menuTileTableLookupDispatchAbi, 0x0800F059)) return;
        rt.r[2] = rt.r[0];
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!map.terrain.writeTileGridCall(0x0800F063)) return;
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(map.viewport.mapGridFullLayerRefreshAbi, 0x0800F06B)) return;
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(map.viewport.mapTileLayerPassAAbi, 0x0800F073)) return;
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(map.tile_grid.menuTileGridCommitWriteAbi, 0x0800F07B)) return;
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(map.minimap.mapMinimapFogTileStepAbi, 0x0800F083)) return;
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(renderMapTerrainOverlayAbi, 0x0800F08B)) return;
    }
    abi.popRegsSeq(&.{ 4, 5 });
    popPcR0();
}

pub fn clampMapCameraBoundsAbi() callconv(.c) void {
    if (!abi.enter(0x0800F0CC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    var dst = rt.r[3] +% (((rt.r[0] & 0xFFFF) << 1) +% 0x40);
    var val: u32 = rt.r[2] & 0xFFFF;
    const digit_base_addr = mem.readU32(0x0800F104);
    while (true) {
        const rem = val % 10;
        const digit_base = mem.readU16(digit_base_addr);
        mem.writeU16(dst, @truncate(digit_base +% rem));
        dst -%= 2;
        val = (val / 10) & 0xFFFF;
        if (val == 0) break;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn updateBgScrollFromCursorAbi() callconv(.c) void {
    if (!abi.enter(0x0800F108)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    var dst = rt.r[3] +% (((rt.r[0] & 0xFFFF) +% ((rt.r[1] & 0xFFFF) << 5)) << 1);
    var src = rt.r[2];
    const tbl = mem.readU32(0x0800F13C);
    while (true) {
        const ch = mem.readU8(src);
        if (ch == 0) break;
        if (ch == 0x20) {
            mem.writeU16(dst, 0);
        } else if (ch > 0x40) {
            const tile = ch +% mem.readU16(tbl +% 2) +% mem.readU32(0x0800F140);
            mem.writeU16(dst, @truncate(tile));
        } else {
            const tile = ch +% mem.readU16(tbl) +% mem.readU32(0x0800F160);
            mem.writeU16(dst, @truncate(tile));
        }
        src +%= 1;
        dst +%= 2;
    }
    abi.popRegsSeq(&.{ 4, 5 });
    popPcR0();
}

fn finishFadeDisplayToBlack(flag_addr: u32) void {
    mem.writeU16(flag_addr, 1);
    if (!abi.call(initDisplayWindowShadow, 0x0800F201)) return;
    const disp_flags_addr = mem.readU32(0x0800F23C);
    mem.writeU8(disp_flags_addr, mem.readU8(disp_flags_addr) | 0xC0);
    mem.writeU16(mem.readU32(0x0800F240), 0);
    const proc_base = mem.readU32(0x0800F244);
    const proc_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F248)));
    const slot = proc_base +% @as(u32, @bitCast(@as(i32, proc_idx) * 96));
    mem.writeU16(slot +% 0x1E, 0x100);
    mem.writeU16(slot +% 0x20, 0);
    abi.popRegsSeq(&.{4});
    popPcR0();
}

pub fn fadeDisplayToBlackAbi() callconv(.c) void {
    if (!abi.enter(0x0800F1D8)) return;
    abi.pushRegs(&.{ 4, 14 });
    const flag_addr = mem.readU32(0x0800F1F0);
    if (mem.readU16(flag_addr) == 1) {
        const proc_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F1F4)));
        rt.r[0] = @bitCast(@as(i32, proc_idx));
        if (!abi.call(proc.procSlotReleaseAbi, 0x0800F1ED)) return;
        abi.popRegsSeq(&.{4});
        popPcR0();
        return;
    }
    finishFadeDisplayToBlack(flag_addr);
}

pub fn fadeDisplayToBlackFastAbi() callconv(.c) void {
    if (!abi.enter(0x0800F1F4)) return;
    finishFadeDisplayToBlack(rt.r[1]);
}

pub fn fadeDisplayToWhiteAbi() callconv(.c) void {
    if (!abi.enter(0x0800F24C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const level_addr = mem.readU32(0x0800F264);
    if (mem.readU16(level_addr) == 0x1F) {
        const proc_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F268)));
        rt.r[0] = @bitCast(@as(i32, proc_idx));
        if (!abi.call(proc.procSlotReleaseAbi, 0x0800F261)) return;
    } else {
        const proc_base = mem.readU32(0x0800F2B8);
        const proc_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F2BC)));
        const slot = proc_base +% @as(u32, @bitCast(@as(i32, proc_idx) * 96));
        const cur: u16 = mem.readU16(slot +% 0x20) +% mem.readU16(slot +% 0x1E);
        mem.writeU16(slot +% 0x20, cur);
        const cur_s: i16 = @bitCast(cur);
        const limit: i32 = @bitCast(mem.readU32(0x0800F2C0));
        if (@as(i32, cur_s) > limit) {
            mem.writeU16(slot +% 0x20, @truncate(@as(u32, @bitCast(limit +% 1))));
        }
        const final_s: i16 = @bitCast(mem.readU16(slot +% 0x20));
        mem.writeU16(level_addr, @truncate(@as(u32, @bitCast(@as(i32, final_s) >> 8))));
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn fadeDisplayFromWhiteAbi() callconv(.c) void {
    if (!abi.enter(0x0800F2C4)) return;
    abi.pushLr();
    const level_addr = mem.readU32(0x0800F2DC);
    if (mem.readU16(level_addr) == 0) {
        const proc_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F2E0)));
        rt.r[0] = @bitCast(@as(i32, proc_idx));
        if (!abi.call(proc.procSlotReleaseAbi, 0x0800F2D9)) return;
    } else {
        mem.writeU16(level_addr, 0);
        if (!abi.call(initDisplayWindowShadow, 0x0800F2ED)) return;
        const disp_flags_addr = mem.readU32(0x0800F328);
        mem.writeU8(disp_flags_addr, mem.readU8(disp_flags_addr) | 0xC0);
        mem.writeU16(mem.readU32(0x0800F32C), 0x1F);
        const proc_base = mem.readU32(0x0800F330);
        const proc_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F334)));
        const slot = proc_base +% @as(u32, @bitCast(@as(i32, proc_idx) * 96));
        mem.writeU16(slot +% 0x1E, 0x100);
        mem.writeU16(slot +% 0x20, 0x1F00);
    }
    popPcR0();
}

pub fn fadeDisplayCustomAbi() callconv(.c) void {
    if (!abi.enter(0x0800F338)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const level_addr = mem.readU32(0x0800F398);
    if (mem.readU16(level_addr) == 0) {
        const proc_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F39C)));
        rt.r[0] = @bitCast(@as(i32, proc_idx));
        if (!abi.call(proc.procSlotReleaseAbi, 0x0800F34D)) return;
    }
    const proc_base = mem.readU32(0x0800F3A0);
    const proc_idx: i16 = @bitCast(mem.readU16(mem.readU32(0x0800F39C)));
    const slot = proc_base +% @as(u32, @bitCast(@as(i32, proc_idx) * 96));
    const next_u: u16 = mem.readU16(slot +% 0x20) -% mem.readU16(slot +% 0x1E);
    const next_s: i16 = @bitCast(next_u);
    if (next_s <= 0) {
        mem.writeU16(slot +% 0x20, 0);
    } else {
        mem.writeU16(slot +% 0x20, next_u);
    }
    const final_s: i16 = @bitCast(mem.readU16(slot +% 0x20));
    mem.writeU16(level_addr, @truncate(@as(u32, @bitCast(@as(i32, final_s) >> 8))));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn spawnMosaicInProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F50C)) return;
    abi.pushRegs(&.{ 4, 14 });
    const proc_ptr = rt.r[0];
    const flag_addr = mem.readU32(0x0800F520);
    if (mem.readU16(flag_addr) == 0) {
        rt.r[0] = proc_ptr;
        if (!abi.call(proc.procWakeByScriptDefAbi, 0x0800F51F)) return;
    } else {
        mem.writeU16(flag_addr, 0);
        const dst_b = mem.readU32(0x0800F554);
        const dst_a = mem.readU32(0x0800F550);
        mem.writeU16(dst_b, 0x140);
        mem.writeU16(dst_a, mem.readU16(dst_b));
        mem.writeU16(proc_ptr +% 0x1E, 1);
        if (!abi.call(setDisplayMosaicShadowAbi, 0x0800F541)) return;
        if (!abi.call(clearDisplayMosaicShadowAbi, 0x0800F545)) return;
        rt.r[0] = mem.readU32(0x0800F558);
        if (!abi.call(registerIrqHandlersAndResetAbi, 0x0800F54B)) return;
    }
    abi.popRegsSeq(&.{4});
    popPcR0();
}

pub fn stepMosaicEffectProcAbi() callconv(.c) void {
    if (!abi.enter(0x0800F58C)) return;
    abi.pushRegs(&.{ 4, 14 });
    const proc_ptr = rt.r[0];
    const timer_addr = mem.readU32(0x0800F5C0);
    const step: i16 = @bitCast(mem.readU16(proc_ptr +% 0x1E));
    const cur_u: u16 = mem.readU16(timer_addr) +% @as(u16, @bitCast(step));
    mem.writeU16(timer_addr, cur_u);
    const cur_s: i16 = @bitCast(cur_u);
    const limit: i32 = @as(i32, step) +% 0x140;
    if (@as(i32, cur_s) >= limit) {
        mem.writeU16(timer_addr, 0x140);
        if (!abi.call(setDisplayMosaicShadowAbi, 0x0800F5B5)) return;
        if (!abi.call(clearDisplayMosaicShadowAbi, 0x0800F5B9)) return;
        mem.writeU32(proc_ptr +% 8, 0);
    } else {
        const neg_limit: i32 = @bitCast(mem.readU32(0x0800F5DC));
        if ((@as(i32, cur_s) << 16) > neg_limit) {
            mem.writeU16(timer_addr, 0x140);
        }
        rt.r[0] = mem.readU32(0x0800F5E0);
        if (!abi.call(resetWindowAndBlendShadowAbi, 0x0800F5D7)) return;
    }
    abi.popRegsSeq(&.{4});
    popPcR0();
}

pub fn stepPaletteFlashAbi() callconv(.c) void {
    if (!abi.enter(0x0800F754)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const specs = [_]struct { addr: u32, ret_addr: u32 }{
        .{ .addr = 0x0800F798, .ret_addr = 0x0800F75D },
        .{ .addr = 0x0800F79C, .ret_addr = 0x0800F76F },
        .{ .addr = 0x0800F7A0, .ret_addr = 0x0800F77D },
        .{ .addr = 0x0800F7A4, .ret_addr = 0x0800F78B },
    };
    var res: u32 = 0;
    var prev: i8 = 0;
    inline for (specs, 0..) |s, i| {
        rt.r[0] = mem.readU32(s.addr);
        if (!proc.allocProcSlotCall(s.ret_addr)) return;
        const val: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
        if (i == 0) {
            if (val == -1) {
                res = 1;
                break;
            }
            prev = val;
        } else if (val != prev) {
            res = 1;
            break;
        }
    }
    rt.r[0] = res;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn lerpPaletteEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0800F8B0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const c0 = rt.r[0] & 0xFFFF;
    const c1 = rt.r[1] & 0xFFFF;
    const c2 = rt.r[2] & 0xFFFF;
    const cnt_addr = mem.readU32(0x0800F8FC);
    const cnt = mem.readU16(cnt_addr);
    if (@as(i32, @bitCast(@as(u32, cnt) +% 1)) <= 0x80) {
        const dst = mem.readU32(0x0800F900) +% (@as(u32, cnt) << 3);
        const base_tbl = mem.readU32(0x0800F904);
        const mask0 = mem.readU32(0x0800F908);
        mem.writeU16(dst, @truncate(mem.readU16(base_tbl) +% (c1 & 0xFF)));
        mem.writeU16(dst +% 2, @truncate(mem.readU16(base_tbl +% 2) +% (c0 & mask0)));
        mem.writeU16(dst +% 4, @truncate(mem.readU16(base_tbl +% 4) +% c2));
        mem.writeU16(cnt_addr, cnt +% 1);
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn applyPaletteBrightnessAbi() callconv(.c) void {
    if (!abi.enter(0x0800FADC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[4] = rt.r[2];
    rt.r[5] = rt.r[0] & 0xFFFF;
    rt.r[6] = rt.r[1] & 0xFFFF;
    _ = applyPaletteBrightnessLoop();
}

pub fn scalePaletteBrightnessAbi() callconv(.c) void {
    if (!abi.enter(0x0800FB0C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    var x: u16 = @truncate(rt.r[0]);
    const y: u16 = @truncate(rt.r[1]);
    var val = rt.r[2];
    while (val != 0) {
        const nibble = val & 0xF;
        rt.r[0] = x;
        rt.r[1] = y;
        if (nibble <= 9) {
            rt.r[2] = nibble | 0x3D0;
            if (!abi.call(lerpPaletteEntryAbi, 0x0800FB31)) return;
        } else {
            rt.r[2] = nibble +% mem.readU32(0x0800FB54);
            if (!abi.call(lerpPaletteEntryAbi, 0x0800FB3F)) return;
        }
        x -%= 8;
        val >>= 4;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn fadePaletteToTargetAbi() callconv(.c) void {
    if (!abi.enter(0x0800FB58)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    var x: u16 = @truncate(rt.r[0]);
    const y: u16 = @truncate(rt.r[1]);
    var val = rt.r[2];
    while (val != 0) {
        const digit = (val % 10) +% 0x3D0;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = digit & 0xFFFF;
        if (!abi.call(lerpPaletteEntryAbi, 0x0800FB81)) return;
        x -%= 8;
        val /= 10;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn invokeVBlankCallbacksAbi() callconv(.c) void {
    if (!abi.enter(0x0800FC18)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const count_addr = mem.readU32(0x0800FC50);
    if (@as(i16, @bitCast(mem.readU16(count_addr))) > 0) {
        const table = mem.readU32(0x0800FC54);
        var i: u8 = 0;
        while (true) {
            rt.r[0] = mem.readU32(table +% (@as(u32, i) << 2));
            if (!abi.call(math.callViaR0, 0x0800FC35)) return;
            i +%= 1;
            const limit: i16 = @bitCast(mem.readU16(count_addr));
            if (@as(i32, i) >= @as(i32, limit)) break;
        }
    }
    if (!abi.call(flushDisplayPaletteAndOamAbi, 0x0800FC49)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

fn pushOamSlotCommon(cursor_ptr_addr: u32, base_ptr_addr: u32, mode: enum { entry, affine, hw }) void {
    abi.pushRegs(&.{ 4, 5, 14 });
    const arg0 = rt.r[0];
    const arg1 = rt.r[1];
    const cursor_addr = mem.readU32(cursor_ptr_addr);
    const cur = mem.readU16(cursor_addr);
    if (cur == 0x30) {
        rt.r[0] = @bitCast(@as(i32, -1));
    } else {
        const base = mem.readU32(base_ptr_addr);
        const cur_s: i16 = @bitCast(cur);
        const slot = base +% @as(u32, @bitCast(@as(i32, cur_s) * 12));
        mem.writeU32(slot, arg0);
        switch (mode) {
            .entry => {
                mem.writeU32(slot +% 4, arg1);
                mem.writeU8(slot +% 0xA, 3);
            },
            .affine => {
                mem.writeU16(slot +% 8, @truncate(arg1));
                mem.writeU8(slot +% 0xA, 4);
            },
            .hw => {
                mem.writeU16(slot +% 8, @truncate(arg1));
                mem.writeU8(slot +% 0xA, 5);
            },
        }
        mem.writeU16(cursor_addr, cur +% 1);
        rt.r[0] = @bitCast(@as(i32, cur_s));
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn pushOamSpriteEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0800FE64)) return;
    pushOamSlotCommon(0x0800FEBC, 0x0800FEC0, .entry);
}

pub fn pushOamSpriteAffineAbi() callconv(.c) void {
    if (!abi.enter(0x0800FED0)) return;
    pushOamSlotCommon(0x0800FF28, 0x0800FF2C, .affine);
}

pub fn flushOamShadowToHwAbi() callconv(.c) void {
    if (!abi.enter(0x0800FF3C)) return;
    pushOamSlotCommon(0x0800FF94, 0x0800FF98, .hw);
}

pub fn paletteFadeNoopAbi() callconv(.c) void {
    abi.bxRegLegacy(0x0800F8FA, 0);
}

pub fn vblankHookNoopAbi() callconv(.c) void {
    abi.bxRegLegacy(0x0800FCF8, 0);
}

pub fn fadeDisplayStepReturnAbi() callconv(.c) void {
    if (!abi.enter(0x0800F2C2)) return;
    abi.fetches(3);
    rt.updateNz(rt.r[0]);
    fadeDisplayFromWhiteAbi();
}

pub fn fadeBgStepReturnAbi() callconv(.c) void {
    if (!abi.enter(0x0800F7F6)) return;
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    fadeBgFromBlackProcAbi();
}

pub fn clearDispCntFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x0800FC10)) return;
    abi.fetches(6);
    rt.cpuAdd(&rt.r[3], rt.r[3], 0x90, true);
    rt.r[0] <<= 12;
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x90, true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    invokeVBlankCallbacksAbi();
}

pub fn clearMapOverlayStateAbi() callconv(.c) void {
    if (!abi.enter(0x0800EE12)) return;
    abi.fetches(7);
    rt.r[10] = 0;
    abi.setRegNz(&rt.r[2], rt.r[4] >> 8);
    abi.setRegNz(&rt.r[0], 0);
    fillMapOverlayRowAbi();
}

pub fn initPaletteFlashStateAbi() callconv(.c) void {
    if (!abi.enter(0x0800F710)) return;
    abi.fetches(8);
    abi.setRegNz(&rt.r[4], rt.r[0] >> 19);
    rt.r[0] = (rt.r[2] >> 24) << 12;
    rt.cpuAdd(&rt.r[3], rt.r[3], 0x88, true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    menu.setup.menuSpawnParamProcAAbi();
}

fn hwBgSyncHelper(start_block: u32) void {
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
    blendPaletteBufferAbi();
}

fn hwDispCntSyncHelper(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(12);
        abi.pushRegs(&.{ 4, 5, 6, 14 });
        abi.copyRegFlags(&rt.r[4], rt.r[0]);
        abi.copyRegFlags(&rt.r[5], rt.r[1]);
        abi.copyRegFlags(&rt.r[6], rt.r[2]);
        abi.zeroExt16(4);
        abi.zeroExt16(5);
        if (!abi.call(sprite_anim.oamPoolClearAllAbi, 0x0800FBB1)) return;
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

pub fn fadePaletteChannels() callconv(.c) void {
    abi.tailCall0(0x080796A4, fadePaletteChannelsBody);
}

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
