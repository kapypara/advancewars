//! Lifted Advance Wars UI, menus, result screens, BG tilemaps & fade transitions (`0x0803D038..0x0807660C`).

const std = @import("std");
const rt = @import("runtime");
const ai_actions = @import("ai_actions.zig");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const battle = @import("battle.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const clusters_low_2 = @import("legacy/clusters_low_2.zig");
const co = @import("co.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const low_peel_1 = @import("legacy/low_peel_1.zig");
const low_peel_10 = @import("legacy/low_peel_10.zig");
const low_peel_12 = @import("legacy/low_peel_12.zig");
const low_peel_13 = @import("legacy/low_peel_13.zig");
const low_peel_14 = @import("legacy/low_peel_14.zig");
const low_peel_15 = @import("legacy/low_peel_15.zig");
const low_peel_16 = @import("legacy/low_peel_16.zig");
const low_peel_18 = @import("legacy/low_peel_18.zig");
const low_peel_2 = @import("legacy/low_peel_2.zig");
const low_peel_3 = @import("legacy/low_peel_3.zig");
const low_peel_4 = @import("legacy/low_peel_4.zig");
const low_peel_5 = @import("legacy/low_peel_5.zig");
const low_peel_6 = @import("legacy/low_peel_6.zig");
const low_peel_8 = @import("legacy/low_peel_8.zig");
const low_peel_9 = @import("legacy/low_peel_9.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const proc_mod = @import("proc.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const state_mod = @import("state.zig");
const tail_low = @import("legacy/tail_low.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const unit = @import("unit.zig");

/// Typed cross-module bridge drawing a UI panel (`func_0803FD1C`).
pub inline fn drawUiPanelCall(comptime ret_addr: u32) bool {
    return abi.call(low_peel_8.func_0803FD1C, ret_addr);
}

/// Encode a 4bpp GBA screen entry `(tile_id | (hflip_pal_fields))`.
pub inline fn encodeScreenEntry(tile: u16, pal_bank: u16, extra: u16) u16 {
    return (tile +% (pal_bank << 12)) | (extra << 10);
}

/// Write UI dialog state halfwords `+0x1A = u16(r0)` and `+0x1E = u16(r1)` (`0x08049000`).
pub fn func_08049000() callconv(.c) void {
    if (!abi.enter(0x08049000)) return;
    abi.fetches(7);
    const state_ptr = mem.readU32(types.addr.ui_dialog_state_ptr);
    rt.r[2] = state_ptr;
    mem.writeU16(state_ptr +% 0x1A, @truncate(rt.r[0]));
    mem.writeU16(state_ptr +% 0x1E, @truncate(rt.r[1]));
    abi.retLr();
}

/// Read UI dialog state halfword `+0x1A` (`0x08049010`).
pub fn func_08049010() callconv(.c) void {
    if (!abi.enter(0x08049010)) return;
    abi.fetches(6);
    const state_ptr = mem.readU32(types.addr.ui_dialog_state_ptr);
    rt.r[0] = mem.readU16(state_ptr +% 0x1A);
    abi.retLr();
}

fn writeTilemapScreenEntry(comptime base_pool_ref: u32) void {
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tile: u16 = @truncate(rt.r[0]);
    const cell_idx: u16 = @truncate(rt.r[1]);
    const pal: u16 = @truncate(rt.r[2]);
    const extra: u16 = @truncate(rt.r[3]);
    const base = abi.read32(base_pool_ref);
    const dst = base +% (@as(u32, cell_idx) << 1);
    const entry = encodeScreenEntry(tile, pal, extra);
    abi.write16(dst, entry);

    rt.r[1] = dst;
    rt.r[2] = @as(u32, pal) << 12;
    rt.r[3] = @as(u32, extra) << 10;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(entry);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn bumpUiDirtyCounter(comptime ptr_pool_ref: u32) u32 {
    const base = abi.read32(abi.read32(ptr_pool_ref));
    const ctr_addr = base +% 0x2D;
    const next: u32 = @as(u32, abi.read8(ctr_addr)) +% 1;
    abi.write8(ctr_addr, @truncate(next));
    return ctr_addr;
}

fn uiResetCursorDirty(comptime ptr_pool_ref: u32) void {
    abi.fetches(9);
    const ctr = bumpUiDirtyCounter(ptr_pool_ref);
    rt.r[1] = abi.read8(ctr);
    rt.r[0] = ctr;
    abi.retLr();
}

fn uiSetMode16AndBump(comptime ptr_pool_ref: u32) void {
    abi.fetches(11);
    const panel = rt.r[0];
    const ctr = bumpUiDirtyCounter(ptr_pool_ref);
    const val = abi.read8(ctr);
    abi.write16(panel +% 0x26, 0x10);
    rt.r[2] = val;
    rt.r[1] = 0x10;
    abi.retLr();
}

fn uiSetActiveItem(comptime ptr_pool_ref: u32, comptime has_field_38: bool) void {
    abi.fetches(if (has_field_38) 24 else 22);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const panel = rt.r[0];
    const arg1 = rt.r[1];
    const slot_idx = rt.r[2];
    const arg3 = rt.r[3];
    abi.write16(panel +% 0x26, 0xB);
    abi.write16(panel +% 0x1C, @truncate(slot_idx));
    abi.write16(panel +% 0x28, @truncate(arg1));
    if (has_field_38) {
        abi.write16(panel +% 0x38, 0x4E);
    }
    abi.write16(panel +% 0x24, @truncate(arg3));

    const mgr_base = abi.read32(abi.read32(ptr_pool_ref));
    const slot_off = slot_idx << 2;
    abi.write32(mgr_base +% 0x48 +% slot_off, panel);
    const ctr = mgr_base +% 0x2D;
    const next: u32 = @as(u32, abi.read8(ctr)) +% 1;
    abi.write8(ctr, @truncate(next));

    rt.r[1] = mgr_base +% 0x48 +% slot_off;
    rt.r[2] = slot_off;
    rt.r[3] = ctr;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(next);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn uiSetFadeMaskFFFE(comptime mask_pool_ref: u32) void {
    abi.fetches(7);
    const mask = abi.read32(mask_pool_ref);
    abi.write16(rt.r[0] +% 0x3C, @truncate(mask));
    abi.write16(rt.r[0] +% 0x3A, 0);
    rt.r[2] = 0;
    rt.r[1] = mask;
    abi.retLr();
}

fn uiBumpAndSetFade2(comptime ptr_pool_ref: u32) void {
    abi.fetches(13);
    const ctr = bumpUiDirtyCounter(ptr_pool_ref);
    const next = abi.read8(ctr);
    abi.write16(rt.r[0] +% 0x3C, 2);
    abi.write16(rt.r[0] +% 0x3A, 0);
    rt.r[3] = 0;
    rt.r[2] = next;
    rt.r[1] = 2;
    abi.retLr();
}

fn uiApplyBlendReset(comptime ctrl_ref: u32, comptime val_a_ref: u32, comptime val_b_ref: u32, comptime val_a: u16, comptime val_b: u16, comptime tail_kind: u8) void {
    abi.fetches(switch (tail_kind) {
        0 => 49,
        1 => 44,
        2 => 39,
        3 => 50,
        else => unreachable,
    });
    if (tail_kind != 2) {
        abi.pushLr();
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[4]);
    }
    const ctrl = abi.read32(ctrl_ref);
    const b0: u32 = ((abi.read8(ctrl) & 0x3F) | 0x40) & 0xE0;
    abi.write8(ctrl, @truncate(b0));
    const b1: u32 = (abi.read8(ctrl +% 1) | 0x0F) & @as(u32, @bitCast(-@as(i32, 0x11)));
    abi.write8(ctrl +% 1, @truncate(b1));

    const addr_a = abi.read32(val_a_ref);
    abi.write16(addr_a, val_a);
    const addr_b = abi.read32(val_b_ref);
    abi.write16(addr_b, val_b);

    switch (tail_kind) {
        0 => {
            abi.write16(rt.r[0] +% 0x44, 0x19);
            abi.write32(rt.r[0] +% 0x2C, 0x200);
            rt.r[1] = 0x200;
            rt.r[2] = rt.r[0] +% 0x44;
            rt.r[3] = ctrl;
            rt.updateNz(0x200);
        },
        1 => {
            abi.write16(rt.r[0] +% 0x44, 0);
            rt.r[0] +%= 0x44;
            rt.r[1] = 0;
            rt.r[2] = val_b;
            rt.r[3] = ctrl;
            rt.updateNz(0);
        },
        2 => {
            rt.r[2] = ctrl;
            rt.r[1] = addr_b;
            abi.setRegNz(&rt.r[0], val_b);
            abi.retLr();
            return;
        },
        3 => {
            const base_obj = rt.r[0];
            abi.write16(base_obj +% 0x1C, 1);
            abi.write16(base_obj +% 0x42, 0);
            abi.write16(base_obj +% 0x44, 0);
            rt.r[0] = base_obj +% 0x44;
            rt.r[1] = base_obj +% 0x42;
            rt.r[2] = 0;
            rt.r[3] = ctrl;
        },
        else => unreachable,
    }

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Snapshot post-battle/summary stats (`0x0201_226C` & `0x0201_2B3C`) into panel `[r0 + 0x20..0x2E]` (`0x0803D038`).
pub fn func_0803D038() callconv(.c) void {
    if (!abi.enter(0x0803D038)) return;
    abi.fetches(43);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const panel = rt.r[0];
    const summary = abi.read32(0x0803D08C);
    abi.write16(panel +% 0x20, abi.read8(summary +% 0x1D));
    abi.write16(panel +% 0x22, abi.read8(summary +% 0x1F));
    abi.write16(panel +% 0x24, abi.read8(summary +% 0x20));
    abi.write16(panel +% 0x26, @truncate(abi.read32(summary +% 0x10)));
    abi.write16(panel +% 0x28, @truncate(abi.read32(summary +% 0x14)));
    abi.write16(panel +% 0x2A, 0);

    const base_off = abi.read32(0x0803D090);
    const any_sum: u32 = @as(u32, abi.read8(summary +% 0x1C0)) +%
        abi.read8(summary +% base_off) +%
        abi.read8(summary +% base_off +% 1) +%
        abi.read8(summary +% base_off +% 2);
    const has_any: u32 = @as(u32, @bitCast(-@as(i32, @bitCast(any_sum)))) >> 31;
    abi.write16(panel +% 0x2C, @truncate(has_any));

    const flag_val = abi.read8(abi.read32(0x0803D094));
    abi.write16(panel +% 0x2E, flag_val);

    rt.r[1] = flag_val;
    rt.r[2] = abi.read8(summary +% base_off +% 2);
    rt.r[3] = summary;
    rt.updateNz(has_any);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Clear panel `+0x1E = 0` and `+0x20 = 0` (`u16`) (`0x0803D2C4`).
pub fn func_0803D2C4() callconv(.c) void {
    if (!abi.enter(0x0803D2C4)) return;
    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, 0);
    abi.write16(rt.r[0] +% 0x20, 0);
    abi.setRegNz(&rt.r[1], 0);
    abi.retLr();
}

/// Initialize summary result flags `[0x0201_226C + 0x0C] = 0`, `[+0x1D] = 1` (`0x0803D588`).
pub fn func_0803D588() callconv(.c) void {
    if (!abi.enter(0x0803D588)) return;
    abi.fetches(8);
    const base = abi.read32(0x0803D594);
    abi.write8(base +% 0xC, 0);
    abi.write8(base +% 0x1D, 1);
    rt.r[0] = base;
    abi.setRegNz(&rt.r[1], 1);
    abi.retLr();
}

/// Increment `[*(0x082E_BB70) + 0x8CF]` (`u8`) (`0x0804505C`).
pub fn func_0804505C() callconv(.c) void {
    if (!abi.enter(0x0804505C)) return;
    abi.fetches(10);
    const dst = abi.read32(abi.read32(0x0804506C)) +% abi.read32(0x08045070);
    const next: u32 = @as(u32, abi.read8(dst)) +% 1;
    abi.write8(dst, @truncate(next));
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], next);
    abi.retLr();
}

/// Set `[*(0x0300_48D4) + 0x22] = 1` (`0x08048BD0`).
pub fn func_08048BD0() callconv(.c) void {
    if (!abi.enter(0x08048BD0)) return;
    abi.fetches(8);
    const dst = abi.read32(abi.read32(0x08048BDC)) +% 0x22;
    abi.write8(dst, 1);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 1);
    abi.retLr();
}

/// Set `[*(0x0300_48D4) + 0x20] = 0xFF` (`0x08048F4C`).
pub fn func_08048F4C() callconv(.c) void {
    if (!abi.enter(0x08048F4C)) return;
    abi.fetches(8);
    const dst = abi.read32(abi.read32(0x08048F58)) +% 0x20;
    abi.write8(dst, 0xFF);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 0xFF);
    abi.retLr();
}

/// Increment menu step byte `[0x0201_FD7F]` (`0x080494B4`).
pub fn func_080494B4() callconv(.c) void {
    if (!abi.enter(0x080494B4)) return;
    abi.fetches(7);
    const dst = abi.read32(0x080494C0);
    const next: u32 = @as(u32, abi.read8(dst)) +% 1;
    abi.write8(dst, @truncate(next));
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], next);
    abi.retLr();
}

/// Set UI cursor byte `[0x0201_FD93] = u8(r0)` (`0x0804B454`).
pub fn func_0804B454() callconv(.c) void {
    if (!abi.enter(0x0804B454)) return;
    abi.fetches(5);
    const dst = abi.read32(0x0804B45C);
    abi.write8(dst, @truncate(rt.r[0]));
    rt.r[1] = dst;
    abi.retLr();
}

/// Sync cursor coordinates `[0x0300_48FC] = [0x0300_48EC]`, `[0x0300_48E4] = [0x0300_48DC]` (`0x0804B4E8`).
pub fn func_0804B4E8() callconv(.c) void {
    if (!abi.enter(0x0804B4E8)) return;
    abi.fetches(11);
    abi.write16(abi.read32(0x0804B4FC), abi.read16(abi.read32(0x0804B500)));
    const dst2 = abi.read32(0x0804B504);
    const val2 = abi.read16(abi.read32(0x0804B508));
    abi.write16(dst2, val2);
    rt.r[1] = dst2;
    rt.r[0] = val2;
    abi.retLr();
}

/// Reset `*(0x0300_4904) + 0x36 = 0` and `+0x38 = 0x10` (`0x0804C3B8`).
pub fn func_0804C3B8() callconv(.c) void {
    if (!abi.enter(0x0804C3B8)) return;
    abi.fetches(9);
    const base = abi.read32(abi.read32(0x0804C3C8));
    abi.write16(base +% 0x36, 0);
    abi.write16(base +% 0x38, 0x10);
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], 0x10);
    abi.retLr();
}

/// UI predicate returning `1` (`0x0804C664`).
pub fn func_0804C664() callconv(.c) void {
    if (!abi.enter(0x0804C664)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Initialize card transition state using `[0x0201_FDD5]` and `*(0x0830_9118)` (`0x0805196C`).
pub fn func_0805196C() callconv(.c) void {
    if (!abi.enter(0x0805196C)) return;
    abi.fetches(36);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const obj = rt.r[0];
    const ctr_addr = abi.read32(0x080519B0);
    const idx8 = abi.read8(ctr_addr);
    abi.write16(obj +% 0x22, idx8);
    const signed_idx: i16 = @bitCast(abi.read16(obj +% 0x22));
    const y_val: u32 = @bitCast((@as(i32, signed_idx) << 5) +% 0x38);
    abi.write16(obj +% 0x1E, @truncate(y_val));

    const other = abi.read32(abi.read32(0x080519B4));
    abi.write16(other +% 0x20, 0x40);
    abi.write8(ctr_addr, idx8 +% 1);
    abi.write8(obj +% 0x26, 0x50);
    abi.write8(obj +% 0x28, 0);
    abi.write8(other +% 0x2A, 0);
    abi.write16(obj +% 0x24, 0);

    rt.r[12] = obj;
    rt.r[0] = obj;
    rt.r[1] = other +% 0x2A;
    rt.r[2] = ctr_addr;
    rt.r[3] = 0;

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(0x50);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Reset `*(0x0830_95F0) + 0x26 = 0` and `+0x24 = 0x07D0` (`0x08051D18`).
pub fn func_08051D18() callconv(.c) void {
    if (!abi.enter(0x08051D18)) return;
    abi.fetches(10);
    const obj = abi.read32(abi.read32(0x08051D28));
    abi.write16(obj +% 0x26, 0);
    abi.write16(obj +% 0x24, 0x07D0);
    rt.r[1] = obj;
    abi.setRegNz(&rt.r[0], 0x07D0);
    abi.retLr();
}

/// Initialize menu layout globals from cursor table `0x083B_7BEC` / `0x083B_7C02` (`0x0805A2F8`).
pub fn func_0805A2F8() callconv(.c) void {
    if (!abi.enter(0x0805A2F8)) return;
    abi.fetches(40);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    abi.write16(abi.read32(0x0805A344), abi.read16(abi.read32(0x0805A348)));
    abi.write16(abi.read32(0x0805A34C), 0);
    abi.write16(abi.read32(0x0805A350), 0);

    const menu = abi.read32(0x0805A35C);
    const key_a = abi.read16(menu +% 0xA);
    const key_b = abi.read16(menu +% 0x1A);

    const dst_a = abi.read32(0x0805A354);
    const tbl_a = abi.read32(0x0805A358);
    abi.write16(dst_a, abi.read16(tbl_a +% (@as(u32, key_a) << 1)));
    abi.write16(dst_a +% 2, abi.read16(tbl_a +% (@as(u32, key_b) << 1)));

    const dst_b = abi.read32(0x0805A360);
    const tbl_b = abi.read32(0x0805A364);
    abi.write16(dst_b, abi.read16(tbl_b +% (@as(u32, key_a) << 1)));
    const last_v = abi.read16(tbl_b +% (@as(u32, key_b) << 1));
    abi.write16(dst_b +% 2, last_v);

    rt.r[1] = key_b;
    rt.r[2] = tbl_b;
    rt.r[3] = dst_b;
    rt.updateNz(@as(u32, key_b) << 1);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Set UI flag bits in `0x0300_4918` and reset `+0x02 = 0xFFFF` (`0x0805B5AC`).
pub fn func_0805B5AC() callconv(.c) void {
    if (!abi.enter(0x0805B5AC)) return;
    abi.fetches(24);
    const addr = abi.read32(0x0805B5D8);
    const cur = abi.read8(addr);
    const mask_clr = @as(u32, @bitCast(-@as(i32, 2))) & @as(u32, @bitCast(-@as(i32, 5))) & @as(u32, @bitCast(-@as(i32, 9)));
    _ = mask_clr;
    // Exact sequence: ((cur & ~1) | 2) & ~0xC | 0x70 -> effectively ((cur & ~0xD) | 0x72)
    const next_flags: u8 = @truncate(((cur & 0xFE) | 0x02) & 0xF3 | 0x70);
    abi.write8(addr, next_flags);
    const fill = abi.read32(0x0805B5DC);
    abi.write16(addr +% 2, @truncate(fill));
    rt.r[2] = addr;
    rt.r[1] = 0x40;
    rt.r[0] = fill;
    abi.retLr();
}

/// Populate 5 menu grid halfwords into `0x0300_4CB0[row * 0xB4 + col * 36]` (`0x0805DC84`).
pub fn func_0805DC84() callconv(.c) void {
    if (!abi.enter(0x0805DC84)) return;
    abi.fetches(62);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const src = rt.r[0];
    const base = abi.read32(0x0805DCFC);
    const row = abi.read16(src);
    const col = abi.read16(src +% 2);
    const dst = base +% (@as(u32, row) *% 0xB4) +% (@as(u32, col) *% 36);

    abi.write16(dst +% 0x0C, abi.read16(src +% 0x4));
    abi.write16(dst +% 0x10, abi.read16(src +% 0x6));
    abi.write16(dst +% 0x0E, abi.read16(src +% 0x8));
    abi.write16(dst +% 0x12, abi.read16(src +% 0xA));
    const v5 = abi.read16(src +% 0xC);
    abi.write16(dst +% 0x16, v5);

    rt.r[1] = dst;
    rt.r[2] = v5;
    rt.r[3] = 0xB4;
    rt.updateNz(dst -% base);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Write BG tilemap screen entry into `0x0202_25DC[r1]` (`0x0805E680`).
pub fn func_0805E680() callconv(.c) void {
    if (!abi.enter(0x0805E680)) return;
    writeTilemapScreenEntry(0x0805E6A4);
}

/// Write BG tilemap screen entry into `0x0202_15DC[r1]` (`0x0805E908`).
pub fn func_0805E908() callconv(.c) void {
    if (!abi.enter(0x0805E908)) return;
    writeTilemapScreenEntry(0x0805E92C);
}

/// Enable blend layer bits in `bldcnt_shadow` (`0x0300_3354`) (`0x0805EC0C`).
pub fn func_0805EC0C() callconv(.c) void {
    if (!abi.enter(0x0805EC0C)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const addr = abi.read32(0x0805EC34);
    const v1 = hal.video.enableBlendShadowBits(addr, 0x34, 0x38);

    rt.r[1] = addr;
    rt.r[2] = 0x20;
    rt.r[3] = 0x10;
    rt.updateNz(v1);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Configure BG control shadows (`0x0300_3364`, `0x0300_2F2C`) from table `0x083B_7CE0` (`0x0805EC38`).
pub fn func_0805EC38() callconv(.c) void {
    if (!abi.enter(0x0805EC38)) return;
    abi.fetches(29);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const idx: u16 = @truncate(rt.r[0]);
    const tbl = abi.read32(0x0805EC74);
    const alt = abi.read16(tbl +% (@as(u32, idx ^ 1) << 1));
    abi.write16(abi.read32(0x0805EC70), @truncate(0x0608 | alt));

    const dst2 = abi.read32(0x0805EC78);
    const mask2 = abi.read32(0x0805EC7C);
    const entry2 = abi.read16(tbl +% (@as(u32, idx) << 1));
    const combined: u32 = mask2 | entry2;
    abi.write16(dst2, @truncate(combined));

    rt.r[0] = tbl +% (@as(u32, idx) << 1);
    rt.r[1] = combined;
    rt.r[2] = dst2;
    rt.r[3] = mask2;
    rt.updateNz(combined);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// UI no-op stub (`0x08062EC8`).
pub fn func_08062EC8() callconv(.c) void {
    if (!abi.enter(0x08062EC8)) return;
    abi.fetches(3);
    abi.retLr();
}

/// UI no-op stub (`0x0806586C`).
pub fn func_0806586C() callconv(.c) void {
    if (!abi.enter(0x0806586C)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Increment UI panel manager dirty byte `[*(0x083B_918C) + 0x2D]` (`0x0806D8D4`).
pub fn func_0806D8D4() callconv(.c) void {
    if (!abi.enter(0x0806D8D4)) return;
    uiResetCursorDirty(0x0806D8E4);
}

/// Bump UI dirty counter and set panel `+0x26 = 0x10` (`0x0806D944`).
pub fn func_0806D944() callconv(.c) void {
    if (!abi.enter(0x0806D944)) return;
    uiSetMode16AndBump(0x0806D958);
}

/// Bind active UI panel slot without updating `+0x38` (`0x0806DE20`).
pub fn func_0806DE20() callconv(.c) void {
    if (!abi.enter(0x0806DE20)) return;
    uiSetActiveItem(0x0806DE48, false);
}

/// Set fade target `0xFFFE` and clear timer `+0x3A` (`0x0806DF00`).
pub fn func_0806DF00() callconv(.c) void {
    if (!abi.enter(0x0806DF00)) return;
    uiSetFadeMaskFFFE(0x0806DF0C);
}

/// Bump UI dirty counter and set fade target `2`, `+0x3A = 0` (`0x0806DF48`).
pub fn func_0806DF48() callconv(.c) void {
    if (!abi.enter(0x0806DF48)) return;
    uiBumpAndSetFade2(0x0806DF60);
}

/// Bind active UI panel slot with `+0x38 = 0x4E` (`0x0806DFAC`).
pub fn func_0806DFAC() callconv(.c) void {
    if (!abi.enter(0x0806DFAC)) return;
    uiSetActiveItem(0x0806DFD8, true);
}

/// Set fade target `0xFFFE` and clear timer `+0x3A` (`0x0806E2D4`).
pub fn func_0806E2D4() callconv(.c) void {
    if (!abi.enter(0x0806E2D4)) return;
    uiSetFadeMaskFFFE(0x0806E2E0);
}

/// Bump UI dirty counter and set fade target `2`, `+0x3A = 0` (`0x0806E31C`).
pub fn func_0806E31C() callconv(.c) void {
    if (!abi.enter(0x0806E31C)) return;
    uiBumpAndSetFade2(0x0806E334);
}

/// Bump UI dirty counter and set panel `+0x26 = 0xB, +0x38 = 0` (`0x0806E380`).
pub fn func_0806E380() callconv(.c) void {
    if (!abi.enter(0x0806E380)) return;
    abi.fetches(13);
    const ctr = bumpUiDirtyCounter(0x0806E398);
    const val = abi.read8(ctr);
    abi.write16(rt.r[0] +% 0x26, 0xB);
    abi.write16(rt.r[0] +% 0x38, 0);
    rt.r[3] = 0;
    rt.r[2] = val;
    rt.r[1] = 0xB;
    abi.retLr();
}

/// Set panel state `[r0 + 0x26] = 3` (`0x0806F564`).
pub fn func_0806F564() callconv(.c) void {
    if (!abi.enter(0x0806F564)) return;
    abi.fetches(5);
    abi.write16(rt.r[0] +% 0x26, 3);
    abi.setRegNz(&rt.r[1], 3);
    abi.retLr();
}

/// Reset panel anim counters `+0x30 = 0x200`, `+0x34 = -1` (`0x08070EFC`).
pub fn func_08070EFC() callconv(.c) void {
    if (!abi.enter(0x08070EFC)) return;
    abi.fetches(9);
    abi.write32(rt.r[0] +% 0x30, 0x200);
    const neg1: u32 = @bitCast(-@as(i32, 1));
    abi.write32(rt.r[0] +% 0x34, neg1);
    rt.r[1] = neg1;
    abi.retLr();
}

/// Set panel `+0x44 = 0x10`, enable upper bits in `ui_blend_ctrl`, write `0x10` to `0x0300_1E40` (`0x08070F78`).
pub fn func_08070F78() callconv(.c) void {
    if (!abi.enter(0x08070F78)) return;
    abi.fetches(13);
    abi.write16(rt.r[0] +% 0x44, 0x10);
    const ctrl = abi.read32(0x08070F90);
    abi.write8(ctrl, abi.read8(ctrl) | 0xC0);
    const dst = abi.read32(0x08070F94);
    abi.write16(dst, 0x10);
    rt.r[2] = 0x10;
    rt.r[3] = abi.read8(ctrl);
    rt.r[1] = ctrl;
    rt.r[0] = dst;
    abi.retLr();
}

/// Configure blend mask + fade `0x10` / `0` and panel `+0x44=0x19, +0x2C=0x200` (`0x08071004`).
pub fn func_08071004() callconv(.c) void {
    if (!abi.enter(0x08071004)) return;
    uiApplyBlendReset(0x08071064, 0x08071068, 0x0807106C, 0x10, 0, 0);
}

/// Set panel `+0x44 = 7` (`u16`) (`0x08071184`).
pub fn func_08071184() callconv(.c) void {
    if (!abi.enter(0x08071184)) return;
    abi.fetches(6);
    rt.r[0] +%= 0x44;
    abi.write16(rt.r[0], 7);
    abi.setRegNz(&rt.r[1], 7);
    abi.retLr();
}

/// Configure blend mask + fade `8` / `8` and clear panel `+0x44 = 0` (`0x080714C4`).
pub fn func_080714C4() callconv(.c) void {
    if (!abi.enter(0x080714C4)) return;
    uiApplyBlendReset(0x08071518, 0x0807151C, 0x08071520, 8, 8, 1);
}

/// Configure full blend mask on `0x0300_3388` and store `(r1, r3, r2)` in panel `+0x30/34/38` (`0x08072C6C`).
pub fn func_08072C6C() callconv(.c) void {
    if (!abi.enter(0x08072C6C)) return;
    abi.fetches(40);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const ctrl = abi.read32(0x08072CB8);
    abi.write8(ctrl, abi.read8(ctrl) | 0xDF);
    abi.write8(ctrl +% 1, abi.read8(ctrl +% 1) & 0xF0);

    abi.write32(rt.r[0] +% 0x30, rt.r[1]);
    abi.write32(rt.r[0] +% 0x38, rt.r[2]);
    abi.write32(rt.r[0] +% 0x34, rt.r[3]);
    const dst = abi.read32(0x08072CBC);
    abi.write16(dst, @truncate(rt.r[1]));

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Clear panel `+0x48 = 0` (`u8`) and `+0x2C = 0` (`u32`) (`0x08073B08`).
pub fn func_08073B08() callconv(.c) void {
    if (!abi.enter(0x08073B08)) return;
    abi.fetches(8);
    abi.write8(rt.r[0] +% 0x48, 0);
    abi.write32(rt.r[0] +% 0x2C, 0);
    rt.r[2] = rt.r[0] +% 0x48;
    abi.setRegNz(&rt.r[1], 0);
    abi.retLr();
}

/// Configure blend mask and set fade `0` / `0x10` (`0x08073CE8`).
pub fn func_08073CE8() callconv(.c) void {
    if (!abi.enter(0x08073CE8)) return;
    uiApplyBlendReset(0x08073D34, 0x08073D38, 0x08073D3C, 0, 0x10, 2);
}

/// Write vertical 1x2 BG tile pair (`tile+0x2A`, `tile+0x3A`) into `0x0201_2B40` at `(x, y)` (`0x08074630`).
pub fn func_08074630() callconv(.c) void {
    if (!abi.enter(0x08074630)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const x = rt.r[0];
    const y = rt.r[1];
    const tile_base = rt.r[2];
    const buf = abi.read32(0x08074658);

    const addr_top = buf +% (((y << 5) +% x) << 1);
    abi.write16(addr_top, @truncate(tile_base +% 0x2A));
    const addr_bot = buf +% ((((y +% 1) << 5) +% x) << 1);
    const tile_bot = tile_base +% 0x3A;
    abi.write16(addr_bot, @truncate(tile_bot));

    rt.r[1] = addr_bot;
    rt.r[2] = tile_bot;
    rt.r[3] = addr_top;

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Set panel `+0x44 = 0x0F` (`u16`) (`0x08075090`).
pub fn func_08075090() callconv(.c) void {
    if (!abi.enter(0x08075090)) return;
    abi.fetches(6);
    rt.r[0] +%= 0x44;
    abi.write16(rt.r[0], 0xF);
    abi.setRegNz(&rt.r[1], 0xF);
    abi.retLr();
}

/// Configure blend mask + fade `0` / `0x10` and reset panel `+0x1C=1, +0x42=0, +0x44=0` (`0x08075B60`).
pub fn func_08075B60() callconv(.c) void {
    if (!abi.enter(0x08075B60)) return;
    uiApplyBlendReset(0x08075BC0, 0x08075BC4, 0x08075BC8, 0, 0x10, 3);
}

/// Increment UI panel manager dirty byte `[*(0x083B_918C) + 0x2D]` (`0x080761C0`).
pub fn func_080761C0() callconv(.c) void {
    if (!abi.enter(0x080761C0)) return;
    uiResetCursorDirty(0x080761D0);
}

/// Bump UI dirty counter and set panel `+0x26 = 0x10` (`0x08076228`).
pub fn func_08076228() callconv(.c) void {
    if (!abi.enter(0x08076228)) return;
    uiSetMode16AndBump(0x0807623C);
}

/// Bump UI dirty counter and set panel `+0x26 = 0x10, +0x28 = 0xF0` (`0x0807660C`).
pub fn func_0807660C() callconv(.c) void {
    if (!abi.enter(0x0807660C)) return;
    abi.fetches(13);
    const ctr = bumpUiDirtyCounter(0x08076624);
    const val = abi.read8(ctr);
    abi.write16(rt.r[0] +% 0x26, 0x10);
    abi.write16(rt.r[0] +% 0x28, 0xF0);
    rt.r[2] = val;
    rt.r[1] = 0xF0;
    abi.retLr();
}

fn callUiPanelMode16(comptime mode: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = mode;
    abi.setRegNz(&rt.r[1], 0x10);
    if (!abi.call(low_peel_6.func_08018D84, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Forward to `0x08018D84(1, 0x10)` (`0x08018DE4`).
pub fn func_08018DE4() callconv(.c) void {
    if (!abi.enter(0x08018DE4)) return;
    callUiPanelMode16(1, 0x08018DEF);
}

/// Forward to `0x08018D84(2, 0x10)` (`0x08018DF4`).
pub fn func_08018DF4() callconv(.c) void {
    if (!abi.enter(0x08018DF4)) return;
    callUiPanelMode16(2, 0x08018DFF);
}

/// Forward to `0x080193C0(r0, u16(r1), u16(r2), u16(r3), 0)` (`0x080195E8`).
pub fn func_080195E8() callconv(.c) void {
    if (!abi.enter(0x080195E8)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], 0);
    rt.r[1] &= 0xFFFF;
    rt.r[2] &= 0xFFFF;
    rt.r[3] &= 0xFFFF;
    rt.r[4] = 0;
    rt.updateNz(0);
    if (!abi.call(func_080193C0, 0x08019601)) return;
    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Forward to `0x08019E60(r0, r1, r2, r3, 0)` returning `r0` (`0x08019F04`).
pub fn func_08019F04() callconv(.c) void {
    if (!abi.enter(0x08019F04)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], 0);
    rt.r[4] = 0;
    rt.updateNz(0);
    if (!abi.call(low_peel_10.func_08019E60, 0x08019F11)) return;
    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Forward to `0x08019F18(r0, r1, r2, r3, 0, 0x27)` returning `r0` (`0x08019F60`).
pub fn func_08019F60() callconv(.c) void {
    if (!abi.enter(0x08019F60)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;
    abi.write32(rt.r[13], 0);
    abi.write32(rt.r[13] +% 4, 0x27);
    rt.r[4] = 0x27;
    rt.updateNz(0x27);
    if (!abi.call(low_peel_6.func_08019F18, 0x08019F71)) return;
    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Forward to `0x08019F18(r0, r1, r2, 0, orig_r3, sp_arg)` returning `r0` (`0x08019F78`).
pub fn func_08019F78() callconv(.c) void {
    if (!abi.enter(0x08019F78)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;
    const sp_arg = abi.read32(rt.r[13] +% 0x10);
    abi.write32(rt.r[13], rt.r[3]);
    abi.write32(rt.r[13] +% 4, sp_arg);
    rt.r[4] = sp_arg;
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(low_peel_6.func_08019F18, 0x08019F89)) return;
    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Forward to `0x08019F18(r0, r1, r2, 0, 0, 0x27)` returning `r0` (`0x08019F90`).
pub fn func_08019F90() callconv(.c) void {
    if (!abi.enter(0x08019F90)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 8;
    abi.write32(rt.r[13], 0);
    abi.write32(rt.r[13] +% 4, 0x27);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(low_peel_6.func_08019F18, 0x08019FA3)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn sendPacket4(
    comptime tag: u8,
    comptime pkt_ref: u32,
    comptime state_ref: u32,
    comptime extra_ref: ?u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(if (extra_ref != null) 21 else 15);
    abi.pushLr();
    const pkt = abi.read32(pkt_ref);
    const state = abi.read32(abi.read32(state_ref));
    abi.write8(pkt, tag);
    abi.write8(pkt +% 1, abi.read8(state +% 6));
    if (extra_ref) |tbl_ref| {
        const slot_signed: u32 = @bitCast(abi.signExtend8(abi.read8(state +% 6)));
        const tbl_addr = abi.read32(tbl_ref) +% slot_signed +% 0x3E;
        abi.write16(pkt +% 2, abi.read8(tbl_addr));
    } else {
        abi.write16(pkt +% 2, 0);
    }
    rt.r[0] = pkt;
    abi.setRegNz(&rt.r[1], 4);
    if (!abi.call(state_mod.enqueueLinkSendPacket, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn spawnProcZero(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn endProcPool(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    if (!abi.call(low_peel_6.func_0801329C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn spawnBannerProc3291C(comptime id: u32, comptime x_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(8);
    abi.pushLr();
    rt.r[1] = abi.read32(x_ref);
    abi.setRegNz(&rt.r[0], id);
    abi.setRegNz(&rt.r[2], 0xE);
    if (!abi.call(func_0803291C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn checkProcActive(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    if (!abi.call(proc_mod.func_08013B70, ret_addr)) return;
    abi.fetches(11);
    const active = abi.signExtend8(@truncate(rt.r[0])) != -1;
    abi.setRegNz(&rt.r[0], @intFromBool(active));
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Emit 4-byte command `0x39` with active slot & `0x0300_4310 + 0x3E` flag (`0x08030D90`).
pub fn func_08030D90() callconv(.c) void {
    if (!abi.enter(0x08030D90)) return;
    sendPacket4(0x39, 0x08030DBC, 0x08030DC0, 0x08030DC4, 0x08030DB7);
}

/// Spawn `0x0828_C17C` UI proc with `proc->+0x1C = 0` (`0x080328A0`).
pub fn func_080328A0() callconv(.c) void {
    if (!abi.enter(0x080328A0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080328B4);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x080328AB)) return;
    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1C, 0);
    abi.popReturn();
}

/// Clear HUD/window bits `0x41` / `0x21` and end proc `0x0828_C17C` (`0x080328B8`).
pub fn func_080328B8() callconv(.c) void {
    if (!abi.enter(0x080328B8)) return;
    abi.fetches(18);
    abi.pushLr();
    const reg_a = abi.read32(0x080328DC);
    abi.write8(reg_a +% 1, abi.read8(reg_a +% 1) & ~@as(u8, 0x41));
    const reg_b = abi.read32(0x080328E0);
    abi.write8(reg_b, abi.read8(reg_b) & ~@as(u8, 0x21));
    rt.r[0] = abi.read32(0x080328E4);
    if (!proc_mod.killProcByCallbackCall(0x080328D9)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Update banner position using `(proc->+0x1E, proc->+0x20)` via `0x08049998` (`0x0803290C`).
pub fn func_0803290C() callconv(.c) void {
    if (!abi.enter(0x0803290C)) return;
    abi.fetches(8);
    abi.pushLr();
    const x = abi.read16(rt.r[0] +% 0x1E);
    const y = abi.read16(rt.r[0] +% 0x20);
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(low_peel_12.func_08049998, 0x08032919)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x0828_C18C` banner proc storing `(id=r0, x=r1, y=r2)` (`0x0803291C`).
pub fn func_0803291C() callconv(.c) void {
    if (!abi.enter(0x0803291C)) return;
    abi.fetches(10);
    abi.pushLr();
    inline for ([_]u8{ 6, 5, 4 }) |reg| {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[reg]);
    }
    rt.r[6] = rt.r[0];
    rt.r[4] = rt.r[1];
    rt.r[5] = rt.r[2];
    rt.r[0] = abi.read32(0x08032938);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x0803292D)) return;
    abi.fetches(8);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
    abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[5]));
    abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[6]));
    inline for ([_]u8{ 4, 5, 6 }) |reg| {
        rt.r[reg] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    abi.popReturn();
}

/// End `0x0828_C18C` banner proc (`0x0803293C`).
pub fn func_0803293C() callconv(.c) void {
    if (!abi.enter(0x0803293C)) return;
    endProcPool(0x08032948, 0x08032945);
}

/// Spawn banner proc variant `0x12` at X from `0x0803295C` (`0x0803294C`).
pub fn func_0803294C() callconv(.c) void {
    if (!abi.enter(0x0803294C)) return;
    spawnBannerProc3291C(0x12, 0x0803295C, 0x08032959);
}

/// Spawn banner proc variant `0x13` at X from `0x08032970` (`0x08032960`).
pub fn func_08032960() callconv(.c) void {
    if (!abi.enter(0x08032960)) return;
    spawnBannerProc3291C(0x13, 0x08032970, 0x0803296D);
}

/// Spawn banner proc variant `0x14` at X from `0x08032984` (`0x08032974`).
pub fn func_08032974() callconv(.c) void {
    if (!abi.enter(0x08032974)) return;
    spawnBannerProc3291C(0x14, 0x08032984, 0x08032981);
}

/// End UI panel proc `0x08033238` (`0x0803322C`).
pub fn func_0803322C() callconv(.c) void {
    if (!abi.enter(0x0803322C)) return;
    endProcPool(0x08033238, 0x08033235);
}

/// Spawn `0x0828_C1BC` proc with default coordinates `(0x64, 0x48)` and ID `0x64` (`0x08033384`).
pub fn func_08033384() callconv(.c) void {
    if (!abi.enter(0x08033384)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803339C);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0803338F)) return;
    abi.fetches(9);
    abi.write16(rt.r[0] +% 0x22, 0x64);
    abi.write16(rt.r[0] +% 0x1E, 0x64);
    abi.write16(rt.r[0] +% 0x20, 0x48);
    abi.popReturn();
}

/// End `0x0828_C1BC` UI proc (`0x080333A0`).
pub fn func_080333A0() callconv(.c) void {
    if (!abi.enter(0x080333A0)) return;
    endProcPool(0x080333AC, 0x080333A9);
}

/// Emit 4-byte command `0x38` with active slot & zero payload (`0x080335F4`).
pub fn func_080335F4() callconv(.c) void {
    if (!abi.enter(0x080335F4)) return;
    sendPacket4(0x38, 0x08033614, 0x08033618, null, 0x0803360F);
}

/// End `0x0828_C21C` UI proc (`0x0803361C`).
pub fn func_0803361C() callconv(.c) void {
    if (!abi.enter(0x0803361C)) return;
    endProcPool(0x08033628, 0x08033625);
}

/// Play/queue UI banner effect `0x54` at signed `i16(arg0 + 48)` with priority `3` (`0x0803385C`).
pub fn func_0803385C() callconv(.c) void {
    if (!abi.enter(0x0803385C)) return;
    abi.fetches(13);
    abi.pushLr();
    const y_off: u16 = @truncate(rt.r[0] +% 0x30);
    rt.r[1] = @bitCast(abi.signExtend16(y_off));
    abi.setRegNz(&rt.r[0], 0x54);
    abi.setRegNz(&rt.r[2], 3);
    if (!abi.call(func_08020CDC, 0x08033873)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x0828_C54C` proc (`0x080338E8`).
pub fn func_080338E8() callconv(.c) void {
    if (!abi.enter(0x080338E8)) return;
    spawnProcZero(0x080338F8, 0x080338F3);
}

/// Spawn `0x0828_C5C4` proc (`0x08034008`).
pub fn func_08034008() callconv(.c) void {
    if (!abi.enter(0x08034008)) return;
    spawnProcZero(0x08034018, 0x08034013);
}

/// End `0x0828_C5C4` proc (`0x0803401C`).
pub fn func_0803401C() callconv(.c) void {
    if (!abi.enter(0x0803401C)) return;
    endProcPool(0x08034028, 0x08034025);
}

/// Spawn `0x0828_C2C4` UI overlay proc (`0x0803470C`).
pub fn func_0803470C() callconv(.c) void {
    if (!abi.enter(0x0803470C)) return;
    spawnProcZero(0x0803471C, 0x08034717);
}

/// Return `1` if `0x0803473C` proc is currently running, else `0` (`0x08034720`).
pub fn func_08034720() callconv(.c) void {
    if (!abi.enter(0x08034720)) return;
    checkProcActive(0x0803473C, 0x08034729);
}

/// Spawn `0x0828_C79C` UI overlay proc (`0x08034740`).
pub fn func_08034740() callconv(.c) void {
    if (!abi.enter(0x08034740)) return;
    spawnProcZero(0x08034750, 0x0803474B);
}

/// Return `1` if `0x0828_C79C` proc is currently running, else `0` (`0x08034754`).
pub fn func_08034754() callconv(.c) void {
    if (!abi.enter(0x08034754)) return;
    checkProcActive(0x08034770, 0x0803475D);
}

/// Spawn `0x0828_C974` UI overlay proc (`0x08034774`).
pub fn func_08034774() callconv(.c) void {
    if (!abi.enter(0x08034774)) return;
    spawnProcZero(0x08034784, 0x0803477F);
}

/// Return `1` if `0x0828_C974` proc is currently running, else `0` (`0x08034788`).
pub fn func_08034788() callconv(.c) void {
    if (!abi.enter(0x08034788)) return;
    checkProcActive(0x080347A4, 0x08034791);
}

/// Spawn `0x080347B8` UI overlay proc (`0x080347A8`).
pub fn func_080347A8() callconv(.c) void {
    if (!abi.enter(0x080347A8)) return;
    spawnProcZero(0x080347B8, 0x080347B3);
}

fn callUI18400Pool(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(ptr_ref);
    if (!abi.call(low_peel_6.func_08018400, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn callMenuAction353A8(comptime mode: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], mode);
    if (!abi.call(turn.func_080353A8, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Forward 5-arg `(r0, u16 r1..r3, u16 [sp+0])` UI widget draw to `0x08019424` (`0x080193C0`).
pub fn func_080193C0() callconv(.c) void {
    if (!abi.enter(0x080193C0)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    rt.r[4] = abi.read32(rt.r[13] +% 0xC) & 0xFFFF;
    rt.r[1] &= 0xFFFF;
    rt.r[2] &= 0xFFFF;
    rt.r[3] &= 0xFFFF;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(low_peel_14.func_08019424, 0x080193DD)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Resolve UI text resource `0x0802C66C` via `0x08018400` (`0x0802C660`).
pub fn func_0802C660() callconv(.c) void {
    if (!abi.enter(0x0802C660)) return;
    callUI18400Pool(0x0802C66C, 0x0802C669);
}

/// Resolve UI string `0x0802C67C` via `0x080183C0` (`0x0802C670`).
pub fn func_0802C670() callconv(.c) void {
    if (!abi.enter(0x0802C670)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0802C67C);
    if (!abi.call(low_peel_6.func_080183C0, 0x0802C679)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x0802C6B0` proc and clear HUD flag bit `2` at `*(0x0802C6B4) + 1` (`0x0802C694`).
pub fn func_0802C694() callconv(.c) void {
    if (!abi.enter(0x0802C694)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0802C6B0);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0802C69F)) return;
    abi.fetches(10);
    const dst = abi.read32(0x0802C6B4) +% 1;
    abi.write8(dst, abi.read8(dst) & ~@as(u8, 2));
    abi.popReturn();
}

/// Dispatch UI menu mode `1` via `0x080353A8` (`0x08037FC4`).
pub fn func_08037FC4() callconv(.c) void {
    if (!abi.enter(0x08037FC4)) return;
    callMenuAction353A8(1, 0x08037FCD);
}

/// Close/reset active menu panel via `0x08035804` (`0x08037FD0`).
pub fn func_08037FD0() callconv(.c) void {
    if (!abi.enter(0x08037FD0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state_mod.func_08035804, 0x08037FD7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch UI menu mode `0` via `0x080353A8` (`0x08037FDC`).
pub fn func_08037FDC() callconv(.c) void {
    if (!abi.enter(0x08037FDC)) return;
    callMenuAction353A8(0, 0x08037FE5);
}

/// Dispatch UI menu mode `1` via `0x080353A8` (`0x08037FE8`).
pub fn func_08037FE8() callconv(.c) void {
    if (!abi.enter(0x08037FE8)) return;
    callMenuAction353A8(1, 0x08037FF1);
}

/// Dispatch UI menu mode `2` via `0x080353A8` (`0x08037FF4`).
pub fn func_08037FF4() callconv(.c) void {
    if (!abi.enter(0x08037FF4)) return;
    callMenuAction353A8(2, 0x08037FFD);
}

/// Resolve UI text resource `0x08038928` via `0x08018400` (`0x0803891C`).
pub fn func_0803891C() callconv(.c) void {
    if (!abi.enter(0x0803891C)) return;
    callUI18400Pool(0x08038928, 0x08038925);
}

/// Refresh tactical HUD via `0x08019608` (`0x080389DC`).
pub fn func_080389DC() callconv(.c) void {
    if (!abi.enter(0x080389DC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc_mod.func_08019608, 0x080389E3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Return `1` if `0x08038C40` proc is active, else `0` (`0x08038C24`).
pub fn func_08038C24() callconv(.c) void {
    if (!abi.enter(0x08038C24)) return;
    checkProcActive(0x08038C40, 0x08038C2D);
}

/// Spawn `0x080397B4` overlay proc storing `u16(r0)` at `+0x1E` (`0x0803979C`).
pub fn func_0803979C() callconv(.c) void {
    if (!abi.enter(0x0803979C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFFFF;
    rt.r[0] = abi.read32(0x080397B4);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x080397AD)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// End `0x08039A30` UI proc (`0x08039A24`).
pub fn func_08039A24() callconv(.c) void {
    if (!abi.enter(0x08039A24)) return;
    endProcPool(0x08039A30, 0x08039A2D);
}

/// Spawn `0x08039EFC` UI proc (`0x08039EEC`).
pub fn func_08039EEC() callconv(.c) void {
    if (!abi.enter(0x08039EEC)) return;
    spawnProcZero(0x08039EFC, 0x08039EF7);
}

/// Spawn `0x0803A660` UI proc (`0x0803A650`).
pub fn func_0803A650() callconv(.c) void {
    if (!abi.enter(0x0803A650)) return;
    spawnProcZero(0x0803A660, 0x0803A65B);
}

/// Spawn `0x0803BC44` overlay proc storing `u8(r0)` at `+0x20` (`0x0803BC2C`).
pub fn func_0803BC2C() callconv(.c) void {
    if (!abi.enter(0x0803BC2C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFF;
    rt.r[0] = abi.read32(0x0803BC44);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0803BC3D)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Return `1` if `0x0803BD70` proc is active, else `0` (`0x0803BD54`).
pub fn func_0803BD54() callconv(.c) void {
    if (!abi.enter(0x0803BD54)) return;
    checkProcActive(0x0803BD70, 0x0803BD5D);
}

fn callUIProc31E0(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn callUIWindow11060(
    comptime mode_val: ?u8,
    comptime mode_ref: ?u32,
    comptime a0_ref: u32,
    comptime a1_ref: u32,
    comptime a2_ref: u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(if (mode_val != null) 11 else 8);
    abi.pushLr();
    if (mode_val) |m| {
        abi.write8(abi.read32(mode_ref.?) +% 1, m);
    }
    rt.r[0] = abi.read32(a0_ref);
    rt.r[1] = abi.read32(a1_ref);
    rt.r[2] = abi.read32(a2_ref);
    if (!abi.call(proc_mod.func_08011060, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn queryUI13BA0(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    if (!abi.call(proc_mod.func_08013BA0, ret_addr)) return;
    abi.fetches(6);
    rt.r[0] &= 0xFF;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn callUIStep3DD24(comptime step: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], step);
    if (!abi.call(low_peel_8.func_0803DD24, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Queue overlay callback `0x0803C828` with arg `1` via `0x08015824` (`0x0803C818`).
pub fn func_0803C818() callconv(.c) void {
    if (!abi.enter(0x0803C818)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803C828);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_6.func_08015824, 0x0803C823)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Return `1` if `0x0803D034` UI proc is active, else `0` (`0x0803D018`).
pub fn func_0803D018() callconv(.c) void {
    if (!abi.enter(0x0803D018)) return;
    checkProcActive(0x0803D034, 0x0803D021);
}

/// Spawn `0x0803D2C0` UI proc (`0x0803D2B0`).
pub fn func_0803D2B0() callconv(.c) void {
    if (!abi.enter(0x0803D2B0)) return;
    spawnProcZero(0x0803D2C0, 0x0803D2BB);
}

/// Dispatch UI palette/panel init `0x0801B478` (`0x0803D2CC`).
pub fn func_0803D2CC() callconv(.c) void {
    if (!abi.enter(0x0803D2CC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_10.func_0801B478, 0x0803D2D3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch UI palette/panel cleanup `0x0801B4F8` (`0x0803D2D8`).
pub fn func_0803D2D8() callconv(.c) void {
    if (!abi.enter(0x0803D2D8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_6.func_0801B4F8, 0x0803D2DF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x0803D44C` UI proc (`0x0803D43C`).
pub fn func_0803D43C() callconv(.c) void {
    if (!abi.enter(0x0803D43C)) return;
    spawnProcZero(0x0803D44C, 0x0803D447);
}

/// End `0x0803D4CC` UI proc (`0x0803D4C0`).
pub fn func_0803D4C0() callconv(.c) void {
    if (!abi.enter(0x0803D4C0)) return;
    endProcPool(0x0803D4CC, 0x0803D4C9);
}

/// Return `1` if `0x0803D4EC` UI proc is active, else `0` (`0x0803D4D0`).
pub fn func_0803D4D0() callconv(.c) void {
    if (!abi.enter(0x0803D4D0)) return;
    checkProcActive(0x0803D4EC, 0x0803D4D9);
}

/// Clear `[0x0803D584]` flag byte and configure menu via `0x08048AA4(..., 6)` (`0x0803D570`).
pub fn func_0803D570() callconv(.c) void {
    if (!abi.enter(0x0803D570)) return;
    abi.fetches(9);
    abi.pushLr();
    const ptr = abi.read32(0x0803D584);
    abi.write8(ptr, 0);
    rt.r[0] = ptr;
    abi.setRegNz(&rt.r[1], 6);
    if (!abi.call(func_08048AA4, 0x0803D57F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn indexed proc `0x0803D614` via `0x080131E0` (`0x0803D604`).
pub fn func_0803D604() callconv(.c) void {
    if (!abi.enter(0x0803D604)) return;
    callUIProc31E0(0x0803D614, 0x0803D60F);
}

/// End `0x0803D624` UI proc (`0x0803D618`).
pub fn func_0803D618() callconv(.c) void {
    if (!abi.enter(0x0803D618)) return;
    endProcPool(0x0803D624, 0x0803D621);
}

/// Spawn `0x0803DB10` UI proc (`0x0803DB00`).
pub fn func_0803DB00() callconv(.c) void {
    if (!abi.enter(0x0803DB00)) return;
    spawnProcZero(0x0803DB10, 0x0803DB0B);
}

/// Query byte proc flag `0x0803DB24` via `0x08013BA0` (`0x0803DB14`).
pub fn func_0803DB14() callconv(.c) void {
    if (!abi.enter(0x0803DB14)) return;
    queryUI13BA0(0x0803DB24, 0x0803DB1D);
}

/// Spawn `0x0803DB38` UI proc (`0x0803DB28`).
pub fn func_0803DB28() callconv(.c) void {
    if (!abi.enter(0x0803DB28)) return;
    spawnProcZero(0x0803DB38, 0x0803DB33);
}

/// Query byte proc flag `0x0803DB4C` via `0x08013BA0` (`0x0803DB3C`).
pub fn func_0803DB3C() callconv(.c) void {
    if (!abi.enter(0x0803DB3C)) return;
    queryUI13BA0(0x0803DB4C, 0x0803DB45);
}

/// Spawn `0x0803DB7C` UI proc (`0x0803DB6C`).
pub fn func_0803DB6C() callconv(.c) void {
    if (!abi.enter(0x0803DB6C)) return;
    spawnProcZero(0x0803DB7C, 0x0803DB77);
}

/// Open/draw UI window preset `0x0803DBD4..0x0803DBDC` (`0x0803DBC4`).
pub fn func_0803DBC4() callconv(.c) void {
    if (!abi.enter(0x0803DBC4)) return;
    callUIWindow11060(null, null, 0x0803DBD4, 0x0803DBD8, 0x0803DBDC, 0x0803DBD1);
}

/// Spawn `0x0803DC10` UI proc (`0x0803DC00`).
pub fn func_0803DC00() callconv(.c) void {
    if (!abi.enter(0x0803DC00)) return;
    spawnProcZero(0x0803DC10, 0x0803DC0B);
}

/// Dispatch UI panel mode `1` via `0x0803DD24` (`0x0803DC14`).
pub fn func_0803DC14() callconv(.c) void {
    if (!abi.enter(0x0803DC14)) return;
    callUIStep3DD24(1, 0x0803DC1D);
}

/// Dispatch UI panel mode `2` via `0x0803DD24` (`0x0803DC20`).
pub fn func_0803DC20() callconv(.c) void {
    if (!abi.enter(0x0803DC20)) return;
    callUIStep3DD24(2, 0x0803DC29);
}

/// Dispatch UI panel mode `3` via `0x0803DD24` (`0x0803DC2C`).
pub fn func_0803DC2C() callconv(.c) void {
    if (!abi.enter(0x0803DC2C)) return;
    callUIStep3DD24(3, 0x0803DC35);
}

/// Dispatch UI panel mode `4` via `0x0803DD24` (`0x0803DC38`).
pub fn func_0803DC38() callconv(.c) void {
    if (!abi.enter(0x0803DC38)) return;
    callUIStep3DD24(4, 0x0803DC41);
}

/// Set UI window mode byte `3` and open window `0x0803DC60..0x0803DC68` (`0x0803DC44`).
pub fn func_0803DC44() callconv(.c) void {
    if (!abi.enter(0x0803DC44)) return;
    callUIWindow11060(3, 0x0803DC5C, 0x0803DC60, 0x0803DC64, 0x0803DC68, 0x0803DC57);
}

/// Trigger UI helper `0x0806A3A0` (`0x0803DD94`).
pub fn func_0803DD94() callconv(.c) void {
    if (!abi.enter(0x0803DD94)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0806A3A0, 0x0803DD9B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set UI window mode byte `4` and open window `0x0803DDBC..0x0803DDC4` (`0x0803DDA0`).
pub fn func_0803DDA0() callconv(.c) void {
    if (!abi.enter(0x0803DDA0)) return;
    callUIWindow11060(4, 0x0803DDB8, 0x0803DDBC, 0x0803DDC0, 0x0803DDC4, 0x0803DDB3);
}

/// Set UI window mode byte `4` and open window `0x0803DDE4..0x0803DDEC` (`0x0803DDC8`).
pub fn func_0803DDC8() callconv(.c) void {
    if (!abi.enter(0x0803DDC8)) return;
    callUIWindow11060(4, 0x0803DDE0, 0x0803DDE4, 0x0803DDE8, 0x0803DDEC, 0x0803DDDB);
}

/// Trigger UI helper `0x0804DA34` (`0x0803DDF0`).
pub fn func_0803DDF0() callconv(.c) void {
    if (!abi.enter(0x0803DDF0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0804DA34, 0x0803DDF7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set mode byte `2` at `*(0x0803DE20)+1` and spawn `0x0803DE24` proc (`0x0803DE0C`).
pub fn func_0803DE0C() callconv(.c) void {
    if (!abi.enter(0x0803DE0C)) return;
    abi.fetches(10);
    abi.pushLr();
    abi.write8(abi.read32(0x0803DE20) +% 1, 2);
    rt.r[0] = abi.read32(0x0803DE24);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0803DE1D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x0803E934` UI proc (`0x0803E924`).
pub fn func_0803E924() callconv(.c) void {
    if (!abi.enter(0x0803E924)) return;
    spawnProcZero(0x0803E934, 0x0803E92F);
}

/// Return `1` if `0x0803E954` UI proc is active, else `0` (`0x0803E938`).
pub fn func_0803E938() callconv(.c) void {
    if (!abi.enter(0x0803E938)) return;
    checkProcActive(0x0803E954, 0x0803E941);
}

/// Dispatch slot entry `u8(r0)` (stride `24`) callback pair `(+0x10, 1, +0x0C)` via `0x0807B454` (`0x0803EE30`).
pub fn func_0803EE30() callconv(.c) void {
    if (!abi.enter(0x0803EE30)) return;
    abi.fetches(19);
    abi.pushLr();
    const base = abi.read32(0x0803EE58);
    const entry = base +% ((rt.r[0] & 0xFF) * 24);
    rt.r[0] = abi.read32(entry +% 0x10);
    abi.setRegNz(&rt.r[1], 1);
    rt.r[2] = abi.read32(entry +% 0xC);
    if (!abi.call(tail_low.func_0807B454, 0x0803EE53)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Return `1` if `0x0803FBD0` UI proc is active, else `0` (`0x0803FBB4`).
pub fn func_0803FBB4() callconv(.c) void {
    if (!abi.enter(0x0803FBB4)) return;
    checkProcActive(0x0803FBD0, 0x0803FBBD);
}

/// Spawn `0x08040178` UI proc (`0x08040168`).
pub fn func_08040168() callconv(.c) void {
    if (!abi.enter(0x08040168)) return;
    spawnProcZero(0x08040178, 0x08040173);
}

/// Spawn `0x08040AFC` UI proc (`0x08040AEC`).
pub fn func_08040AEC() callconv(.c) void {
    if (!abi.enter(0x08040AEC)) return;
    spawnProcZero(0x08040AFC, 0x08040AF7);
}

/// Trigger transition via `0x08010C18` with `(0x08040B1C, 0x08040B20, 0, 0, stack: 0x08040B24)` (`0x08040B00`).
pub fn func_08040B00() callconv(.c) void {
    if (!abi.enter(0x08040B00)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    rt.r[0] = abi.read32(0x08040B1C);
    rt.r[1] = abi.read32(0x08040B20);
    abi.write32(rt.r[13], abi.read32(0x08040B24));
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x08040B15)) return;
    abi.fetches(5);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x08041F0C` UI proc (`0x08041EFC`).
pub fn func_08041EFC() callconv(.c) void {
    if (!abi.enter(0x08041EFC)) return;
    spawnProcZero(0x08041F0C, 0x08041F07);
}

/// Reset hardware audio/display state and apply blend preset `(0xF, 6)` (`0x08042B28`).
pub fn func_08042B28() callconv(.c) void {
    if (!abi.enter(0x08042B28)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x08042B2F)) return;
    abi.fetches(27);
    const reg = abi.read32(0x08042B60);
    abi.write8(reg, @truncate((abi.read8(reg) & 0x3F) | 0x44));
    abi.write8(reg +% 1, abi.read8(reg +% 1) | 0x1A);
    abi.write16(abi.read32(0x08042B64), 0xF);
    abi.write16(abi.read32(0x08042B68), 6);
    abi.popReturn();
}

fn callUIProc320C(comptime def_ref: u32, comptime mode: u32, comptime clear_flag_ref: ?u32, comptime ret_addr: u32) void {
    abi.fetches(if (clear_flag_ref != null) 9 else 7);
    abi.pushLr();
    if (clear_flag_ref) |flag_ref| {
        abi.write8(abi.read32(flag_ref) +% 1, 0);
    }
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], mode);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn allocProcWorkBuf(comptime slot_ref: u32, comptime byte_size: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(slot_ref);
    abi.setRegNz(&rt.r[0], byte_size);
    if (!abi.call(low_peel_3.func_08012D8C, ret_addr)) return;

    abi.fetches(6);
    abi.write32(rt.r[4], rt.r[0]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn freeProcWorkBuf(comptime slot_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(abi.read32(slot_ref));
    if (!abi.call(low_peel_3.func_08012E14, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn applyBlendSceneSetup(
    comptime reg_ref: u32,
    comptime bldcnt_ref: u32,
    comptime bldy_ref: u32,
    comptime mode_bits: u8,
    comptime fetches_after: u32,
) void {
    abi.fetches(fetches_after);
    const dispcnt = abi.read32(reg_ref);
    abi.write8(dispcnt, (abi.read8(dispcnt) & 0x3F) | mode_bits);
    abi.write8(dispcnt +% 1, abi.read8(dispcnt +% 1) | 0x18);
    rt.r[1] = abi.read32(bldcnt_ref);
    abi.write16(rt.r[1], 0xF);
    rt.r[2] = dispcnt;
    rt.r[1] = abi.read32(bldy_ref);
    abi.setRegNz(&rt.r[0], 6);
    abi.write16(rt.r[1], 6);
}

fn callUI18400Direct(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(ptr_ref);
    if (!abi.call(low_peel_6.func_08018400, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x08044E7C` UI proc (`0x08044E6C`).
pub fn func_08044E6C() callconv(.c) void {
    if (!abi.enter(0x08044E6C)) return;
    callUIProc320C(0x08044E7C, 1, null, 0x08044E77);
}

/// End `0x08044E8C` UI proc (`0x08044E80`).
pub fn func_08044E80() callconv(.c) void {
    if (!abi.enter(0x08044E80)) return;
    endProcPool(0x08044E8C, 0x08044E89);
}

/// Spawn `0x08044EA0` UI proc at priority `0x7E` (`0x08044E90`).
pub fn func_08044E90() callconv(.c) void {
    if (!abi.enter(0x08044E90)) return;
    callUIProc320C(0x08044EA0, 0x7E, null, 0x08044E9B);
}

/// Spawn `0x08044EB4` UI proc at priority `0x7F` (`0x08044EA4`).
pub fn func_08044EA4() callconv(.c) void {
    if (!abi.enter(0x08044EA4)) return;
    callUIProc320C(0x08044EB4, 0x7F, null, 0x08044EAF);
}

/// Spawn `0x08045084` UI proc (`0x08045074`).
pub fn func_08045074() callconv(.c) void {
    if (!abi.enter(0x08045074)) return;
    spawnProcZero(0x08045084, 0x0804507F);
}

/// Trigger UI helper `0x08020D14(2)` (`0x08045568`).
pub fn func_08045568() callconv(.c) void {
    if (!abi.enter(0x08045568)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 2);
    if (!abi.call(map.func_08020D14, 0x08045571)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Invoke `0x08045308` with state bytes `[0x080459BC]` and `[0x080459C0]` (`0x080459A8`).
pub fn func_080459A8() callconv(.c) void {
    if (!abi.enter(0x080459A8)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x080459BC));
    rt.r[1] = abi.read8(abi.read32(0x080459C0));
    if (!abi.call(low_peel_15.func_08045308, 0x080459B7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset UI/unit panel state via `0x0801B8D4(0)` (`0x08045A0C`).
pub fn func_08045A0C() callconv(.c) void {
    if (!abi.enter(0x08045A0C)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.lookupUnitRecordCall(0x08045A15)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// End `0x08045A24` UI proc (`0x08045A18`).
pub fn func_08045A18() callconv(.c) void {
    if (!abi.enter(0x08045A18)) return;
    endProcPool(0x08045A24, 0x08045A21);
}

/// Reset UI/unit panel state via `0x0801B8D4(0)` (`0x08046DAC`).
pub fn func_08046DAC() callconv(.c) void {
    if (!abi.enter(0x08046DAC)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.lookupUnitRecordCall(0x08046DB5)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x08046DFC` UI proc (`0x08046DEC`).
pub fn func_08046DEC() callconv(.c) void {
    if (!abi.enter(0x08046DEC)) return;
    spawnProcZero(0x08046DFC, 0x08046DF7);
}

/// Store `u16(r0)` at `*(0x080471C0)+0x2A` and dispatch table entry `0x080471C4[r0]` via `0x08018400` (`0x080471A4`).
pub fn func_080471A4() callconv(.c) void {
    if (!abi.enter(0x080471A4)) return;
    abi.fetches(14);
    abi.pushLr();
    const idx = rt.r[0] & 0xFFFF;
    rt.r[1] = abi.read32(abi.read32(0x080471C0));
    abi.write16(rt.r[1] +% 0x2A, @truncate(idx));
    rt.r[1] = abi.read32(0x080471C4);
    rt.r[0] = abi.read32(rt.r[1] +% (idx << 2));
    if (!abi.call(low_peel_6.func_08018400, 0x080471BD)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch table entry `0x0804720C[u16(r0)]` via `0x08018400` (`0x080471F8`).
pub fn func_080471F8() callconv(.c) void {
    if (!abi.enter(0x080471F8)) return;
    abi.fetches(10);
    abi.pushLr();
    const idx_off = ((rt.r[0] & 0xFFFF) << 16) >> 14;
    rt.r[1] = abi.read32(0x0804720C);
    rt.r[0] = abi.read32(rt.r[1] +% idx_off);
    if (!abi.call(low_peel_6.func_08018400, 0x08047209)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset hardware audio/display state and apply blend preset `(0x42, 0x18, 0xF, 6)` (`0x0804723C`).
pub fn func_0804723C() callconv(.c) void {
    if (!abi.enter(0x0804723C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x08047243)) return;
    applyBlendSceneSetup(0x08047270, 0x08047274, 0x08047278, 0x42, 25);
    abi.popReturn();
}

/// Dispatch UI callback `0x08047584` via `0x08018400` (`0x08047578`).
pub fn func_08047578() callconv(.c) void {
    if (!abi.enter(0x08047578)) return;
    callUI18400Direct(0x08047584, 0x08047581);
}

/// Spawn `0x080478D8` UI proc (`0x080478C8`).
pub fn func_080478C8() callconv(.c) void {
    if (!abi.enter(0x080478C8)) return;
    spawnProcZero(0x080478D8, 0x080478D3);
}

/// End `0x080478E8` UI proc (`0x080478DC`).
pub fn func_080478DC() callconv(.c) void {
    if (!abi.enter(0x080478DC)) return;
    endProcPool(0x080478E8, 0x080478E5);
}

/// Spawn `0x080487B0` UI proc (`0x080487A0`).
pub fn func_080487A0() callconv(.c) void {
    if (!abi.enter(0x080487A0)) return;
    spawnProcZero(0x080487B0, 0x080487AB);
}

/// Dispatch indexed callback `0x080487D0[*(0x080487D4)+0x5C]` via `0x08018400` (`0x080487B4`).
pub fn func_080487B4() callconv(.c) void {
    if (!abi.enter(0x080487B4)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[1] = abi.read32(0x080487D0);
    const idx = abi.read8(abi.read32(abi.read32(0x080487D4)) +% 0x5C);
    rt.r[0] = abi.read32(rt.r[1] +% (idx << 2));
    if (!abi.call(low_peel_6.func_08018400, 0x080487CB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch UI callback `0x08048810` via `0x08018400` (`0x08048804`).
pub fn func_08048804() callconv(.c) void {
    if (!abi.enter(0x08048804)) return;
    callUI18400Direct(0x08048810, 0x0804880D);
}

/// Allocate `0x6C`-byte UI buffer into `[0x08048AA0]` (`0x08048A8C`).
pub fn func_08048A8C() callconv(.c) void {
    if (!abi.enter(0x08048A8C)) return;
    allocProcWorkBuf(0x08048AA0, 0x6C, 0x08048A97);
}

/// Release UI buffer `[0x08048B3C]` (`0x08048B2C`).
pub fn func_08048B2C() callconv(.c) void {
    if (!abi.enter(0x08048B2C)) return;
    freeProcWorkBuf(0x08048B3C, 0x08048B37);
}

/// Return `1` if `i8(func_08013B70(0x08048B5C)) != -1`, else `0` (`0x08048B40`).
pub fn func_08048B40() callconv(.c) void {
    if (!abi.enter(0x08048B40)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08048B5C);
    if (!proc_mod.allocProcSlotCall(0x08048B49)) return;

    abi.fetches(11);
    const inverted: u32 = @bitCast(~abi.signExtend8(@truncate(rt.r[0])));
    var neg_inv: u32 = undefined;
    rt.cpuSub(&neg_inv, 0, inverted, true);
    const res = (neg_inv | inverted) >> 31;
    rt.cpuAdd(&rt.r[0], res, 0, true);
    rt.r[1] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

/// Clear flag `[0x08048B74]+1` and spawn `0x08048B78` UI proc (`0x08048B60`).
pub fn func_08048B60() callconv(.c) void {
    if (!abi.enter(0x08048B60)) return;
    callUIProc320C(0x08048B78, 0, 0x08048B74, 0x08048B6F);
}

/// Spawn indexed proc `0x0804921C` via `0x080131E0` (`0x0804920C`).
pub fn func_0804920C() callconv(.c) void {
    if (!abi.enter(0x0804920C)) return;
    callUIProc31E0(0x0804921C, 0x08049217);
}

/// Allocate `0x24`-byte UI buffer into `[0x080495A8]` (`0x08049594`).
pub fn func_08049594() callconv(.c) void {
    if (!abi.enter(0x08049594)) return;
    allocProcWorkBuf(0x080495A8, 0x24, 0x0804959F);
}

/// Release UI buffer `[0x080495BC]` (`0x080495AC`).
pub fn func_080495AC() callconv(.c) void {
    if (!abi.enter(0x080495AC)) return;
    freeProcWorkBuf(0x080495BC, 0x080495B7);
}

/// Release UI buffer `[0x080498C0]` (`0x080498B0`).
pub fn func_080498B0() callconv(.c) void {
    if (!abi.enter(0x080498B0)) return;
    freeProcWorkBuf(0x080498C0, 0x080498BB);
}

/// Set flag word `*(0x08049E1C)+0x50 = 0x40` and reset via `0x0804A400(0)` (`0x08049E08`).
pub fn func_08049E08() callconv(.c) void {
    if (!abi.enter(0x08049E08)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[1] = abi.read32(abi.read32(0x08049E1C));
    abi.write32(rt.r[1] +% 0x50, 0x40);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_8.func_0804A400, 0x08049E19)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload selected `0x7F`-masked UI graphics table entry via `0x080122D8` (`0x0804A1A8`).
pub fn func_0804A1A8() callconv(.c) void {
    if (!abi.enter(0x0804A1A8)) return;
    abi.fetches(29);
    abi.pushLr();
    rt.r[13] -%= 8;
    rt.r[2] = abi.read32(0x0804A1E4);
    const tbl = abi.read32(0x0804A1E8);
    const st = abi.read32(abi.read32(0x0804A1EC));
    const idx = abi.read8(st +% 0x30 +% abi.read8(st +% 0x2F)) & 0x7F;
    rt.r[3] = abi.read32(tbl +% (idx << 2));
    abi.write32(rt.r[13], 0x3000);
    abi.write32(rt.r[13] +% 4, 0x100);
    abi.setRegNz(&rt.r[0], 2);
    abi.setRegNz(&rt.r[1], 0xE);
    if (!abi.call(sprite_anim.func_080122D8, 0x0804A1DF)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}

/// Reset hardware audio/display state and apply blend preset `(0x46, 0x18, 0xF, 6)` (`0x0804A3BC`).
pub fn func_0804A3BC() callconv(.c) void {
    if (!abi.enter(0x0804A3BC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x0804A3C3)) return;
    applyBlendSceneSetup(0x0804A3F4, 0x0804A3F8, 0x0804A3FC, 0x46, 27);
    abi.popReturn();
}

/// Spawn `0x0804B41C` UI proc (`0x0804B40C`).
pub fn func_0804B40C() callconv(.c) void {
    if (!abi.enter(0x0804B40C)) return;
    spawnProcZero(0x0804B41C, 0x0804B417);
}

/// End `0x0804B42C` UI proc (`0x0804B420`).
pub fn func_0804B420() callconv(.c) void {
    if (!abi.enter(0x0804B420)) return;
    endProcPool(0x0804B42C, 0x0804B429);
}

/// Spawn `0x0804B450` UI proc (`0x0804B440`).
pub fn func_0804B440() callconv(.c) void {
    if (!abi.enter(0x0804B440)) return;
    spawnProcZero(0x0804B450, 0x0804B44B);
}

/// Dispatch UI callback `0x0804C1B4` via `0x08018400` (`0x0804C1A8`).
pub fn func_0804C1A8() callconv(.c) void {
    if (!abi.enter(0x0804C1A8)) return;
    callUI18400Direct(0x0804C1B4, 0x0804C1B1);
}

/// Clear byte `*(0x0804C23C)+0x33`, query `0x08049010`, and store result into `+0x34` (`0x0804C220`).
pub fn func_0804C220() callconv(.c) void {
    if (!abi.enter(0x0804C220)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(0x0804C23C);
    abi.write8(abi.read32(rt.r[4]) +% 0x33, 0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(func_08049010, 0x0804C231)) return;

    abi.fetches(7);
    rt.r[1] = abi.read32(rt.r[4]);
    abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x0804C5AC` UI proc (`0x0804C59C`).
pub fn func_0804C59C() callconv(.c) void {
    if (!abi.enter(0x0804C59C)) return;
    spawnProcZero(0x0804C5AC, 0x0804C5A7);
}

/// Allocate `0x40`-byte UI buffer into `[0x0804C618]` (`0x0804C604`).
pub fn func_0804C604() callconv(.c) void {
    if (!abi.enter(0x0804C604)) return;
    allocProcWorkBuf(0x0804C618, 0x40, 0x0804C60F);
}

/// Spawn `0x0804C64C` UI proc (`0x0804C63C`).
pub fn func_0804C63C() callconv(.c) void {
    if (!abi.enter(0x0804C63C)) return;
    spawnProcZero(0x0804C64C, 0x0804C647);
}

/// Release UI buffer `[0x0804C660]` (`0x0804C650`).
pub fn func_0804C650() callconv(.c) void {
    if (!abi.enter(0x0804C650)) return;
    freeProcWorkBuf(0x0804C660, 0x0804C65B);
}

/// Store `r0` at `*(0x0804C694) + [0x0804C698]` and forward `r0` to `0x08018400` (`0x0804C680`).
pub fn func_0804C680() callconv(.c) void {
    if (!abi.enter(0x0804C680)) return;
    abi.fetches(10);
    abi.pushLr();
    const base = abi.read32(abi.read32(0x0804C694));
    const off = abi.read32(0x0804C698);
    rt.r[2] = off;
    rt.cpuAdd(&rt.r[1], base, off, true);
    abi.write32(rt.r[1], rt.r[0]);
    if (!abi.call(low_peel_6.func_08018400, 0x0804C691)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn indexed proc `0x0804D994` via `0x080131E0` (`0x0804D984`).
pub fn func_0804D984() callconv(.c) void {
    if (!abi.enter(0x0804D984)) return;
    callUIProc31E0(0x0804D994, 0x0804D98F);
}

/// Spawn `0x0804DA44` UI proc (`0x0804DA34`).
pub fn func_0804DA34() callconv(.c) void {
    if (!abi.enter(0x0804DA34)) return;
    spawnProcZero(0x0804DA44, 0x0804DA3F);
}

/// Reset hardware audio/display state and apply blend preset `(0x44, 0x18, 0xF, 6)` (`0x0804DC68`).
pub fn func_0804DC68() callconv(.c) void {
    if (!abi.enter(0x0804DC68)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x0804DC6F)) return;
    applyBlendSceneSetup(0x0804DC9C, 0x0804DCA0, 0x0804DCA4, 0x44, 25);
    abi.popReturn();
}

/// Upload VRAM `0x0804E4F0..0x0804E4F4` (`0x2000` bytes) via `0x08010C18` and apply blend `(0x44, 0x18, 0xF, 6)` (`0x0804E4A8`).
pub fn func_0804E4A8() callconv(.c) void {
    if (!abi.enter(0x0804E4A8)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    rt.r[0] = abi.read32(0x0804E4F0);
    rt.r[1] = abi.read32(0x0804E4F4);
    abi.write32(rt.r[13], 0x2000);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x0804E4BF)) return;

    applyBlendSceneSetup(0x0804E4F8, 0x0804E4FC, 0x0804E500, 0x44, 26);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// End `0x0804F1F4` UI proc (`0x0804F1E8`).
pub fn func_0804F1E8() callconv(.c) void {
    if (!abi.enter(0x0804F1E8)) return;
    endProcPool(0x0804F1F4, 0x0804F1F1);
}

/// Close UI proc via `0x0804F7AC` and set `*(0x0804F6E4)+0x24 = 0xFF` (`0x0804F6D0`).
pub fn func_0804F6D0() callconv(.c) void {
    if (!abi.enter(0x0804F6D0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0804F7AC, 0x0804F6D7)) return;

    abi.fetches(8);
    rt.r[1] = abi.read32(abi.read32(0x0804F6E4));
    abi.setRegNz(&rt.r[0], 0xFF);
    abi.write16(rt.r[1] +% 0x24, 0xFF);
    abi.popReturn();
}

/// End `0x0804F7B8` UI proc (`0x0804F7AC`).
pub fn func_0804F7AC() callconv(.c) void {
    if (!abi.enter(0x0804F7AC)) return;
    endProcPool(0x0804F7B8, 0x0804F7B5);
}

/// End `0x0804F7C8` UI proc (`0x0804F7BC`).
pub fn func_0804F7BC() callconv(.c) void {
    if (!abi.enter(0x0804F7BC)) return;
    endProcPool(0x0804F7C8, 0x0804F7C5);
}

/// End `0x0804F7D8` UI proc (`0x0804F7CC`).
pub fn func_0804F7CC() callconv(.c) void {
    if (!abi.enter(0x0804F7CC)) return;
    endProcPool(0x0804F7D8, 0x0804F7D5);
}

/// Spawn `0x0804F7EC` UI proc at priority `0x7E` (`0x0804F7DC`).
pub fn func_0804F7DC() callconv(.c) void {
    if (!abi.enter(0x0804F7DC)) return;
    callUIProc320C(0x0804F7EC, 0x7E, null, 0x0804F7E7);
}

/// End `0x0804F7FC` UI proc (`0x0804F7F0`).
pub fn func_0804F7F0() callconv(.c) void {
    if (!abi.enter(0x0804F7F0)) return;
    endProcPool(0x0804F7FC, 0x0804F7F9);
}

fn callVoidForward(comptime target: fn () callconv(.c) void, comptime ret_addr: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(target, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn callUISet2ESpawn320C(comptime ptr_ref: u32, comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(11);
    abi.pushLr();
    rt.r[1] = abi.read32(abi.read32(ptr_ref)) +% 0x2E;
    abi.write8(rt.r[1], @truncate(rt.r[0]));
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn callUIMaskU16Step53368(comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFFFF;
    if (!abi.call(low_peel_8.func_08053368, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn callMenuMetric54BA8(comptime tbl_ref: u32, comptime idx_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(19);
    abi.pushLr();
    rt.r[3] = abi.read32(tbl_ref);
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(idx_ref))));
    const off = ((idx << 1) +% idx) << 5;
    rt.r[0] = abi.read16(off +% rt.r[3] +% 0x30);
    rt.r[1] = abi.read16(off +% (rt.r[3] +% 0x34));
    if (!abi.call(func_08054BA8, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn checkUIProc13B70Active(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    if (!abi.call(proc_mod.func_08013B70, ret_addr)) return;

    abi.fetches(11);
    const inverted: u32 = @bitCast(~abi.signExtend8(@truncate(rt.r[0])));
    var neg_inv: u32 = undefined;
    rt.cpuSub(&neg_inv, 0, inverted, true);
    const res = (neg_inv | inverted) >> 31;
    rt.cpuAdd(&rt.r[0], res, 0, true);
    rt.r[1] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

/// Release UI buffer `[0x0804F834]` (`0x0804F824`).
pub fn func_0804F824() callconv(.c) void {
    if (!abi.enter(0x0804F824)) return;
    freeProcWorkBuf(0x0804F834, 0x0804F82F);
}

/// Spawn `0x08050564` UI proc (`0x08050554`).
pub fn func_08050554() callconv(.c) void {
    if (!abi.enter(0x08050554)) return;
    spawnProcZero(0x08050564, 0x0805055F);
}

/// Spawn `0x08050630` UI proc (`0x08050620`).
pub fn func_08050620() callconv(.c) void {
    if (!abi.enter(0x08050620)) return;
    spawnProcZero(0x08050630, 0x0805062B);
}

/// Spawn `0x08050C80` UI proc (`0x08050C70`).
pub fn func_08050C70() callconv(.c) void {
    if (!abi.enter(0x08050C70)) return;
    spawnProcZero(0x08050C80, 0x08050C7B);
}

/// Spawn `0x08050EB0` UI proc (`0x08050EA0`).
pub fn func_08050EA0() callconv(.c) void {
    if (!abi.enter(0x08050EA0)) return;
    spawnProcZero(0x08050EB0, 0x08050EAB);
}

/// Spawn `0x08051884` UI proc (`0x08051874`).
pub fn func_08051874() callconv(.c) void {
    if (!abi.enter(0x08051874)) return;
    spawnProcZero(0x08051884, 0x0805187F);
}

/// Reset UI panel state via `0x0801B8D4(0)` and clear `[0x08051C38]` / `*(0x08051C3C)+0x2C` (`0x08051C1C`).
pub fn func_08051C1C() callconv(.c) void {
    if (!abi.enter(0x08051C1C)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.lookupUnitRecordCall(0x08051C25)) return;

    abi.fetches(11);
    abi.write8(abi.read32(0x08051C38), 0);
    rt.r[1] = abi.read32(abi.read32(0x08051C3C));
    abi.setRegNz(&rt.r[0], 0);
    abi.write16(rt.r[1] +% 0x2C, 0);
    abi.popReturn();
}

/// Store `u8(r0)` at `*(0x08051CF0)+0x2E` and spawn `0x08051CF4` UI proc (`0x08051CD8`).
pub fn func_08051CD8() callconv(.c) void {
    if (!abi.enter(0x08051CD8)) return;
    callUISet2ESpawn320C(0x08051CF0, 0x08051CF4, 0x08051CEB);
}

/// Store `u8(r0)` at `*(0x08051D10)+0x2E` and spawn `0x08051D14` UI proc (`0x08051CF8`).
pub fn func_08051CF8() callconv(.c) void {
    if (!abi.enter(0x08051CF8)) return;
    callUISet2ESpawn320C(0x08051D10, 0x08051D14, 0x08051D0B);
}

/// Spawn `0x080521FC` UI proc (`0x080521EC`).
pub fn func_080521EC() callconv(.c) void {
    if (!abi.enter(0x080521EC)) return;
    spawnProcZero(0x080521FC, 0x080521F7);
}

/// Spawn `0x0805222C` UI proc (`0x0805221C`).
pub fn func_0805221C() callconv(.c) void {
    if (!abi.enter(0x0805221C)) return;
    spawnProcZero(0x0805222C, 0x08052227);
}

/// Dispatch `u16(r0)` to `0x08053368` (`0x08053400`).
pub fn func_08053400() callconv(.c) void {
    if (!abi.enter(0x08053400)) return;
    callUIMaskU16Step53368(0x0805340B);
}

/// Dispatch `u16(r0)` to `0x08053368` (`0x08053410`).
pub fn func_08053410() callconv(.c) void {
    if (!abi.enter(0x08053410)) return;
    callUIMaskU16Step53368(0x0805341B);
}

/// Select item `u16(r0)`, copy table word `[0x08053518][r0]` into `[0x08053514]`, and dispatch `0x08053368` (`0x080534F0`).
pub fn func_080534F0() callconv(.c) void {
    if (!abi.enter(0x080534F0)) return;
    abi.fetches(15);
    abi.pushLr();
    const id = rt.r[0] & 0xFFFF;
    rt.r[0] = id;
    abi.write16(abi.read32(0x08053510), @truncate(id));
    rt.r[3] = abi.read32(0x08053514);
    rt.r[2] = abi.read32(0x08053518);
    rt.r[1] = abi.read16((id << 1) +% rt.r[2]);
    abi.write16(rt.r[3], @truncate(rt.r[1]));
    if (!abi.call(low_peel_8.func_08053368, 0x0805350B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch `0x60`-strided UI entry `(+0x30, +0x34)` via `0x08054BA8` (`0x08054840`).
pub fn func_08054840() callconv(.c) void {
    if (!abi.enter(0x08054840)) return;
    callMenuMetric54BA8(0x08054868, 0x0805486C, 0x08054863);
}

/// Dispatch `0x60`-strided UI entry `(+0x30, +0x34)` via `0x08054BA8` (`0x08055260`).
pub fn func_08055260() callconv(.c) void {
    if (!abi.enter(0x08055260)) return;
    callMenuMetric54BA8(0x08055288, 0x0805528C, 0x08055283);
}

/// Forward masked `(u16 r0, u16 r1, u16 r2)` to `0x080573B4` (`0x0805739C`).
pub fn func_0805739C() callconv(.c) void {
    if (!abi.enter(0x0805739C)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[0] &= 0xFFFF;
    rt.r[1] &= 0xFFFF;
    rt.r[2] &= 0xFFFF;
    if (!abi.call(unit.func_080573B4, 0x080573AF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Trigger UI action `0x08059E6C` (`0x08059E44`).
pub fn func_08059E44() callconv(.c) void {
    if (!abi.enter(0x08059E44)) return;
    callVoidForward(low_peel_8.func_08059E6C, 0x08059E4B);
}

/// Trigger UI action `0x0805A198` (`0x08059FFC`).
pub fn func_08059FFC() callconv(.c) void {
    if (!abi.enter(0x08059FFC)) return;
    callVoidForward(low_peel_16.func_0805A198, 0x0805A003);
}

/// Forward `u16(r0)` to `0x0805A5C4` (`0x0805A5B4`).
pub fn func_0805A5B4() callconv(.c) void {
    if (!abi.enter(0x0805A5B4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFFFF;
    if (!abi.call(low_peel_8.func_0805A5C4, 0x0805A5BF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Trigger UI action `0x08061DA0` (`0x08064900`).
pub fn func_08064900() callconv(.c) void {
    if (!abi.enter(0x08064900)) return;
    callVoidForward(ai.clearAiUnitAssignedFlags, 0x08064907);
}

/// Trigger UI action `0x08066040` (`0x08064C88`).
pub fn func_08064C88() callconv(.c) void {
    if (!abi.enter(0x08064C88)) return;
    callVoidForward(ai_actions.advanceAiUnitByState, 0x08064C8F);
}

/// Clear `[0x0806A3BC]` UI counters, set `[0x0806A3C0]+1 = 4`, and spawn `0x0806A3C4` proc (`0x0806A3A0`).
pub fn func_0806A3A0() callconv(.c) void {
    if (!abi.enter(0x0806A3A0)) return;
    abi.fetches(14);
    abi.pushLr();
    const st = abi.read32(0x0806A3BC);
    abi.write8(st, 0);
    abi.write16(st +% 2, 0);
    abi.write8(abi.read32(0x0806A3C0) +% 1, 4);
    rt.r[0] = abi.read32(0x0806A3C4);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x0806A3B9)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Return `1` if `i8(func_08013B70(0x0806A3E4)) != -1`, else `0` (`0x0806A3C8`).
pub fn func_0806A3C8() callconv(.c) void {
    if (!abi.enter(0x0806A3C8)) return;
    checkUIProc13B70Active(0x0806A3E4, 0x0806A3D1);
}

/// Pass `(u16 r0+0x24, u16 r0+0x28)` to `0x08049998` (`0x0806A8B4`).
pub fn func_0806A8B4() callconv(.c) void {
    if (!abi.enter(0x0806A8B4)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[2] = abi.read16(rt.r[0] +% 0x24);
    rt.r[1] = abi.read16(rt.r[0] +% 0x28);
    rt.r[0] = rt.r[2];
    if (!abi.call(low_peel_12.func_08049998, 0x0806A8C1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x0806A8E0` UI proc and record `(r1, r2, r0)` at `+0x24/+0x28/+0x2C` (`0x0806A8C4`).
pub fn func_0806A8C4() callconv(.c) void {
    if (!abi.enter(0x0806A8C4)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[6] = rt.r[0];
    rt.r[4] = rt.r[1];
    rt.r[5] = rt.r[2];
    rt.r[0] = abi.read32(0x0806A8E0);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x0806A8D5)) return;

    abi.fetches(8);
    abi.write32(rt.r[0] +% 0x24, rt.r[4]);
    abi.write32(rt.r[0] +% 0x28, rt.r[5]);
    abi.write32(rt.r[0] +% 0x2C, rt.r[6]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// End `0x0806A8F0` UI proc (`0x0806A8E4`).
pub fn func_0806A8E4() callconv(.c) void {
    if (!abi.enter(0x0806A8E4)) return;
    endProcPool(0x0806A8F0, 0x0806A8ED);
}

/// Spawn `0x0806BB18` overlay proc linked to parent `r0`, initializing table ptr `+0x3C` and timer `+0x44 = 8` (`0x0806BADC`).
pub fn func_0806BADC() callconv(.c) void {
    if (!abi.enter(0x0806BADC)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0806BB18);
    abi.setRegNz(&rt.r[1], 5);
    if (!proc_mod.spawnProcCall(0x0806BAE9)) return;

    abi.fetches(26);
    const proc_ptr = rt.r[0];
    rt.r[3] = proc_ptr;
    abi.write32(proc_ptr +% 0x20, rt.r[4]);
    abi.write16(proc_ptr +% 0x44, 8);
    rt.r[4] = rt.r[4] +% 0x46;
    const key: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[4])));
    rt.r[1] = abi.read32(0x0806BB1C);
    abi.write32(proc_ptr +% 0x3C, abi.read32(rt.r[1] +% (key << 2)));
    abi.write16(proc_ptr +% 0x40, 0);
    rt.r[0] = key;
    rt.r[2] = 0;
    abi.setRegNz(&rt.r[5], 0);
    abi.write32(proc_ptr +% 0x2C, key);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x0806BB5C` overlay proc storing parent `r0` at `+0x20` (`0x0806BB48`).
pub fn func_0806BB48() callconv(.c) void {
    if (!abi.enter(0x0806BB48)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0806BB5C);
    abi.setRegNz(&rt.r[1], 6);
    if (!proc_mod.spawnProcCall(0x0806BB55)) return;

    abi.fetches(6);
    abi.write32(rt.r[0] +% 0x20, rt.r[4]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Set UI proc timers `(r0+0x1C = 1, r0+0x44 = 0x10)` and signal `0x08013BD0([0x0806BD34])` (`0x0806BD1C`).
pub fn func_0806BD1C() callconv(.c) void {
    if (!abi.enter(0x0806BD1C)) return;
    abi.fetches(12);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x1C, 1);
    abi.write16(rt.r[0] +% 0x44, 0x10);
    rt.r[1] = 0x10;
    rt.r[0] = abi.read8(abi.read32(0x0806BD34));
    if (!proc_mod.clearProcSlotCall(0x0806BD31)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Load shifted offset `i16([0x0806BDBC][i16(r0+0x46)]) << 11` to `r0+0x2C`, zero `+0x44`, and signal `0x08013BD0` (`0x0806BD90`).
pub fn func_0806BD90() callconv(.c) void {
    if (!abi.enter(0x0806BD90)) return;
    abi.fetches(21);
    abi.pushLr();
    const key: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[0] +% 0x46)));
    const val: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x0806BDBC) +% (key << 1))));
    rt.r[2] = 0;
    rt.r[1] = val << 11;
    abi.write32(rt.r[0] +% 0x2C, rt.r[1]);
    abi.write16(rt.r[0] +% 0x44, 0);
    rt.r[0] = abi.read8(abi.read32(0x0806BDC0));
    if (!proc_mod.clearProcSlotCall(0x0806BDB7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Return `1` if `i8(func_08013B70(0x0806C278)) != -1`, else `0` (`0x0806C25C`).
pub fn func_0806C25C() callconv(.c) void {
    if (!abi.enter(0x0806C25C)) return;
    checkUIProc13B70Active(0x0806C278, 0x0806C265);
}

/// End `0x0806C374` UI proc (`0x0806C368`).
pub fn func_0806C368() callconv(.c) void {
    if (!abi.enter(0x0806C368)) return;
    endProcPool(0x0806C374, 0x0806C371);
}

/// Spawn `0x0806C93C` UI proc at priority `1` (`0x0806C92C`).
pub fn func_0806C92C() callconv(.c) void {
    if (!abi.enter(0x0806C92C)) return;
    callUIProc320C(0x0806C93C, 1, null, 0x0806C937);
}

/// Return `1` if `i8(func_08013B70(0x0806C95C)) != -1`, else `0` (`0x0806C940`).
pub fn func_0806C940() callconv(.c) void {
    if (!abi.enter(0x0806C940)) return;
    checkUIProc13B70Active(0x0806C95C, 0x0806C949);
}

/// Look up `u16([0x0806C978]+0xAC + [0x0806C97C][2]*2)` and dispatch to `0x08075808` (`0x0806C960`).
pub fn func_0806C960() callconv(.c) void {
    if (!abi.enter(0x0806C960)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x0806C978) +% 0xAC;
    const idx: u32 = abi.read8(abi.read32(0x0806C97C) +% 2);
    rt.r[1] = tbl;
    rt.r[0] = abi.read16(tbl +% (idx << 1));
    if (!abi.call(func_08075808, 0x0806C975)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Look up `u16([0x0806C998]+0xAC + [0x0806C99C][2]*2)` into `r1` and dispatch to `0x0806C6D8` (`0x0806C980`).
pub fn func_0806C980() callconv(.c) void {
    if (!abi.enter(0x0806C980)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x0806C998) +% 0xAC;
    const idx: u32 = abi.read8(abi.read32(0x0806C99C) +% 2);
    rt.r[2] = tbl;
    rt.r[1] = abi.read16(tbl +% (idx << 1));
    rt.r[0] = idx;
    if (!abi.call(low_peel_13.func_0806C6D8, 0x0806C995)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn callUI6CB50(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(ptr_ref);
    if (!abi.call(low_peel_5.func_0806CB50, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn callUI6CF28(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[1] = abi.read32(ptr_ref);
    if (!abi.call(low_peel_2.func_0806CF28, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn spawnProcOffsetSet1E(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 3);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;

    abi.fetches(11);
    abi.write32(rt.r[0] +% 0x28, 0x1E);
    abi.write32(rt.r[0] +% 0x2C, @bitCast(@as(i32, -1)));
    abi.write16(rt.r[0] +% 0x44, 0xE);
    rt.r[0] +%= 0x44;
    abi.setRegNz(&rt.r[1], 0xE);
    abi.popReturn();
}

fn setByteFlagSpawnUI320C(comptime flag_ref: u32, comptime flag_val: u8, comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(10);
    abi.pushLr();
    abi.write8(abi.read32(flag_ref), flag_val);
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 2);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn setUIWait114B0(comptime wait_neg: u32, comptime status_val: u16, comptime ret_addr: u32) void {
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = @as(u32, 0) -% wait_neg;
    if (!abi.call(low_peel_6.func_080114B0, ret_addr)) return;

    abi.fetches(8);
    rt.r[4] +%= 0x44;
    abi.setRegNz(&rt.r[0], status_val);
    abi.write16(rt.r[4], status_val);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x08042D98` UI proc (`0x08042D88`).
pub fn func_08042D88() callconv(.c) void {
    if (!abi.enter(0x08042D88)) return;
    spawnProcZero(0x08042D98, 0x08042D93);
}

/// Spawn `0x08042DE4` UI proc (`0x08042DD4`).
pub fn func_08042DD4() callconv(.c) void {
    if (!abi.enter(0x08042DD4)) return;
    spawnProcZero(0x08042DE4, 0x08042DDF);
}

/// Spawn `0x0806E2D0` UI proc and trigger `0x0806DE20` using parent `+0x28` and `+0x1C` (`0x0806E2B0`).
pub fn func_0806E2B0() callconv(.c) void {
    if (!abi.enter(0x0806E2B0)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0806E2D0);
    abi.setRegNz(&rt.r[1], 3);
    if (!proc_mod.spawnProcCall(0x0806E2BD)) return;

    abi.fetches(9);
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)))) +% 8;
    rt.r[2] = abi.read16(rt.r[4] +% 0x1C);
    rt.r[3] = rt.r[2] << 1;
    if (!abi.call(func_0806DE20, 0x0806E2CB)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x0806E948` UI proc with signed offsets `(0x1E, -1, 0xE)` (`0x0806E92C`).
pub fn func_0806E92C() callconv(.c) void {
    if (!abi.enter(0x0806E92C)) return;
    spawnProcOffsetSet1E(0x0806E948, 0x0806E937);
}

/// Dispatch `0x0806E958` via `0x0806CB50` (`0x0806E94C`).
pub fn func_0806E94C() callconv(.c) void {
    if (!abi.enter(0x0806E94C)) return;
    callUI6CB50(0x0806E958, 0x0806E955);
}

/// Dispatch `0x0806F194` via `0x0806CF28` (`0x0806F188`).
pub fn func_0806F188() callconv(.c) void {
    if (!abi.enter(0x0806F188)) return;
    callUI6CF28(0x0806F194, 0x0806F191);
}

/// Dispatch `0x0806F1A4` via `0x0806CF28` (`0x0806F198`).
pub fn func_0806F198() callconv(.c) void {
    if (!abi.enter(0x0806F198)) return;
    callUI6CF28(0x0806F1A4, 0x0806F1A1);
}

/// Dispatch `0x0806F434` via `0x0806CF28` (`0x0806F428`).
pub fn func_0806F428() callconv(.c) void {
    if (!abi.enter(0x0806F428)) return;
    callUI6CF28(0x0806F434, 0x0806F431);
}

/// Dispatch `0x0806F444` via `0x0806CF28` (`0x0806F438`).
pub fn func_0806F438() callconv(.c) void {
    if (!abi.enter(0x0806F438)) return;
    callUI6CF28(0x0806F444, 0x0806F441);
}

/// Spawn `0x0806F7C8` slot `r0` UI proc at `(r1, r2)` and register pointer/tag in `[0x0806F7CC]` (`0x0806F794`).
pub fn func_0806F794() callconv(.c) void {
    if (!abi.enter(0x0806F794)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[6] = rt.r[2];
    rt.r[0] = abi.read32(0x0806F7C8);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x0806F7A5)) return;

    abi.fetches(19);
    abi.write16(rt.r[0] +% 0x28, @truncate(rt.r[5]));
    abi.write16(rt.r[0] +% 0x2A, @truncate(rt.r[6]));
    abi.write16(rt.r[0] +% 0x1C, @truncate(rt.r[4]));
    const st = abi.read32(abi.read32(0x0806F7CC));
    rt.r[1] = st +% 0x78 +% (rt.r[4] << 2);
    abi.write32(rt.r[1], rt.r[0]);
    rt.r[2] = st +% 0x74 +% rt.r[4];
    abi.setRegNz(&rt.r[0], 0xFF);
    abi.write8(rt.r[2], 0xFF);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear `[0x08070280] = 0` and spawn `0x08070284` UI proc (`0x0807026C`).
pub fn func_0807026C() callconv(.c) void {
    if (!abi.enter(0x0807026C)) return;
    setByteFlagSpawnUI320C(0x08070280, 0, 0x08070284, 0x0807027D);
}

/// Set `[0x0807029C] = 1` and spawn `0x080702A0` UI proc (`0x08070288`).
pub fn func_08070288() callconv(.c) void {
    if (!abi.enter(0x08070288)) return;
    setByteFlagSpawnUI320C(0x0807029C, 1, 0x080702A0, 0x08070299);
}

/// Return `1` if `i8(func_08013B70(0x080702C0)) != -1`, else `0` (`0x080702A4`).
pub fn func_080702A4() callconv(.c) void {
    if (!abi.enter(0x080702A4)) return;
    checkUIProc13B70Active(0x080702C0, 0x080702AD);
}

/// Call `0x080114B0(-2)` and set `u16(r0+0x44) = 0x10` (`0x08070EB8`).
pub fn func_08070EB8() callconv(.c) void {
    if (!abi.enter(0x08070EB8)) return;
    setUIWait114B0(2, 0x10, 0x08070EC5);
}

/// Spawn `0x0807117C` UI proc at `(r0, r1, r2)` (`0x08071158`).
pub fn func_08071158() callconv(.c) void {
    if (!abi.enter(0x08071158)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[6] = rt.r[2];
    rt.r[0] = abi.read32(0x0807117C);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x08071169)) return;

    abi.fetches(11);
    abi.write32(rt.r[0] +% 0x24, rt.r[4]);
    abi.write32(rt.r[0] +% 0x28, rt.r[5]);
    rt.r[1] = abi.read32(0x08071180);
    abi.write32(rt.r[0] +% 0x3C, rt.r[1]);
    rt.r[0] +%= 0x40;
    abi.write16(rt.r[0], @truncate(rt.r[6]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x08071384` UI proc at `(r0, r1, r2, r3)` (`0x08071350`).
pub fn func_08071350() callconv(.c) void {
    if (!abi.enter(0x08071350)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[6] = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);

    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[6] = rt.r[2];
    rt.r[8] = rt.r[3];
    rt.r[0] = abi.read32(0x08071384);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x08071367)) return;

    abi.fetches(17);
    abi.write32(rt.r[0] +% 0x24, rt.r[4]);
    abi.write32(rt.r[0] +% 0x28, rt.r[5]);
    rt.r[1] = abi.read32(0x08071388);
    abi.write32(rt.r[0] +% 0x3C, rt.r[1]);
    abi.write16(rt.r[0] +% 0x40, @truncate(rt.r[6]));
    rt.r[0] +%= 0x46;
    rt.r[1] = rt.r[8];
    abi.write16(rt.r[0], @truncate(rt.r[1]));
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset UI screens via `0x0806CDD0(0)` and `0x0806CD78(0)` (`0x08072130`).
pub fn func_08072130() callconv(.c) void {
    if (!abi.enter(0x08072130)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_5.func_0806CDD0, 0x08072139)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_5.func_0806CD78, 0x0807213F)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Signal UI proc `[0x08073000]` via `0x08013BD0` (`0x08072FF0`).
pub fn func_08072FF0() callconv(.c) void {
    if (!abi.enter(0x08072FF0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x08073000));
    if (!proc_mod.clearProcSlotCall(0x08072FFB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set `u16(r0+0x44) = 0x20` and clear `0x0801163C(1)` (`0x0807388C`).
pub fn func_0807388C() callconv(.c) void {
    if (!abi.enter(0x0807388C)) return;
    abi.fetches(9);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x44, 0x20);
    abi.setRegNz(&rt.r[1], 0x20);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(low_peel_3.func_0801163C, 0x0807389B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch `0x08073B04` via `0x0806CB50` (`0x08073AF8`).
pub fn func_08073AF8() callconv(.c) void {
    if (!abi.enter(0x08073AF8)) return;
    callUI6CB50(0x08073B04, 0x08073B01);
}

/// Dismiss UI menu via `0x08075A90` and signal `[0x08073C64]` via `0x08013BD0` (`0x08073C50`).
pub fn func_08073C50() callconv(.c) void {
    if (!abi.enter(0x08073C50)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_08075A90, 0x08073C57)) return;

    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08073C64));
    if (!proc_mod.clearProcSlotCall(0x08073C5F)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Initialize audio via `0x0803D920`, clear `[0x08073CC0]`, and spawn `0x08073CC4` (`0x08073CA8`).
pub fn func_08073CA8() callconv(.c) void {
    if (!abi.enter(0x08073CA8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sound.func_0803D920, 0x08073CAF)) return;

    abi.fetches(9);
    abi.write8(abi.read32(0x08073CC0), 0);
    rt.r[0] = abi.read32(0x08073CC4);
    abi.setRegNz(&rt.r[1], 2);
    if (!proc_mod.spawnProcCall(0x08073CBD)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Return `1` if `i8(func_08013B70(0x08073CE4)) != -1`, else `0` (`0x08073CC8`).
pub fn func_08073CC8() callconv(.c) void {
    if (!abi.enter(0x08073CC8)) return;
    checkUIProc13B70Active(0x08073CE4, 0x08073CD1);
}

/// Reset UI via `0x0801163C(1)` and set `u16(r0+0x44) = 8` (`0x08073E6C`).
pub fn func_08073E6C() callconv(.c) void {
    if (!abi.enter(0x08073E6C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = rt.r[0];
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(low_peel_3.func_0801163C, 0x08073E77)) return;

    abi.fetches(8);
    rt.r[4] +%= 0x44;
    abi.setRegNz(&rt.r[0], 8);
    abi.write16(rt.r[4], 8);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Return `1` if `i8(func_08013B70(0x080742DC)) != -1`, else `0` (`0x080742C0`).
pub fn func_080742C0() callconv(.c) void {
    if (!abi.enter(0x080742C0)) return;
    checkUIProc13B70Active(0x080742DC, 0x080742C9);
}

/// Call `0x080114B0(-1)` and set `u16(r0+0x44) = 0x80` (`0x08074C34`).
pub fn func_08074C34() callconv(.c) void {
    if (!abi.enter(0x08074C34)) return;
    setUIWait114B0(1, 0x80, 0x08074C41);
}

/// Dispatch `0x08075190` via `0x0806CB50` (`0x08075184`).
pub fn func_08075184() callconv(.c) void {
    if (!abi.enter(0x08075184)) return;
    callUI6CB50(0x08075190, 0x0807518D);
}

/// Return `1` if `i8(func_08013B70(0x080754F0)) != -1`, else `0` (`0x080754D4`).
pub fn func_080754D4() callconv(.c) void {
    if (!abi.enter(0x080754D4)) return;
    checkUIProc13B70Active(0x080754F0, 0x080754DD);
}

/// Fade screen via `0x080113E8([0x08075570], 9, 1, 1)` and zero `r0+0x1C/+0x44` (`0x08075550`).
pub fn func_08075550() callconv(.c) void {
    if (!abi.enter(0x08075550)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x08075570);
    abi.setRegNz(&rt.r[1], 9);
    abi.setRegNz(&rt.r[2], 1);
    abi.setRegNz(&rt.r[3], 1);
    if (!abi.call(low_peel_10.func_080113E8, 0x08075561)) return;

    abi.fetches(9);
    abi.setRegNz(&rt.r[0], 0);
    abi.write16(rt.r[4] +% 0x1C, 0);
    rt.r[4] +%= 0x44;
    abi.write16(rt.r[4], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Call `0x080114B0(-1)` and set `u16(r0+0x44) = 0x20` (`0x08075914`).
pub fn func_08075914() callconv(.c) void {
    if (!abi.enter(0x08075914)) return;
    setUIWait114B0(1, 0x20, 0x08075921);
}

/// Clear `u16([0x08075AA4]) = 0` and spawn `0x08075AA8` UI proc (`0x08075A90`).
pub fn func_08075A90() callconv(.c) void {
    if (!abi.enter(0x08075A90)) return;
    abi.fetches(10);
    abi.pushLr();
    abi.write16(abi.read32(0x08075AA4), 0);
    rt.r[0] = abi.read32(0x08075AA8);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x08075AA1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Return `1` if `i8(func_08013B70(0x08075AC8)) != -1`, else `0` (`0x08075AAC`).
pub fn func_08075AAC() callconv(.c) void {
    if (!abi.enter(0x08075AAC)) return;
    checkUIProc13B70Active(0x08075AC8, 0x08075AB5);
}

/// Spawn `0x08076930` UI proc with signed offsets `(0x1E, -1, 0xE)` (`0x08076914`).
pub fn func_08076914() callconv(.c) void {
    if (!abi.enter(0x08076914)) return;
    spawnProcOffsetSet1E(0x08076930, 0x0807691F);
}

/// Dispatch `0x08076940` via `0x0806CB50` (`0x08076934`).
pub fn func_08076934() callconv(.c) void {
    if (!abi.enter(0x08076934)) return;
    callUI6CB50(0x08076940, 0x0807693D);
}

/// Forward UI close via `0x0806A8E4` (`0x0807753C`).
pub fn func_0807753C() callconv(.c) void {
    if (!abi.enter(0x0807753C)) return;
    callVoidForward(func_0806A8E4, 0x08077543);
}

/// Clear `[0x0807755C] = 0` and spawn `0x08077560` UI proc (`0x08077548`).
pub fn func_08077548() callconv(.c) void {
    if (!abi.enter(0x08077548)) return;
    setByteFlagSpawnUI320C(0x0807755C, 0, 0x08077560, 0x08077559);
}

/// Set `[0x08077578] = 1` and spawn `0x0807757C` UI proc (`0x08077564`).
pub fn func_08077564() callconv(.c) void {
    if (!abi.enter(0x08077564)) return;
    setByteFlagSpawnUI320C(0x08077578, 1, 0x0807757C, 0x08077575);
}

/// Return `1` if `i8(func_08013B70(0x0807759C)) != -1`, else `0` (`0x08077580`).
pub fn func_08077580() callconv(.c) void {
    if (!abi.enter(0x08077580)) return;
    checkUIProc13B70Active(0x0807759C, 0x08077589);
}

fn popReturnR1Ui() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn setBgPrioritiesAndSync(
    comptime r0_ref: u32,
    comptime r1_ref: u32,
    comptime r2_ref: u32,
    comptime r3_ref: u32,
    comptime bg1_prio: u8,
    comptime bg2_prio: u8,
    comptime ret1: u32,
    comptime ret2: u32,
) void {
    abi.fetches(30);
    abi.pushLr();
    const mask: u8 = ~@as(u8, 3);
    const p0 = abi.read32(r0_ref);
    abi.write8(p0, abi.read8(p0) & mask);
    const p1 = abi.read32(r1_ref);
    abi.write8(p1, (abi.read8(p1) & mask) | bg1_prio);
    const p2 = abi.read32(r2_ref);
    const old_b2 = abi.read8(p2);
    abi.write8(p2, (old_b2 & mask) | bg2_prio);
    const p3 = abi.read32(r3_ref);
    const old_b3 = abi.read8(p3);
    abi.write8(p3, old_b3 | 3);
    rt.r[1] = p3;
    rt.r[2] = old_b3;
    rt.r[3] = old_b2;
    abi.setRegNz(&rt.r[0], old_b3 | 3);
    if (!abi.call(hw.clearWindowShadows, ret1)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_3.func_080104D4, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn setActiveCursorModeAndNotify(comptime flag: u32, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const id = rt.r[0] & 0xFF;
    rt.updateNz(id);
    rt.r[4] = id;
    rt.r[0] = id;
    if (!abi.call(func_08026118, ret1)) return;
    abi.fetches(6);
    rt.r[0] = id;
    abi.setRegNz(&rt.r[1], flag);
    if (!abi.call(battle.launchCombatResolution, ret2)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn sumDualMapChecks(comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_arg = rt.r[0];
    rt.r[5] = saved_arg;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(unit.resupplyUnitAmmo, ret1)) return;

    abi.fetches(7);
    const first_res = rt.r[0];
    rt.r[4] = first_res;
    rt.r[0] = saved_arg;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(unit.resupplyUnitFuel, ret2)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], first_res +% rt.r[0]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnR1Ui();
}

fn syncUi25C70AndSpawn(comptime proc_ref: u32, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.collectAttackTargetsInRange, ret1)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear 4 UI dialogue tilemap entries (`0x174`) and cursor tiles, then finish via `0x0807B44C` (`0x0801862C`).
pub fn func_0801862C() callconv(.c) void {
    if (!abi.enter(0x0801862C)) return;
    abi.fetches(32);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const obj = rt.r[0];
    const base = abi.read32(obj +% 0x18);
    const blank: u16 = 0xBA << 1;
    abi.write16(base, blank);
    abi.write16(base +% 0x40, blank);
    abi.write16(base +% 8, blank);
    abi.write16(base +% 0x48, blank);

    const row = @as(u32, @bitCast(abi.signExtend16(abi.read16(obj +% 0x1E)))) << 3;
    const t0: u16 = @truncate(abi.read32(0x08018670));
    const t1: u16 = @truncate(abi.read32(0x08018674));
    abi.write16(base +% row, t0);
    abi.write16(base +% row +% 0x40, t1);
    rt.r[4] = abi.read32(0x08018670);
    rt.r[0] = abi.read32(obj +% 0x2C);
    if (!abi.call(tail_low.func_0807B44C, 0x08018669)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload dialogue portrait tiles `0x08012A68` and redraw window via `func_0801862C` (`0x08018678`).
pub fn func_08018678() callconv(.c) void {
    if (!abi.enter(0x08018678)) return;
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;
    const obj = rt.r[0];
    rt.r[4] = obj;
    const param = (@as(u32, abi.read8(abi.read32(0x080186A8))) << 28) >> 16;
    abi.write32(rt.r[13], param);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = abi.read32(obj +% 0x18);
    rt.r[3] = abi.read32(0x080186A4);
    if (!sprite_anim.spawnSpriteAnimCall(0x08018697)) return;

    abi.fetches(5);
    rt.r[0] = obj;
    if (!abi.call(func_0801862C, 0x0801869D)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Set cursor state `[0x08018C38] + 1..2 = (r1, r2)`, play transition `0x08035220`, bind `r0` after `0x08018400` (`0x08018C1C`).
pub fn func_08018C1C() callconv(.c) void {
    if (!abi.enter(0x08018C1C)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved = rt.r[0];
    rt.r[4] = saved;
    const dst = abi.read32(0x08018C38);
    abi.write8(dst +% 1, @truncate(rt.r[1]));
    abi.write8(dst +% 2, @truncate(rt.r[2]));
    if (!abi.call(state_mod.func_08035220, 0x08018C2B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08018C3C);
    if (!abi.call(low_peel_6.func_08018400, 0x08018C31)) return;

    abi.fetches(6);
    abi.write32(rt.r[0] +% 0x14, saved);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Store callback/state `r0` at `[0x08018CB0]` (`0x08018CA8`).
pub fn func_08018CA8() callconv(.c) void {
    if (!abi.enter(0x08018CA8)) return;
    abi.fetches(5);
    const dst = abi.read32(0x08018CB0);
    abi.write32(dst, rt.r[0]);
    rt.r[1] = dst;
    abi.retLr();
}

/// Initialize overlay via `0x08019168`, clear tilebox `0x08010C70`, and bind layer `2` (`0x08019194`).
pub fn func_08019194() callconv(.c) void {
    if (!abi.enter(0x08019194)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 8;
    if (!abi.call(map.func_08019168, 0x0801919D)) return;

    abi.fetches(12);
    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, abi.read32(0x080191C0));
    rt.r[0] = abi.read32(0x080191BC);
    rt.r[1] = 0;
    rt.r[2] = 0;
    abi.setRegNz(&rt.r[3], 0x20);
    if (!hw.fillTileRectCall(0x080191B1)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 2);
    if (!abi.call(low_peel_1.func_080117EC, 0x080191B7)) return;

    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}

/// Interpolate dialogue cursor field `+0x1E` and reposition via `func_08020CDC` (`0x08019208`).
pub fn func_08019208() callconv(.c) void {
    if (!abi.enter(0x08019208)) return;
    abi.fetches(31);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const obj = rt.r[0];
    const base_v = abi.read16(obj +% 0x26);
    const delta = @as(u32, @bitCast(abi.signExtend16(abi.read16(obj +% 0x22))));
    const target_s: u32 = @bitCast(abi.signExtend16(@truncate(base_v +% 0x10 +% (delta << 5))));
    const cur_s: u32 = @bitCast(abi.signExtend16(abi.read16(obj +% 0x1E)));
    const sum: u32 = target_s +% cur_s;
    const avg: u32 = (sum +% (sum >> 31)) >> 1;
    abi.write16(obj +% 0x1E, @truncate(avg));

    const arg0: u32 = @bitCast(abi.signExtend16(abi.read16(obj +% 0x24)));
    const arg1: u32 = @bitCast(abi.signExtend16(@truncate(base_v +% (delta << 4))));
    rt.r[0] = arg0;
    rt.r[1] = arg1;
    abi.setRegNz(&rt.r[2], 3);
    rt.r[3] = delta << 4;
    rt.r[4] = 0x22;
    if (!abi.call(func_08020CDC, 0x08019243)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset HUD sprites `0x08018E38` and configure BG priority order via `func_080220F8` (`0x080198FC`).
pub fn func_080198FC() callconv(.c) void {
    if (!abi.enter(0x080198FC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_1.func_08018E38, 0x08019903)) return;
    abi.fetches(4);
    if (!abi.call(func_080220F8, 0x08019907)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Scroll BG window `0x0802C11C` vertically and horizontally from pair `[0x0801F054]` (`0x0801F034`).
pub fn func_0801F034() callconv(.c) void {
    if (!abi.enter(0x0801F034)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const pair = abi.read32(0x0801F054);
    rt.r[4] = pair;
    abi.setRegNz(&rt.r[0], 0xD0);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = abi.read16(pair);
    if (!abi.call(battle.drawHudAltDecimalDigits, 0x0801F043)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0xE0);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = abi.read16(pair +% 2);
    if (!abi.call(battle.drawHudAltDecimalDigits, 0x0801F04D)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA UI palette `0x0800FFA8([0x08020374], [0x08020378], 0x20)` and refresh tile state `0x0801990C` (`0x0802035C`).
pub fn func_0802035C() callconv(.c) void {
    if (!abi.enter(0x0802035C)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08020374);
    rt.r[1] = abi.read32(0x08020378);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.enqueueOrCopyAbiCall(0x08020369)) return;
    abi.fetches(6);
    rt.r[0] = abi.read16(abi.read32(0x0802037C));
    if (!abi.call(low_peel_6.func_0801990C, 0x08020371)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Project world/tile coords `(r0, r1, r2)` via `0x08020B7C` and apply via `0x08020B48` (`0x08020CDC`).
pub fn func_08020CDC() callconv(.c) void {
    if (!abi.enter(0x08020CDC)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const a2: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[2])));
    const out_y = rt.r[13] +% 6;
    const out_x = rt.r[13] +% 4;
    abi.write32(rt.r[13], out_y);
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    rt.r[2] = a2;
    rt.r[3] = out_x;
    rt.r[4] = a2;
    rt.r[5] = out_y;
    if (!abi.call(map.easeCursorPxTowards, 0x08020CFD)) return;

    abi.fetches(12);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(out_x)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(out_y)));
    rt.r[2] = a2;
    if (!abi.call(map.drawMapCursorIfMenuInactive, 0x08020D0D)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Set BG priorities `(0, 1, 2, 3)` and commit DISPCNT/WIN via `0x080104B0`/`0x080104D4` (`0x08021F78`).
pub fn func_08021F78() callconv(.c) void {
    if (!abi.enter(0x08021F78)) return;
    setBgPrioritiesAndSync(0x08021FB8, 0x08021FBC, 0x08021FC0, 0x08021FC4, 1, 2, 0x08021FB1, 0x08021FB5);
}

/// Set BG priorities `(0, 2, 1, 3)` and commit DISPCNT/WIN via `0x080104B0`/`0x080104D4` (`0x080220F8`).
pub fn func_080220F8() callconv(.c) void {
    if (!abi.enter(0x080220F8)) return;
    setBgPrioritiesAndSync(0x08022138, 0x0802213C, 0x08022140, 0x08022144, 2, 1, 0x08022131, 0x08022135);
}

/// Set BG priorities `(0, 2, 1, 3)` (variant B) and commit DISPCNT/WIN via `0x080104B0`/`0x080104D4` (`0x080221D0`).
pub fn func_080221D0() callconv(.c) void {
    if (!abi.enter(0x080221D0)) return;
    setBgPrioritiesAndSync(0x08022210, 0x08022214, 0x08022218, 0x0802221C, 2, 1, 0x08022209, 0x0802220D);
}

/// Clear/reset UI panel pair `[0x080238C8]` and `[0x080238CC]` via `0x080238B0` (`0x080238B4`).
pub fn func_080238B4() callconv(.c) void {
    if (!abi.enter(0x080238B4)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080238C8);
    if (!abi.call(battle.noopBattleHook, 0x080238BD)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080238CC);
    if (!abi.call(battle.noopBattleHook, 0x080238C3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Sync cursor `(x, y)` from `[0x0802613C]` into `*[0x08026138]` and refresh `0x08023EDC` (`0x08026118`).
pub fn func_08026118() callconv(.c) void {
    if (!abi.enter(0x08026118)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.clearUnitMovedFlags, 0x0802611F)) return;
    abi.fetches(12);
    const dst = abi.read32(abi.read32(0x08026138));
    const src = abi.read32(0x0802613C);
    abi.write8(dst +% 2, @truncate(abi.read16(src)));
    abi.write8(dst +% 3, @truncate(abi.read16(src +% 2)));
    if (!abi.call(map.refreshMapFogAndDisplay, 0x08026133)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Snap cursor and notify `0x0802CF04(u8(r0), 1)` (`0x08026140`).
pub fn func_08026140() callconv(.c) void {
    if (!abi.enter(0x08026140)) return;
    setActiveCursorModeAndNotify(1, 0x0802614D, 0x08026155);
}

/// Snap cursor and notify `0x0802CF04(u8(r0), 0)` (`0x0802615C`).
pub fn func_0802615C() callconv(.c) void {
    if (!abi.enter(0x0802615C)) return;
    setActiveCursorModeAndNotify(0, 0x08026169, 0x08026171);
}

/// Play confirm cue `0x6D`, update flag `0x080136A4(i8(*(*[0x08027618])+0xA), 1)`, attach handler `[0x0802761C]` (`0x080275EC`).
pub fn func_080275EC() callconv(.c) void {
    if (!abi.enter(0x080275EC)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved = rt.r[0];
    rt.r[4] = saved;
    if (!sound.playSfxCall(0x6D, 0x080275F7)) return;

    abi.fetches(10);
    const val: u32 = @bitCast(abi.signExtend8(abi.read8(abi.read32(abi.read32(0x08027618)) +% 0xA)));
    rt.r[0] = val;
    rt.updateNz(val);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_3.func_080136A4, 0x08027607)) return;

    abi.fetches(7);
    rt.r[1] = abi.read32(0x0802761C);
    abi.write32(saved +% 8, rt.r[1]);
    rt.r[0] = saved;
    if (!abi.call(tail_low.func_0807B450, 0x08027611)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down BG layers (`0x08011910`, `0x08011804`) and restore `(0, 2, 1, 3)` priority (`0x08027F30`).
pub fn func_08027F30() callconv(.c) void {
    if (!abi.enter(0x08027F30)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_3.func_08011910, 0x08027F37)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x08027F3B)) return;
    abi.fetches(4);
    if (!abi.call(func_080220F8, 0x08027F3F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Sum `0x08029C1C(r0, 0) + 0x08029CEC(r0, 0)` (`0x0802A064`).
pub fn func_0802A064() callconv(.c) void {
    if (!abi.enter(0x0802A064)) return;
    sumDualMapChecks(0x0802A06F, 0x0802A079);
}

/// Sum `0x08029C1C(r0, 0) + 0x08029CEC(r0, 0)` (duplicate callsite `0x0802A784`).
pub fn func_0802A784() callconv(.c) void {
    if (!abi.enter(0x0802A784)) return;
    sumDualMapChecks(0x0802A78F, 0x0802A799);
}

/// Render tile block via `0x0801B888` and upload `0x80`-byte palette via `0x0800FFA8` (`0x0802BCA8`).
pub fn func_0802BCA8() callconv(.c) void {
    if (!abi.enter(0x0802BCA8)) return;
    abi.fetches(24);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot_scaled = (rt.r[2] << 16) >> 14;
    rt.r[4] = slot_scaled;
    rt.r[5] = abi.read32(0x0802BCF0);
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(@truncate(rt.r[1])))) | 0x400;
    rt.r[2] = abi.read32(abi.read32(0x0802BCEC) +% 4);
    rt.r[3] = (slot_scaled | rt.r[5]) & 0xFFFF;
    rt.updateNz(rt.r[3]);
    if (!hw.drawDispatchCall(0x0802BCD5)) return;

    abi.fetches(10);
    rt.r[0] = abi.read32(0x0802BCF4);
    const pal_dst = (slot_scaled << 5) +% abi.read32(0x0802BCF8);
    rt.r[4] = pal_dst;
    rt.r[1] = pal_dst;
    abi.setRegNz(&rt.r[2], 0x80);
    if (!dma.enqueueOrCopyAbiCall(0x0802BCE5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Sync cursor `0x08025C70` and spawn UI proc `[0x0802C8AC]` (`0x0802C898`).
pub fn func_0802C898() callconv(.c) void {
    if (!abi.enter(0x0802C898)) return;
    syncUi25C70AndSpawn(0x0802C8AC, 0x0802C89F, 0x0802C8A7);
}

/// Sync cursor `0x08025C70` and spawn UI proc `[0x0802C8C4]` (`0x0802C8B0`).
pub fn func_0802C8B0() callconv(.c) void {
    if (!abi.enter(0x0802C8B0)) return;
    syncUi25C70AndSpawn(0x0802C8C4, 0x0802C8B7, 0x0802C8BF);
}

/// Refresh tactical overlay `0x08020D6C` and clear UI state `0x080381C4` (`0x0802C8C8`).
pub fn func_0802C8C8() callconv(.c) void {
    if (!abi.enter(0x0802C8C8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(map.func_08020D6C, 0x0802C8CF)) return;
    abi.fetches(4);
    if (!abi.call(campaign.func_080381C4, 0x0802C8D3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Finalize range display (`0x080237C0`, `0x08023EDC`), set flag `[0x0802C8F0] = 1`, sync via `0x08035230` (`0x0802C8D8`).
pub fn func_0802C8D8() callconv(.c) void {
    if (!abi.enter(0x0802C8D8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(battle.commitCombatOutcome, 0x0802C8DF)) return;
    abi.fetches(4);
    if (!abi.call(map.refreshMapFogAndDisplay, 0x0802C8E3)) return;
    abi.fetches(7);
    const dst = abi.read32(0x0802C8F0);
    abi.write8(dst, 1);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(turn.func_08035230, 0x0802C8ED)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn fillBoxWith174ThenSync(
    comptime call_first: fn () callconv(.c) void,
    comptime box_ref: u32,
    comptime sp0: u32,
    comptime a1: u32,
    comptime a2: u32,
    comptime a3: u32,
    comptime sync_41328: bool,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(if (sync_41328) 15 else 6);
    abi.pushLr();
    rt.r[13] -%= 8;
    if (!sync_41328) {
        if (!abi.call(call_first, r0)) return;
        abi.fetches(13);
    }
    abi.write32(rt.r[13], sp0);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = abi.read32(box_ref);
    abi.setRegNz(&rt.r[1], a1);
    abi.setRegNz(&rt.r[2], a2);
    abi.setRegNz(&rt.r[3], a3);
    if (!abi.call(hw.func_08010C70, if (sync_41328) r0 else r1)) return;
    if (sync_41328) {
        abi.fetches(4);
        if (!abi.call(call_first, r1)) return;
    }
    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011804, r2)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}

fn dmaPaletteAndResetPanel(
    comptime src1_ref: u32,
    comptime dst1_ref: u32,
    comptime src2_ref: ?u32,
    comptime dst2_ref: ?u32,
    comptime reset_ref: u32,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(if (src2_ref != null) 10 else 9);
    abi.pushLr();
    if (src2_ref != null) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[4]);
        rt.r[4] = @as(u32, 0x80) << 1;
    }
    rt.r[0] = abi.read32(src1_ref);
    rt.r[1] = abi.read32(dst1_ref);
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << 1);
    if (!abi.call(dma.copyAutoAbi, r0)) return;
    if (src2_ref) |s2| {
        abi.fetches(7);
        rt.r[0] = abi.read32(s2);
        rt.r[1] = abi.read32(dst2_ref.?);
        rt.r[2] = @as(u32, 0x80) << 1;
        if (!abi.call(dma.copyAutoAbi, r1)) return;
    }
    abi.fetches(5);
    rt.r[0] = abi.read32(reset_ref);
    if (!abi.call(low_peel_3.func_0800FC74, if (src2_ref != null) r2 else r1)) return;
    abi.fetches(if (src2_ref != null) 5 else 4);
    if (src2_ref != null) {
        rt.r[4] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    abi.popReturn();
}

fn clearPalAndDraw1B888(
    comptime clear_ref: u32,
    comptime tbl2_ref: u32,
    comptime tbl3_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
) void {
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const x_u16 = rt.r[0] & 0xFFFF;
    const y_u16 = rt.r[1] & 0xFFFF;
    rt.r[4] = x_u16;
    rt.r[5] = y_u16;
    rt.r[0] = abi.read32(clear_ref);
    abi.setRegNz(&rt.r[1], @as(u32, 0x9C) << 2);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, ret1)) return;

    abi.fetches(12);
    rt.r[4] = @bitCast(abi.signExtend16(@truncate(x_u16)));
    rt.r[5] = @bitCast(abi.signExtend16(@truncate(y_u16)));
    rt.r[0] = rt.r[4];
    rt.r[1] = rt.r[5];
    rt.r[2] = abi.read32(tbl2_ref);
    rt.r[3] = abi.read32(tbl3_ref);
    if (!abi.call(hw.func_0801B888, ret2)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn spawnUiProcAndZeroArg(comptime proc_ref: u32, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const proc = abi.read32(proc_ref);
    rt.r[4] = proc;
    rt.r[0] = proc;
    if (!abi.call(low_peel_6.func_0801329C, ret1)) return;
    abi.fetches(6);
    rt.r[0] = proc;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret2)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn spawn48WindowWithMode(
    comptime flag_5c: u8,
    comptime proc_ref: u32,
    comptime mgr_ref: u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved = rt.r[0];
    const mode = rt.r[1] & 0xFF;
    rt.r[5] = saved;
    rt.r[4] = mode;
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;

    abi.fetches(23);
    const mgr = abi.read32(abi.read32(mgr_ref));
    abi.write8(mgr +% 0x5C, flag_5c);
    abi.write8(mgr +% 0x5E, @truncate(mode));
    abi.write8(mgr +% 0x5F, @truncate(mode << 1));
    abi.write8(mgr +% 0x60, @truncate(mode << 3));
    abi.write32(mgr +% 0x58, saved);
    rt.r[0] = mgr;
    rt.r[1] = mode << 1;
    rt.r[2] = abi.read32(mgr_ref);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn openOverlayTilemap4C7C0(
    comptime init_first_pal: bool,
    comptime pal_or_proc_ref: u32,
    comptime state_ref: u32,
    comptime tbl2_ref: u32,
    comptime off_ref: u32,
    comptime stack_flag: u32,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(if (init_first_pal) 9 else 7);
    abi.pushLr();
    rt.r[13] -%= 4;
    if (init_first_pal) {
        rt.r[0] = abi.read32(pal_or_proc_ref);
        abi.setRegNz(&rt.r[1], 0x80);
        abi.setRegNz(&rt.r[2], 0x20);
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, r0)) return;
    } else {
        rt.r[0] = abi.read32(pal_or_proc_ref);
        if (!abi.call(low_peel_6.func_0801329C, r0)) return;
    }

    abi.fetches(21);
    const st = abi.read32(abi.read32(state_ref));
    const sx = abi.read16(st +% 0x1E);
    const sy = abi.read16(st +% 0x20);
    const row_byte = ((@as(u32, sx -% sy) << 25) +% (@as(u32, 0xA0) << 19)) >> 24;
    abi.write32(rt.r[13], stack_flag);
    abi.setRegNz(&rt.r[0], 1);
    rt.r[1] = row_byte;
    rt.r[2] = abi.read32(tbl2_ref);
    rt.r[3] = abi.read8(sx +% abi.read32(off_ref));
    if (!abi.call(func_0804C7C0, r1)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011804, r2)) return;

    abi.fetches(5);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear War Room window region `(1, 11, 28, 8)` to `0x174` and commit `0x08041328` + `0x08011804` (`0x080416B8`).
pub fn func_080416B8() callconv(.c) void {
    if (!abi.enter(0x080416B8)) return;
    fillBoxWith174ThenSync(low_peel_12.func_08041328, 0x080416E0, 8, 1, 0xB, 0x1C, true, 0x080416D3, 0x080416D7, 0x080416DB);
}

/// Clear briefing window region `(1, 5, 15, 10)` to `0x174` after `0x080124D4` and commit `0x08011804` (`0x080420D0`).
pub fn func_080420D0() callconv(.c) void {
    if (!abi.enter(0x080420D0)) return;
    fillBoxWith174ThenSync(sprite_anim.func_080124D4, 0x080420F8, 0xA, 1, 5, 0xF, false, 0x080420D9, 0x080420EF, 0x080420F3);
}

/// Render War Room CO emblem slot `i8([*p+0x22] + [0x08042144])` via `0x080122D8` (`0x080420FC`).
pub fn func_080420FC() callconv(.c) void {
    if (!abi.enter(0x080420FC)) return;
    abi.fetches(29);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const st = abi.read32(abi.read32(0x08042148));
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(st +% 0x22)));
    const entry_id = abi.read8(idx +% abi.read32(0x08042144));
    const ptr = (entry_id *% 36) +% (abi.read32(0x08042140) +% 0xC);
    abi.write32(rt.r[13], @as(u32, 0xC0) << 6);
    abi.write32(rt.r[13] +% 4, @as(u32, 0x80) << 1);
    abi.setRegNz(&rt.r[0], 1);
    abi.setRegNz(&rt.r[1], 5);
    rt.r[2] = abi.read32(0x0804213C);
    rt.r[3] = abi.read32(ptr);
    rt.r[4] = entry_id;
    rt.r[5] = 0x22;
    if (!abi.call(sprite_anim.func_080122D8, 0x08042133)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw CO badge `0x080402D4` and upload CO unit palette `0x0801BEE4` to slot `r2 + 0x10` (`0x080422EC`).
pub fn func_080422EC() callconv(.c) void {
    if (!abi.enter(0x080422EC)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const pal_slot = rt.r[2] & 0xFFFF;
    const raw_co = rt.r[0];
    rt.r[4] = pal_slot;
    rt.r[5] = (raw_co << 16) >> 16;
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(raw_co)));
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    if (!abi.call(func_080402D4, 0x08042303)) return;

    abi.fetches(5);
    rt.r[0] = (raw_co << 16) >> 16;
    if (!abi.call(co.func_0801BEE4, 0x08042309)) return;

    abi.fetches(9);
    const dst_pal = ((pal_slot +% 0x10) << 21) >> 16;
    rt.r[4] = dst_pal;
    rt.r[1] = dst_pal;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08042317)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Look up CO info `0x08040310` for selection `[0x080427C4]` and render via `0x0801B888` (`0x0804278C`).
pub fn func_0804278C() callconv(.c) void {
    if (!abi.enter(0x0804278C)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st_slot = abi.read32(0x080427C4);
    rt.r[4] = st_slot;
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(st_slot) +% 0x22)));
    rt.r[0] = abi.read8(idx +% abi.read32(0x080427C0));
    if (!abi.call(campaign.func_08040310, 0x080427A1)) return;

    abi.fetches(14);
    const base_x = rt.r[0] +% 0x80 +% abi.read8(abi.read32(st_slot) +% 0x42);
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(base_x)));
    abi.setRegNz(&rt.r[1], 8);
    rt.r[2] = abi.read32(0x080427C8);
    rt.r[3] = abi.read32(0x080427CC);
    if (!hw.drawDispatchCall(0x080427B9)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA dual `0x100`-byte UI tilemaps and clear overlay `[0x08042E20]` (`0x08042DE8`).
pub fn func_08042DE8() callconv(.c) void {
    if (!abi.enter(0x08042DE8)) return;
    dmaPaletteAndResetPanel(0x08042E10, 0x08042E14, 0x08042E18, 0x08042E1C, 0x08042E20, 0x08042DF9, 0x08042E03, 0x08042E09);
}

/// Clear War Room BG layers (`0x0801193C`, `0x08011814`) around `0x0803942C` (`0x08043890`).
pub fn func_08043890() callconv(.c) void {
    if (!abi.enter(0x08043890)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_3.func_0801193C, 0x08043897)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x080438A8);
    rt.r[1] = abi.read32(0x080438AC);
    if (!abi.call(low_peel_8.func_0803942C, 0x0804389F)) return;
    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x080438A3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload cursor palette slice `[0x08043A70]` and draw `(x, y)` panel via `0x0801B888` (`0x08043A3C`).
pub fn func_08043A3C() callconv(.c) void {
    if (!abi.enter(0x08043A3C)) return;
    clearPalAndDraw1B888(0x08043A70, 0x08043A74, 0x08043A78, 0x08043A57, 0x08043A6B);
}

/// Clear status panel `0x08043C64(8, 0)` and flush `0x08011834` (`0x08043EF0`).
pub fn func_08043EF0() callconv(.c) void {
    if (!abi.enter(0x08043EF0)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 8);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(func_08043C64, 0x08043EFB)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011834, 0x08043EFF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Focus and spawn submenu proc `[0x08044350]` (`0x08044338`).
pub fn func_08044338() callconv(.c) void {
    if (!abi.enter(0x08044338)) return;
    spawnUiProcAndZeroArg(0x08044350, 0x08044343, 0x0804434B);
}

/// Sync display regs `0x080104B0`, configure window blend masks, and tag byte in `0x08044398..0x080443A8` (`0x08044354`).
pub fn func_08044354() callconv(.c) void {
    if (!abi.enter(0x08044354)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x0804435B)) return;

    abi.fetches(34);
    const ctrl = abi.read32(0x08044398);
    abi.write8(ctrl, (abi.read8(ctrl) & 0x3F) | 0x44);
    abi.write8(ctrl +% 1, abi.read8(ctrl +% 1) | 0x1A);
    abi.write16(abi.read32(0x0804439C), 0xF);
    abi.write16(abi.read32(0x080443A0), 6);
    const dst = abi.read32(abi.read32(0x080443A4)) +% abi.read32(0x080443A8);
    abi.write8(dst, 0xF);
    rt.r[0] = dst;
    rt.r[1] = abi.read32(0x080443A8);
    rt.r[2] = 0xF;
    abi.popReturn();
}

/// Tear down result overlay (`0x08021DF8`, `0x08011910`, `0x08011804`) (`0x08046D98`).
pub fn func_08046D98() callconv(.c) void {
    if (!abi.enter(0x08046D98)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.func_08021DF8, 0x08046D9F)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_3.func_08011910, 0x08046DA3)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x08046DA7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// DMA `0x100`-byte result palette `[0x08046E18] -> [0x08046E1C]` and reset `[0x08046E20]` (`0x08046E00`).
pub fn func_08046E00() callconv(.c) void {
    if (!abi.enter(0x08046E00)) return;
    dmaPaletteAndResetPanel(0x08046E18, 0x08046E1C, null, null, 0x08046E20, 0x08046E0F, 0x08046E15, 0);
}

/// Upload UI palette slice `[0x08046FF0]` and draw `(x, y)` panel via `0x0801B888` (`0x08046FBC`).
pub fn func_08046FBC() callconv(.c) void {
    if (!abi.enter(0x08046FBC)) return;
    clearPalAndDraw1B888(0x08046FF0, 0x08046FF4, 0x08046FF8, 0x08046FD7, 0x08046FEB);
}

/// Spawn campaign dialogue proc `[0x080471EC]` and play script indexed by `read16(*[0x080471F4] + 0x2A)` (`0x080471C8`).
pub fn func_080471C8() callconv(.c) void {
    if (!abi.enter(0x080471C8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080471EC);
    if (!proc_mod.killProcByCallbackCall(0x080471D1)) return;
    abi.fetches(11);
    const idx = abi.read16(abi.read32(abi.read32(0x080471F4)) +% 0x2A);
    rt.r[0] = abi.read32(abi.read32(0x080471F0) +% (@as(u32, idx) << 2));
    if (!abi.call(low_peel_6.func_080183C0, 0x080471E3)) return;
    abi.fetches(4);
    if (!abi.call(proc_mod.func_08016F30, 0x080471E7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn dialogue proc `[0x08047234]` and play script `u16(r0)` from `[0x08047238]` (`0x08047210`).
pub fn func_08047210() callconv(.c) void {
    if (!abi.enter(0x08047210)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const idx = rt.r[0] & 0xFFFF;
    rt.r[4] = idx;
    rt.r[0] = abi.read32(0x08047234);
    if (!proc_mod.killProcByCallbackCall(0x0804721F)) return;
    abi.fetches(8);
    rt.r[4] = abi.read32(0x08047238) +% (idx << 2);
    rt.r[0] = abi.read32(rt.r[4]);
    if (!abi.call(low_peel_6.func_080183C0, 0x0804722B)) return;
    abi.fetches(4);
    if (!abi.call(proc_mod.func_08016F30, 0x0804722F)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Wrap scroll coords via `0x08013578`/`0x08013550` and save `x` into animator `+0x24` (`0x08047944`).
pub fn func_08047944() callconv(.c) void {
    if (!abi.enter(0x08047944)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const anim_idx_ptr = abi.read32(0x08047994);
    const anim_idx: i32 = abi.signExtend16(abi.read16(anim_idx_ptr));
    const slot_ptr = @as(u32, @bitCast((anim_idx *% 3) << 5)) +% abi.read32(0x08047998);
    const sp_x = rt.r[13];
    const sp_y = rt.r[13] +% 2;
    rt.r[4] = slot_ptr;
    rt.r[5] = sp_y;
    rt.r[6] = anim_idx_ptr;
    rt.r[0] = @bitCast(anim_idx);
    rt.r[1] = sp_x;
    rt.r[2] = sp_y;
    if (!abi.call(sprite_anim.func_08013578, 0x08047965)) return;

    abi.fetches(22);
    const px = abi.read16(sp_x);
    abi.write16(slot_ptr +% 0x24, px);
    const wrapped_x = (px -% abi.read16(abi.read32(0x0804799C))) & abi.read32(0x080479A0);
    abi.write16(sp_x, @truncate(wrapped_x));
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(anim_idx_ptr)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(sp_x)));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(sp_y)));
    rt.r[3] = 0;
    if (!sprite_anim.updateSpriteAnimCall(0x0804798D)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn UI manager `[0x08048AE0]` with mode `0` (`0x08048AA4`).
pub fn func_08048AA4() callconv(.c) void {
    if (!abi.enter(0x08048AA4)) return;
    spawn48WindowWithMode(0, 0x08048AE0, 0x08048AE4, 0x08048AB5);
}

/// Spawn UI manager `[0x08048B24]` with mode `1` (`0x08048AE8`).
pub fn func_08048AE8() callconv(.c) void {
    if (!abi.enter(0x08048AE8)) return;
    spawn48WindowWithMode(1, 0x08048B24, 0x08048B28, 0x08048AF9);
}

/// Draw submenu cursor label relative to `*[0x080491FC]` via `0x0801B888` (`0x080491C0`).
pub fn func_080491C0() callconv(.c) void {
    if (!abi.enter(0x080491C0)) return;
    abi.fetches(28);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const s = abi.read32(abi.read32(0x080491FC));
    const mask = abi.read32(0x08049200);
    const x = (abi.read16(s +% 0x14) +% abi.read16(s +% 0x1A) +% 9) & mask;
    const y: u32 = @bitCast(abi.signExtend16(@truncate(abi.read16(s +% 0x16) +% abi.read16(s +% 0x1E) -% 0x1C)));
    const attr = ((abi.read16(s +% 0x18) +% 0xD0) | abi.read32(0x08049208)) & 0xFFFF;
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = abi.read32(0x08049204);
    rt.r[3] = attr;
    rt.r[4] = abi.read32(0x08049200);
    rt.r[5] = abi.read32(0x08049208);
    rt.updateNz(attr);
    if (!hw.drawDispatchCall(0x080491F5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Initialize result camera animator fields `[0x0804930C]` from `0x08013578` (`0x080492AC`).
pub fn func_080492AC() callconv(.c) void {
    if (!abi.enter(0x080492AC)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const anim_idx: i32 = abi.signExtend16(abi.read16(abi.read32(0x08049304)));
    const slot_ptr = @as(u32, @bitCast((anim_idx *% 3) << 5)) +% abi.read32(0x08049308);
    const sp_x = rt.r[13];
    const sp_y = rt.r[13] +% 2;
    rt.r[4] = slot_ptr;
    rt.r[5] = sp_y;
    rt.r[6] = 0;
    rt.r[0] = @bitCast(anim_idx);
    rt.r[1] = sp_x;
    rt.r[2] = sp_y;
    if (!abi.call(sprite_anim.func_08013578, 0x080492CD)) return;

    abi.fetches(29);
    const mgr_slot = abi.read32(0x0804930C);
    const mgr = abi.read32(mgr_slot);
    abi.write16(mgr +% 0xA, abi.read16(sp_x));
    abi.write16(mgr +% 0xC, abi.read16(sp_y));
    abi.write16(mgr +% 0xE, @as(u16, 0xFA) << 3);
    abi.write16(mgr +% 0x10, 0);
    abi.write16(mgr +% 0x12, 0);
    abi.write16(slot_ptr +% 0x1E, 0x32);
    abi.write16(mgr +% 0x1A, 0);
    abi.write16(mgr +% 0x1E, 0);
    abi.write8(mgr +% 0x20, 0);
    abi.write8(abi.read32(mgr_slot) +% 0x21, 0);

    rt.r[0] = abi.read32(mgr_slot) +% 0x21;
    rt.r[1] = mgr +% 0x20;
    rt.r[2] = 0;
    rt.r[3] = 0;
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Allocate `0x28`-byte buffer `[0x080498AC]` via `0x08012D8C` and open menu `[0x0804B460]`/`[0x080497B8]` (`0x08049870`).
pub fn func_08049870() callconv(.c) void {
    if (!abi.enter(0x08049870)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFF;
    rt.r[4] = a0;
    rt.r[5] = a1;
    rt.r[0] = a2;
    rt.updateNz(a2);
    if (!abi.call(low_peel_8.func_0804B460, 0x08049889)) return;

    abi.fetches(8);
    abi.write8(abi.read32(0x080498A8), @truncate(rt.r[0]));
    rt.r[6] = abi.read32(0x080498AC);
    abi.setRegNz(&rt.r[0], 0x28);
    if (!abi.call(low_peel_3.func_08012D8C, 0x08049895)) return;

    abi.fetches(8);
    abi.write32(rt.r[6], rt.r[0]);
    rt.r[0] = a0;
    rt.r[1] = a1;
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(low_peel_8.func_080497B8, 0x080498A1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Enable portrait index `[0x08049CD8]` (`0x080136A4`) and upload tile graphic via `0x0800FE18` (`0x08049C9C`).
pub fn func_08049C9C() callconv(.c) void {
    if (!abi.enter(0x08049C9C)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08049CD8))));
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_3.func_080136A4, 0x08049CAB)) return;

    abi.fetches(21);
    const id = abi.read8((abi.read8(abi.read32(0x08049CE8)) -% 1) +% abi.read32(0x08049CE4));
    const entry_ptr = (id *% 12) +% abi.read32(0x08049CE0);
    const tile_idx = abi.read8(entry_ptr +% 0xA);
    rt.r[4] = abi.read32(0x08049CDC);
    rt.r[0] = abi.read32(rt.r[4] +% (@as(u32, tile_idx) << 2));
    rt.r[1] = abi.read32(0x08049CEC);
    rt.r[2] = id;
    rt.r[3] = abi.read32(0x08049CE0);
    if (!hw.syncDisplayRegCall(0x08049CD1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Hide portrait index `[0x08049D98]` (`0x080136A4`) and upload backdrop tiles via `0x0800FE18` (`0x08049D68`).
pub fn func_08049D68() callconv(.c) void {
    if (!abi.enter(0x08049D68)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08049D98))));
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080136A4, 0x08049D77)) return;

    abi.fetches(17);
    const id = abi.read8(abi.read8(abi.read32(0x08049DA4)) +% abi.read32(0x08049DA0));
    const base = abi.read32(0x08049D9C) +% 4;
    rt.r[0] = abi.read32((id *% 12) +% base);
    rt.r[1] = abi.read32(0x08049DA8);
    rt.r[2] = base;
    rt.r[3] = id;
    if (!hw.syncDisplayRegCall(0x08049D95)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Set VRAM palette bank (`[0x08049DF4]`), upload `0x20`-byte palette (`0x08011330`), and finalize `0x08049C8C` (`0x08049DAC`).
pub fn func_08049DAC() callconv(.c) void {
    if (!abi.enter(0x08049DAC)) return;
    abi.fetches(33);
    abi.pushLr();
    const mgr = abi.read32(abi.read32(0x08049DF4));
    const slot = abi.read8(mgr +% 0x2F);
    abi.write32(mgr +% 0x38 +% (@as(u32, slot) << 2), @as(u32, 0x80) << 1);
    const id = abi.read8(abi.read8(abi.read32(0x08049E00)) +% abi.read32(0x08049DFC));
    const pal_id = abi.read8((id *% 12) +% abi.read32(0x08049DF8) +% 8);
    rt.r[0] = (@as(u32, pal_id) << 5) +% abi.read32(0x08049E04);
    rt.r[1] = @as(u32, 0xE0) << 2;
    abi.setRegNz(&rt.r[2], 0x20);
    rt.r[3] = id;
    if (!dma.copyPaletteCall(0x08049DEB)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_2.func_08049C8C, 0x08049DEF)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Query animator pos `0x08013578` for `[0x08049EFC]` and store Q8 coords `(x<<8, y<<8)` at `+0x28/+0x2C` (`0x08049EC0`).
pub fn func_08049EC0() callconv(.c) void {
    if (!abi.enter(0x08049EC0)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const anim_idx: i32 = abi.signExtend16(abi.read16(abi.read32(0x08049EFC)));
    const slot_ptr = @as(u32, @bitCast((anim_idx *% 3) << 5)) +% abi.read32(0x08049F00);
    const sp_x = rt.r[13];
    const sp_y = rt.r[13] +% 2;
    rt.r[4] = slot_ptr;
    rt.r[5] = sp_y;
    rt.r[0] = @bitCast(anim_idx);
    rt.r[1] = sp_x;
    rt.r[2] = sp_y;
    if (!abi.call(sprite_anim.func_08013578, 0x08049EE1)) return;

    abi.fetches(15);
    const qx: u32 = @as(u32, @bitCast(abi.signExtend16(abi.read16(sp_x)))) << 8;
    const qy: u32 = @as(u32, @bitCast(abi.signExtend16(abi.read16(sp_y)))) << 8;
    abi.write32(slot_ptr +% 0x28, qx);
    abi.write32(slot_ptr +% 0x2C, qy);
    abi.setRegNz(&rt.r[0], qy);
    rt.r[1] = 0;
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear box `(4, 2, 14, 16)` to `0x174` after `0x080124D4` and commit `0x08011804` (`0x0804A17C`).
pub fn func_0804A17C() callconv(.c) void {
    if (!abi.enter(0x0804A17C)) return;
    fillBoxWith174ThenSync(sprite_anim.func_080124D4, 0x0804A1A4, 4, 2, 0xE, 0x10, false, 0x0804A185, 0x0804A19B, 0x0804A19F);
}

/// Focus and spawn submenu proc `[0x0804A208]` (`0x0804A1F0`).
pub fn func_0804A1F0() callconv(.c) void {
    if (!abi.enter(0x0804A1F0)) return;
    spawnUiProcAndZeroArg(0x0804A208, 0x0804A1FB, 0x0804A203);
}

/// Sync field scroll counters `[0x0804B538..0x0804B548]`, mask BG via `0x08010AF8`, and spawn `[0x0804B550]` (`0x0804B50C`).
pub fn func_0804B50C() callconv(.c) void {
    if (!abi.enter(0x0804B50C)) return;
    abi.fetches(17);
    abi.pushLr();
    abi.write16(abi.read32(0x0804B538), 0);
    abi.write16(abi.read32(0x0804B53C), abi.read16(abi.read32(0x0804B540)));
    abi.write16(abi.read32(0x0804B544), abi.read16(abi.read32(0x0804B548)));
    rt.r[0] = abi.read32(0x0804B54C);
    if (!abi.call(hw.func_08010AF8, 0x0804B52B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0804B550);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, 0x0804B533)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Focus procs `[0x0804C5C4]` and `[0x0804C5C8]` via `0x0801329C` (`0x0804C5B0`).
pub fn func_0804C5B0() callconv(.c) void {
    if (!abi.enter(0x0804C5B0)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0804C5C4);
    if (!proc_mod.killProcByCallbackCall(0x0804C5B9)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0804C5C8);
    if (!proc_mod.killProcByCallbackCall(0x0804C5BF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Unpack UI graphic `[0x0804C708]` (`0x0800FE18`) and clear palette `[0x0804C710]` (`0x08011374`) (`0x0804C6EC`).
pub fn func_0804C6EC() callconv(.c) void {
    if (!abi.enter(0x0804C6EC)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0804C708);
    rt.r[1] = abi.read32(0x0804C70C);
    if (!hw.syncDisplayRegCall(0x0804C6F7)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0804C710);
    abi.setRegNz(&rt.r[1], @as(u32, 0xBC) << 2);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804C703)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Upload palette `[0x0804D198]`, open tilemap row (`stack=4`) via `0x0804C7C0`, and flush BG `0x08011804` (`0x0804D158`).
pub fn func_0804D158() callconv(.c) void {
    if (!abi.enter(0x0804D158)) return;
    openOverlayTilemap4C7C0(true, 0x0804D198, 0x0804D19C, 0x0804D1A0, 0x0804D1A4, 4, 0x0804D167, 0x0804D18D, 0x0804D191);
}

/// Activate proc `[0x0804D230]`, open tilemap row (`stack=3`) via `0x0804C7C0`, and flush BG `0x08011804` (`0x0804D1F4`).
pub fn func_0804D1F4() callconv(.c) void {
    if (!abi.enter(0x0804D1F4)) return;
    openOverlayTilemap4C7C0(false, 0x0804D230, 0x0804D234, 0x0804D238, 0x0804D23C, 3, 0x0804D1FF, 0x0804D225, 0x0804D229);
}

/// DMA `0x100`-byte UI tileset `[0x0804DA00] -> [0x0804DA04]` and reset `[0x0804DA08]` (`0x0804D9E8`).
pub fn func_0804D9E8() callconv(.c) void {
    if (!abi.enter(0x0804D9E8)) return;
    dmaPaletteAndResetPanel(0x0804DA00, 0x0804DA04, null, null, 0x0804DA08, 0x0804D9F7, 0x0804D9FD, 0);
}

fn callFn0And1(comptime step_fn: fn () callconv(.c) void, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(step_fn, ret1)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(step_fn, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn drawPanelCopy1B888(comptime tbl_copy: u32, comptime tbl_pal: u32, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const panel_ptr = rt.r[0];
    rt.r[4] = panel_ptr;
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(tbl_copy);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(low_peel_5.func_0807A8A0, ret1)) return;

    abi.fetches(21);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(panel_ptr +% 0x28)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(panel_ptr +% 0x2A) +% 0xC));
    rt.r[2] = abi.read32(tbl_pal);
    const idx = abi.read8(panel_ptr +% 0x48);
    rt.r[4] = idx;
    rt.r[3] = (abi.read16(rt.r[13] +% (@as(u32, idx) << 1)) +% (@as(u32, 0xC0) << 7)) & 0xFFFF;
    if (!abi.call(hw.func_0801B888, ret2)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn dialoguePortraitWordAddr(idx: u32, comptime tbl_ptr: u32, comptime state_ptr: u32, comptime aux_ptr: u32) u32 {
    const tbl = abi.read32(tbl_ptr);
    const state = abi.read32(state_ptr);
    const aux = abi.read32(aux_ptr);
    const slot_base = (idx *% 36) +% state;
    const sub_idx = abi.read8(aux +% 0x20);
    const row = abi.read8(slot_base +% 0xB);
    return (row +% (sub_idx *% 7)) *% 4 +% (tbl +% 4);
}

/// Update dialogue CO index `+0x28 = +0x1E` and select portrait via `0x08018400` (`0x0804DBB8`).
pub fn func_0804DBB8() callconv(.c) void {
    if (!abi.enter(0x0804DBB8)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(low_peel_1.func_08018E04, 0x0804DBBF)) return;

    abi.fetches(30);
    const ctx = abi.read32(abi.read32(0x0804DBFC));
    abi.write16(ctx +% 0x28, abi.read16(ctx +% 0x1E));
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(ctx +% 0x1E)));
    const entry_id = abi.read8(ctx +% 0x4D +% idx);
    rt.r[0] = abi.read32(dialoguePortraitWordAddr(entry_id, 0x0804DC00, 0x0804DC04, 0x0804DC08));
    if (!abi.call(low_peel_6.func_08018400, 0x0804DBF7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Focus dialogue proc `[0x0804DC54]`, set portrait `0x080183C0`, and clear panel `0x08016F30` (`0x0804DC0C`).
pub fn func_0804DC0C() callconv(.c) void {
    if (!abi.enter(0x0804DC0C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] = abi.read32(0x0804DC54);
    if (!proc_mod.killProcByCallbackCall(0x0804DC15)) return;

    abi.fetches(28);
    const ctx = abi.read32(abi.read32(0x0804DC60));
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(ctx +% 0x28)));
    const entry_id = abi.read8(ctx +% 0x4D +% idx);
    rt.r[0] = abi.read32(dialoguePortraitWordAddr(entry_id, 0x0804DC58, 0x0804DC5C, 0x0804DC64));
    if (!abi.call(low_peel_6.func_080183C0, 0x0804DC49)) return;

    abi.fetches(4);
    if (!abi.call(proc_mod.func_08016F30, 0x0804DC4D)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Initialize dialogue portrait window offsets from ROM table `[0x0804F070]` and run `0x0804EDE4` (`0x0804F018`).
pub fn func_0804F018() callconv(.c) void {
    if (!abi.enter(0x0804F018)) return;
    abi.fetches(42);
    abi.pushLr();
    const s = abi.read32(abi.read32(0x0804F06C));
    abi.write8(s +% 0x47, 1);
    abi.write16(s +% 0x26, abi.read16(s +% 0x1E));
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(s +% 0x1E)));
    const tbl_entry = (abi.read8(s +% 0x79 +% idx) << 2) +% abi.read32(0x0804F070);
    abi.write16(s +% 0x38, abi.read16(tbl_entry) -% 0x7A);
    abi.write16(s +% 0x3A, abi.read16(tbl_entry +% 2) -% 0x47);
    abi.write16(s +% 0x40, abi.read16(abi.read32(0x0804F074)));
    abi.write16(s +% 0x42, abi.read16(abi.read32(0x0804F078)));
    abi.write8(s +% 0x33, 0);
    if (!abi.call(low_peel_8.func_0804EDE4, 0x0804F069)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Allocate `0x7C`-byte dialogue buffer into `[0x0804F81C]` and spawn proc `[0x0804F820]` (`0x0804F800`).
pub fn func_0804F800() callconv(.c) void {
    if (!abi.enter(0x0804F800)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const slot_ptr = abi.read32(0x0804F81C);
    rt.r[4] = slot_ptr;
    abi.setRegNz(&rt.r[0], 0x7C);
    if (!abi.call(low_peel_3.func_08012D8C, 0x0804F80B)) return;

    abi.fetches(7);
    abi.write32(slot_ptr, rt.r[0]);
    rt.r[0] = abi.read32(0x0804F820);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0804F815)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Query Q0 coords via `0x08013578`, write Q8 position to slot `[0x0804FA58][i16([0x0804FA54])]`, and increment counter `[0x0804FA5C]` (`0x0804FA10`).
pub fn func_0804FA10() callconv(.c) void {
    if (!abi.enter(0x0804FA10)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const slot_idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x0804FA54))));
    const ent = ((slot_idx *% 3) << 5) +% abi.read32(0x0804FA58);
    rt.r[4] = ent;
    rt.r[5] = rt.r[13] +% 2;
    rt.r[1] = rt.r[13];
    rt.r[2] = rt.r[13] +% 2;
    if (!abi.call(sprite_anim.func_08013578, 0x0804FA31)) return;

    abi.fetches(19);
    const x_q8: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[13])) << 8);
    const y_q8: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[13] +% 2)) << 8);
    abi.write32(ent +% 0x28, x_q8);
    abi.write32(ent +% 0x2C, y_q8);
    const cnt_ptr = abi.read32(0x0804FA5C);
    abi.write8(cnt_ptr, abi.read8(cnt_ptr) +% 1);

    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Focus proc `[0x080502DC]` twice via `0x0801329C` (`0x080502C4`).
pub fn func_080502C4() callconv(.c) void {
    if (!abi.enter(0x080502C4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const proc_desc = abi.read32(0x080502DC);
    rt.r[4] = proc_desc;
    abi.copyRegFlags(&rt.r[0], proc_desc);
    if (!proc_mod.killProcByCallbackCall(0x080502CF)) return;

    abi.fetches(5);
    abi.copyRegFlags(&rt.r[0], proc_desc);
    if (!proc_mod.killProcByCallbackCall(0x080502D5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Close overlay `0x08016F30` and restore portrait `[0x08050354]` via `0x08018400` (`0x08050344`).
pub fn func_08050344() callconv(.c) void {
    if (!abi.enter(0x08050344)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc_mod.func_08016F30, 0x0805034B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08050354);
    if (!abi.call(low_peel_6.func_08018400, 0x08050351)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Draw dialogue frame `[0x0805044C]` (`0xD`, `0`), clear `[0x08050450]`, and render `[0x08050454]` (`0x38`) via `0x080495C0` (`0x0805041C`).
pub fn func_0805041C() callconv(.c) void {
    if (!abi.enter(0x0805041C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const frame_ptr = abi.read32(0x0805044C);
    rt.r[4] = frame_ptr;
    abi.copyRegFlags(&rt.r[0], frame_ptr);
    abi.setRegNz(&rt.r[1], 0xD);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(func_08049870, 0x0805042D)) return;

    abi.fetches(13);
    abi.write8(abi.read32(0x08050450), 0);
    abi.write32(rt.r[13], 0);
    rt.r[0] = abi.read32(0x08050454);
    abi.setRegNz(&rt.r[1], 0x38);
    abi.copyRegFlags(&rt.r[2], frame_ptr);
    abi.setRegNz(&rt.r[3], 0xD);
    if (!abi.call(low_peel_12.func_080495C0, 0x08050443)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA `0x180` UI tiles `[0x080508B4] -> [0x080508B8]` and upload `0x20`-byte palette `[0x080508BC]` at `0x3A0` (`0x08050894`).
pub fn func_08050894() callconv(.c) void {
    if (!abi.enter(0x08050894)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080508B4);
    rt.r[1] = abi.read32(0x080508B8);
    abi.setRegNz(&rt.r[2], @as(u32, 0xC0) << 1);
    if (!dma.copyAutoAbiCall(0x080508A3)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x080508BC);
    abi.setRegNz(&rt.r[1], @as(u32, 0xE8) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x080508AF)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Upload `0x20`-byte palette `[0x08050A6C]` at `0x220` and setup `[0x08050A70]` via `0x0806CC78` (`0x08050A54`).
pub fn func_08050A54() callconv(.c) void {
    if (!abi.enter(0x08050A54)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08050A6C);
    abi.setRegNz(&rt.r[1], @as(u32, 0x88) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08050A63)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08050A70);
    if (!abi.call(hw.func_0806CC78, 0x08050A69)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Sync window `0x080104D4`, reset palette `0x0801B8D4(0)`, update map focus `0x080199A0`, and clear scene flags (`0x08050DE4`).
pub fn func_08050DE4() callconv(.c) void {
    if (!abi.enter(0x08050DE4)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(low_peel_3.func_080104D4, 0x08050DEB)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.lookupUnitRecordCall(0x08050DF1)) return;

    abi.fetches(8);
    const ctx_ptr = abi.read32(0x08050E14);
    rt.r[4] = ctx_ptr;
    rt.r[0] = abi.read8(abi.read32(ctx_ptr) +% 0x2E);
    if (!abi.call(map.func_080199A0, 0x08050DFD)) return;

    abi.fetches(13);
    abi.write16(abi.read32(0x08050E18), 0);
    abi.write8(abi.read32(ctx_ptr) +% 0x46, 0);
    abi.write8(abi.read32(0x08050E1C), 0);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear `[0x08051B20]`, upload `0x20`-byte palette `[0x08051B24]` at `0x260`, and decompress `[0x08051B28] -> [0x08051B2C]` (`0x08051B00`).
pub fn func_08051B00() callconv(.c) void {
    if (!abi.enter(0x08051B00)) return;
    abi.fetches(12);
    abi.pushLr();
    abi.write8(abi.read32(0x08051B20), 0);
    rt.r[0] = abi.read32(0x08051B24);
    abi.setRegNz(&rt.r[1], @as(u32, 0x98) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08051B15)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08051B28);
    rt.r[1] = abi.read32(0x08051B2C);
    if (!hw.syncDisplayRegCall(0x08051B1D)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Run `0x0805266C` for indices `0` and `1` (`0x08052658`).
pub fn func_08052658() callconv(.c) void {
    if (!abi.enter(0x08052658)) return;
    callFn0And1(low_peel_8.func_0805266C, 0x08052661, 0x08052667);
}

/// Copy `0x10` words via `0x080796C0` from table `[0x08052CCC][r0][r1]` to `r2` and call `0x08052CD0(*entry, r3)` (`0x08052C98`).
pub fn func_08052C98() callconv(.c) void {
    if (!abi.enter(0x08052C98)) return;
    abi.fetches(20);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const col = rt.r[0] & 0xFFFF;
    const row = rt.r[1] & 0xFFFF;
    const entry = (col << 2) +% (row *% 20) +% abi.read32(0x08052CCC);
    const aux = rt.r[3];
    rt.r[4] = entry;
    rt.r[5] = aux;
    rt.r[0] = abi.read32(entry);
    rt.r[1] = rt.r[2];
    abi.setRegNz(&rt.r[2], 0x10);
    if (!abi.call(bios.func_080796C0, 0x08052CBD)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(entry);
    rt.r[1] = aux;
    if (!abi.call(low_peel_8.func_08052CD0, 0x08052CC5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Run `0x08056ED8` for indices `0` and `1` (`0x08053054`).
pub fn func_08053054() callconv(.c) void {
    if (!abi.enter(0x08053054)) return;
    callFn0And1(low_peel_12.func_08056ED8, 0x0805305D, 0x08053063);
}

/// DMA `0x400`-byte tile slice from `*(0x08054678 + 0x18 + u16(r0)*32) + ((r2<<26)>>16)` to VRAM (`0x08054644`).
pub fn func_08054644() callconv(.c) void {
    if (!abi.enter(0x08054644)) return;
    abi.fetches(25);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const bank = rt.r[0] & 0xFFFF;
    const src_off = (rt.r[2] << 26) >> 16;
    const dst_off = ((bank << 13) +% 0x400) & 0xFFFF;
    const src_ptr = abi.read32(abi.read32(0x08054678) +% 0x18 +% (bank << 5));
    rt.r[0] = src_ptr +% src_off;
    rt.r[1] = dst_off +% abi.read32(0x0805467C);
    rt.r[2] = 0x400;
    rt.r[4] = 0x400;
    if (!dma.enqueueOrCopyAbiCall(0x08054673)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Forward entry coords from `[0x08054BF0][r0][r1]` relative to `*[0x08054BEC][r0]` into `0x08013550` (`0x08054BA8`).
pub fn func_08054BA8() callconv(.c) void {
    if (!abi.enter(0x08054BA8)) return;
    abi.fetches(32);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const grp = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const val: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[2])));
    const ref_ptr = abi.read32(abi.read32(0x08054BEC) +% (grp << 2));
    const ent = (slot *% 36) +% (grp *% 0xB4) +% abi.read32(0x08054BF0);
    rt.r[4] = val;
    rt.r[5] = abi.read16(ref_ptr);
    rt.r[0] = val;
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(ent +% 8)));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(ent +% 0xA) -% abi.read16(ref_ptr)));
    if (!sprite_anim.updateSpriteAnimCall(0x08054BE5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Forward `(u16(r0), u16(r1), u16(r2))` to `0x080559B8` then `0x08055A50` (`0x08055988`).
pub fn func_08055988() callconv(.c) void {
    if (!abi.enter(0x08055988)) return;
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    rt.r[4] = a0;
    rt.r[5] = a1;
    rt.r[6] = a2;
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.updateNz(a2);
    if (!abi.call(unit.func_080559B8, 0x080559A7)) return;

    abi.fetches(7);
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    if (!abi.call(unit.func_08055A50, 0x080559B1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Compute delta `(x, y)` for slot `i16([0x080570B0])` in `[0x080570AC]` and forward to `0x08013550` (`0x08057060`).
pub fn func_08057060() callconv(.c) void {
    if (!abi.enter(0x08057060)) return;
    abi.fetches(37);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot_idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x080570B0))));
    const ent = ((slot_idx *% 3) << 5) +% (abi.read32(0x080570AC) +% 0x30);
    const id = abi.read16(ent);
    const ptr_x = abi.read32((@as(u32, id) << 2) +% abi.read32(0x080570B4));
    const ptr_y = abi.read32((@as(u32, id) << 2) +% abi.read32(0x080570B8));
    const target_x = abi.read16((@as(u32, id) << 1) +% abi.read32(0x080570BC));
    const target_y = abi.read16((@as(u32, id) << 1) +% abi.read32(0x080570C0));
    rt.r[4] = abi.read16(ptr_x);
    rt.r[5] = abi.read16(ptr_y);
    rt.r[0] = slot_idx;
    rt.r[1] = @bitCast(abi.signExtend16(target_x -% abi.read16(ptr_x)));
    rt.r[2] = @bitCast(abi.signExtend16(target_y -% abi.read16(ptr_y)));
    rt.updateNz(rt.r[2]);
    if (!sprite_anim.updateSpriteAnimCall(0x080570A7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Update overlay step `0x0805C284` then `0x0805BAC0` (`0x0805A008`).
pub fn func_0805A008() callconv(.c) void {
    if (!abi.enter(0x0805A008)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_18.func_0805C284, 0x0805A00F)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_12.func_0805BAC0, 0x0805A013)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Run overlay trio `0x0805DD64`, `0x0805E414`, `0x0805E808` (`0x0805DD50`).
pub fn func_0805DD50() callconv(.c) void {
    if (!abi.enter(0x0805DD50)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0805DD64, 0x0805DD57)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_16.func_0805E414, 0x0805DD5B)) return;
    abi.fetches(4);
    if (!abi.call(unit.func_0805E808, 0x0805DD5F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Run `0x0805E7B4` for indices `0` and `1` (`0x0805E7A0`).
pub fn func_0805E7A0() callconv(.c) void {
    if (!abi.enter(0x0805E7A0)) return;
    callFn0And1(low_peel_12.func_0805E7B4, 0x0805E7A9, 0x0805E7AF);
}

/// Run summary screen trio `0x080651AC`, `0x08065300`, `0x08066040` (`0x080648EC`).
pub fn func_080648EC() callconv(.c) void {
    if (!abi.enter(0x080648EC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(ai_actions.guardEmptyFriendlyProperty, 0x080648F3)) return;
    abi.fetches(4);
    if (!abi.call(ai_actions.selectAndCommitBestAiAttack, 0x080648F7)) return;
    abi.fetches(4);
    if (!abi.call(ai_actions.advanceAiUnitByState, 0x080648FB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn cursor proc `[0x0806C354]`, configure fields/flags, and DMA `[0x0806C360] -> [0x0806C364]` (`0x0806C328`).
pub fn func_0806C328() callconv(.c) void {
    if (!abi.enter(0x0806C328)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0806C354);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0806C333)) return;

    abi.fetches(17);
    const p = rt.r[0];
    abi.write32(p +% 0x24, 0x66);
    abi.write32(p +% 0x28, 6);
    abi.write32(p +% 0x3C, abi.read32(0x0806C358));
    abi.write16(p +% 0x40, @truncate(abi.read32(0x0806C35C)));
    rt.r[0] = abi.read32(0x0806C360);
    rt.r[1] = abi.read32(0x0806C364);
    abi.setRegNz(&rt.r[2], @as(u32, 0xE0) << 1);
    if (!dma.enqueueOrCopyAbiCall(0x0806C351)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Reset BG2/BG3 affine transforms `[0x0806CE7C]` and `[0x0806CE80]` to identity centered at `(120, 80)` (`0x0806CE3C`).
pub fn func_0806CE3C() callconv(.c) void {
    if (!abi.enter(0x0806CE3C)) return;
    abi.fetches(26);
    abi.pushLr();
    rt.r[13] -%= 0x14;
    abi.write32(rt.r[13], @as(u32, 0xF0) << 7);
    abi.write32(rt.r[13] +% 4, @as(u32, 0xA0) << 7);
    abi.write16(rt.r[13] +% 8, 0x78);
    abi.write16(rt.r[13] +% 0xA, 0x50);
    abi.write16(rt.r[13] +% 0xC, 0x100);
    abi.write16(rt.r[13] +% 0xE, 0x100);
    abi.write16(rt.r[13] +% 0x10, 0);
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x0806CE7C);
    abi.setRegNz(&rt.r[2], 1);
    if (!abi.call(bios.func_080796BC, 0x0806CE6D)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x0806CE80);
    abi.setRegNz(&rt.r[2], 1);
    if (!abi.call(bios.func_080796BC, 0x0806CE77)) return;

    abi.fetches(5);
    rt.r[13] +%= 0x14;
    abi.popReturn();
}

/// LZ77-decompress pair of ROM tile assets `[0x0806CEF0][r0]` and `[0x0806CEF4][r0]` to OBJ VRAM tiles `r1` and `r1 + 8` (`0x0806CEBC`).
pub fn func_0806CEBC() callconv(.c) void {
    if (!abi.enter(0x0806CEBC)) return;
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const idx_off = rt.r[0] << 2;
    const base_tile = rt.r[1];
    const vram_base = @as(u32, 0xC0) << 19;
    rt.r[5] = idx_off;
    rt.r[4] = base_tile;
    rt.r[6] = vram_base;
    rt.r[0] = abi.read32(idx_off +% abi.read32(0x0806CEF0));
    rt.r[1] = (base_tile << 5) +% vram_base;
    if (!hw.syncDisplayRegCall(0x0806CED7)) return;

    abi.fetches(11);
    rt.r[5] = idx_off +% abi.read32(0x0806CEF4);
    rt.r[0] = abi.read32(rt.r[5]);
    rt.r[4] = (base_tile +% 8) << 5;
    rt.r[4] +%= vram_base;
    rt.r[1] = rt.r[4];
    if (!hw.syncDisplayRegCall(0x0806CEE9)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Copy `[0x0806DA44]` tile IDs to stack and draw text at `(x, y+12)` via `0x0801B888` (`0x0806DA04`).
pub fn func_0806DA04() callconv(.c) void {
    if (!abi.enter(0x0806DA04)) return;
    drawPanelCopy1B888(0x0806DA44, 0x0806DA48, 0x0806DA15, 0x0806DA3B);
}

/// Copy `[0x0806DCB4]` tile IDs to stack and draw text at `(x, y+12)` via `0x0801B888` (`0x0806DC74`).
pub fn func_0806DC74() callconv(.c) void {
    if (!abi.enter(0x0806DC74)) return;
    drawPanelCopy1B888(0x0806DCB4, 0x0806DCB8, 0x0806DC85, 0x0806DCAB);
}

/// Compute tilemap char/OAM coords from `[0x0806DE90]` and render via `0x0801B888` (`0x0806DE4C`).
pub fn func_0806DE4C() callconv(.c) void {
    if (!abi.enter(0x0806DE4C)) return;
    abi.fetches(32);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const s = rt.r[0];
    const x = (abi.read16(s +% 0x28) +% 0x200) & 0x1FF;
    const ch = abi.read8(abi.read32(abi.read32(0x0806DE90)) +% 0x11 +% abi.read16(s +% 0x1C));
    const y = (abi.read16(s +% 0x2A) +% (@as(u32, ch) << 2) +% 0x100) & 0xFF;
    const tile = ((@as(u32, ch) << 20) +% abi.read32(0x0806DE98)) >> 16;
    rt.r[4] = x;
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = abi.read32(0x0806DE94);
    rt.r[3] = tile;
    rt.updateNz(tile);
    if (!hw.drawDispatchCall(0x0806DE89)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decompress endings banner `[0x08073820]` to WRAM, populate pointers `[0x08073824]`, upload palette & DMA tiles (`0x080737D8`).
pub fn func_080737D8() callconv(.c) void {
    if (!abi.enter(0x080737D8)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const p = rt.r[0];
    const wram_buf: u32 = @as(u32, 0x80) << 18;
    rt.r[5] = p;
    rt.r[4] = wram_buf;
    rt.r[0] = abi.read32(0x08073820);
    rt.r[1] = wram_buf;
    if (!abi.call(bios.func_080796DC, 0x080737E9)) return;

    abi.fetches(14);
    const tbl = abi.read32(0x08073824);
    abi.write32(tbl, wram_buf);
    abi.write32(tbl +% 4, abi.read32(0x08073828));
    abi.write32(tbl +% 8, abi.read32(0x0807382C));
    rt.r[0] = abi.read32(0x08073830);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08073801)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08073834);
    rt.r[1] = abi.read32(0x08073838);
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << 2);
    if (!dma.enqueueOrCopyAbiCall(0x0807380D)) return;

    abi.fetches(12);
    abi.write32(p +% 0x24, 0x110);
    abi.write32(p +% 0x28, 0x110);
    abi.write16(p +% 0x44, 0);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Update affine scale matrix `[0x08073888]` from proc `+0x24/+0x28/+0x44` via `0x080796BC` and advance `+0x44 += 2` (`0x0807383C`).
pub fn func_0807383C() callconv(.c) void {
    if (!abi.enter(0x0807383C)) return;
    abi.fetches(33);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x14;

    const p = rt.r[0];
    const step_ptr = p +% 0x44;
    const step = abi.read16(step_ptr);
    rt.r[4] = step_ptr;
    rt.r[5] = 0;
    rt.r[6] = abi.read16(p +% 0x24);
    abi.write32(rt.r[13], @as(u32, 0x98) << 7);
    abi.write32(rt.r[13] +% 4, @as(u32, 0xD0) << 6);
    abi.write16(rt.r[13] +% 8, 0x78);
    abi.write16(rt.r[13] +% 0xA, 0x50);
    abi.write16(rt.r[13] +% 0xC, @truncate(rt.r[6] -% step));
    abi.write16(rt.r[13] +% 0xE, abi.read16(p +% 0x28) -% step);
    abi.write16(rt.r[13] +% 0x10, 0);
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x08073888);
    abi.setRegNz(&rt.r[2], 1);
    if (!abi.call(bios.func_080796BC, 0x0807387B)) return;

    abi.fetches(9);
    abi.write16(step_ptr, abi.read16(step_ptr) +% 2);
    rt.r[13] +%= 0x14;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Focus procs `[0x08074274]` and `[0x08074278]` via `0x0801329C` (`0x08074260`).
pub fn func_08074260() callconv(.c) void {
    if (!abi.enter(0x08074260)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08074274);
    if (!proc_mod.killProcByCallbackCall(0x08074269)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08074278);
    if (!proc_mod.killProcByCallbackCall(0x0807426F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play SFX `0xC5`, spawn cursor proc `[0x080742B8]`, and scroll to `(r0, r1)` via `0x08073F04` (`0x0807427C`).
pub fn func_0807427C() callconv(.c) void {
    if (!abi.enter(0x0807427C)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tx = rt.r[0];
    const ty = rt.r[1];
    rt.r[4] = tx;
    rt.r[5] = ty;
    if (!sound.playSfxCall(0xC5, 0x08074289)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x080742B8);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x08074291)) return;

    abi.fetches(18);
    const cam = abi.read32(abi.read32(0x080742BC));
    const cam_x: u32 = @bitCast(abi.signExtend16(abi.read16(cam +% 4)));
    const cam_y: u32 = @bitCast(abi.signExtend16(abi.read16(cam +% 6)));
    const dx = (tx << 4) -% (cam_x -% 8);
    const dy = (ty << 4) -% (cam_y -% 8);
    rt.r[4] = dx;
    rt.r[5] = dy;
    rt.r[1] = dx;
    rt.r[2] = dy;
    if (!abi.call(low_peel_13.func_08073F04, 0x080742B1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Query unlocked count `0x0803A128`, pass `5 - val` to `0x080501DC(0xF0, ...)`, and store `[0x08075300]+4 = r4` (`0x080752E0`).
pub fn func_080752E0() callconv(.c) void {
    if (!abi.enter(0x080752E0)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(state_mod.func_0803A128, 0x080752E7)) return;

    abi.fetches(10);
    const cnt = rt.r[0];
    rt.r[4] = cnt;
    abi.setRegNz(&rt.r[0], 0xF0);
    rt.r[1] = (5 -% cnt) & 0xFFFF;
    rt.updateNz(rt.r[1]);
    if (!abi.call(func_080501DC, 0x080752F7)) return;

    abi.fetches(7);
    abi.write8(abi.read32(0x08075300) +% 4, @truncate(cnt));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Fade out BGM `0x080787CC(0xB00)`, zero UI bytes `[0x080754C4..0x080754CC]`, play `0xDF`, and spawn `[0x080754D0]` (`0x08075490`).
pub fn func_08075490() callconv(.c) void {
    if (!abi.enter(0x08075490)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], @as(u32, 0xB0) << 4);
    if (!abi.call(clusters_low_2.func_080787CC, 0x0807549B)) return;

    abi.fetches(17);
    const base = abi.read32(0x080754C4);
    abi.write16(base, 0);
    abi.write8(base +% 2, 0);
    abi.write8(base +% 3, 0);
    abi.write8(base +% 4, 0);
    abi.write8(base +% 5, 0);
    abi.write16(abi.read32(0x080754C8), 0);
    abi.write16(abi.read32(0x080754CC), 0);
    abi.setRegNz(&rt.r[0], 0xDF);
    if (!abi.call(low_peel_8.func_0803D8C8, 0x080754B9)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x080754D0);
    abi.setRegNz(&rt.r[1], 0x80);
    if (!proc_mod.spawnProcCall(0x080754C1)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Measure/decompress asset `[0x08075B58]` to WRAM (`0x02000000`) and DMA `[0x08075B5C]` bytes (`0x08075B2C`).
pub fn func_08075B2C() callconv(.c) void {
    if (!abi.enter(0x08075B2C)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const wram_buf: u32 = @as(u32, 0x80) << 18;
    const src = abi.read32(0x08075B58);
    rt.r[6] = wram_buf;
    rt.r[5] = src;
    rt.r[0] = src;
    if (!abi.call(low_peel_2.func_0806CCA4, 0x08075B3B)) return;

    abi.fetches(7);
    const sz = rt.r[0];
    rt.r[4] = sz;
    rt.r[0] = src;
    rt.r[1] = wram_buf;
    if (!abi.call(bios.func_080796DC, 0x08075B45)) return;

    abi.fetches(9);
    const sz16 = sz & 0xFFFF;
    rt.r[4] = sz16;
    rt.r[0] = wram_buf;
    rt.r[1] = abi.read32(0x08075B5C);
    rt.r[2] = sz16;
    rt.updateNz(sz16);
    if (!dma.enqueueOrCopyAbiCall(0x08075B53)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload dual `0x180`-byte HUD blocks via `0x0802C5E0` and sync BG layers `0` & `2` via `0x080117EC` (`0x0802C604`).
pub fn func_0802C604() callconv(.c) void {
    if (!abi.enter(0x0802C604)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = 0x180;
    rt.r[0] = abi.read32(0x0802C630);
    rt.r[1] = abi.read32(0x0802C634);
    abi.setRegNz(&rt.r[2], 0x180);
    if (!abi.call(battle.copyBytes, 0x0802C615)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x0802C638);
    rt.r[1] = abi.read32(0x0802C63C);
    abi.setRegNz(&rt.r[2], 0x180);
    if (!abi.call(battle.copyBytes, 0x0802C61F)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_1.func_080117EC, 0x0802C625)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 2);
    if (!abi.call(low_peel_1.func_080117EC, 0x0802C62B)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down tactical HUD (`0x08021DF8`, `0x08011910`, `0x08011804`, `0x0803906C`) and set `r0+0x1E = 6` (`0x0802C808`).
pub fn func_0802C808() callconv(.c) void {
    if (!abi.enter(0x0802C808)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st = rt.r[0];
    rt.r[4] = st;
    if (!abi.call(unit.func_08021DF8, 0x0802C811)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_3.func_08011910, 0x0802C815)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0802C819)) return;
    abi.fetches(4);
    if (!abi.call(state_mod.func_0803906C, 0x0802C81D)) return;

    abi.fetches(7);
    abi.write16(st +% 0x1E, 6);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn fillDualBgBoxesAndFlush(
    comptime buf_ref: u32,
    comptime y1: u32,
    comptime h1: u32,
    comptime y2: u32,
    comptime w2: u32,
    comptime h2: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) bool {
    abi.fetches(14);
    const bg_buf = abi.read32(buf_ref);
    const fill_tile: u32 = 0x174;
    abi.write32(rt.r[13], h1);
    abi.write32(rt.r[13] +% 4, fill_tile);
    rt.r[0] = bg_buf;
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], y1);
    abi.setRegNz(&rt.r[3], 0x10);
    if (!abi.call(hw.func_08010C70, ret1)) return false;

    abi.fetches(11);
    abi.write32(rt.r[13], h2);
    abi.write32(rt.r[13] +% 4, fill_tile);
    rt.r[0] = bg_buf;
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], y2);
    abi.setRegNz(&rt.r[3], w2);
    if (!abi.call(hw.func_08010C70, ret2)) return false;

    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011804, ret3)) return false;
    return true;
}

/// Write shop item index `r0` to `[[0x0804076C]]+0x62`, clear dual menu boxes, and spawn proc `[0x08040774]` (`0x0804071C`).
pub fn func_0804071C() callconv(.c) void {
    if (!abi.enter(0x0804071C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    abi.write8(abi.read32(abi.read32(0x0804076C)) +% 0x62, @truncate(rt.r[0]));
    if (!abi.call(sprite_anim.func_080124D4, 0x0804072D)) return;

    if (!fillDualBgBoxesAndFlush(0x08040770, 7, 2, 9, 0xF, 0xA, 0x08040745, 0x08040757, 0x0804075B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08040774);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, 0x08040763)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Open CO/shop detail header via `0x080402D4`, `0x0801BEE4`, palette `0x3E0`, clear top box, and run `func_0804071C` (`0x08040778`).
pub fn func_08040778() callconv(.c) void {
    if (!abi.enter(0x08040778)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const item_u16 = rt.r[0] & 0xFFFF;
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(item_u16)));
    abi.setRegNz(&rt.r[1], 0x19C);
    if (!abi.call(func_080402D4, 0x0804078B)) return;

    abi.fetches(5);
    rt.r[0] = item_u16;
    if (!abi.call(co.func_0801BEE4, 0x08040791)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[1], 0x3E0);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0804079B)) return;

    abi.fetches(13);
    abi.write32(rt.r[13], 2);
    abi.write32(rt.r[13] +% 4, 0x174);
    rt.r[0] = abi.read32(0x080407C0);
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], 5);
    abi.setRegNz(&rt.r[3], 0xF);
    if (!hw.fillTileRectCall(0x080407B1)) return;

    abi.fetches(5);
    rt.r[0] = item_u16;
    if (!abi.call(func_0804071C, 0x080407B7)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear shop/map overlay dual BG boxes via `0x080124D4` + `0x08010C70` and call `0x0801990C([0x08040AE8])` (`0x08040A9C`).
pub fn func_08040A9C() callconv(.c) void {
    if (!abi.enter(0x08040A9C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    if (!abi.call(sprite_anim.func_080124D4, 0x08040AA5)) return;

    if (!fillDualBgBoxesAndFlush(0x08040AE4, 5, 4, 9, 0xF, 0xA, 0x08040ABD, 0x08040ACF, 0x08040AD3)) return;

    abi.fetches(6);
    rt.r[0] = abi.read16(abi.read32(0x08040AE8));
    if (!abi.call(low_peel_6.func_0801990C, 0x08040ADB)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw shop/War Room option strip rows (`0x08020414` + `0x0801B888`) indexed by `[[0x08041EEC]+0x57]` (`0x08041E94`).
pub fn func_08041E94() callconv(.c) void {
    if (!abi.enter(0x08041E94)) return;
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const state_ref = abi.read32(0x08041EEC);
    const val0 = abi.read8(abi.read32(state_ref) +% 0x57);
    abi.setRegNz(&rt.r[0], ((@as(u32, val0) *% 5) << 3) +% 4);
    abi.setRegNz(&rt.r[1], 0x12);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(map.func_08020414, 0x08041EAF)) return;

    abi.fetches(16);
    const val1 = abi.read8(abi.read32(state_ref) +% 0x57);
    const signed_x = rt.asrConst(((@as(u32, val1) *% 5) << 19) +% (@as(u32, 0xB0) << 14), 16);
    abi.setRegNz(&rt.r[0], signed_x);
    abi.setRegNz(&rt.r[1], 0x12);
    abi.setRegNz(&rt.r[2], 3);
    if (!abi.call(map.func_08020414, 0x08041ECB)) return;

    abi.fetches(15);
    const val2 = abi.read8(abi.read32(state_ref) +% 0x57);
    const x_tbl = abi.read32(0x08041EF0);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(x_tbl +% (@as(u32, val2) << 1))));
    abi.setRegNz(&rt.r[1], 0x10);
    rt.r[2] = abi.read32(0x08041EF4);
    rt.r[3] = abi.read32(0x08041EF8);
    if (!hw.drawDispatchCall(0x08041EE5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn drawAnimatedMenuIconPalette(
    comptime has_stack_idx: bool,
    comptime tbl_ref: u32,
    comptime cnt_ref: u32,
    comptime spr_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) void {
    abi.fetches(if (has_stack_idx) 23 else 18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const sx: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const sy: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    const tile_lo = rt.r[2] & 0xFFFF;
    const pal_bank = rt.r[3] & 0xFFFF;
    const gfx = if (has_stack_idx)
        abi.read32(abi.read32(tbl_ref) +% ((abi.read32(rt.r[13] +% 0xC) & 0xFFFF) << 2))
    else
        abi.read32(tbl_ref);

    rt.r[0] = sx;
    rt.r[1] = sy;
    rt.r[2] = gfx;
    abi.setRegNz(&rt.r[3], tile_lo | ((pal_bank & 0xF) << 12));
    if (!abi.call(hw.func_0801B888, ret1)) return;

    abi.fetches(8);
    abi.setRegNz(&rt.r[0], abi.read32(abi.read32(cnt_ref)) >> 2);
    abi.setRegNz(&rt.r[1], 0xF);
    if (!abi.call(math.func_0807B6AC, ret2)) return;

    abi.fetches(14);
    rt.r[0] = abi.read32(spr_ref) +% (rt.r[0] << 1);
    abi.setRegNz(&rt.r[1], ((pal_bank +% 0x10) << 5) +% 0xE);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, ret3)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw indexed menu cursor icon (`0x0801B888`) and DMA blink palette `0x08011374` (`0x08041F90`).
pub fn func_08041F90() callconv(.c) void {
    if (!abi.enter(0x08041F90)) return;
    drawAnimatedMenuIconPalette(true, 0x08041FE4, 0x08041FE8, 0x08041FEC, 0x08041FBB, 0x08041FC7, 0x08041FDF);
}

/// Draw fixed menu cursor icon (`0x0801B888`) and DMA blink palette `0x08011374` (`0x08041FF0`).
pub fn func_08041FF0() callconv(.c) void {
    if (!abi.enter(0x08041FF0)) return;
    drawAnimatedMenuIconPalette(false, 0x0804203C, 0x08042040, 0x08042044, 0x08042011, 0x0804201D, 0x08042035);
}

/// Reposition menu cursor via `0x08013578`/`0x08013550`, spawn proc `[0x080420CC]`, and play cue `0x72` (`0x08042084`).
pub fn func_08042084() callconv(.c) void {
    if (!abi.enter(0x08042084)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const slot_ref = abi.read32(0x080420C8);
    const sp_base = rt.r[13];
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = sp_base;
    rt.r[2] = sp_base +% 2;
    if (!abi.call(sprite_anim.func_08013578, 0x0804209B)) return;

    abi.fetches(13);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(sp_base)));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(sp_base +% 2) -% 2));
    if (!sprite_anim.updateSpriteAnimCall(0x080420B1)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x080420CC);
    abi.setRegNz(&rt.r[1], 0x7F);
    if (!proc_mod.spawnProcCall(0x080420B9)) return;

    abi.fetches(5);
    if (!sound.playSfxCall(0x72, 0x080420BF)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down `[0x08042DB8..0x08042DC0]` procs after `0x080124D4` (`0x08042D9C`).
pub fn func_08042D9C() callconv(.c) void {
    if (!abi.enter(0x08042D9C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sprite_anim.func_080124D4, 0x08042DA3)) return;
    inline for ([_]u32{ 0x08042DB8, 0x08042DBC, 0x08042DC0 }, [_]u32{ 0x08042DA9, 0x08042DAF, 0x08042DB5 }) |ref, ret_addr| {
        abi.fetches(5);
        rt.r[0] = abi.read32(ref);
        if (!abi.call(low_peel_6.func_0801329C, ret_addr)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}

/// Clear `8x2` UI box and strip-draw `[0x08043000][[0x08043004]]` via `0x08012A68` (`0x08042FA8`).
pub fn func_08042FA8() callconv(.c) void {
    if (!abi.enter(0x08042FA8)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const pal_bank = rt.r[0] & 0xFFFF;
    const bg_buf = abi.read32(abi.read32(0x08042FF8)) +% abi.read32(0x08042FFC);
    abi.write32(rt.r[13], 2);
    abi.write32(rt.r[13] +% 4, 0x174);
    rt.r[0] = bg_buf;
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 8);
    if (!hw.fillTileRectCall(0x08042FCF)) return;

    abi.fetches(18);
    const dst = abi.read32(abi.read32(0x08042FF8)) +% abi.read32(0x08042FFC);
    const mode = abi.read8(abi.read32(0x08043004));
    const src = abi.read32(abi.read32(0x08043000) +% (@as(u32, mode) << 2));
    abi.write32(rt.r[13], (pal_bank << 28) >> 16);
    abi.write32(rt.r[13] +% 4, 0);
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = dst;
    rt.r[3] = src;
    if (!sprite_anim.spawnSpriteAnimCall(0x08042FEF)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Load sub-panel tiles `0x0800FE18`, palette `0x1C0`, and fill BG frame `0x08010C18` (`0x08043C64`).
pub fn func_08043C64() callconv(.c) void {
    if (!abi.enter(0x08043C64)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const tile_idx = rt.r[0] & 0xFFFF;
    const pal_idx = rt.r[1] & 0xFFFF;
    rt.r[0] = abi.read32(0x08043CB0);
    abi.setRegNz(&rt.r[1], (tile_idx << 5) +% abi.read32(0x08043CB4));
    if (!hw.syncDisplayRegCall(0x08043C81)) return;

    abi.fetches(11);
    rt.r[0] = (pal_idx << 6) +% abi.read32(0x08043CB8);
    abi.setRegNz(&rt.r[1], 0x1C0);
    abi.setRegNz(&rt.r[2], 0x40);
    if (!dma.copyPaletteCall(0x08043C93)) return;

    abi.fetches(13);
    abi.write32(rt.r[13], tile_idx | 0xE000);
    rt.r[0] = abi.read32(0x08043CBC);
    rt.r[1] = abi.read32(0x08043CC0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x08043CA9)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down UI procs `[0x08044ED8..0x08044EE4]` via `0x0801329C` (`0x08044EB8`).
pub fn func_08044EB8() callconv(.c) void {
    if (!abi.enter(0x08044EB8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08044ED8);
    if (!proc_mod.killProcByCallbackCall(0x08044EC1)) return;
    inline for ([_]u32{ 0x08044EDC, 0x08044EE0, 0x08044EE4 }, [_]u32{ 0x08044EC7, 0x08044ECD, 0x08044ED3 }) |ref, ret_addr| {
        abi.fetches(5);
        rt.r[0] = abi.read32(ref);
        if (!abi.call(low_peel_6.func_0801329C, ret_addr)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}

/// Draw UI detail dialog for slot `r0` via `0x08045AC8`, clear BG regions, draw strip `0x08012B04`, and refresh (`0x08046564`).
pub fn func_08046564() callconv(.c) void {
    if (!abi.enter(0x08046564)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const obj = rt.r[0];
    rt.r[1] = abi.read8(obj +% 0x1E);
    if (!abi.call(low_peel_18.func_08045AC8, 0x08046571)) return;

    abi.fetches(14);
    const bg_buf = abi.read32(0x080465C4);
    abi.write32(rt.r[13], 2);
    abi.write32(rt.r[13] +% 4, 0x174);
    rt.r[0] = bg_buf;
    abi.setRegNz(&rt.r[1], 0xF);
    abi.setRegNz(&rt.r[2], 1);
    abi.setRegNz(&rt.r[3], 1);
    if (!hw.fillTileRectCall(0x08046589)) return;

    abi.fetches(11);
    abi.write32(rt.r[13], 0xC);
    abi.write32(rt.r[13] +% 4, 0x174);
    rt.r[0] = bg_buf;
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], 7);
    abi.setRegNz(&rt.r[3], 0x1C);
    if (!hw.fillTileRectCall(0x0804659B)) return;

    abi.fetches(14);
    abi.write32(rt.r[13], 0x4000);
    abi.write32(rt.r[13] +% 4, 0);
    abi.setRegNz(&rt.r[0], 0x10);
    abi.setRegNz(&rt.r[1], 1);
    rt.r[2] = bg_buf;
    abi.setRegNz(&rt.r[3], @as(u32, abi.read8(obj +% 0x1F)) +% 1);
    if (!sprite_anim.spawnSpriteAnimExCall(0x080465B3)) return;

    abi.fetches(5);
    rt.r[0] = obj;
    if (!abi.call(low_peel_18.func_0804625C, 0x080465B9)) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x080465BD)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload UI panel chars (`0x0800FE18`), map (`0x08010C18`), and palette (`0x08011310`) (`0x08046E24`).
pub fn func_08046E24() callconv(.c) void {
    if (!abi.enter(0x08046E24)) return;
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const tile_idx = rt.r[0] & 0xFFFF;
    const pal_bank = rt.r[1] & 0xFFFF;
    const pal_idx = rt.r[2] & 0xFF;
    rt.r[0] = abi.read32(0x08046E78);
    abi.setRegNz(&rt.r[1], (tile_idx << 5) +% abi.read32(0x08046E7C));
    if (!hw.syncDisplayRegCall(0x08046E47)) return;

    abi.fetches(13);
    abi.write32(rt.r[13], ((pal_bank << 12) | tile_idx) & 0xFFFF);
    rt.r[0] = abi.read32(0x08046E80);
    rt.r[1] = abi.read32(0x08046E84);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x08046E5D)) return;

    abi.fetches(12);
    rt.r[0] = (pal_idx << 5) +% abi.read32(0x08046E88);
    abi.setRegNz(&rt.r[1], (pal_bank << 21) >> 16);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!abi.call(dma.copyMaskedVramHalfwordsA, 0x08046E71)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset summary cursor globals `[0x08048A78..0x08048A7C]` and tear down procs `[0x08048A80..0x08048A88]` (`0x08048A44`).
pub fn func_08048A44() callconv(.c) void {
    if (!abi.enter(0x08048A44)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    abi.write16(abi.read32(0x08048A78), 0);
    abi.write16(abi.read32(0x08048A7C), 0);
    rt.r[0] = abi.read32(0x08048A80);
    if (!proc_mod.killProcByCallbackCall(0x08048A57)) return;

    abi.fetches(6);
    const shared_proc = abi.read32(0x08048A84);
    inline for ([_]u32{ 0x08048A5F, 0x08048A65, 0x08048A6B }) |ret_addr| {
        if (ret_addr != 0x08048A5F) abi.fetches(5);
        rt.r[0] = shared_proc;
        if (!abi.call(low_peel_6.func_0801329C, ret_addr)) return;
    }

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08048A88);
    if (!proc_mod.killProcByCallbackCall(0x08048A71)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Position and draw battle results panel via `0x08013578`, `0x08048F5C`, palettes `0x380`/`0x360`, and spawn `[0x0804929C]` (`0x08049220`).
pub fn func_08049220() callconv(.c) void {
    if (!abi.enter(0x08049220)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const sp_base = rt.r[13];
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x0804928C))));
    rt.r[1] = sp_base;
    rt.r[2] = sp_base +% 2;
    if (!abi.call(sprite_anim.func_08013578, 0x08049237)) return;

    abi.fetches(24);
    const panel = abi.read32(abi.read32(0x08049290));
    const px = abi.read16(sp_base);
    const py = abi.read16(sp_base +% 2);
    const prev_st = abi.read16(panel +% 4);
    abi.write16(panel +% 0x14, px -% 4);
    abi.write16(panel +% 0x16, py +% 2);
    abi.write16(panel +% 0x18, prev_st);
    rt.r[0] = (px +% 0x2A) & 0xFFFF;
    rt.r[1] = (py +% 7) & 0xFFFF;
    rt.r[2] = (prev_st +% 0xC0) & 0xFFFF;
    rt.r[3] = panel;
    if (!abi.call(low_peel_12.func_08048F5C, 0x08049263)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08049294);
    abi.setRegNz(&rt.r[1], 0x380);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0804926F)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08049298);
    abi.setRegNz(&rt.r[1], 0x360);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0804927B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0804929C);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, 0x08049283)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA two-digit countdown glyphs (`0x61 - r1`) into BG VRAM row `r0` (`0x08049674`).
pub fn func_08049674() callconv(.c) void {
    if (!abi.enter(0x08049674)) return;
    abi.fetches(18);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const row = rt.r[0] & 0xFFFF;
    const digits_val = (0x61 -% (rt.r[1] & 0xFFFF)) & 0xFFFF;
    rt.r[0] = digits_val;
    abi.setRegNz(&rt.r[1], 0xA);
    if (!math.divUnsigned32Call(0x08049695)) return;

    abi.fetches(15);
    const gfx_src = abi.read32(0x080496DC);
    const vram_dst = abi.read32(0x080496E0);
    if (!dma.copyAutoCall(((rt.r[0] << 16) >> 11) +% gfx_src, ((row +% 0x1D) << 5) +% vram_dst, 0x20, 0x080496AF)) return;

    abi.fetches(6);
    rt.r[0] = digits_val;
    abi.setRegNz(&rt.r[1], 0xA);
    if (!math.modUnsigned32Call(0x080496B7)) return;

    abi.fetches(15);
    if (!dma.copyAutoCall(((rt.r[0] << 16) >> 11) +% 0x140 +% gfx_src, ((row +% 0x1E) << 5) +% vram_dst, 0x20, 0x080496D1)) return;

    abi.fetches(7);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA two halves (`q*0x100` & `rem*0x100+0x600`) of numeric/letter strip for `(r0 - 1) /% 6` (`0x080496E4`).
pub fn func_080496E4() callconv(.c) void {
    if (!abi.enter(0x080496E4)) return;
    abi.fetches(17);
    abi.pushLr();
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const idx = (rt.r[0] & 0xFFFF) -% 1;
    const base_tile = rt.r[1] & 0xFFFF;
    rt.r[0] = idx;
    abi.setRegNz(&rt.r[1], 6);
    if (!math.modSigned32Call(0x08049703)) return;

    abi.fetches(17);
    const gfx_src = abi.read32(0x08049750);
    const vram_dst = abi.read32(0x08049754);
    if (!dma.copyAutoCall(((rt.r[0] << 16) >> 8) +% gfx_src, ((base_tile +% 0xC0) << 5) +% vram_dst, 0x100, 0x08049721)) return;

    abi.fetches(6);
    rt.r[0] = idx;
    abi.setRegNz(&rt.r[1], 6);
    if (!math.divSigned32Call(0x08049729)) return;

    abi.fetches(15);
    if (!dma.copyAutoCall(((rt.r[0] << 16) >> 8) +% 0x600 +% gfx_src, ((base_tile +% 0xC8) << 5) +% vram_dst, 0x100, 0x08049743)) return;

    abi.fetches(8);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[9] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decompress `(r0 - 1) /% 6` rank/header graphics via `0x0800FE24` into `base_tile + 0xDC/0xE4` (`0x08049758`).
pub fn func_08049758() callconv(.c) void {
    if (!abi.enter(0x08049758)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const idx = (rt.r[0] & 0xFFFF) -% 1;
    const base_tile = rt.r[1] & 0xFFFF;
    rt.r[0] = idx;
    abi.setRegNz(&rt.r[1], 6);
    if (!math.modSigned32Call(0x08049771)) return;

    abi.fetches(14);
    const vram_dst = abi.read32(0x080497B0);
    rt.r[0] = abi.read32(abi.read32(0x080497AC) +% ((rt.r[0] << 16) >> 14));
    abi.setRegNz(&rt.r[1], ((base_tile +% 0xDC) << 5) +% vram_dst);
    if (!dma.copyVramCheckedCall(0x08049789)) return;

    abi.fetches(6);
    rt.r[0] = idx;
    abi.setRegNz(&rt.r[1], 6);
    if (!math.divSigned32Call(0x08049791)) return;

    abi.fetches(13);
    rt.r[0] = abi.read32(abi.read32(0x080497B4) +% ((rt.r[0] << 16) >> 14));
    abi.setRegNz(&rt.r[1], ((base_tile +% 0xE4) << 5) +% vram_dst);
    if (!dma.copyVramCheckedCall(0x080497A7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down result overlay procs `[0x0804985C..0x0804986C]` and flush `0x080498B0` (`0x08049834`).
pub fn func_08049834() callconv(.c) void {
    if (!abi.enter(0x08049834)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0804985C);
    if (!proc_mod.killProcByCallbackCall(0x0804983D)) return;
    inline for (
        [_]u32{ 0x08049860, 0x08049864, 0x08049868, 0x0804986C },
        [_]u32{ 0x08049843, 0x08049849, 0x0804984F, 0x08049855 },
    ) |ref, ret_addr| {
        abi.fetches(5);
        rt.r[0] = abi.read32(ref);
        if (!abi.call(low_peel_6.func_0801329C, ret_addr)) return;
    }
    abi.fetches(4);
    if (!abi.call(func_080498B0, 0x08049859)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Load active page background (`0x0800FE18`), palette `0x380`, and run `0x08049C8C` after `0x080136A4` (`0x08049CF0`).
pub fn func_08049CF0() callconv(.c) void {
    if (!abi.enter(0x08049CF0)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08049D4C))));
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_3.func_080136A4, 0x08049CFF)) return;

    abi.fetches(20);
    const gfx_tbl = abi.read32(0x08049D50);
    const meta_tbl = abi.read32(0x08049D54);
    const map_arr = abi.read32(0x08049D58);
    const page_ptr = abi.read32(0x08049D5C);
    const item_id = abi.read8(map_arr +% abi.read8(page_ptr));
    const gfx_id = abi.read8(meta_tbl +% (@as(u32, item_id) *% 0xC) +% 0xA);
    rt.r[0] = abi.read32(gfx_tbl +% (@as(u32, gfx_id) << 2));
    rt.r[1] = abi.read32(0x08049D60);
    if (!hw.syncDisplayRegCall(0x08049D23)) return;

    abi.fetches(18);
    const item_id2 = abi.read8(map_arr +% abi.read8(page_ptr));
    const pal_id = abi.read8(meta_tbl +% (@as(u32, item_id2) *% 0xC) +% 8);
    rt.r[0] = (@as(u32, pal_id) << 5) +% abi.read32(0x08049D64);
    abi.setRegNz(&rt.r[1], 0x380);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08049D43)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_2.func_08049C8C, 0x08049D47)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Bind War Room / CO slot `u8(r0)` to entry `u8(r1)` via `0x0800FE18` and palette `0x08011330` (`0x0804A20C`).
pub fn func_0804A20C() callconv(.c) void {
    if (!abi.enter(0x0804A20C)) return;
    abi.fetches(34);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot = rt.r[0] & 0xFF;
    const idx = rt.r[1] & 0xFF;
    const state_ref = abi.read32(0x0804A268);
    const dst_byte_addr = abi.read32(state_ref) +% 0x30 +% slot;
    abi.write8(dst_byte_addr, abi.read8(abi.read32(0x0804A26C) +% idx));
    const entry_off = @as(u32, abi.read8(dst_byte_addr) & 0x7F) *% 0xC;
    const meta_tbl = abi.read32(0x0804A270);
    rt.r[0] = abi.read32(meta_tbl +% entry_off +% 4);
    rt.r[1] = (slot << 11) +% abi.read32(0x0804A274);
    if (!hw.syncDisplayRegCall(0x0804A24D)) return;

    abi.fetches(13);
    const pal_id = abi.read8(meta_tbl +% entry_off +% 8);
    rt.r[0] = (@as(u32, pal_id) << 5) +% abi.read32(0x0804A278);
    abi.setRegNz(&rt.r[1], (slot +% 0x16) << 5);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0804A263)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Measure stacked text lines (`0x0802FC70` ids `0x6D`, `0x6E`) and upload rank icon palette (`0x08011330`) (`0x0804B72C`).
pub fn func_0804B72C() callconv(.c) void {
    if (!abi.enter(0x0804B72C)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    var cur_y = rt.r[0] & 0xFFFF;
    const pal_slot = rt.r[1] & 0xFFFF;
    rt.r[0] = cur_y;
    abi.setRegNz(&rt.r[1], 0x6D);
    if (!battle.resolveCombatStateCall(0x0804B743)) return;

    abi.fetches(9);
    cur_y = (cur_y +% rt.r[0]) & 0xFFFF;
    rt.r[0] = cur_y;
    abi.setRegNz(&rt.r[1], 0x6E);
    if (!battle.resolveCombatStateCall(0x0804B751)) return;

    abi.fetches(17);
    const pal_idx = abi.read8(abi.read32(0x0804B774) +% 0x194);
    rt.r[0] = (@as(u32, pal_idx) << 5) +% abi.read32(0x0804B778);
    abi.setRegNz(&rt.r[1], ((pal_slot +% 0x10) << 21) >> 16);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0804B76F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear `17x4` panel box on `[0x0804C6DC]`, tear down proc `[0x0804C6E0]`, and run callback `0x080183C0` (`0x0804C69C`).
pub fn func_0804C69C() callconv(.c) void {
    if (!abi.enter(0x0804C69C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 8;

    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(low_peel_1.func_08018E10, 0x0804C6A7)) return;

    abi.fetches(13);
    abi.write32(rt.r[13], 4);
    abi.write32(rt.r[13] +% 4, 0x174);
    rt.r[0] = abi.read32(0x0804C6DC);
    abi.setRegNz(&rt.r[1], 7);
    abi.setRegNz(&rt.r[2], 0xF);
    abi.setRegNz(&rt.r[3], 0x17);
    if (!hw.fillTileRectCall(0x0804C6BD)) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0804C6C1)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0804C6E0);
    if (!proc_mod.killProcByCallbackCall(0x0804C6C7)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(abi.read32(abi.read32(0x0804C6E4)) +% abi.read32(0x0804C6E8));
    if (!abi.call(low_peel_6.func_080183C0, 0x0804C6D5)) return;

    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}

/// Enable UI overlay window + alpha blend registers (`[0x0804CC70..0x0804CC94]`) around `0x080104B0` (`0x0804CBE0`).
pub fn func_0804CBE0() callconv(.c) void {
    if (!abi.enter(0x0804CBE0)) return;
    abi.fetches(7);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    if (!abi.call(low_peel_3.func_080104D4, 0x0804CBEB)) return;

    abi.fetches(45);
    const dispcnt_hi_ptr = abi.read32(0x0804CC70) +% 1;
    abi.write8(dispcnt_hi_ptr, abi.read8(dispcnt_hi_ptr) | 0x20);
    abi.write8(abi.read32(0x0804CC74), 2);
    abi.write8(abi.read32(0x0804CC78), 0x72);
    abi.write8(abi.read32(0x0804CC7C), 0xEF);
    abi.write8(abi.read32(0x0804CC80), 0xA0);
    const winin_lo = abi.read32(0x0804CC84);
    abi.write8(winin_lo, abi.read8(winin_lo) | 1 | 2 | 4 | 8 | 0x10);
    const winout_lo = abi.read32(0x0804CC88);
    abi.write8(winout_lo, abi.read8(winout_lo) | 1 | 2 | 4 | 8 | 0x10 | 0x20);
    if (!abi.call(hw.clearWindowShadows, 0x0804CC41)) return;

    abi.fetches(25);
    const bld = abi.read32(0x0804CC8C);
    const bld_lo = (abi.read8(bld) & 0x3F) | 0x40 | 2;
    abi.write8(bld, bld_lo);
    abi.write8(bld +% 1, abi.read8(bld +% 1) | 8 | 0x10);
    abi.write16(abi.read32(0x0804CC90), 0xF);
    const bldy_ptr = abi.read32(0x0804CC94);
    abi.write16(bldy_ptr, 6);
    abi.setRegNz(&rt.r[0], 6);
    rt.r[1] = bldy_ptr;
    rt.r[2] = bld;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA four 0x100-byte portrait/UI strips (`[0x0804DAC0..0x0804DADC]`) via `0x0800FDA4` (`0x0804DA8C`).
pub fn func_0804DA8C() callconv(.c) void {
    if (!abi.enter(0x0804DA8C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = abi.read32(0x0804DAC0);
    rt.r[1] = abi.read32(0x0804DAC4);
    abi.setRegNz(&rt.r[2], 0x100);
    if (!dma.copyAutoAbiCall(0x0804DA9D)) return;

    inline for (
        [_][2]u32{
            .{ 0x0804DAC8, 0x0804DACC },
            .{ 0x0804DAD0, 0x0804DAD4 },
            .{ 0x0804DAD8, 0x0804DADC },
        },
        [_]u32{ 0x0804DAA7, 0x0804DAB1, 0x0804DABB },
    ) |pair, ret_addr| {
        abi.fetches(7);
        rt.r[0] = abi.read32(pair[0]);
        rt.r[1] = abi.read32(pair[1]);
        abi.setRegNz(&rt.r[2], 0x100);
        if (!abi.call(dma.copyAutoAbi, ret_addr)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload dual `0x100`-byte font/border strips (`[0x0804F890..0x0804F898]`), configure alpha blend, and call `0x0800FC74` (`0x0804F838`).
pub fn func_0804F838() callconv(.c) void {
    if (!abi.enter(0x0804F838)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    if (!dma.copyAutoCall(abi.read32(0x0804F890), @as(u32, 0xC0) << 19, 0x100, 0x0804F84B)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x0804F894);
    rt.r[1] = abi.read32(0x0804F898);
    abi.setRegNz(&rt.r[2], 0x100);
    if (!dma.copyAutoAbiCall(0x0804F855)) return;

    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x0804F859)) return;

    abi.fetches(26);
    const bld = abi.read32(0x0804F89C);
    abi.write8(bld, (abi.read8(bld) & 0x3F) | 0x40 | 2);
    abi.write8(bld +% 1, abi.read8(bld +% 1) | 8 | 0x10);
    abi.write16(abi.read32(0x0804F8A0), 0xF);
    abi.write16(abi.read32(0x0804F8A4), 6);
    rt.r[0] = abi.read32(0x0804F8A8);
    if (!abi.call(low_peel_3.func_0800FC74, 0x0804F889)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear dialog overlay (`func_08046E24(0,0,0)`), hide BG3 (`0x08011834`), VBlank wait, and fade in (`0x0804F944`).
pub fn func_0804F944() callconv(.c) void {
    if (!abi.enter(0x0804F944)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(func_08046E24, 0x0804F951)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011834, 0x0804F955)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x0804F959)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0);
    rt.cpuSub(&rt.r[1], 0, 1, true);
    if (!abi.call(low_peel_6.func_08011660, 0x0804F963)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Render battle preview header lines (`0x080501DC`, `0x0802FC70` ids `0x54..0x56`), palette `0x260`, and chars `0x0800FE18` (`0x08050568`).
pub fn func_08050568() callconv(.c) void {
    if (!abi.enter(0x08050568)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const idx_byte = abi.read8(abi.read32(abi.read32(0x080505D4)) +% 0x2E);
    const row_addr = abi.read32(abi.read32(0x080505D8)) +% (@as(u32, idx_byte) *% 0x68) +% 0x2E;
    rt.r[0] = abi.read32(0x080505D0);
    abi.setRegNz(&rt.r[1], (@as(u32, 5) -% abi.read8(row_addr)) & 0xFFFF);
    if (!abi.call(func_080501DC, 0x0805058F)) return;

    abi.fetches(7);
    var y_cur = abi.read32(0x080505DC);
    rt.r[0] = y_cur;
    abi.setRegNz(&rt.r[1], 0x54);
    if (!battle.resolveCombatStateCall(0x08050599)) return;

    abi.fetches(10);
    y_cur = (y_cur +% rt.r[0]) & 0xFFFF;
    rt.r[0] = y_cur;
    abi.setRegNz(&rt.r[1], 0x55);
    if (!battle.resolveCombatStateCall(0x080505A9)) return;

    abi.fetches(9);
    y_cur = (y_cur +% rt.r[0]) & 0xFFFF;
    rt.r[0] = y_cur;
    abi.setRegNz(&rt.r[1], 0x56);
    if (!battle.resolveCombatStateCall(0x080505B7)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x080505E0);
    abi.setRegNz(&rt.r[1], 0x260);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x080505C3)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x080505E4);
    rt.r[1] = abi.read32(0x080505E8);
    if (!hw.syncDisplayRegCall(0x080505CB)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset BG scroll/window registers `[0x08050E98]=0`, `[0x08050E9C]=3` and disable BG1/2 layers (`0x08050E74`).
pub fn func_08050E74() callconv(.c) void {
    if (!abi.enter(0x08050E74)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.write16(abi.read32(0x08050E98), 0);
    abi.write16(abi.read32(0x08050E9C), 3);
    if (!abi.call(low_peel_3.func_0801193C, 0x08050E87)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_3.func_08011968, 0x08050E8B)) return;
    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08050E8F)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011824, 0x08050E93)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Tear down primary `[0x08051CD0]` and four shared `[0x08051CD4]` overlay procs (`0x08051CA8`).
pub fn func_08051CA8() callconv(.c) void {
    if (!abi.enter(0x08051CA8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = abi.read32(0x08051CD0);
    if (!proc_mod.killProcByCallbackCall(0x08051CB1)) return;

    abi.fetches(6);
    const shared_proc = abi.read32(0x08051CD4);
    inline for ([_]u32{ 0x08051CB9, 0x08051CBF, 0x08051CC5, 0x08051CCB }) |ret_addr| {
        if (ret_addr != 0x08051CB9) abi.fetches(5);
        rt.r[0] = shared_proc;
        if (!abi.call(low_peel_6.func_0801329C, ret_addr)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Setup tactical unit/CO action panel slot `u16(r0)` (`0x08053368`, `0x0800FE24`, `0x08013330`) (`0x0805390C`).
pub fn func_0805390C() callconv(.c) void {
    if (!abi.enter(0x0805390C)) return;
    abi.fetches(22);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const slot = rt.r[0] & 0xFFFF;
    abi.write16(abi.read32(0x08053990), @truncate(slot));
    const idx_val = abi.read16(abi.read32(0x08053998) +% (slot << 1));
    abi.write16(abi.read32(0x08053994), idx_val);
    const entry_off = @as(u32, idx_val) *% 0xC;
    const tag = abi.read16(abi.read32(0x0805399C) +% (slot << 4));
    rt.r[0] = slot;
    if (!abi.call(low_peel_8.func_08053368, 0x08053935)) return;

    abi.fetches(15);
    const anim_tbl = abi.read32(0x080539A0);
    const tag_off = @as(u32, tag) *% 0xC;
    abi.write32(rt.r[13] +% 4, anim_tbl);
    rt.r[0] = abi.read32(anim_tbl +% tag_off);
    rt.r[1] = abi.read32(abi.read32(0x080539A4) +% (slot << 2));
    if (!dma.copyVramCheckedCall(0x0805394F)) return;

    abi.fetches(25);
    const unit_tbl = abi.read32(0x080539A8);
    const anim_ref = abi.read32(rt.r[13] +% 4);
    const byte1 = abi.read16(unit_tbl +% (slot *% 0xA) +% 8);
    const delay_byte = ((byte1 *% 7) & 0xFF);
    abi.write32(rt.r[13], delay_byte);
    rt.r[0] = abi.read32(0x080539AC);
    abi.setRegNz(&rt.r[1], 1);
    rt.r[2] = abi.read32(anim_ref +% tag_off +% 8);
    rt.r[3] = abi.read32(anim_ref +% tag_off +% 4);
    _ = entry_off;
    if (!abi.call(low_peel_10.func_08013330, 0x0805397D)) return;

    abi.fetches(12);
    const signed_ret = rt.asrConst(rt.r[0] << 24, 24);
    const out_ptr = abi.read32(0x080539B0) +% (slot *% 0xA) +% 8;
    abi.write16(out_ptr, @truncate(signed_ret));
    abi.setRegNz(&rt.r[0], signed_ret);
    rt.r[1] = abi.read32(0x080539B0) +% 8;
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Render animated battle-unit cursor bracket sprites for slot `r0` (`0x0806E0E4`).
pub fn func_0806E0E4() callconv(.c) void {
    if (!abi.enter(0x0806E0E4)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[7] = rt.r[0];
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[7] +% 0x28)))) +% 0x20;
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(rt.r[7] +% 0x2A)));
    rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
    if (!abi.call(low_peel_9.func_0806E044, 0x0806E0F9)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[7] +% 0x28)))) +% 0x20;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[7] +% 0x2A)))) +% 0x10;
    rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
    if (!abi.call(hw.func_0806E098, 0x0806E10B)) return;

    abi.fetches(19);
    const mask_x = abi.read32(0x0806E15C);
    const mask_y_base = mask_x -% 0xE3;
    rt.r[0] = (0x200 +% abi.read16(rt.r[7] +% 0x28)) & mask_x;
    rt.r[1] = (abi.read16(rt.r[7] +% 0x2A) +% mask_y_base) & 0xFF;
    rt.r[2] = abi.read32(0x0806E160);
    rt.r[3] = abi.read16(rt.r[7] +% 0x3E);
    if (!hw.drawDispatchCall(0x0806E12D)) return;

    abi.fetches(17);
    rt.r[0] = (0x200 +% abi.read16(rt.r[7] +% 0x28)) & mask_x;
    rt.r[1] = (abi.read16(rt.r[7] +% 0x2A) +% 0x100) & 0xFF;
    rt.r[2] = abi.read32(0x0806E164);
    rt.r[3] = abi.read16(rt.r[7] +% 0x44);
    if (!hw.drawDispatchCall(0x0806E14B)) return;

    abi.fetches(10);
    abi.write8(rt.r[7] +% 0x49, abi.read8(rt.r[7] +% 0x48));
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

/// Queue active tactical dialog cursor indicator and arrow widgets (`0x0806F298`).
pub fn func_0806F298() callconv(.c) void {
    if (!abi.enter(0x0806F298)) return;
    abi.fetches(26);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const menu_ctx = abi.read32(abi.read32(0x0806F2F4));
    const slot_idx: u32 = @bitCast(abi.signExtend8(abi.read8(menu_ctx +% 0x36)));
    rt.r[4] = abi.read32(menu_ctx +% 0x48 +% (slot_idx << 2));
    rt.r[5] = @as(u32, abi.read8(menu_ctx +% 0x11 +% slot_idx)) << 2;

    const base_x: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)));
    const base_y: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x2A)));
    rt.r[0] = base_x;
    rt.r[1] = base_y +% rt.r[5];
    rt.r[2] = 0x11;
    rt.r[3] = 0x10;
    if (!abi.call(func_0806D714, 0x0806F2C9)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)))) +% 9;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x2A)))) +% (rt.r[5] -% 4);
    if (!abi.call(low_peel_9.func_0806D624, 0x0806F2DB)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)))) +% 9;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x2A)))) +% (rt.r[5] +% 0x1C);
    if (!abi.call(low_peel_9.func_0806D69C, 0x0806F2ED)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Configure dialog/results BG layers, scroll state, and effect timers on proc `r0` (`0x08071F68`).
pub fn func_08071F68() callconv(.c) void {
    if (!abi.enter(0x08071F68)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[5] = rt.r[0];
    if (!abi.call(hw.clearWindowShadows, 0x08071F71)) return;

    abi.fetches(56);
    const disp_ctl = abi.read32(0x08071FDC);
    const b0 = ((0x3F & @as(u32, abi.read8(disp_ctl))) | 0x40) & ~@as(u32, 0xF) | 0x10;
    abi.write8(disp_ctl, @truncate(b0));
    const b1 = (@as(u32, abi.read8(disp_ctl +% 1)) & ~@as(u32, 0x15)) | 0x0A;
    abi.write8(disp_ctl +% 1, @truncate(b1));
    abi.write16(abi.read32(0x08071FE0), 8);
    abi.write16(abi.read32(0x08071FE4), 8);
    const p2 = abi.read32(0x08071FE8);
    abi.write8(p2, @truncate(@as(u32, abi.read8(p2)) | 0x20));
    abi.write16(rt.r[5] +% 0x44, 0x10);
    abi.write32(rt.r[5] +% 0x30, 0x15);
    abi.write32(rt.r[5] +% 0x34, 0x4D);
    abi.write32(rt.r[5] +% 0x38, 0x85);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Launch campaign victory/match-result summary dialogue sequence for proc `r0` (`0x08072DB0`).
pub fn func_08072DB0() callconv(.c) void {
    if (!abi.enter(0x08072DB0)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x34;

    rt.r[4] = rt.r[0];
    rt.r[0] = 0;
    if (!abi.call(low_peel_5.func_0806CD78, 0x08072DBD)) return;

    abi.fetches(10);
    const step_ptr = abi.read32(0x08072E2C);
    const step_idx = abi.read8(step_ptr);
    abi.write8(step_ptr, step_idx +% 1);
    rt.r[0] = step_idx;
    if (!abi.call(low_peel_2.func_080702EC, 0x08072DCD)) return;

    abi.fetches(31);
    abi.write16(rt.r[4] +% 0x42, @truncate(rt.r[0]));
    const args = [_]u32{ 1, 0x64, 0x5A, 6, 4, 1, 0x13, 1, 0x64, 0xA, 1, 1 };
    inline for (args, 0..) |v, i| {
        abi.write32(rt.r[13] +% @as(u32, i * 4), v);
    }
    abi.write32(rt.r[13] +% 0x30, abi.read32(0x08072E30));
    rt.r[0] = 8;
    rt.r[1] = 3;
    rt.r[2] = 0xC;
    rt.r[3] = 0xE;
    if (!abi.call(campaign.func_08038A70, 0x08072E07)) return;

    abi.fetches(11);
    const p1 = abi.read32(0x08072E34);
    abi.write8(p1, @truncate(@as(u32, abi.read8(p1)) | 0x80));
    rt.r[0] = abi.read32(0x08072E38);
    rt.r[1] = 0;
    if (!proc_mod.spawnProcCall(0x08072E19)) return;

    abi.fetches(8);
    rt.r[1] = 0x10;
    rt.r[2] = 0;
    rt.r[3] = 0xFFFF_FFFE;
    if (!abi.call(func_08072C6C, 0x08072E25)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x34;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Enable blend/window BG layers and clear transition countdown on proc `r0` (`0x080747F8`).
pub fn func_080747F8() callconv(.c) void {
    if (!abi.enter(0x080747F8)) return;
    abi.fetches(81);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[9]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);

    abi.write16(rt.r[0] +% 0x44, 0x168);
    abi.write16(rt.r[0] +% 0x42, 0);

    const p1 = abi.read32(0x08074898);
    abi.write8(p1 +% 1, @truncate(@as(u32, abi.read8(p1 +% 1)) | 0x1F));

    const p2 = abi.read32(0x0807489C);
    abi.write8(p2 +% 0, @truncate(((0xC0 | @as(u32, abi.read8(p2))) & ~@as(u32, 3)) | 0x1C));
    abi.write8(p2 +% 1, @truncate(@as(u32, abi.read8(p2 +% 1)) & ~@as(u32, 0x1F)));

    abi.write16(abi.read32(0x080748A0), 0x10);
    const p4 = abi.read32(0x080748A4);
    abi.write8(p4, @truncate((@as(u32, abi.read8(p4)) | 3) & ~@as(u32, 0x1C)));

    const val = abi.read32(0x080748AC);
    abi.write16(abi.read32(0x080748A8), @truncate(val));
    abi.write16(abi.read32(0x080748B0), @truncate(val));

    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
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

/// Tear down campaign intro/title overlay screen and reset active proc (`0x08074C84`).
pub fn func_08074C84() callconv(.c) void {
    if (!abi.enter(0x08074C84)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(campaign.func_08038C44, 0x08074C8B)) return;
    abi.fetches(4);
    if (!abi.call(clusters_low_2.func_0800FC58, 0x08074C8F)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08074CA0);
    if (!proc_mod.killProcByCallbackCall(0x08074C95)) return;
    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08074CA4));
    if (!proc_mod.clearProcSlotCall(0x08074C9D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear and initialize dual 32x32 BG screens for summary/credits view (`0x080754F4`).
pub fn func_080754F4() callconv(.c) void {
    if (!abi.enter(0x080754F4)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    rt.r[0] = abi.read32(0x08075538);
    rt.r[1] = abi.read32(0x0807553C);
    if (!hw.syncDisplayRegCall(0x08075501)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08075540);
    if (!abi.call(low_peel_2.func_0806CD50, 0x08075507)) return;

    const fill_val = abi.read32(0x08075548);
    const bg_fills = [_][2]u32{
        .{ 0x08075544, 0x0807551B },
        .{ 0x0807554C, 0x0807552B },
    };
    inline for (bg_fills, 0..) |f, i| {
        abi.fetches(if (i == 0) 12 else 10);
        abi.write32(rt.r[13] +% 0, 0x20);
        abi.write32(rt.r[13] +% 4, fill_val);
        rt.r[0] = abi.read32(f[0]);
        rt.r[1] = 0;
        rt.r[2] = 0;
        rt.r[3] = 0x20;
        if (!abi.call(hw.func_08010C70, f[1])) return;
    }

    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x0807552F)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw campaign ending rank badge `(5 - r0)` and paired UI labels (`0x08075808`).
pub fn func_08075808() callconv(.c) void {
    if (!abi.enter(0x08075808)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    if (!abi.call(turn.scoreToRankGrade, 0x08075815)) return;

    abi.fetches(15);
    const rank_val: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    abi.write16(abi.read32(0x08075870), 0);
    rt.r[4] = abi.read32(0x08075874);
    rt.r[0] = rt.r[4];
    rt.r[1] = (5 -% rank_val) & 0xFFFF;
    if (!abi.call(func_080501DC, 0x0807582F)) return;

    abi.fetches(15);
    const pal_idx: u32 = abi.read8(abi.read32(0x08075878) +% (0x9F << 2));
    rt.r[0] = (pal_idx << 5) +% abi.read32(0x0807587C);
    rt.r[1] = 0x240;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08075849)) return;

    abi.fetches(10);
    abi.write32(rt.r[13] +% 0, abi.read32(0x08075880));
    rt.r[0] = 0x46;
    rt.r[1] = 0x82;
    rt.r[2] = rt.r[4];
    rt.r[3] = 2;
    if (!abi.call(func_0804FF1C, 0x08075859)) return;

    abi.fetches(10);
    abi.write32(rt.r[13] +% 0, abi.read32(0x08075888));
    rt.r[0] = 0x46;
    rt.r[1] = 0x8A;
    rt.r[2] = abi.read32(0x08075884);
    rt.r[3] = 2;
    if (!abi.call(func_0804FF1C, 0x08075869)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Set summary timer `(0xAD, 0x20)`, fade-in BGM track `0x79`, and reset OAM (`0x08075EB8`).
pub fn func_08075EB8() callconv(.c) void {
    if (!abi.enter(0x08075EB8)) return;
    abi.fetches(12);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x44, 0x20);
    abi.write16(rt.r[0] +% 0x42, 0xAD);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x08075ECD)) return;

    abi.fetches(7);
    rt.r[0] = 0x11;
    rt.r[1] = 0xFFFF_FFFF;
    if (!abi.call(low_peel_6.func_08011660, 0x08075ED7)) return;

    abi.fetches(4);
    if (!abi.call(tail_low.func_080796A4, 0x08075EDB)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, 0x08075EDF)) return;

    abi.fetches(5);
    rt.r[0] = 0x79;
    if (!abi.call(sound.func_0803D880, 0x08075EE5)) return;

    abi.fetches(4);
    abi.popReturn();
}

const UiAnimatorMode = enum {
    add160_a3_arr_shr2,
    addd4_rom2f_add2,
    direct_a4_u8,
    fixed2f8_a2,
    fixed2f8_a2_prio1,
    add_pool_3_shr4,
    stack_a2_a3_shr4,
    fixed_0_6,
};

const UiAnimatorSpawnCfg = struct {
    mode: UiAnimatorMode,
    entry_fetches: u32,
    high_regs: u8,
    pool0: u32,
    pool1: u32,
    pool2: u32 = 0,
    pool3: u32 = 0,
    finish_90c: bool,
    tail_scale: u32,
    ret_spawn: u32,
    ret_anim: u32,
    ret_pos: u32,
    ret_f0: u32,
    ret_f1: u32,
    ret_prio: u32 = 0,
    ret_t0: u32,
    ret_t1: u32,
};

fn spawnUiAnimatorSlot(comptime cfg: UiAnimatorSpawnCfg) void {
    abi.fetches(cfg.entry_fetches);
    const entry_sp = rt.r[13];
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    if (cfg.high_regs >= 3) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], saved_r10);
    }
    if (cfg.high_regs >= 2) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], saved_r9);
    }
    if (cfg.high_regs >= 1) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], saved_r8);
    }
    rt.r[13] -%= 4;

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    const a4 = switch (cfg.mode) {
        .direct_a4_u8 => abi.read32(entry_sp) & 0xFF,
        .stack_a2_a3_shr4 => abi.read32(entry_sp),
        else => 0,
    };

    rt.r[0] = abi.read32(cfg.pool0);
    rt.r[2] = switch (cfg.mode) {
        .stack_a2_a3_shr4 => a4,
        else => abi.read32(cfg.pool1),
    };
    abi.write32(rt.r[13], 0);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(low_peel_10.func_080133C0, cfg.ret_spawn)) return;

    abi.fetches(switch (cfg.mode) {
        .add160_a3_arr_shr2 => 15,
        .addd4_rom2f_add2 => 17,
        .direct_a4_u8, .stack_a2_a3_shr4, .fixed_0_6 => 10,
        .fixed2f8_a2, .fixed2f8_a2_prio1 => 11,
        .add_pool_3_shr4 => 14,
    });
    const slot_i32 = abi.signExtend8(@truncate(rt.r[0]));
    const slot: u32 = @bitCast(slot_i32);
    rt.r[0] = slot;
    switch (cfg.mode) {
        .add160_a3_arr_shr2 => {
            rt.r[1] = (a2 +% 0x160) & 0xFFFF;
            rt.r[2] = a3;
        },
        .addd4_rom2f_add2 => {
            rt.r[1] = (a2 +% 0xD4) & 0xFFFF;
            rt.r[2] = abi.read8(abi.read32(abi.read32(cfg.pool2)) +% 0x2F) +% 2;
        },
        .direct_a4_u8, .stack_a2_a3_shr4 => {
            rt.r[1] = a2;
            rt.r[2] = a3;
        },
        .fixed2f8_a2, .fixed2f8_a2_prio1 => {
            rt.r[1] = 0x2F8;
            rt.r[2] = a2;
        },
        .add_pool_3_shr4 => {
            rt.r[1] = (a2 +% abi.read32(cfg.pool2)) & 0xFFFF;
            abi.setRegNz(&rt.r[2], 3);
        },
        .fixed_0_6 => {
            abi.setRegNz(&rt.r[1], 0);
            abi.setRegNz(&rt.r[2], 6);
        },
    }
    if (!abi.call(proc_mod.func_0801381C, cfg.ret_anim)) return;

    abi.fetches(switch (cfg.mode) {
        .add160_a3_arr_shr2, .addd4_rom2f_add2, .add_pool_3_shr4 => 13,
        else => 11,
    });
    rt.r[0] = slot;
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(a0)));
    rt.r[2] = @bitCast(abi.signExtend16(@truncate(a1)));
    if (!abi.call(sprite_anim.func_08013550, cfg.ret_pos)) return;

    switch (cfg.mode) {
        .add160_a3_arr_shr2, .direct_a4_u8, .add_pool_3_shr4, .stack_a2_a3_shr4 => {
            const arr_pool = switch (cfg.mode) {
                .add160_a3_arr_shr2, .direct_a4_u8 => cfg.pool2,
                .add_pool_3_shr4 => cfg.pool3,
                .stack_a2_a3_shr4 => cfg.pool1,
                else => unreachable,
            };
            const field_val: u16 = switch (cfg.mode) {
                .add160_a3_arr_shr2 => @truncate(a2 >> 2),
                .direct_a4_u8 => @truncate(a4),
                .add_pool_3_shr4, .stack_a2_a3_shr4 => @truncate(a2 >> 4),
                else => unreachable,
            };
            abi.fetches(if (cfg.mode == .direct_a4_u8) 12 else 13);
            abi.write16(abi.read32(arr_pool) +% (slot *% 0x60) +% 0x1C, field_val);
        },
        else => abi.fetches(5),
    }

    rt.r[0] = slot;
    if (!abi.call(proc_mod.func_080147B8, cfg.ret_f0)) return;

    abi.fetches(5);
    rt.r[0] = slot;
    if (!abi.call(if (cfg.finish_90c) sprite_anim.func_0801490C else sprite_anim.func_080148DC, cfg.ret_f1)) return;

    if (cfg.ret_prio != 0) {
        abi.fetches(6);
        rt.r[0] = slot;
        abi.setRegNz(&rt.r[1], 1);
        if (!abi.call(low_peel_3.func_080136A4, cfg.ret_prio)) return;
    }

    abi.fetches(8);
    rt.r[0] = slot;
    rt.r[1] = cfg.tail_scale;
    if (!abi.call(sprite_anim.func_08013744, cfg.ret_t0)) return;

    abi.fetches(6);
    rt.r[0] = slot;
    rt.r[1] = cfg.tail_scale;
    if (!abi.call(sprite_anim.func_08013794, cfg.ret_t1)) return;

    abi.fetches(if (cfg.high_regs == 0) 6 else 7 +% cfg.high_regs);
    rt.r[13] +%= 4;
    if (cfg.high_regs == 1) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
    } else if (cfg.high_regs == 2) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[4] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
        rt.r[9] = rt.r[4];
    } else if (cfg.high_regs == 3) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[4] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[5] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
        rt.r[9] = rt.r[4];
        rt.r[10] = rt.r[5];
    }
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn UI animator slot `(a0, a1, a2 + 0x160, a3)` with `slot+0x1C = a2 >> 2` (`0x08040218`).
pub fn func_08040218() callconv(.c) void {
    if (!abi.enter(0x08040218)) return;
    spawnUiAnimatorSlot(.{
        .mode = .add160_a3_arr_shr2,
        .entry_fetches = 33,
        .high_regs = 3,
        .pool0 = 0x080402C8,
        .pool1 = 0x080402CC,
        .pool2 = 0x080402D0,
        .finish_90c = false,
        .tail_scale = 0x100,
        .ret_spawn = 0x08040257,
        .ret_anim = 0x08040271,
        .ret_pos = 0x08040287,
        .ret_f0 = 0x0804029D,
        .ret_f1 = 0x080402A3,
        .ret_t0 = 0x080402AF,
        .ret_t1 = 0x080402B7,
    });
}

/// Initialize CO/battle info screen layout, palettes, portraits & labels (`0x08041A80`).
pub fn func_08041A80() callconv(.c) void {
    if (!abi.enter(0x08041A80)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 8;

    rt.r[0] = abi.read32(0x08041B68);
    rt.r[1] = abi.read32(0x08041B6C);
    abi.write32(rt.r[13], abi.read32(0x08041B70));
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 4);
    if (!hw.copyTileRectCall(0x08041A99)) return;

    abi.fetches(7);
    const tile_base = abi.read32(0x08041B74);
    rt.r[0] = tile_base;
    abi.setRegNz(&rt.r[1], 0x38);
    if (!battle.resolveCombatStateCall(0x08041AA3)) return;

    abi.fetches(8);
    rt.r[0] = (rt.r[0] +% tile_base) & 0xFFFF;
    abi.setRegNz(&rt.r[1], 0x3B);
    if (!battle.resolveCombatStateCall(0x08041AAF)) return;

    abi.fetches(9);
    const idx_ptr = abi.read32(0x08041B78);
    rt.r[0] = abi.read16(idx_ptr);
    rt.r[1] = 0x160;
    if (!abi.call(low_peel_8.func_080465C8, 0x08041ABD)) return;

    abi.fetches(7);
    rt.r[0] = tile_base +% 0x1F;
    abi.setRegNz(&rt.r[1], 0x19);
    if (!battle.resolveCombatStateCall(0x08041AC7)) return;

    const lz_pairs = [_]struct { src: u32, dst: u32, ret: u32 }{
        .{ .src = 0x08041B7C, .dst = 0x08041B80, .ret = 0x08041ACF },
        .{ .src = 0x08041B84, .dst = 0x08041B88, .ret = 0x08041AD7 },
        .{ .src = 0x08041B8C, .dst = 0x08041B90, .ret = 0x08041ADF },
    };
    inline for (lz_pairs) |p| {
        abi.fetches(6);
        rt.r[0] = abi.read32(p.src);
        rt.r[1] = abi.read32(p.dst);
        if (!abi.call(low_peel_3.func_0800FE24, p.ret)) return;
    }

    abi.fetches(12);
    const state = abi.read32(0x08041B94);
    const pal_tbl = abi.read32(0x08041B98);
    rt.r[0] = (@as(u32, abi.read8(state +% 4)) << 5) +% pal_tbl;
    rt.r[1] = 0x280;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08041AF3)) return;

    abi.fetches(11);
    rt.r[0] = (@as(u32, abi.read8(state +% 0xCC)) << 5) +% pal_tbl;
    rt.r[1] = 0x2A0;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08041B05)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.lookupUnitRecordCall(0x08041B0B)) return;

    abi.fetches(25);
    const txt_dst = abi.read32(0x08041B9C);
    const title_tbl = abi.read32(0x08041BA0);
    const cur_idx = abi.read16(idx_ptr);
    const arr_base = abi.read32(abi.read32(0x08041BA4));
    const entry_off = cur_idx *% 0x68;
    const title_idx = abi.read8(arr_base +% entry_off +% 0x1A);
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 3;
    rt.r[1] = 5;
    rt.r[2] = txt_dst;
    rt.r[3] = abi.read32(title_tbl +% (@as(u32, title_idx) << 2));
    if (!sprite_anim.spawnSpriteAnimCall(0x08041B39)) return;

    abi.fetches(10);
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0x10;
    rt.r[1] = 5;
    rt.r[2] = txt_dst;
    rt.r[3] = abi.read32(0x08041BA8);
    if (!sprite_anim.spawnSpriteAnimCall(0x08041B49)) return;

    abi.fetches(10);
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0x18;
    rt.r[1] = 5;
    rt.r[2] = txt_dst;
    rt.r[3] = abi.read32(0x08041BAC);
    if (!sprite_anim.spawnSpriteAnimCall(0x08041B59)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_15.func_08041428, 0x08041B5D)) return;

    abi.fetches(8);
    rt.r[13] +%= 8;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear menu/UI overlay state fields in `[0x08041C30]` and reload screen resources (`0x08041BB0`).
pub fn func_08041BB0() callconv(.c) void {
    if (!abi.enter(0x08041BB0)) return;
    abi.fetches(27);
    abi.pushLr();

    const ptr_ref = abi.read32(0x08041C30);
    for ([_]u32{ 0x57, 0x50, 0x53, 0x54 }) |off| {
        abi.write8(abi.read32(ptr_ref) +% off, 0);
    }
    abi.write8(abi.read32(ptr_ref) +% 0x5F, @truncate(abi.read16(abi.read32(0x08041C34))));
    abi.write8(abi.read32(ptr_ref) +% 0x5A, 0);

    if (!abi.call(low_peel_3.func_08011910, 0x08041BE3)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_3.func_08011968, 0x08041BE7)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08041C38);
    rt.r[1] = abi.read32(0x08041C3C);
    abi.setRegNz(&rt.r[2], 0x60);
    if (!dma.copyAutoAbiCall(0x08041BF1)) return;

    abi.fetches(15);
    const faction = abi.read8(abi.read32(0x08041C40) +% (0x87 << 2));
    rt.r[0] = (@as(u32, faction) << 5) +% abi.read32(0x08041C44);
    rt.r[1] = 0x3C0;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08041C0B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08041C48);
    rt.r[1] = abi.read32(0x08041C4C);
    if (!dma.copyVramCheckedCall(0x08041C13)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08041C50);
    rt.r[1] = abi.read32(0x08041C54);
    if (!dma.copyVramCheckedCall(0x08041C1B)) return;

    const tail_calls = [_]struct { func: *const fn () callconv(.c) void, ret: u32 }{
        .{ .func = low_peel_18.func_08040BDC, .ret = 0x08041C1F },
        .{ .func = func_08040B00, .ret = 0x08041C23 },
        .{ .func = low_peel_1.func_08011804, .ret = 0x08041C27 },
        .{ .func = low_peel_1.func_08011824, .ret = 0x08041C2B },
    };
    inline for (tail_calls) |tc| {
        abi.fetches(4);
        if (!abi.call(tc.func, tc.ret)) return;
    }

    abi.fetches(4);
    abi.popReturn();
}

/// Spawn UI animator slot `(a0, a1, a2 + 0xD4, state[0x2F] + 2)` (`0x080421EC`).
pub fn func_080421EC() callconv(.c) void {
    if (!abi.enter(0x080421EC)) return;
    spawnUiAnimatorSlot(.{
        .mode = .addd4_rom2f_add2,
        .entry_fetches = 24,
        .high_regs = 1,
        .pool0 = 0x08042278,
        .pool1 = 0x0804227C,
        .pool2 = 0x08042280,
        .finish_90c = true,
        .tail_scale = 0x100,
        .ret_spawn = 0x08042219,
        .ret_anim = 0x08042237,
        .ret_pos = 0x0804224D,
        .ret_f0 = 0x08042253,
        .ret_f1 = 0x08042259,
        .ret_t0 = 0x08042265,
        .ret_t1 = 0x0804226D,
    });
}

/// Spawn UI animator slot `(a0, a1, a2, a3)` with `u8(stack_arg)` in `slot+0x1C` (`0x08047AB0`).
pub fn func_08047AB0() callconv(.c) void {
    if (!abi.enter(0x08047AB0)) return;
    spawnUiAnimatorSlot(.{
        .mode = .direct_a4_u8,
        .entry_fetches = 37,
        .high_regs = 3,
        .pool0 = 0x08047B58,
        .pool1 = 0x08047B5C,
        .pool2 = 0x08047B60,
        .finish_90c = false,
        .tail_scale = 0x100,
        .ret_spawn = 0x08047AF7,
        .ret_anim = 0x08047B07,
        .ret_pos = 0x08047B19,
        .ret_f0 = 0x08047B2D,
        .ret_f1 = 0x08047B33,
        .ret_t0 = 0x08047B3F,
        .ret_t1 = 0x08047B47,
    });
}

/// Draw two-digit UI indicator via `0x0807B488` / `0x0807B564` and `0x0801B888` (`0x0804901C`).
pub fn func_0804901C() callconv(.c) void {
    if (!abi.enter(0x0804901C)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r10);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const val = abi.read8(abi.read32(0x080490EC)) -% 1;
    rt.r[0] = val;
    abi.setRegNz(&rt.r[1], 6);
    if (!math.divSigned32Call(0x08049035)) return;

    abi.fetches(9);
    const mod_hi_x2 = (rt.r[0] & 0x7FFF) << 1;
    rt.r[0] = val;
    abi.setRegNz(&rt.r[1], 6);
    if (!math.modSigned32Call(0x08049043)) return;

    abi.fetches(49);
    const rem_idx = rt.r[0] & 0xFFFF;
    const rem_ptr = rem_idx +% abi.read32(0x080490F0);
    const tbl_base = abi.read32(0x080490F4);
    const sum_w = abi.read8(mod_hi_x2 +% 1 +% tbl_base) +% abi.read8(rem_ptr);
    const half_w: u32 = @bitCast(@as(i32, @bitCast(@as(u32, 0x30) -% sum_w)) >> 1);
    const state = abi.read32(abi.read32(0x080490F8));
    const base_x = (half_w +% abi.read16(state +% 0x14) +% abi.read32(0x080490FC)) & 0xFFFF;
    const x_mask = abi.read32(0x08049100);
    const draw_ptr = abi.read32(0x08049104);
    const attr_or = abi.read32(0x08049108);

    rt.r[0] = (abi.read16(state +% 0x1C) +% base_x -% 4) & x_mask;
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(abi.read16(state +% 0x16) +% abi.read16(state +% 0x1E))));
    rt.r[2] = draw_ptr;
    rt.r[3] = ((abi.read16(state +% 0x18) +% 0xDC) | attr_or) & 0xFFFF;
    if (!hw.drawDispatchCall(0x080490A1)) return;

    abi.fetches(32);
    const cur_state = abi.read32(abi.read32(0x080490F8));
    const delta = abi.read8(rem_ptr) -% abi.read8(mod_hi_x2 +% abi.read32(0x080490F4));
    const x2 = (base_x +% delta) & 0xFFFF;
    rt.r[0] = (abi.read16(cur_state +% 0x1C) +% x2 -% 2) & x_mask;
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(abi.read16(cur_state +% 0x16) +% abi.read16(cur_state +% 0x1E))));
    rt.r[2] = draw_ptr;
    rt.r[3] = ((abi.read16(cur_state +% 0x18) +% 0xE4) | attr_or) & 0xFFFF;
    if (!hw.drawDispatchCall(0x080490DD)) return;

    abi.fetches(9);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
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

/// Spawn UI animator slot `(a0, a1, 0x2F8, a2)` without priority bit (`0x0804A06C`).
pub fn func_0804A06C() callconv(.c) void {
    if (!abi.enter(0x0804A06C)) return;
    spawnUiAnimatorSlot(.{
        .mode = .fixed2f8_a2,
        .entry_fetches = 24,
        .high_regs = 1,
        .pool0 = 0x0804A0E8,
        .pool1 = 0x0804A0EC,
        .finish_90c = true,
        .tail_scale = 0x100,
        .ret_spawn = 0x0804A099,
        .ret_anim = 0x0804A0AB,
        .ret_pos = 0x0804A0BD,
        .ret_f0 = 0x0804A0C3,
        .ret_f1 = 0x0804A0C9,
        .ret_t0 = 0x0804A0D5,
        .ret_t1 = 0x0804A0DD,
    });
}

/// Spawn UI animator slot `(a0, a1, 0x2F8, a2)` and set priority flag `(slot, 1)` (`0x0804A0F0`).
pub fn func_0804A0F0() callconv(.c) void {
    if (!abi.enter(0x0804A0F0)) return;
    spawnUiAnimatorSlot(.{
        .mode = .fixed2f8_a2_prio1,
        .entry_fetches = 24,
        .high_regs = 1,
        .pool0 = 0x0804A174,
        .pool1 = 0x0804A178,
        .finish_90c = true,
        .tail_scale = 0x100,
        .ret_spawn = 0x0804A11D,
        .ret_anim = 0x0804A12F,
        .ret_pos = 0x0804A141,
        .ret_f0 = 0x0804A147,
        .ret_f1 = 0x0804A14D,
        .ret_prio = 0x0804A155,
        .ret_t0 = 0x0804A161,
        .ret_t1 = 0x0804A169,
    });
}

/// Render labeled stat triple `(header, body, label)` via `0x08012A68` / `0x08012B04` (`0x0804C7C0`).
pub fn func_0804C7C0() callconv(.c) void {
    if (!abi.enter(0x0804C7C0)) return;
    abi.fetches(37);
    const entry_sp = rt.r[13];
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r10);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 8;

    const col = rt.r[0] & 0xFF;
    const row = rt.r[1] & 0xFF;
    const dst = rt.r[2];
    const entry_idx = rt.r[3] & 0xFFFF;
    const pal_bits = (abi.read32(entry_sp) << 28) >> 16;
    const entry_base = abi.read32(0x0804C844) +% (entry_idx *% 24);

    abi.write32(rt.r[13], pal_bits);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = col;
    rt.r[1] = row;
    rt.r[2] = dst;
    rt.r[3] = abi.read32(entry_base);
    if (!sprite_anim.spawnSpriteAnimCall(0x0804C807)) return;

    abi.fetches(15);
    abi.write32(rt.r[13], pal_bits);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = col +% 0xE;
    rt.r[1] = row;
    rt.r[2] = dst;
    rt.r[3] = abi.read32(entry_base +% 4);
    if (!sprite_anim.spawnSpriteAnimExCall(0x0804C821)) return;

    abi.fetches(12);
    abi.write32(rt.r[13], pal_bits);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = col +% 0xF;
    rt.r[1] = row;
    rt.r[2] = dst;
    rt.r[3] = abi.read32(0x0804C848);
    if (!sprite_anim.spawnSpriteAnimCall(0x0804C835)) return;

    abi.fetches(10);
    rt.r[13] +%= 8;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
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

/// Spawn UI animator slot `(a0, a1, a2 + [0x0804FCE8], 3)` with scale `0x200` (primary, `0x0804FC40`).
pub fn func_0804FC40() callconv(.c) void {
    if (!abi.enter(0x0804FC40)) return;
    spawnUiAnimatorSlot(.{
        .mode = .add_pool_3_shr4,
        .entry_fetches = 27,
        .high_regs = 2,
        .pool0 = 0x0804FCE0,
        .pool1 = 0x0804FCE4,
        .pool2 = 0x0804FCE8,
        .pool3 = 0x0804FCEC,
        .finish_90c = false,
        .tail_scale = 0x200,
        .ret_spawn = 0x0804FC73,
        .ret_anim = 0x0804FC8B,
        .ret_pos = 0x0804FCA1,
        .ret_f0 = 0x0804FCB7,
        .ret_f1 = 0x0804FCBD,
        .ret_t0 = 0x0804FCC9,
        .ret_t1 = 0x0804FCD1,
    });
}

/// Spawn UI animator slot `(a0, a1, a2 + [0x0804FDC4], 3)` with scale `0x200` (secondary, `0x0804FD1C`).
pub fn func_0804FD1C() callconv(.c) void {
    if (!abi.enter(0x0804FD1C)) return;
    spawnUiAnimatorSlot(.{
        .mode = .add_pool_3_shr4,
        .entry_fetches = 27,
        .high_regs = 2,
        .pool0 = 0x0804FDBC,
        .pool1 = 0x0804FDC0,
        .pool2 = 0x0804FDC4,
        .pool3 = 0x0804FDC8,
        .finish_90c = false,
        .tail_scale = 0x200,
        .ret_spawn = 0x0804FD4F,
        .ret_anim = 0x0804FD67,
        .ret_pos = 0x0804FD7D,
        .ret_f0 = 0x0804FD93,
        .ret_f1 = 0x0804FD99,
        .ret_t0 = 0x0804FDA5,
        .ret_t1 = 0x0804FDAD,
    });
}

/// Spawn UI animator slot `(a0, a1, a2, a3, stack_arg)` with `slot+0x1C = a2 >> 4` (primary, `0x0804FF1C`).
pub fn func_0804FF1C() callconv(.c) void {
    if (!abi.enter(0x0804FF1C)) return;
    spawnUiAnimatorSlot(.{
        .mode = .stack_a2_a3_shr4,
        .entry_fetches = 32,
        .high_regs = 3,
        .pool0 = 0x0804FFBC,
        .pool1 = 0x0804FFC0,
        .finish_90c = false,
        .tail_scale = 0x100,
        .ret_spawn = 0x0804FF59,
        .ret_anim = 0x0804FF69,
        .ret_pos = 0x0804FF7B,
        .ret_f0 = 0x0804FF91,
        .ret_f1 = 0x0804FF97,
        .ret_t0 = 0x0804FFA3,
        .ret_t1 = 0x0804FFAB,
    });
}

/// Spawn UI animator slot `(a0, a1, a2, a3, stack_arg)` with `slot+0x1C = a2 >> 4` (secondary, `0x08050134`).
pub fn func_08050134() callconv(.c) void {
    if (!abi.enter(0x08050134)) return;
    spawnUiAnimatorSlot(.{
        .mode = .stack_a2_a3_shr4,
        .entry_fetches = 32,
        .high_regs = 3,
        .pool0 = 0x080501D4,
        .pool1 = 0x080501D8,
        .finish_90c = false,
        .tail_scale = 0x100,
        .ret_spawn = 0x08050171,
        .ret_anim = 0x08050181,
        .ret_pos = 0x08050193,
        .ret_f0 = 0x080501A9,
        .ret_f1 = 0x080501AF,
        .ret_t0 = 0x080501BB,
        .ret_t1 = 0x080501C3,
    });
}

/// Load tilesets `0x62..0x65` and `0x00..0x04` sequentially via `0x0802FC70`, then finish via `0x0800FE18` (`0x08050EB4`).
pub fn func_08050EB4() callconv(.c) void {
    if (!abi.enter(0x08050EB4)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const base = abi.read32(0x08050F40);
    const group0 = [_]struct { tile: u32, ret: u32 }{
        .{ .tile = 0x62, .ret = 0x08050EC1 },
        .{ .tile = 0x63, .ret = 0x08050ED1 },
        .{ .tile = 0x64, .ret = 0x08050EDF },
        .{ .tile = 0x65, .ret = 0x08050EED },
    };
    var acc: u32 = base;
    inline for (group0, 0..) |g, i| {
        if (i != 0) abi.fetches(if (i == 1) 10 else 9);
        rt.r[0] = acc;
        abi.setRegNz(&rt.r[1], g.tile);
        if (!abi.call(battle.func_0802FC70, g.ret)) return;
        if (i == 0) {
            acc = (rt.r[0] +% base) & 0xFFFF;
        } else if (i < 3) {
            acc = (acc +% rt.r[0]) & 0xFFFF;
        }
    }

    abi.fetches(7);
    const base1 = base +% 0x10;
    acc = base1;
    const group1 = [_]struct { tile: u32, ret: u32 }{
        .{ .tile = 0, .ret = 0x08050EF7 },
        .{ .tile = 1, .ret = 0x08050F07 },
        .{ .tile = 2, .ret = 0x08050F15 },
        .{ .tile = 3, .ret = 0x08050F23 },
        .{ .tile = 4, .ret = 0x08050F31 },
    };
    inline for (group1, 0..) |g, i| {
        if (i != 0) abi.fetches(if (i == 1) 10 else 9);
        rt.r[0] = acc;
        abi.setRegNz(&rt.r[1], g.tile);
        if (!abi.call(battle.func_0802FC70, g.ret)) return;
        if (i == 0) {
            acc = (rt.r[0] +% base1) & 0xFFFF;
        } else if (i < 4) {
            acc = (acc +% rt.r[0]) & 0xFFFF;
        }
    }

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08050F44);
    rt.r[1] = abi.read32(0x08050F48);
    if (!hw.syncDisplayRegCall(0x08050F39)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down battle results / map procs via `0x08049834` and 20 `0x0801329C` calls (`0x080518B4`).
pub fn func_080518B4() callconv(.c) void {
    if (!abi.enter(0x080518B4)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    if (!abi.call(func_08049834, 0x080518BB)) return;

    const kill_list = [_]struct { pool: u32, reload: bool, ret: u32 }{
        .{ .pool = 0x0805193C, .reload = true, .ret = 0x080518C1 },
        .{ .pool = 0x08051940, .reload = true, .ret = 0x080518C7 },
        .{ .pool = 0x08051944, .reload = true, .ret = 0x080518CD },
        .{ .pool = 0x08051948, .reload = true, .ret = 0x080518D5 },
        .{ .pool = 0x08051948, .reload = false, .ret = 0x080518DB },
        .{ .pool = 0x08051948, .reload = false, .ret = 0x080518E1 },
        .{ .pool = 0x08051948, .reload = false, .ret = 0x080518E7 },
        .{ .pool = 0x0805194C, .reload = true, .ret = 0x080518EF },
        .{ .pool = 0x0805194C, .reload = false, .ret = 0x080518F5 },
        .{ .pool = 0x0805194C, .reload = false, .ret = 0x080518FB },
        .{ .pool = 0x0805194C, .reload = false, .ret = 0x08051901 },
        .{ .pool = 0x0805194C, .reload = false, .ret = 0x08051907 },
        .{ .pool = 0x0805194C, .reload = false, .ret = 0x0805190D },
        .{ .pool = 0x08051950, .reload = true, .ret = 0x08051913 },
        .{ .pool = 0x08051954, .reload = true, .ret = 0x08051919 },
        .{ .pool = 0x08051958, .reload = true, .ret = 0x0805191F },
        .{ .pool = 0x0805195C, .reload = true, .ret = 0x08051925 },
        .{ .pool = 0x08051960, .reload = true, .ret = 0x0805192B },
        .{ .pool = 0x08051964, .reload = true, .ret = 0x08051931 },
        .{ .pool = 0x08051968, .reload = true, .ret = 0x08051937 },
    };
    var cached_arg: u32 = 0;
    inline for (kill_list, 0..) |k, i| {
        const is_first_group = (i == 3 or i == 7);
        abi.fetches(if (is_first_group) 6 else 5);
        if (k.reload) cached_arg = abi.read32(k.pool);
        rt.r[0] = cached_arg;
        if (!abi.call(low_peel_6.func_0801329C, k.ret)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn UI animator slot `(a0, a1, 0, 6)` with `0x0801490C` (`0x08051DE8`).
pub fn func_08051DE8() callconv(.c) void {
    if (!abi.enter(0x08051DE8)) return;
    spawnUiAnimatorSlot(.{
        .mode = .fixed_0_6,
        .entry_fetches = 17,
        .high_regs = 0,
        .pool0 = 0x08051E50,
        .pool1 = 0x08051E54,
        .finish_90c = true,
        .tail_scale = 0x100,
        .ret_spawn = 0x08051E07,
        .ret_anim = 0x08051E17,
        .ret_pos = 0x08051E29,
        .ret_f0 = 0x08051E2F,
        .ret_f1 = 0x08051E35,
        .ret_t0 = 0x08051E41,
        .ret_t1 = 0x08051E49,
    });
}

/// Upload combat summary panel graphics, palettes, unit detail rows & gauges (`0x0805DD64`).
pub fn func_0805DD64() callconv(.c) void {
    if (!abi.enter(0x0805DD64)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const head_dma = [_]struct { src: u32, dst: u32, len: u32, ret: u32 }{
        .{ .src = 0x0805DE34, .dst = 0x0805DE38, .len = 0xA0, .ret = 0x0805DD71 },
        .{ .src = 0x0805DE3C, .dst = 0x0805DE40, .len = 0xA0, .ret = 0x0805DD7B },
        .{ .src = 0x0805DE44, .dst = 0x0805DE48, .len = 0x90, .ret = 0x0805DD85 },
    };
    inline for (head_dma, 0..) |d, i| {
        if (i != 0) abi.fetches(7);
        rt.r[0] = abi.read32(d.src);
        rt.r[1] = abi.read32(d.dst);
        abi.setRegNz(&rt.r[2], d.len);
        if (!abi.call(bios.func_080796C0, d.ret)) return;
    }

    abi.fetches(12);
    const tbl_ptr = abi.read32(0x0805DE4C);
    const side_ptr = abi.read32(0x0805DE50);
    rt.r[0] = abi.read32(tbl_ptr +% (@as(u32, abi.read8(side_ptr)) << 2));
    rt.r[1] = abi.read32(0x0805DE54);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.func_080796C0, 0x0805DD99)) return;

    abi.fetches(10);
    rt.r[0] = abi.read32(tbl_ptr +% (@as(u32, abi.read8(side_ptr +% 1)) << 2));
    rt.r[1] = abi.read32(0x0805DE58);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.func_080796C0, 0x0805DDA9)) return;

    abi.fetches(6);
    const pair_ptr = abi.read32(0x0805DE5C);
    rt.r[0] = abi.read16(pair_ptr);
    if (!abi.call(unit.func_0805DE84, 0x0805DDB1)) return;

    abi.fetches(5);
    rt.r[0] = abi.read16(pair_ptr +% 2);
    if (!abi.call(unit.func_0805E0AC, 0x0805DDB7)) return;

    abi.fetches(7);
    const gauge_ptr = abi.read32(0x0805DE60);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[1] = abi.read16(gauge_ptr);
    if (!abi.call(func_0805E2DC, 0x0805DDC1)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 1);
    rt.r[1] = abi.read16(gauge_ptr +% 2);
    if (!abi.call(func_0805E2DC, 0x0805DDC9)) return;

    abi.fetches(7);
    const stats_ptr = abi.read32(0x0805DE64);
    rt.r[0] = abi.read16(stats_ptr +% 0xE);
    abi.setRegNz(&rt.r[1], 0xA);
    if (!math.divUnsigned32Call(0x0805DDD3)) return;

    abi.fetches(9);
    const v0 = rt.r[0] & 0xFFFF;
    rt.r[0] = abi.read16(stats_ptr +% 0x1E);
    abi.setRegNz(&rt.r[1], 0xA);
    if (!math.divUnsigned32Call(0x0805DDE1)) return;

    abi.fetches(20);
    const v1 = rt.r[0] & 0xFFFF;
    const digit_tbl = abi.read32(0x0805DE68);
    const src0_off = (@as(u32, abi.read16(digit_tbl +% (v0 << 1))) << 21) >> 16;
    const src1_off = (@as(u32, abi.read16(digit_tbl +% (v1 << 1))) << 21) >> 16;
    rt.r[0] = src0_off +% abi.read32(0x0805DE6C);
    rt.r[1] = abi.read32(0x0805DE70);
    abi.setRegNz(&rt.r[2], 0x40);
    if (!abi.call(bios.func_080796C0, 0x0805DE05)) return;

    abi.fetches(10);
    rt.r[0] = src1_off +% abi.read32(0x0805DE74);
    rt.r[1] = abi.read32(0x0805DE78);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!abi.call(bios.func_080796C0, 0x0805DE15)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x0805DE7C);
    rt.r[1] = abi.read32(0x0805DE80);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.func_080796C0, 0x0805DE1F)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0x30);
    if (!abi.call(unit.func_0805E3A8, 0x0805DE27)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 1);
    abi.setRegNz(&rt.r[1], 0x40);
    if (!abi.call(unit.func_0805E3A8, 0x0805DE2F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Apply compressed UI tile strip for entry `(index_u8, offset_s16)` using LUT `[0x08040308]` (`0x080402D4`).
pub fn func_080402D4() callconv(.c) void {
    if (!abi.enter(0x080402D4)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const y_off = abi.arg(1) & 0xFFFF;
    const lut_base = abi.read32(0x08040308);
    rt.r[4] = y_off;
    rt.r[5] = lut_base;
    rt.r[0] = abi.arg(0) & 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(co.func_0801BE04, 0x080402E7)) return;

    abi.fetches(15);
    const idx = rt.r[0] & 0xFF;
    const src = abi.read32(lut_base +% (idx *% 36));
    const dst = (@as(u32, @bitCast(abi.signExtend16(@truncate(y_off)))) << 5) +% abi.read32(0x0804030C);
    rt.r[4] = dst;
    rt.r[0] = src;
    rt.r[1] = dst;
    if (!hw.syncDisplayRegCall(0x08040303)) return;

    abi.fetches(3 + 3);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn UI animator slot with stack arg `[sp]` and `slot+0x1C = a2 >> 4` (`0x0804FE74`).
pub fn func_0804FE74() callconv(.c) void {
    if (!abi.enter(0x0804FE74)) return;
    spawnUiAnimatorSlot(.{
        .mode = .stack_a2_a3_shr4,
        .entry_fetches = 32,
        .high_regs = 3,
        .pool0 = 0x0804FF14,
        .pool1 = 0x0804FF18,
        .finish_90c = false,
        .tail_scale = 0x200,
        .ret_spawn = 0x0804FEB1,
        .ret_anim = 0x0804FEC1,
        .ret_pos = 0x0804FED3,
        .ret_f0 = 0x0804FEE9,
        .ret_f1 = 0x0804FEEF,
        .ret_t0 = 0x0804FEFB,
        .ret_t1 = 0x0804FF03,
    });
}

/// Query two UI metric slots via `0x0802FC70` and chain total with slot `0x57` (`0x080501DC`).
pub fn func_080501DC() callconv(.c) void {
    if (!abi.enter(0x080501DC)) return;
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(4);
    const base_val = abi.arg(0) & 0xFFFF;
    const raw_b = abi.arg(1);
    rt.r[4] = base_val;
    rt.r[0] = base_val;
    rt.r[1] = ((raw_b << 16) +% (0x9C << 15)) >> 16;
    rt.updateNz(rt.r[1]);
    if (!battle.resolveCombatStateCall(0x080501F5)) return;

    abi.fetches(3 + 6);
    const sum = (base_val +% rt.r[0]) & 0xFFFF;
    rt.r[4] = sum;
    rt.r[0] = sum;
    abi.setRegNz(&rt.r[1], 0x57);
    abi.fetches(3);
    if (!battle.resolveCombatStateCall(0x08050203)) return;

    abi.fetches(3 + 3 + 4);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

fn callTextLabel(x: u32, y: u32, str_ptr: u32, ret_lr: u32) bool {
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = str_ptr;
    rt.updateNz(y);
    return abi.call(low_peel_6.func_0800FADC, ret_lr);
}

fn callTextNum(x: u32, y: u32, val: u32, ret_lr: u32) bool {
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = val;
    rt.updateNz(y);
    return abi.call(low_peel_6.func_0800FB58, ret_lr);
}

/// Draw unit/CO statistics summary two-column grid (`0x0805EC80`).
pub fn func_0805EC80() callconv(.c) void {
    if (!abi.enter(0x0805EC80)) return;
    abi.fetches(22);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);

    const h0 = abi.read16(abi.read32(0x0805EE48) +% (abi.read16(abi.read32(0x0805EE4C)) << 1));
    const h1 = abi.read16(abi.read32(0x0805EE50) +% (abi.read16(abi.read32(0x0805EE54)) << 1));
    if (!callTextLabel(h0, h1, abi.read32(0x0805EE58), 0x0805ECA9)) return;

    abi.fetches(12);
    const h2 = abi.read16(abi.read32(0x0805EE5C) +% (abi.read16(abi.read32(0x0805EE60)) << 1));
    if (!callTextLabel(h2, 0x64, abi.read32(0x0805EE64), 0x0805ECBD)) return;

    const left_labels = [_]struct { x: u32, y: u32, pool: u32, ret: u32 }{
        .{ .x = 0x00, .y = 0x00, .pool = 0x0805EE68, .ret = 0x0805ECC7 },
        .{ .x = 0x10, .y = 0x10, .pool = 0x0805EE6C, .ret = 0x0805ECD1 },
        .{ .x = 0x10, .y = 0x18, .pool = 0x0805EE70, .ret = 0x0805ECDB },
        .{ .x = 0x10, .y = 0x20, .pool = 0x0805EE74, .ret = 0x0805ECE7 },
        .{ .x = 0x10, .y = 0x28, .pool = 0x0805EE78, .ret = 0x0805ECF5 },
        .{ .x = 0x10, .y = 0x30, .pool = 0x0805EE7C, .ret = 0x0805ED03 },
        .{ .x = 0x10, .y = 0x38, .pool = 0x0805EE80, .ret = 0x0805ED11 },
        .{ .x = 0x10, .y = 0x40, .pool = 0x0805EE84, .ret = 0x0805ED1D },
        .{ .x = 0x10, .y = 0x48, .pool = 0x0805EE88, .ret = 0x0805ED29 },
    };
    const left_fetches = [_]u32{ 7, 7, 7, 8, 9, 9, 9, 8, 8 };
    inline for (left_labels, left_fetches) |row, f| {
        abi.fetches(f);
        if (!callTextLabel(row.x, row.y, abi.read32(row.pool), row.ret)) return;
    }

    abi.fetches(8);
    const stats_ptr = abi.read32(0x0805EE8C);
    const left_vals = [_]struct { off: u32, y: u32, ret: u32 }{
        .{ .off = 0x0, .y = 0x10, .ret = 0x0805ED35 },
        .{ .off = 0x2, .y = 0x18, .ret = 0x0805ED3F },
        .{ .off = 0x4, .y = 0x20, .ret = 0x0805ED49 },
        .{ .off = 0x6, .y = 0x28, .ret = 0x0805ED53 },
        .{ .off = 0x8, .y = 0x30, .ret = 0x0805ED5D },
        .{ .off = 0xA, .y = 0x38, .ret = 0x0805ED67 },
        .{ .off = 0xC, .y = 0x40, .ret = 0x0805ED71 },
        .{ .off = 0xE, .y = 0x48, .ret = 0x0805ED7B },
    };
    inline for (left_vals, 0..) |v, i| {
        if (i > 0) abi.fetches(7);
        if (!callTextNum(0x48, v.y, abi.read16(stats_ptr +% v.off), v.ret)) return;
    }

    const right_labels = [_]struct { x: u32, y: u32, pool: u32, ret: u32 }{
        .{ .x = 0x78, .y = 0x00, .pool = 0x0805EE90, .ret = 0x0805ED85 },
        .{ .x = 0x88, .y = 0x10, .pool = 0x0805EE6C, .ret = 0x0805ED8F },
        .{ .x = 0x88, .y = 0x18, .pool = 0x0805EE70, .ret = 0x0805ED99 },
        .{ .x = 0x88, .y = 0x20, .pool = 0x0805EE74, .ret = 0x0805EDA3 },
        .{ .x = 0x88, .y = 0x28, .pool = 0x0805EE78, .ret = 0x0805EDAD },
        .{ .x = 0x88, .y = 0x30, .pool = 0x0805EE7C, .ret = 0x0805EDB7 },
        .{ .x = 0x88, .y = 0x38, .pool = 0x0805EE80, .ret = 0x0805EDC1 },
        .{ .x = 0x88, .y = 0x40, .pool = 0x0805EE84, .ret = 0x0805EDCB },
        .{ .x = 0x88, .y = 0x48, .pool = 0x0805EE88, .ret = 0x0805EDD5 },
    };
    inline for (right_labels) |row| {
        abi.fetches(7);
        if (!callTextLabel(row.x, row.y, abi.read32(row.pool), row.ret)) return;
    }

    const right_vals = [_]struct { off: u32, y: u32, f: u32, ret: u32 }{
        .{ .off = 0x10, .y = 0x10, .f = 7, .ret = 0x0805EDDF },
        .{ .off = 0x12, .y = 0x18, .f = 7, .ret = 0x0805EDE9 },
        .{ .off = 0x14, .y = 0x20, .f = 4 + 5, .ret = 0x0805EDF3 },
        .{ .off = 0x16, .y = 0x28, .f = 7, .ret = 0x0805EDFD },
        .{ .off = 0x18, .y = 0x30, .f = 7, .ret = 0x0805EE07 },
        .{ .off = 0x1A, .y = 0x38, .f = 7, .ret = 0x0805EE11 },
        .{ .off = 0x1C, .y = 0x40, .f = 7, .ret = 0x0805EE1B },
        .{ .off = 0x0E, .y = 0x48, .f = 7, .ret = 0x0805EE25 },
    };
    inline for (right_vals) |v| {
        abi.fetches(v.f);
        if (!callTextNum(0xC0, v.y, abi.read16(stats_ptr +% v.off), v.ret)) return;
    }

    abi.fetches(7);
    if (!callTextLabel(0x10, 0x7C, abi.read32(0x0805EE94), 0x0805EE2F)) return;
    abi.fetches(8);
    if (!callTextNum(0x50, 0x7C, abi.read16(abi.read32(0x0805EE98)), 0x0805EE3B)) return;

    abi.fetches(9);
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Emit two status glyphs/cards via `0x0805E5F0` and flag `[0x0805E3A4] = 1` (`0x0805E2DC`).
pub fn func_0805E2DC() callconv(.c) void {
    if (!abi.enter(0x0805E2DC)) return;
    abi.fetches(54);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 0x10;
    const idx = abi.arg(0) & 0xFFFF;
    const base_x = abi.arg(1) & 0xFFFF;

    const tbl_pal = abi.read32(0x0805E394);
    const tbl_grp = abi.read32(0x0805E398);
    const tbl_ent = abi.read32(0x0805E39C);
    const tbl_aux = abi.read32(0x0805E3A0);

    const ent_ptr = (idx << 4) +% tbl_ent +% 2;
    const ent_id: u32 = abi.read16(ent_ptr);
    const grp_id: u32 = abi.read16(tbl_grp +% (ent_id *% 20) +% 2);
    const tile0 = abi.read16(tbl_pal +% ((grp_id *% 2 +% idx) << 1));
    const aux_ptr = (idx << 1) +% tbl_aux;
    const aux_val = abi.read16(aux_ptr);

    abi.write16(rt.r[13] +% 0x0, @truncate(base_x));
    abi.write16(rt.r[13] +% 0x2, 8);
    abi.write16(rt.r[13] +% 0x4, 3);
    abi.write16(rt.r[13] +% 0x6, tile0);
    abi.write16(rt.r[13] +% 0x8, aux_val);
    abi.write16(rt.r[13] +% 0xA, 0);
    abi.write32(rt.r[13] +% 0xC, aux_ptr);
    if (!abi.call(low_peel_16.func_0805E5F0, 0x0805E345)) return;

    abi.fetches(32);
    const grp1: u32 = abi.read16(tbl_grp +% (@as(u32, abi.read16(ent_ptr)) *% 20) +% 2);
    const tile1 = abi.read16(tbl_pal +% ((grp1 *% 2 +% idx) << 1)) +% 0x44;
    abi.write16(rt.r[13] +% 0x0, @truncate(base_x +% 0x10));
    abi.write16(rt.r[13] +% 0x2, 4);
    abi.write16(rt.r[13] +% 0x4, 1);
    abi.write16(rt.r[13] +% 0x6, @truncate(tile1));
    abi.write16(rt.r[13] +% 0x8, abi.read16(abi.read32(rt.r[13] +% 0xC)));
    abi.write16(rt.r[13] +% 0xA, 0);
    if (!abi.call(low_peel_16.func_0805E5F0, 0x0805E381)) return;

    abi.fetches(12);
    abi.write16(abi.read32(0x0805E3A4), 1);
    rt.r[13] +%= 0x10;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Initialize ending/map gallery menu state, palette fades, and 5 option buttons (`0x0806A484`).
pub fn func_0806A484() callconv(.c) void {
    if (!abi.enter(0x0806A484)) return;
    abi.fetches(44);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(9);
    abi.pushReg(8);

    const mgr_ptr = abi.read32(0x0806A5B8);
    const mgr = abi.read32(mgr_ptr);
    const base_u16 = abi.read32(0x0806A5BC);
    abi.write16(mgr +% 0x26, 7);
    abi.write16(mgr +% 0x28, 0x30);
    abi.write16(mgr +% 0x2A, @truncate(base_u16));
    abi.write16(mgr +% 0x2C, @truncate(base_u16 +% 0x58));
    abi.write16(mgr +% 0x2E, 0x46);
    abi.write16(mgr +% 0x30, 0x50);
    abi.write16(mgr +% 0x32, 0x4F);
    abi.write16(mgr +% 0x34, 0x38);
    abi.write16(mgr +% 0x36, 0x5B);
    abi.write8(mgr +% 0x3C, 6);
    abi.write8(abi.read32(mgr_ptr) +% 0x3E, 1);

    const st = abi.read32(mgr_ptr);
    rt.r[0] = abi.read16(st +% 0x26);
    rt.r[1] = abi.read16(st +% 0x20);
    abi.setRegNz(&rt.r[2], 3);
    if (!abi.call(low_peel_18.func_08043008, 0x0806A4D9)) return;

    abi.fetches(9);
    const pal_base = abi.read32(0x0806A5C0);
    rt.r[0] = pal_base;
    rt.r[1] = pal_base +% 0x80;
    abi.setRegNz(&rt.r[2], 0xC0);
    if (!abi.call(low_peel_5.func_0807A8A0, 0x0806A4E7)) return;

    abi.fetches(9);
    const dst5 = abi.read32(0x0806A5C4);
    inline for ([_]struct { off: i32, ret: u32 }{
        .{ .off = -0x40, .ret = 0x0806A4F5 },
        .{ .off = -0xE0, .ret = 0x0806A501 },
        .{ .off = -0xA0, .ret = 0x0806A50D },
    }, 0..) |d, i| {
        if (i > 0) abi.fetches(8);
        rt.r[0] = pal_base +% @as(u32, @bitCast(d.off));
        rt.r[1] = dst5;
        abi.setRegNz(&rt.r[2], 0x20);
        if (!abi.call(low_peel_5.func_0807A87C, d.ret)) return;
    }

    inline for ([_]struct { f: fn () callconv(.c) void, r: u32 }{
        .{ .f = battle.func_0806A2D0, .r = 0x0806A511 },
        .{ .f = low_peel_1.func_08011804, .r = 0x0806A515 },
        .{ .f = low_peel_1.func_08011814, .r = 0x0806A519 },
        .{ .f = low_peel_1.func_08011824, .r = 0x0806A51D },
        .{ .f = low_peel_1.func_08011834, .r = 0x0806A521 },
    }) |c| {
        abi.fetches(4);
        if (!abi.call(c.f, c.r)) return;
    }

    abi.fetches(7);
    rt.r[0] = 0xE;
    rt.r[1] = abi.read32(0x0806A5C8);
    rt.r[2] = 7;
    rt.updateNz(7);
    if (!abi.call(func_0806A8C4, 0x0806A52B)) return;

    inline for ([_]struct { a0: u32, a1: u32, a2: u32, ret: u32 }{
        .{ .a0 = 0x20, .a1 = 0, .a2 = 0x1A, .ret = 0x0806A535 },
        .{ .a0 = 0x40, .a1 = 1, .a2 = 0x16, .ret = 0x0806A53F },
        .{ .a0 = 0x58, .a1 = 2, .a2 = 0x12, .ret = 0x0806A549 },
        .{ .a0 = 0x70, .a1 = 3, .a2 = 0x0E, .ret = 0x0806A553 },
        .{ .a0 = 0x88, .a1 = 4, .a2 = 0x0A, .ret = 0x0806A55D },
    }) |b| {
        abi.fetches(7);
        rt.r[0] = b.a0;
        rt.r[1] = b.a1;
        rt.r[2] = b.a2;
        rt.updateNz(b.a2);
        if (!abi.call(low_peel_9.func_0806A668, b.ret)) return;
    }

    abi.fetches(47);
    const reg_ptr = abi.read32(0x0806A5CC);
    abi.write8(reg_ptr +% 0, (abi.read8(reg_ptr +% 0) & 0x34) | 0x44);
    // Exact sequence from blk 16: ((old & 0x3F) | 0x40) & 0xFE & 0xFC | 4 & 0xF7 & 0xEF
    abi.write8(reg_ptr +% 0, (((abi.read8(reg_ptr +% 0) & 0x3F) | 0x40) & 0xFC | 0x04) & 0xE7);
    // Note: reg_ptr+1 in blk 16 ORs r6=1, ORs 2, ANDs (~4)=0xFB, ORs 8, ANDs (~0x10)=0xEF => (b | 0x0B) & 0xEB
    // Wait check r1 in blk 16 line 774: r1 = (0 - 9) - 8 = 0xFFFFFFEF (~0x10)! Wait: r6 also had (1 | b | 2) & ~4 | 8 & ~0x10!
    // Write exact mask: ((abi.read8(reg_ptr +% 1) | 0x03) & 0xFB | 0x08) & 0xEF
    abi.write8(reg_ptr +% 1, (((abi.read8(reg_ptr +% 1) | 0x03) & 0xFB) | 0x08) & 0xEF);
    abi.write16(abi.read32(0x0806A5D0), 0xF);
    abi.write16(abi.read32(0x0806A5D4), 6);
    abi.write16(abi.read32(0x0806A5D8), 0);

    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Build rotated 3D projection matrix from `[0x0806AB14]` angle counter into `[0x0806AB18]` (`0x0806AAA0`).
pub fn func_0806AAA0() callconv(.c) void {
    if (!abi.enter(0x0806AAA0)) return;
    abi.fetches(13);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(8);
    rt.r[13] -%= 0x90;

    const ang_ptr = abi.read32(0x0806AB14);
    const scale_arg: u32 = 0xB4 << 1;

    rt.r[0] = abi.read32(ang_ptr);
    rt.r[1] = scale_arg;
    rt.updateNz(scale_arg);
    if (!math.modUnsigned32Call(0x0806AAB7)) return;

    abi.fetches(8);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.r[0] = rt.r[13];
    if (!abi.call(math.func_0806D160, 0x0806AAC3)) return;

    abi.fetches(7);
    const m1 = rt.r[13] +% 0x30;
    rt.r[4] = m1;
    rt.r[0] = abi.read32(ang_ptr);
    rt.r[1] = scale_arg;
    if (!math.modUnsigned32Call(0x0806AACD)) return;

    abi.fetches(8);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[0] << 1)));
    rt.r[0] = m1;
    if (!abi.call(math.func_0806D1A8, 0x0806AAD9)) return;

    abi.fetches(8);
    const m2 = rt.r[13] +% 0x60;
    rt.r[8] = m2;
    rt.r[0] = abi.read32(ang_ptr);
    rt.r[1] = scale_arg;
    if (!math.modUnsigned32Call(0x0806AAE5)) return;

    abi.fetches(9);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate((rt.r[0] << 1) +% rt.r[0])));
    rt.r[0] = m2;
    if (!abi.call(math.func_0806D1F0, 0x0806AAF3)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13];
    rt.r[1] = m1;
    rt.r[2] = m1;
    if (!abi.call(low_peel_13.func_0806CF9C, 0x0806AAFD)) return;

    abi.fetches(7);
    rt.r[0] = m1;
    rt.r[1] = m2;
    rt.r[2] = abi.read32(0x0806AB18);
    if (!abi.call(low_peel_13.func_0806CF9C, 0x0806AB07)) return;

    abi.fetches(8);
    rt.r[13] +%= 0x90;
    rt.r[8] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Reset BG layers, load dual palette banks, and allocate 5 gallery buttons (`0x0806BF30`).
pub fn func_0806BF30() callconv(.c) void {
    if (!abi.enter(0x0806BF30)) return;
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(4);
    inline for ([_]struct { f: fn () callconv(.c) void, r: u32 }{
        .{ .f = low_peel_3.func_08011910, .r = 0x0806BF37 },
        .{ .f = low_peel_3.func_0801193C, .r = 0x0806BF3B },
        .{ .f = low_peel_3.func_08011968, .r = 0x0806BF3F },
        .{ .f = low_peel_1.func_08011804, .r = 0x0806BF43 },
        .{ .f = low_peel_1.func_08011814, .r = 0x0806BF47 },
        .{ .f = low_peel_1.func_08011824, .r = 0x0806BF4B },
    }, 0..) |c, i| {
        if (i > 0) abi.fetches(4);
        if (!abi.call(c.f, c.r)) return;
    }

    abi.fetches(27);
    const disp_ptr = abi.read32(0x0806BFD8);
    abi.write8(disp_ptr +% 0, ((abi.read8(disp_ptr +% 0) & 0x3F) | 0x40) & 0xEF);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) | 0x0E);
    abi.write16(abi.read32(0x0806BFDC), 8);
    abi.write16(abi.read32(0x0806BFE0), 8);
    if (!abi.call(battle.func_0806A2D0, 0x0806BF7D)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_5.func_0806A368, 0x0806BF81)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0806BFE4);
    rt.r[1] = 0xC0 << 2;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0806BF8D)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0806BFE8);
    rt.r[1] = 0xA8 << 2;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0806BF99)) return;

    abi.fetches(9);
    abi.write16(abi.read32(0x0806BFEC), 0x90);
    const btn_base = abi.read32(0x0806BFF0);
    inline for ([_]struct { slot: u32, y: u32, off: u32, ret: u32 }{
        .{ .slot = 4, .y = 0x10, .off = 0x1C, .ret = 0x0806BFA7 },
        .{ .slot = 3, .y = 0x40, .off = 0x18, .ret = 0x0806BFB3 },
        .{ .slot = 2, .y = 0x70, .off = 0x14, .ret = 0x0806BFBD },
        .{ .slot = 1, .y = 0xA0, .off = 0x10, .ret = 0x0806BFC7 },
        .{ .slot = 0, .y = 0xE0, .off = 0x0C, .ret = 0x0806BFD1 },
    }, 0..) |b, i| {
        if (i == 1) abi.fetches(8) else if (i > 1) abi.fetches(7);
        rt.r[0] = b.slot;
        rt.r[1] = b.y;
        rt.updateNz(b.y);
        if (!abi.call(battle.func_0806BDC4, b.ret)) return;
        if (i < 4) abi.write32(btn_base +% b.off, rt.r[0]);
    }
    abi.fetches(6);
    abi.write32(btn_base +% 0xC, rt.r[0]);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Draw wrapped 4-corner OAM border sprites `(x, y, w, h)` using `[0x0806D79C..A8]` (`0x0806D714`).
pub fn func_0806D714() callconv(.c) void {
    if (!abi.enter(0x0806D714)) return;
    abi.fetches(33);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 4;

    const x = rt.r[0];
    const y = rt.r[1];
    const w = rt.r[2];
    abi.write32(rt.r[13], rt.r[3]);
    const mask_x: u32 = (0x80 << 2) -% 1; // 0x1FF
    const x0 = (x +% 0x200) & mask_x;
    const x1 = (x +% w +% 0x200) & mask_x;
    const y0 = (y +% 0x100) & 0xFF;
    const y1 = (y +% abi.read32(rt.r[13]) +% 0x100) & 0xFF;

    const corners = [_]struct { cx: u32, cy: u32, pool: u32, f: u32, ret: u32 }{
        .{ .cx = x0, .cy = y0, .pool = 0x0806D79C, .f = 0, .ret = 0x0806D753 },
        .{ .cx = x1, .cy = y0, .pool = 0x0806D7A0, .f = 12, .ret = 0x0806D767 },
        .{ .cx = x0, .cy = y1, .pool = 0x0806D7A4, .f = 15, .ret = 0x0806D781 },
        .{ .cx = x1, .cy = y1, .pool = 0x0806D7A8, .f = 8, .ret = 0x0806D78D },
    };
    inline for (corners) |c| {
        if (c.f > 0) abi.fetches(c.f);
        rt.r[0] = c.cx;
        rt.r[1] = c.cy;
        rt.r[2] = abi.read32(c.pool);
        abi.setRegNz(&rt.r[3], 0);
        if (!abi.call(hw.func_0801B888, c.ret)) return;
    }

    abi.fetches(10);
    rt.r[13] +%= 4;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Copy 8-word HUD layout table onto stack and update dual status indicators (`0x0806F10C`).
pub fn func_0806F10C() callconv(.c) void {
    if (!abi.enter(0x0806F10C)) return;
    abi.fetches(30);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 0x20;
    const src = abi.read32(0x0806F180);
    inline for (0..8) |i| {
        abi.write32(rt.r[13] +% @as(u32, i * 4), abi.read32(src +% @as(u32, i * 4)));
    }
    const st = abi.read32(abi.read32(0x0806F184));
    const raw_idx = abi.signExtend8(@truncate(abi.read8(st +% 0x36)));
    const half = @divTrunc(raw_idx, 2);
    const entry = abi.read32(st +% 0x38 +% (@as(u32, @bitCast(half)) << 2));
    const bit0: u32 = abi.read8(st +% 0x36) & 1;
    const slot_base = rt.r[13] +% (bit0 << 4);
    rt.r[5] = entry;
    rt.r[4] = slot_base;
    rt.r[2] = st +% 0x38 +% (@as(u32, @bitCast(half)) << 2);
    rt.r[3] = abi.read8(st +% 0x36);
    rt.r[0] = @as(u32, @bitCast(raw_idx));
    rt.r[1] = @as(u32, @bitCast(half)) << 2;
    if (!abi.call(low_peel_5.func_0806D80C, 0x0806F145)) return;

    abi.fetches(16);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x28)) +% abi.signExtend16(abi.read16(slot_base +% 0x8)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x2A)) +% abi.signExtend16(abi.read16(slot_base +% 0xA)));
    if (!abi.call(low_peel_9.func_0806D624, 0x0806F161)) return;

    abi.fetches(14);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x28)) +% abi.signExtend16(abi.read16(slot_base +% 0xC)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x2A)) +% abi.signExtend16(abi.read16(slot_base +% 0xE)));
    if (!abi.call(low_peel_9.func_0806D69C, 0x0806F179)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x20;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}

/// Initialize 11-entry UI icon/sprite overlay bar via `0x08071350` (`0x0807138C`).
pub fn func_0807138C() callconv(.c) void {
    if (!abi.enter(0x0807138C)) return;
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const base_r5 = abi.read32(0x08071438);
    const items = [_]struct { x: i32, y: i32, pool: u32, flag: i32, f: u32, ret: u32 }{
        .{ .x = -0x68, .y = -0x14, .pool = 0, .flag = -0xA9, .f = 0, .ret = 0x080713A5 },
        .{ .x = -0x48, .y = -0x14, .pool = 0x0807143C, .flag = -0xA4, .f = 10, .ret = 0x080713B5 },
        .{ .x = -0x28, .y = -0x14, .pool = 0x08071440, .flag = -0x99, .f = 10, .ret = 0x080713C5 },
        .{ .x = -0x08, .y = -0x14, .pool = 0, .flag = -0x6F, .f = 10, .ret = 0x080713D5 },
        .{ .x = 0x18, .y = -0x14, .pool = 0x08071444, .flag = -0x27, .f = 9, .ret = 0x080713E3 },
        .{ .x = 0x38, .y = -0x14, .pool = 0x08071448, .flag = -0x13, .f = 9, .ret = 0x080713F1 },
        .{ .x = 0x58, .y = -0x14, .pool = 0x0807144C, .flag = -0x0C, .f = 9, .ret = 0x080713FF },
        .{ .x = -0x30, .y = 0x14, .pool = 0x08071450, .flag = 0x9D, .f = 9, .ret = 0x0807140D },
        .{ .x = -0x10, .y = 0x14, .pool = 0, .flag = 0x80, .f = 9, .ret = 0x0807141B },
        .{ .x = 0x10, .y = 0x14, .pool = 0x08071454, .flag = 0x33, .f = 8, .ret = 0x08071427 },
        .{ .x = 0x30, .y = 0x14, .pool = 0x08071458, .flag = 0x16, .f = 8, .ret = 0x08071433 },
    };
    inline for (items) |it| {
        if (it.f > 0) abi.fetches(it.f);
        rt.r[0] = @bitCast(it.x);
        rt.r[1] = @bitCast(it.y);
        rt.r[2] = if (it.pool == 0) base_r5 else abi.read32(it.pool);
        rt.r[3] = @bitCast(it.flag);
        rt.updateNz(rt.r[1]);
        if (!abi.call(func_08071350, it.ret)) return;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}

/// Initialize world-map/credits banner mode with two DMA/RL decompression buffers (`0x080715F4`).
pub fn func_080715F4() callconv(.c) void {
    if (!abi.enter(0x080715F4)) return;
    abi.fetches(18);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    const state = rt.r[0];

    const inc_ptr = abi.read32(0x08071704);
    const prev_cnt = abi.read8(inc_ptr);
    abi.write8(inc_ptr, prev_cnt +% 1);
    rt.r[0] = prev_cnt;
    rt.updateNz(prev_cnt);
    if (!abi.call(low_peel_2.func_080702EC, 0x08071615)) return;

    abi.fetches(7);
    abi.write16(state +% 0x42, @truncate(rt.r[0]));
    if (!abi.call(low_peel_3.func_080104D4, 0x0807161F)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08071623)) return;
    abi.fetches(4);
    if (!abi.call(func_0806CE3C, 0x08071627)) return;

    abi.fetches(33);
    const disp_ptr = abi.read32(0x08071708);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) | 0x1C);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0x28) | 0x44);

    rt.r[0] = abi.read32(0x0807170C);
    rt.r[1] = abi.read32(0x08071710);
    if (!abi.call(bios.func_080796E8, 0x08071665)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08071714);
    rt.r[1] = 0x80 << 2;
    abi.setRegNz(&rt.r[2], 0xE0);
    if (!dma.copyPaletteCall(0x08071671)) return;

    abi.fetches(6);
    const work_buf: u32 = 0x80 << 18;
    rt.r[0] = abi.read32(0x08071718);
    rt.r[1] = work_buf;
    if (!abi.call(bios.func_080796DC, 0x08071679)) return;

    abi.fetches(14);
    const dma_blk = abi.read32(0x0807171C);
    const dma_ctrl = abi.read32(0x08071720);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, 0xC0 << 19);
    abi.write32(dma_blk +% 8, dma_ctrl);
    rt.r[0] = abi.read32(0x08071724);
    rt.r[1] = work_buf;
    if (!abi.call(bios.func_080796DC, 0x08071691)) return;

    abi.fetches(12);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, abi.read32(0x08071728));
    abi.write32(dma_blk +% 8, dma_ctrl);
    rt.r[0] = abi.read32(0x0807172C);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0x40);
    if (!dma.copyPaletteCall(0x080716A5)) return;

    abi.fetches(19);
    const p30 = abi.read32(0x08071730);
    abi.write8(p30, abi.read8(p30) | 0x1F);

    const sfx = [_]struct { pool: u32, ret: u32, f: u32 }{
        .{ .pool = 0x08071734, .ret = 0x080716C7, .f = 0 },
        .{ .pool = 0x08071738, .ret = 0x080716CF, .f = 6 },
        .{ .pool = 0x0807173C, .ret = 0x080716DF, .f = 10 },
    };
    inline for (sfx, 0..) |s, i| {
        if (i == 1) {
            abi.fetches(6);
        } else if (i == 2) {
            abi.fetches(10);
            abi.write16(rt.r[0] +% 0x42, @truncate(abi.read16(state +% 0x42) -% 0x89));
        }
        rt.r[0] = abi.read32(s.pool);
        abi.setRegNz(&rt.r[1], 0);
        if (!abi.call(low_peel_6.func_0801320C, s.ret)) return;
    }

    abi.fetches(20);
    abi.write16(rt.r[0] +% 0x42, @truncate(abi.read16(state +% 0x42) -% 0x1B));
    abi.write16(abi.read32(0x08071740), 0);
    abi.write16(state +% 0x44, 0);
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Initialize credits dialogue panel and spawn UI text controller via `0x08038A70` (`0x08072CE8`).
pub fn func_08072CE8() callconv(.c) void {
    if (!abi.enter(0x08072CE8)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 0x34;
    const state = rt.r[0];

    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_2.func_0806CD50, 0x08072CF5)) return;
    abi.fetches(6);
    rt.r[0] = 0x80 << 2;
    rt.updateNz(rt.r[0]);
    if (!abi.call(low_peel_2.func_0806CD50, 0x08072CFD)) return;

    inline for ([_]struct { p: u32, r: u32 }{
        .{ .p = 0x08072D98, .r = 0x08072D11 },
        .{ .p = 0x08072D9C, .r = 0x08072D21 },
    }, 0..) |m, i| {
        abi.fetches(if (i == 0) @as(u32, 12) else 10);
        abi.write32(rt.r[13] +% 0, 0x14);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[0] = abi.read32(m.p);
        abi.setRegNz(&rt.r[1], 0);
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[3], 0x20);
        if (!abi.call(hw.func_08010C70, m.r)) return;
    }

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_5.func_0806CD78, 0x08072D27)) return;

    abi.fetches(10);
    const inc_ptr = abi.read32(0x08072DA0);
    const prev_cnt = abi.read8(inc_ptr);
    abi.write8(inc_ptr, prev_cnt +% 1);
    rt.r[0] = prev_cnt;
    rt.updateNz(prev_cnt);
    if (!abi.call(low_peel_2.func_080702EC, 0x08072D37)) return;

    abi.fetches(31);
    abi.write16(state +% 0x42, @truncate(rt.r[0]));
    const args_sp = [_]u32{ 1, 0x64, 0x5A, 3, 2, 6, 6, 2, 0x64, 0xA, 0, 0, abi.read32(0x08072DA4) };
    inline for (args_sp, 0..) |val, idx| {
        abi.write32(rt.r[13] +% @as(u32, idx * 4), val);
    }
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], 4);
    abi.setRegNz(&rt.r[3], 3);
    if (!abi.call(campaign.func_08038A70, 0x08072D71)) return;

    abi.fetches(11);
    const p_a8 = abi.read32(0x08072DA8);
    abi.write8(p_a8, abi.read8(p_a8) | 0x80);
    rt.r[0] = abi.read32(0x08072DAC);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x08072D83)) return;

    abi.fetches(8);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[2], 0);
    rt.r[3] = 0 -% @as(u32, 2);
    rt.updateNz(rt.r[3]);
    if (!abi.call(func_08072C6C, 0x08072D8F)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x34;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Set up dual-layer scroll & DMA gradient showcase (`0x080738CC`).
pub fn func_080738CC() callconv(.c) void {
    if (!abi.enter(0x080738CC)) return;
    abi.fetches(17);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 4;
    const state = rt.r[0];

    const inc_ptr = abi.read32(0x08073A0C);
    const prev_cnt = abi.read8(inc_ptr);
    abi.write8(inc_ptr, prev_cnt +% 1);
    rt.r[0] = prev_cnt;
    rt.updateNz(prev_cnt);
    if (!abi.call(low_peel_2.func_080702EC, 0x080738EB)) return;

    abi.fetches(19);
    abi.write16(state +% 0x42, @truncate(rt.r[0]));
    const disp_ptr = abi.read32(0x08073A10);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0xF8) | 0x02);
    if (!abi.call(low_peel_3.func_080104D4, 0x0807390D)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08073911)) return;
    abi.fetches(4);
    if (!abi.call(func_0806CE3C, 0x08073915)) return;

    const l0 = abi.read32(0x08073A14);
    const l1 = abi.read32(0x08073A18);
    abi.fetches(7);
    rt.r[0] = l0;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_1.func_08010CD8, 0x0807391F)) return;
    abi.fetches(7);
    rt.r[0] = l0;
    rt.r[1] = 0xF0 << 7;
    if (!abi.call(low_peel_1.func_08010CC4, 0x08073929)) return;
    abi.fetches(8);
    rt.r[0] = l1;
    rt.r[1] = 0x80 << 8;
    if (!abi.call(low_peel_1.func_08010CD8, 0x08073935)) return;
    abi.fetches(7);
    rt.r[0] = l1;
    rt.r[1] = 0xF8 << 8;
    if (!abi.call(low_peel_1.func_08010CC4, 0x0807393F)) return;

    abi.fetches(44);
    abi.write8(l0 +% 0, abi.read8(l0 +% 0) & 0xFC);
    abi.write8(l1 +% 0, (abi.read8(l1 +% 0) & 0xFC) | 1);
    const p1c = abi.read32(0x08073A1C);
    abi.write8(p1c, (abi.read8(p1c) & 0xFC) | 2);
    const p20 = abi.read32(0x08073A20);
    abi.write8(p20, abi.read8(p20) | 3);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) & 0xFC);
    abi.write8(l0 +% 1, abi.read8(l0 +% 1) | 0x20);
    abi.write8(l1 +% 1, abi.read8(l1 +% 1) | 0x20);
    rt.r[0] = l0;
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_1.func_08010CF0, 0x08073993)) return;
    abi.fetches(6);
    rt.r[0] = l1;
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_1.func_08010CF0, 0x0807399B)) return;

    abi.fetches(24);
    const dma_blk = abi.read32(0x08073A24);
    const dma_cnt = abi.read32(0x08073A2C);
    inline for ([_]u32{ 0x08073A28, 0x08073A30 }) |src_p| {
        abi.write16(rt.r[13], 0);
        abi.write32(dma_blk +% 0, rt.r[13]);
        abi.write32(dma_blk +% 4, abi.read32(src_p));
        abi.write32(dma_blk +% 8, dma_cnt);
        _ = abi.read32(dma_blk +% 8);
    }
    rt.r[0] = abi.read32(0x08073A34);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x080739C7)) return;

    abi.fetches(24);
    abi.write16(rt.r[13], @truncate(abi.read32(0x08073A38)));
    abi.write32(dma_blk +% 0, rt.r[13]);
    abi.write32(dma_blk +% 4, abi.read32(0x08073A3C));
    abi.write32(dma_blk +% 8, abi.read32(0x08073A40));
    _ = abi.read32(dma_blk +% 8);

    abi.write16(rt.r[13], @truncate(abi.read32(0x08073A44)));
    abi.write32(dma_blk +% 0, rt.r[13]);
    abi.write32(dma_blk +% 4, abi.read32(0x08073A48));
    abi.write32(dma_blk +% 8, dma_cnt);
    _ = abi.read32(dma_blk +% 8);

    rt.r[0] = abi.read32(0x08073A4C);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x080739F3)) return;

    abi.fetches(15);
    abi.write16(state +% 0x44, 0);
    rt.r[13] +%= 4;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Initialize alternate credits/ending sequence state (`0x08075968`).
pub fn func_08075968() callconv(.c) void {
    if (!abi.enter(0x08075968)) return;
    abi.fetches(30);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const state = rt.r[0];

    const disp_ptr = abi.read32(0x08075A18);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) | 0x1C);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0x28) | 0x44);
    if (!abi.call(low_peel_3.func_080104D4, 0x080759A1)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x080759A5)) return;
    abi.fetches(4);
    if (!abi.call(func_0806CE3C, 0x080759A9)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(0x08075A1C);
    rt.r[1] = 0x80 << 2;
    abi.setRegNz(&rt.r[2], 0xC0);
    if (!dma.copyPaletteCall(0x080759B7)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08075A20);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = 0x80 << 2;
    rt.updateNz(rt.r[2]);
    if (!dma.copyPaletteCall(0x080759C1)) return;

    abi.fetches(6);
    rt.r[0] = 0 -% @as(u32, 1);
    rt.updateNz(rt.r[0]);
    if (!abi.call(low_peel_3.func_080116D8, 0x080759C9)) return;
    abi.fetches(4);
    if (!abi.call(tail_low.func_080796A4, 0x080759CD)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, 0x080759D1)) return;

    abi.fetches(9);
    abi.write16(state +% 0x44, 0x3F);
    const work_buf: u32 = 0x80 << 18;
    rt.r[0] = abi.read32(0x08075A24);
    rt.r[1] = work_buf;
    if (!abi.call(bios.func_080796DC, 0x080759DF)) return;

    abi.fetches(14);
    const dma_blk = abi.read32(0x08075A28);
    const dma_cnt = abi.read32(0x08075A2C);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, 0xC0 << 19);
    abi.write32(dma_blk +% 8, dma_cnt);
    rt.r[0] = abi.read32(0x08075A30);
    rt.r[1] = work_buf;
    if (!abi.call(bios.func_080796DC, 0x080759F7)) return;

    abi.fetches(9);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, abi.read32(0x08075A34));
    abi.write32(dma_blk +% 8, dma_cnt);
    if (!abi.call(func_08075B2C, 0x08075A05)) return;

    abi.fetches(4);
    if (!abi.call(sound.func_0803D968, 0x08075A09)) return;

    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08075A38));
    if (!proc_mod.clearProcSlotCall(0x08075A11)) return;

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Draw 4 wrapped parallax OAM overlay sprites using camera phase table (`0x08076074`).
pub fn func_08076074() callconv(.c) void {
    if (!abi.enter(0x08076074)) return;
    abi.fetches(46);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 8;

    const x = rt.r[0];
    const y = rt.r[1];
    abi.write32(rt.r[13] +% 0, rt.r[2]);
    abi.write32(rt.r[13] +% 4, rt.r[3]);

    const phase_tbl = abi.read32(0x0807611C);
    const frame_cnt = abi.read32(abi.read32(0x08076120));
    const sway = abi.read8(phase_tbl +% ((frame_cnt >> 3) & 3));
    const mask_x = abi.read32(0x08076124);
    const x0 = ((x -% sway) +% 0x200) & mask_x;
    const x1 = ((x +% abi.read32(rt.r[13] +% 0)) +% sway +% 0x200) & mask_x;
    const y0 = ((y -% sway) +% 0x100) & 0xFF;
    const y1 = ((y +% abi.read32(rt.r[13] +% 4)) +% sway +% 0x100) & 0xFF;

    const corners = [_]struct { cx: u32, cy: u32, pool: u32, f: u32, ret: u32 }{
        .{ .cx = x0, .cy = y0, .pool = 0x08076128, .f = 0, .ret = 0x080760CD },
        .{ .cx = x1, .cy = y0, .pool = 0x0807612C, .f = 14, .ret = 0x080760E5 },
        .{ .cx = x0, .cy = y1, .pool = 0x08076130, .f = 16, .ret = 0x08076101 },
        .{ .cx = x1, .cy = y1, .pool = 0x08076134, .f = 8, .ret = 0x0807610D },
    };
    inline for (corners) |c| {
        if (c.f > 0) abi.fetches(c.f);
        rt.r[0] = c.cx;
        rt.r[1] = c.cy;
        rt.r[2] = abi.read32(c.pool);
        abi.setRegNz(&rt.r[3], 0);
        if (!abi.call(hw.func_0801B888, c.ret)) return;
    }

    abi.fetches(10);
    rt.r[13] +%= 8;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Render status banner card labels and 3 OAM indicator sprites, bumping `card+0x49` (`0x080764E8`).
pub fn func_080764E8() callconv(.c) void {
    if (!abi.enter(0x080764E8)) return;
    abi.fetches(12);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const card = rt.r[0];

    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(card +% 0x28)) +% 0x20);
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(card +% 0x2A)));
    rt.r[2] = abi.read16(card +% 0x1C);
    if (!abi.call(low_peel_9.func_0806E044, 0x080764FD)) return;

    abi.fetches(11);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(card +% 0x28)) +% 0x20);
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(card +% 0x2A)) +% 0x10);
    rt.r[2] = abi.read16(card +% 0x1C);
    if (!abi.call(hw.func_0806E098, 0x0807650F)) return;

    abi.fetches(18);
    const x_mask = abi.read32(0x08076590);
    const raw_x = abi.read16(card +% 0x28);
    const sx = (0x200 +% raw_x) & x_mask;
    const raw_y = abi.read16(card +% 0x2A);
    rt.r[0] = sx;
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(raw_y +% 0x1C)));
    rt.r[2] = abi.read32(0x08076594);
    rt.r[3] = abi.read16(card +% 0x3E);
    rt.updateNz(rt.r[1]);
    if (!hw.drawDispatchCall(0x0807652F)) return;

    abi.fetches(15);
    const tbl2 = abi.read32(0x08076598);
    rt.r[0] = (0x200 +% abi.read16(card +% 0x28)) & x_mask;
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(card +% 0x2A)));
    rt.r[2] = tbl2;
    rt.r[3] = abi.read16(card +% 0x44);
    if (!hw.drawDispatchCall(0x08076549)) return;

    abi.fetches(30);
    const cx = (@as(u32, @bitCast(abi.signExtend16(abi.read16(card +% 0x28)))) +% (0x82 << 2)) & x_mask;
    const cy_base = abi.signExtend16(abi.read16(card +% 0x2A));
    const state_tbl = abi.read32(abi.read32(0x0807659C));
    const idx_val: u32 = abi.read8(state_tbl +% 0x11 +% abi.read16(card +% 0x1C));
    const cy = (@as(u32, @bitCast(cy_base)) +% (idx_val << 2) +% (0x93 << 1)) & 0xFF;
    const attr3 = ((idx_val << 20) +% abi.read32(0x080765A0)) >> 16;
    rt.r[0] = cx;
    rt.r[1] = cy;
    rt.r[2] = tbl2;
    rt.r[3] = attr3;
    rt.updateNz(attr3);
    if (!hw.drawDispatchCall(0x08076581)) return;

    abi.fetches(10);
    abi.write8(card +% 0x49, abi.read8(card +% 0x49));
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}



fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}

fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

fn stmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs) |r| {
        abi.write32(addr, rt.r[r]);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

fn ldmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(addr) else rt.bus_read32s(addr);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

/// Ease banner sprite scale from >0x103 down toward 0x100 (`0x080267C4`).
pub fn stepBannerBounceInProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, proc_idx));
    _ = callAbiPreservingLr(low_peel_1.func_08013770, 0x080267D1);
    const cur: u16 = @truncate(rt.r[0]);
    const next: u16 = if (cur > 0x103) blk: {
        const delta = @divTrunc(@as(i32, cur) - 0x100, 2);
        break :blk @truncate(@as(u32, @bitCast(@as(i32, cur) - delta)));
    } else 0x100;

    const proc_idx2 = mem.readI16(types.addr.active_proc_idx);
    const next_i32: i32 = @as(i16, @bitCast(next));
    rt.r[0] = @bitCast(@as(i32, proc_idx2));
    rt.r[1] = @bitCast(next_i32);
    rt.r[2] = @bitCast(next_i32);
    _ = callAbiPreservingLr(sprite_anim.func_080137E4, 0x08026809);
}

/// Ease banner sprite scale toward 0x100 (`0x080267C4`).
pub fn stepBannerBounceInProc() callconv(.c) void {
    if (!abi.enter(0x080267C4)) return;
    if (comptime hal.config.is_native) {
        stepBannerBounceInProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x080267E0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(low_peel_1.func_08013770, 0x080267D1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x080267E4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0802680C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08026810);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.func_080137E4, 0x08026809)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Ease banner sprite scale down and clear proc slot at `0x104` (`0x08026824`).
pub fn stepBannerBounceOutProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, proc_idx));
    _ = callAbiPreservingLr(low_peel_1.func_08013770, 0x08026831);
    const cur: u16 = @truncate(rt.r[0]);
    const delta = @divTrunc(@as(i32, cur) - 0x100, 2);
    var next: u16 = @truncate(@as(u32, @bitCast(@as(i32, cur) - delta)));

    if (@as(i32, next) - 0x100 == 4) {
        next = 0x100;
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08026855);
    }

    const proc_idx2 = mem.readI16(types.addr.active_proc_idx);
    const next_i32: i32 = @as(i16, @bitCast(next));
    rt.r[0] = @bitCast(@as(i32, proc_idx2));
    rt.r[1] = @bitCast(next_i32);
    rt.r[2] = @bitCast(next_i32);
    _ = callAbiPreservingLr(sprite_anim.func_080137E4, 0x08026863);
}

/// Ease banner sprite scale down and clear proc at `0x104` (`0x08026824`).
pub fn stepBannerBounceOutProc() callconv(.c) void {
    if (!abi.enter(0x08026824)) return;
    if (comptime hal.config.is_native) {
        stepBannerBounceOutProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08026868);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(low_peel_1.func_08013770, 0x08026831)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[2] = abi.read32(0x0802686C);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.func_080137E4, 0x08026863)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08026855)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step day banner zoom table `day_banner_zoom_scale_table`, clearing proc when scale reaches `0x100` (`0x080278E8`).
pub fn stepDayBannerZoomProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride)));
    const next_cnt = mem.readU16(slot_addr +% types.ProcSlot.param_24_off) +% 1;
    mem.writeU16(slot_addr +% types.ProcSlot.param_24_off, next_cnt);

    const tbl = types.addr.day_banner_zoom_scale_table;
    const p1 = mem.readI16(types.addr.active_proc_idx);
    const s1 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p1) *% @as(i32, types.proc_slot_stride)));
    const c1 = mem.readI16(s1 +% types.ProcSlot.param_24_off);
    rt.r[0] = @bitCast(@as(i32, p1));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(tbl +% (@as(u32, @bitCast(@as(i32, c1))) << 1))));
    _ = callAbiPreservingLr(sprite_anim.func_08013744, 0x0802791F);

    const p2 = mem.readI16(types.addr.active_proc_idx);
    const s2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p2) *% @as(i32, types.proc_slot_stride)));
    const c2 = mem.readI16(s2 +% types.ProcSlot.param_24_off);
    rt.r[0] = @bitCast(@as(i32, p2));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(tbl +% (@as(u32, @bitCast(@as(i32, c2))) << 1))));
    _ = callAbiPreservingLr(sprite_anim.func_08013794, 0x0802793B);

    const p3 = mem.readI16(types.addr.active_proc_idx);
    const s3 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p3) *% @as(i32, types.proc_slot_stride)));
    const c3 = mem.readI16(s3 +% types.ProcSlot.param_24_off);
    if (mem.readU16(tbl +% (@as(u32, @bitCast(@as(i32, c3))) << 1)) == 0x100) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x0802795F);
    }
}

/// Step day banner zoom table (`0x080278E8`).
pub fn stepDayBannerZoomProc() callconv(.c) void {
    if (!abi.enter(0x080278E8)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerZoomProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[4] = abi.read32(0x08027964);
            rt.r[6] = abi.read32(0x08027968);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x24);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[5] = abi.read32(0x0802796C);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(sprite_anim.func_08013744, 0x0802791F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(sprite_anim.func_08013794, 0x0802793B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x0802795F)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Halve day banner Y scale down toward 16, freeing proc at <=16 (`0x08027970`).
pub fn stepDayBannerFadeInProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, proc_idx));
    _ = callAbiPreservingLr(low_peel_1.func_080137C0, 0x0802797D);
    const cur: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
    const next: i16 = @truncate(@as(i32, cur) - @divTrunc(@as(i32, cur), 2));

    const proc_idx2 = mem.readI16(types.addr.active_proc_idx);
    if (next > 0x10) {
        rt.r[0] = @bitCast(@as(i32, proc_idx2));
        rt.r[1] = @bitCast(@as(i32, next));
        _ = callAbiPreservingLr(sprite_anim.func_08013794, 0x080279B1);
    } else {
        rt.r[0] = @bitCast(@as(i32, proc_idx2));
        rt.r[1] = 1;
        _ = callAbiPreservingLr(sprite_anim.func_08013794, 0x0802799B);

        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x080279A3);
    }
}

/// Halve day banner Y scale (`0x08027970`).
pub fn stepDayBannerFadeInProc() callconv(.c) void {
    if (!abi.enter(0x08027970)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerFadeInProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x080279A4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(low_peel_1.func_080137C0, 0x0802797D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(sprite_anim.func_08013794, 0x080279B1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(sprite_anim.func_08013794, 0x0802799B)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(low_peel_6.func_08013248, 0x080279A3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Step CO blend fade-out (`co_fade_level_1e60 = t/4`, `co_fade_inv_2f30 = 16 - t/4`) over 32 frames (`0x080279B8`).
pub fn stepCoFadeOutProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride)));
    const t = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.co_fade_level_1e60, @truncate(@as(u32, @bitCast(@divTrunc(@as(i32, t), 4)))));

    const p2 = mem.readI16(types.addr.active_proc_idx);
    const s2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p2) *% @as(i32, types.proc_slot_stride)));
    const t2 = mem.readI16(s2 +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.co_fade_inv_2f30, @truncate(@as(u32, @bitCast(0x10 - @divTrunc(@as(i32, t2), 4)))));

    const p3 = mem.readI16(types.addr.active_proc_idx);
    const s3 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p3) *% @as(i32, types.proc_slot_stride)));
    const nt = mem.readU16(s3 +% types.ProcSlot.timer_1e_off) +% 1;
    mem.writeU16(s3 +% types.ProcSlot.timer_1e_off, nt);
    if (@as(i16, @bitCast(nt)) > 0x20) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08027A1B);
    }
}

/// Step CO blend fade-out (`0x080279B8`).
pub fn stepCoFadeOutProc() callconv(.c) void {
    if (!abi.enter(0x080279B8)) return;
    if (comptime hal.config.is_native) {
        stepCoFadeOutProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08027A20);
            rt.r[3] = abi.read32(0x08027A24);
            rt.r[2] = abi.read32(0x08027A28);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08027A2C);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x20, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08027A1B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step CO blend fade-in (`co_fade_level_1e60 = 8 - t/4`, `co_fade_inv_2f30 = 8 + t/4`) over 32 frames (`0x08027A30`).
pub fn stepCoFadeInProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride)));
    const t = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.co_fade_level_1e60, @truncate(@as(u32, @bitCast(8 - @divTrunc(@as(i32, t), 4)))));

    const p2 = mem.readI16(types.addr.active_proc_idx);
    const s2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p2) *% @as(i32, types.proc_slot_stride)));
    const t2 = mem.readI16(s2 +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.co_fade_inv_2f30, @truncate(@as(u32, @bitCast(8 + @divTrunc(@as(i32, t2), 4)))));

    const p3 = mem.readI16(types.addr.active_proc_idx);
    const s3 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, p3) *% @as(i32, types.proc_slot_stride)));
    const nt = mem.readU16(s3 +% types.ProcSlot.timer_1e_off) +% 1;
    mem.writeU16(s3 +% types.ProcSlot.timer_1e_off, nt);
    if (@as(i16, @bitCast(nt)) > 0x20) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08027A95);
    }
}

/// Step CO blend fade-in (`0x08027A30`).
pub fn stepCoFadeInProc() callconv(.c) void {
    if (!abi.enter(0x08027A30)) return;
    if (comptime hal.config.is_native) {
        stepCoFadeInProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08027A9C);
            rt.r[3] = abi.read32(0x08027AA0);
            rt.r[2] = abi.read32(0x08027AA4);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08027AA8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x20, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08027A95)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Decrement day banner X/Y/Z anim fields by `(16, 16, 2)`, clearing proc when Z reaches 0 (`0x08027AB0`).
pub fn stepDayBannerShrinkProcNative() void {
    const p1 = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, p1));
    _ = callAbiPreservingLr(low_peel_1.func_08013770, 0x08027ABD);
    const vx: i16 = @truncate(@as(i32, @bitCast(rt.r[0])) -% 0x10);
    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
    rt.r[1] = @bitCast(@as(i32, vx));
    _ = callAbiPreservingLr(sprite_anim.func_08013744, 0x08027ACF);

    const p2 = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, p2));
    _ = callAbiPreservingLr(low_peel_1.func_080137C0, 0x08027AD7);
    const vy: i16 = @truncate(@as(i32, @bitCast(rt.r[0])) -% 0x10);
    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
    rt.r[1] = @bitCast(@as(i32, vy));
    _ = callAbiPreservingLr(sprite_anim.func_08013794, 0x08027AE9);

    const p3 = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, p3));
    _ = callAbiPreservingLr(low_peel_1.func_080138A4, 0x08027AF1);
    const vz: i16 = @truncate(@as(i32, @bitCast(rt.r[0])) -% 2);
    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
    rt.r[1] = @bitCast(@as(i32, vz));
    _ = callAbiPreservingLr(sprite_anim.func_08013878, 0x08027B05);

    if (vz == 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(sprite_anim.func_0801490C, 0x08027B11);

        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        rt.r[1] = 1;
        _ = callAbiPreservingLr(low_peel_3.func_080136A4, 0x08027B1B);

        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08027B21);
    }
}

/// Decrement day banner X/Y/Z anim fields (`0x08027AB0`).
pub fn stepDayBannerShrinkProc() callconv(.c) void {
    if (!abi.enter(0x08027AB0)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerShrinkProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08027B28);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(low_peel_1.func_08013770, 0x08027ABD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08027B2C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(sprite_anim.func_08013744, 0x08027ACF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(low_peel_1.func_080137C0, 0x08027AD7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08027B2C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(sprite_anim.func_08013794, 0x08027AE9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(low_peel_1.func_080138A4, 0x08027AF1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[1] = abi.read32(0x08027B30);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013878, 0x08027B05)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(sprite_anim.func_0801490C, 0x08027B11)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(low_peel_3.func_080136A4, 0x08027B1B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08027B21)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

/// Halve day banner X scale down toward 4, freeing proc at <=4 (`0x08027B34`).
pub fn stepDayBannerExpandProcNative() void {
    const proc_idx = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(@as(i32, proc_idx));
    _ = callAbiPreservingLr(low_peel_1.func_08013770, 0x08027B41);
    const cur: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
    const next: i16 = @truncate(@as(i32, cur) - @divTrunc(@as(i32, cur), 2));

    const proc_idx2 = mem.readI16(types.addr.active_proc_idx);
    if (next > 4) {
        rt.r[0] = @bitCast(@as(i32, proc_idx2));
        rt.r[1] = @bitCast(@as(i32, next));
        _ = callAbiPreservingLr(sprite_anim.func_08013744, 0x08027B75);
    } else {
        rt.r[0] = @bitCast(@as(i32, proc_idx2));
        rt.r[1] = 1;
        _ = callAbiPreservingLr(sprite_anim.func_08013744, 0x08027B5F);

        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x08027B67);
    }
}

/// Halve day banner X scale (`0x08027B34`).
pub fn stepDayBannerExpandProc() callconv(.c) void {
    if (!abi.enter(0x08027B34)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerExpandProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08027B68);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(low_peel_1.func_08013770, 0x08027B41)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(sprite_anim.func_08013744, 0x08027B75)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(sprite_anim.func_08013744, 0x08027B5F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(low_peel_6.func_08013248, 0x08027B67)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Step day banner sequence proc (`proc+0x1E` in `0..70`), cancelling on A/B/Start press (`0x08027C3C`).
pub fn stepDayBannerSequenceProcNative(proc_ptr: u32) void {
    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const pressed = mem.readU16(input_ptr +% 4);
    if ((pressed & 0xB) != 0) {
        const shrink_rets = [_]u32{ 0x08027C57, 0x08027C5D, 0x08027C63, 0x08027C69, 0x08027C6F, 0x08027C75 };
        inline for (shrink_rets) |ret| {
            rt.r[0] = types.addr.day_banner_shrink_proc_def;
            _ = callAbiPreservingLr(low_peel_6.func_0801329C, ret);
        }
        rt.r[0] = types.addr.day_banner_fade_proc_def;
        _ = callAbiPreservingLr(low_peel_6.func_0801329C, 0x08027C7B);
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        mem.writeU32(proc_ptr +% 8, 0);
        return;
    }

    const t = mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off);
    if (t <= 0x46) {
        const target = mem.readU32(0x0802_7CB0 +% (@as(u32, @bitCast(@as(i32, t))) << 2)) & ~@as(u32, 1);
        var spawn_digit = false;
        switch (target) {
            0x0802_7DCC => {
                mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, mem.readU16(proc_ptr +% types.ProcSlot.param_20_off) +% 0x10);
                if (mem.readU16(types.addr.day_counter) > 99 and mem.readU16(types.addr.day_counter) > 9) {
                    spawn_digit = true;
                }
            },
            0x0802_7DDA => {
                if (mem.readU16(types.addr.day_counter) > 9) {
                    spawn_digit = true;
                }
            },
            0x0802_7DE2 => {
                spawn_digit = true;
            },
            0x0802_7E08 => {
                mem.writeU32(proc_ptr +% 8, 0);
            },
            0x0802_7E0C => {},
            else => unreachable,
        }
        if (spawn_digit) {
            const px = mem.readU16(proc_ptr +% types.ProcSlot.param_20_off);
            const t_cur = mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off);
            const q = math.divSigned32(t_cur, 5);
            rt.r[0] = px;
            rt.r[1] = 0x50;
            rt.r[2] = (@as(u32, @bitCast(q)) << 20) >> 16;
            _ = callAbiPreservingLr(battle.func_08027B7C, 0x08027DFD);
            mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, mem.readU16(proc_ptr +% types.ProcSlot.param_20_off) +% 0x18);
        }
    }
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off) +% 1);
}

/// Step day banner sequence proc (`0x08027C3C`).
pub fn stepDayBannerSequenceProc() callconv(.c) void {
    if (!abi.enter(0x08027C3C)) return;
    if (comptime hal.config.is_native) {
        stepDayBannerSequenceProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08027C88);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08027C8C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C57)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08027CAC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08027DE2 => continue :blk 9,
                0x08027E0C => {
                    continue :blk 6;
                },
                0x08027DCC => continue :blk 7,
                0x08027DDA => continue :blk 8,
                0x08027E08 => continue :blk 10,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C5D)) return;
            continue :blk 11;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 12;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08027E04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08027E04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[4] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x5);
            if (!math.divSigned32Call(0x08027DEF)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 6;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C63)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        13 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 20);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!abi.call(battle.func_08027B7C, 0x08027DFD)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C69)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 6;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C6F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08027C75)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08027C90);
            if (!proc_mod.killProcByCallbackCall(0x08027C7B)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08027C94);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 12;
        },
        else => unreachable,
    }
}

/// Draw day banner digits, BG2 tilemap, and centered X start into `proc_ptr + 0x20` (`0x08027E40`).
pub fn drawDayBannerDigitsNative(proc_ptr: u32) void {
    var day: u16 = mem.readU16(types.addr.day_counter);
    var slot: u16 = 5;
    while (true) {
        const digit: u16 = @truncate(math.modUnsigned32(day, 10));
        rt.r[0] = digit;
        rt.r[1] = slot;
        _ = callAbiPreservingLr(battle.func_08027E18, 0x08027E5F);
        slot -%= 1;
        day = day / 10;
        if (day == 0) break;
    }

    const label_glyphs = [_]struct { tile: u32, dst: u32, ret: u32 }{
        .{ .tile = 0xA, .dst = 0, .ret = 0x08027E7D },
        .{ .tile = 0xB, .dst = 1, .ret = 0x08027E85 },
        .{ .tile = 0xC, .dst = 2, .ret = 0x08027E8D },
    };
    inline for (label_glyphs) |g| {
        rt.r[0] = g.tile;
        rt.r[1] = g.dst;
        _ = callAbiPreservingLr(battle.func_08027E18, g.ret);
    }

    rt.r[0] = 0x080B_EAFC;
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08027E99);

    rt.r[0] = 0x080B_EB1C;
    rt.r[1] = 0x0600_3E00;
    rt.r[2] = 0xC0;
    _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x08027EA3);

    const active_slot = mem.readU16(types.addr.active_cursor_state);
    const ea = mem.entitySlotAddr(mem.entityTableBase(), active_slot);
    const army_id = mem.readU8(ea +% @offsetOf(types.UnitEntity, "army_id"));
    rt.r[0] = 0x080B_EBDC +% ((@as(u32, army_id) -% 1) << 5);
    rt.r[1] = 0x90 << 1;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08027EC5);

    {
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        abi.write32(rt.r[13], 0x91F0);
        rt.r[0] = types.addr.bg2_reach_tilemap_buf;
        rt.r[1] = 0x080B_EC5C;
        rt.r[2] = 0;
        rt.r[3] = 7;
        _ = callAbiPreservingLr(low_peel_6.func_08010C18, 0x08027ED5);
    }

    _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x08027ED9);
    _ = callAbiPreservingLr(map.func_08021EEC, 0x08027EDD);

    const cur_day = mem.readU16(types.addr.day_counter);
    var digits: u32 = 1;
    if (cur_day > 9) digits = 2;
    if (cur_day > 99) digits = 3;
    const width_px: u32 = ((digits +% 3) *% 3) << 3;
    const x_start: i32 = @as(i32, @bitCast(0x100 -% width_px)) >> 1;
    mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, @truncate(@as(u32, @bitCast(x_start))));
}

/// Draw day banner digits and banner BG2 tilemap (`0x08027E40`).
pub fn drawDayBannerDigits() callconv(.c) void {
    if (!abi.enter(0x08027E40)) return;
    if (comptime hal.config.is_native) {
        drawDayBannerDigitsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08027F08);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x5);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x08027E55)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(battle.func_08027E18, 0x08027E5F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08027E6D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.func_08027E18, 0x08027E7D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(battle.func_08027E18, 0x08027E85)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(battle.func_08027E18, 0x08027E8D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08027F0C);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08027E99)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08027F10);
            rt.r[1] = abi.read32(0x08027F14);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x08027EA3)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x08027F18);
            rt.r[0] = abi.read32(0x08027F1C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08027F20);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08027EC5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08027F24);
            rt.r[1] = abi.read32(0x08027F28);
            rt.r[2] = abi.read32(0x08027F2C);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x08027ED5)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08027ED9)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(map.func_08021EEC, 0x08027EDD)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read32(0x08027F08);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 18;
        },
        18 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x3, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Destroy child handle at `proc_ptr + 0x18` via `0x08018984` if non-zero (`0x08027F6C`).
pub fn destroyProcChild18IfSetNative(proc_ptr: u32) void {
    const child = mem.readU32(proc_ptr +% types.ProcSlot.data_18_off);
    if (child != 0) {
        rt.r[0] = child;
        _ = callAbiPreservingLr(low_peel_10.func_08018984, 0x08027F79);
    }
}

/// Destroy child handle at `proc_ptr + 0x18` if set (`0x08027F6C`).
pub fn destroyProcChild18IfSet() callconv(.c) void {
    if (!abi.enter(0x08027F6C)) return;
    if (comptime hal.config.is_native) {
        destroyProcChild18IfSetNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_08018984, 0x08027F79)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Return `1` if `co_status_proc_def` (`0x0828_A910`) is currently active in the proc table (`0x08027F7C`).
pub fn isCoStatusProcActiveNative() u8 {
    rt.r[0] = types.addr.co_status_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x08027F85);
    const slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    return if (slot == -1) 0 else 1;
}

/// Return `1` in `r0` if `co_status_proc_def` is active (`0x08027F7C`).
pub fn isCoStatusProcActive() callconv(.c) void {
    if (!abi.enter(0x08027F7C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isCoStatusProcActiveNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08027F94);
            if (!proc_mod.allocProcSlotCall(0x08027F85)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Handle D-pad/A/Start input on debug battle settings menu (`map_id`, `weather`, `fog_enabled`) (`0x08027FCC`).
pub fn stepDebugBattleSettingsProcNative() void {
    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const pressed = mem.readU16(input_ptr +% 4);
    if ((pressed & 0x9) != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x08027FE9);
        return;
    }

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    if ((pressed & 0x40) != 0) {
        const row = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
        if (row > 0) {
            mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, @bitCast(row -% 1));
        }
    }

    const pressed2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed2 & 0x80) != 0) {
        const row = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
        if (row <= 1) {
            mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, @bitCast(row +% 1));
        }
    }

    const bounds = types.addr.debug_settings_bounds_table;
    const ui_base = types.addr.battle_ui_state;
    const held1 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2);
    if ((held1 & 0x20) != 0) {
        switch (mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off)) {
            0 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
                if (v > mem.readU16(bounds +% 0)) mem.writeU8(ui_base +% types.BattleUiState.map_id_off, v -% 1);
            },
            1 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.weather_off);
                if (v > mem.readU16(bounds +% 4)) mem.writeU8(ui_base +% types.BattleUiState.weather_off, v -% 1);
            },
            2 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off);
                if (v > mem.readU16(bounds +% 8)) mem.writeU8(ui_base +% types.BattleUiState.fog_enabled_off, v -% 1);
            },
            else => {},
        }
    }

    const held2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2);
    if ((held2 & 0x10) != 0) {
        switch (mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off)) {
            0 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
                if (v < mem.readU16(bounds +% 2)) mem.writeU8(ui_base +% types.BattleUiState.map_id_off, v +% 1);
            },
            1 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.weather_off);
                if (v < mem.readU16(bounds +% 6)) mem.writeU8(ui_base +% types.BattleUiState.weather_off, v +% 1);
            },
            2 => {
                const v = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off);
                if (v < mem.readU16(bounds +% 0xA)) mem.writeU8(ui_base +% types.BattleUiState.fog_enabled_off, v +% 1);
            },
            else => {},
        }
    }

    const row_u32: u32 = mem.readU16(slot_addr +% types.ProcSlot.timer_1e_off);
    const cursor_y: i32 = @as(i16, @bitCast(@as(u16, @truncate(((row_u32 << 17) +% (0xE0 << 12)) >> 16))));
    rt.r[0] = 8;
    rt.r[1] = @bitCast(cursor_y);
    rt.r[2] = 0x0808_18F4;
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x08028169);

    rt.r[0] = 0xA;
    rt.r[1] = 0xE;
    rt.r[2] = 0x0808_18F8;
    rt.r[3] = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x08028177);

    const labels = types.addr.debug_settings_label_ptrs;
    rt.r[0] = 0xA;
    rt.r[1] = 0x10;
    rt.r[2] = 0x0808_1904;
    rt.r[3] = mem.readU32(labels +% (@as(u32, mem.readU8(ui_base +% types.BattleUiState.weather_off)) << 2));
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x0802818F);

    rt.r[0] = 0xA;
    rt.r[1] = 0x12;
    rt.r[2] = 0x0808_190C;
    rt.r[3] = mem.readU32(labels +% (@as(u32, mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off)) << 2));
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x080281A1);
}

/// Step debug battle settings menu proc (`0x08027FCC`).
pub fn stepDebugBattleSettingsProc() callconv(.c) void {
    if (!abi.enter(0x08027FCC)) return;
    if (comptime hal.config.is_native) {
        stepDebugBattleSettingsProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x08027FEC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[4] = abi.read32(0x0802806C);
            rt.r[5] = abi.read32(0x08028070);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08027FF0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(low_peel_6.func_08013248, 0x08027FE9)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 4;
        },
        7 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 8;
        },
        11 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080280AC);
            rt.r[0] = abi.read32(0x080280B0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[0] << 17);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080281B0);
            abi.setRegNz(&rt.r[0], 0x8);
            if (!abi.call(low_peel_1.func_08011140, 0x08028169)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        21 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08028130);
            rt.r[0] = abi.read32(0x08028134);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 29;
        },
        22 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080281B4);
            rt.r[4] = abi.read32(0x080281AC);
            rt.r[3] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0xE);
            if (!abi.call(low_peel_1.func_08011140, 0x08028177)) return;
            continue :blk 30;
        },
        23 => {
            abi.fetches(3);
            continue :blk 12;
        },
        24 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802808C);
            rt.r[2] = abi.read32(0x08028090);
            rt.r[1] = abi.read8(rt.r[2] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 31;
        },
        25 => {
            abi.fetches(3);
            continue :blk 12;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080280F0);
            rt.r[2] = abi.read32(0x080280F4);
            rt.r[1] = abi.read8(rt.r[2] +% 0xD);
            rt.r[0] = abi.read16(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        30 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x080281B8);
            rt.r[5] = abi.read32(0x080281BC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(low_peel_1.func_08011140, 0x0802818F)) return;
            continue :blk 37;
        },
        31 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 12;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0xD, @truncate(rt.r[0]));
            continue :blk 12;
        },
        33 => {
            abi.fetches(3);
            continue :blk 16;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08028110);
            rt.r[2] = abi.read32(0x08028114);
            rt.r[1] = abi.read8(rt.r[2] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 38;
        },
        35 => {
            abi.fetches(3);
            continue :blk 16;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080281A8);
            rt.r[2] = abi.read32(0x080281AC);
            rt.r[1] = abi.read8(rt.r[2] +% 0xD);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x080281C0);
            rt.r[4] = abi.read8(rt.r[4] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x12);
            if (!abi.call(low_peel_1.func_08011140, 0x080281A1)) return;
            continue :blk 9;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 16;
        },
        39 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0xD, @truncate(rt.r[0]));
            continue :blk 16;
        },
        else => unreachable,
    }
}

/// Tick debug fog/CO menu proc (`0x080281C4`).
pub fn tickFogDebugMenuProcNative() void {
    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const pressed0 = mem.readU16(input_ptr +% 4);
    const battle_ui = types.addr.battle_ui_state;
    if ((pressed0 & 0x9) != 0) {
        const entity_tbl = mem.entityTableBase();
        mem.writeU8(entity_tbl +% 0x83, mem.readU8(battle_ui +% types.BattleUiState.debug_flag_39_off));
        mem.writeU8(entity_tbl +% 0xEB, mem.readU8(battle_ui +% types.BattleUiState.debug_flag_3a_off));
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080281F7);
    }

    const pressed1 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed1 & 0x100) != 0) {
        const cur_fog = mem.readU8(battle_ui +% types.BattleUiState.fog_enabled_off);
        mem.writeU8(battle_ui +% types.BattleUiState.fog_enabled_off, 1 -% cur_fog);
    }

    const pressed2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed2 & 0x30) != 0) {
        const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
        const cur38 = mem.readU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"));
        mem.writeU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"), 1 -% cur38);
    }

    const pressed3 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed3 & 0xC0) != 0) {
        const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
        const idx38: i32 = mem.readI16(slot_addr +% @offsetOf(types.ProcSlot, "state38"));
        const flag_addr = @as(u32, @bitCast(@as(i32, @bitCast(battle_ui)) + idx38)) +% types.BattleUiState.debug_flag_39_off;
        mem.writeU8(flag_addr, if (mem.readU8(flag_addr) == 1) 2 else 1);
    }

    rt.r[0] = 8;
    rt.r[1] = 0xD;
    rt.r[2] = if (mem.readU8(battle_ui +% types.BattleUiState.fog_enabled_off) == 1) 0x0808_1914 else 0x0808_1924;
    _ = callAbiPreservingLr(low_peel_1.func_08011140, if (mem.readU8(battle_ui +% types.BattleUiState.fog_enabled_off) == 1) 0x0802828F else 0x080282A3);

    rt.r[0] = 0xB;
    rt.r[1] = 0xA;
    rt.r[2] = if (mem.readU8(battle_ui +% types.BattleUiState.debug_flag_39_off) == 1) 0x0808_1938 else 0x0808_193C;
    _ = callAbiPreservingLr(low_peel_1.func_08011140, if (mem.readU8(battle_ui +% types.BattleUiState.debug_flag_39_off) == 1) 0x080282B7 else 0x080282CF);

    rt.r[0] = 0x11;
    rt.r[1] = 0xA;
    rt.r[2] = if (mem.readU8(battle_ui +% types.BattleUiState.debug_flag_3a_off) == 1) 0x0808_1940 else 0x0808_193C;
    _ = callAbiPreservingLr(low_peel_1.func_08011140, if (mem.readU8(battle_ui +% types.BattleUiState.debug_flag_3a_off) == 1) 0x080282E3 else 0x080282FB);

    rt.r[0] = 0xE;
    rt.r[1] = 0xA;
    rt.r[2] = 0x0808_1944;
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x08028305);

    const slot_addr2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const sel38: i32 = mem.readI16(slot_addr2 +% @offsetOf(types.ProcSlot, "state38"));
    const cur_x: i32 = (((sel38 *% 3) << 17) +% (0xB0 << 12)) >> 16;
    rt.r[0] = @bitCast(cur_x);
    rt.r[1] = 0xB;
    rt.r[2] = 0x0808_1948;
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x0802832F);

    rt.r[0] = 0xC;
    rt.r[1] = 0x6;
    rt.r[2] = 0x0808_194C;
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x08028339);
}

/// Step fog debug menu proc (`0x080281C4`).
pub fn tickFogDebugMenuProc() callconv(.c) void {
    if (!abi.enter(0x080281C4)) return;
    if (comptime hal.config.is_native) {
        tickFogDebugMenuProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08028264);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read32(0x0802826C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(0x08028268);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(0x0802826C);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x39, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xD0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x1B, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08028270);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x080281F7)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[3] +% 0xD);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[3] +% 0xD, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08028274);
            rt.r[0] = abi.read32(0x08028270);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x08028274);
            rt.r[0] = abi.read32(0x08028270);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x39, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08028290);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08028294);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0xD);
            if (!abi.call(low_peel_1.func_08011140, 0x0802828F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080282B8);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0xD);
            if (!abi.call(low_peel_1.func_08011140, 0x080282A3)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080282BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080282C0);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(low_peel_1.func_08011140, 0x080282B7)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080282E4);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(low_peel_1.func_08011140, 0x080282CF)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080282E8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080282EC);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(low_peel_1.func_08011140, 0x080282E3)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08028340);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(low_peel_1.func_08011140, 0x080282FB)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            continue :blk 23;
        },
        23 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08028344);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(low_peel_1.func_08011140, 0x08028305)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(23);
            rt.r[2] = abi.read32(0x08028348);
            rt.r[0] = abi.read32(0x0802834C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x38);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            abi.setRegNz(&rt.r[5], 0xB0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 12);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08028350);
            abi.setRegNz(&rt.r[1], 0xB);
            if (!abi.call(low_peel_1.func_08011140, 0x0802832F)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08028354);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!abi.call(low_peel_1.func_08011140, 0x08028339)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Draw debug unit status text and dismiss on A/Start (`0x08028358`).
pub fn tickUnitDebugStatusProcNative() void {
    rt.r[13] -%= 0x2C;
    defer rt.r[13] +%= 0x2C;

    const stack_buf = rt.r[13];
    rt.r[0] = stack_buf;
    rt.r[1] = 0x0808_1952;
    rt.r[2] = 0x12;
    _ = callAbiPreservingLr(low_peel_5.func_0807A8A0, 0x08028367);

    mem.writeU32(stack_buf +% 0x24, mem.readU32(0x0808_1984));
    mem.writeU32(stack_buf +% 0x28, mem.readU32(0x0808_1988));
    for (0..4) |i| {
        const off: u32 = @intCast(i * 4);
        mem.writeU32(stack_buf +% 0x14 +% off, mem.readU32(0x0808_19C8 +% off));
    }

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const idx1 = @as(i32, mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off)) - 1;
    rt.r[0] = 8;
    rt.r[1] = 8;
    rt.r[2] = mem.readU32(@as(u32, @bitCast(@as(i32, @bitCast(stack_buf +% 0x24)) + (idx1 << 2))));
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x080283A5);

    const slot_addr2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const idx2_entry = mem.readI16(@as(u32, @bitCast(@as(i32, @bitCast(stack_buf)) + (@as(i32, mem.readI16(slot_addr2 +% types.ProcSlot.param_20_off)) << 1))));
    rt.r[0] = 8;
    rt.r[1] = 0xA;
    rt.r[2] = mem.readU32(@as(u32, @bitCast(@as(i32, @bitCast(stack_buf +% 0x14)) + (@as(i32, idx2_entry) << 2))));
    _ = callAbiPreservingLr(low_peel_1.func_08011140, 0x080283CB);

    const pressed = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed & 0x9) != 0) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080283DF);
    }
}

/// Step debug unit status proc (`0x08028358`).
pub fn tickUnitDebugStatusProc() callconv(.c) void {
    if (!abi.enter(0x08028358)) return;
    if (comptime hal.config.is_native) {
        tickUnitDebugStatusProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x2C;
            rt.r[1] = abi.read32(0x080283E8);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x12);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x08028367)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(33);
            rt.r[0] = abi.read32(0x080283EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x24, rt.r[0]);
            abi.write32(rt.r[13] +% 0x28, rt.r[1]);
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(0x080283F0);
            ldmRegs(0, &.{ 2, 3, 5 });
            stmRegs(1, &.{ 2, 3, 5 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[5] = abi.read32(0x080283F4);
            rt.r[6] = abi.read32(0x080283F8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = rt.r[13] +% 0x24;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!abi.call(low_peel_1.func_08011140, 0x080283A5)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[13];
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(low_peel_1.func_08011140, 0x080283CB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080283FC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x2C;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x080283DF)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Allocate OAM particle buffer and populate move-range burst sprites (`0x08028E24`).
pub fn initMoveRangeArrowOamProcNative() void {
    rt.r[0] = 0xCC << 3;
    _ = callAbiPreservingLr(low_peel_3.func_08012D8C, 0x08028E3B);
    const buf_ptr = rt.r[0];
    mem.writeU32(types.addr.move_range_oam_buf_ptr, buf_ptr);

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, 0);
    mem.writeU16(slot_addr +% types.ProcSlot.param_20_off, 0);

    const ws = mem.cameraStateAddr();
    const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
    const height: i32 = mem.readU16(ws +% types.CameraState.height_off);
    const tx_target = mem.readU16(types.addr.unit_move_target);
    const ty_target = mem.readU16(types.addr.unit_move_target +% 2);

    var x: i32 = 0;
    while (x < width) : (x += 1) {
        var y: i32 = 0;
        while (y < height) : (y += 1) {
            const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
            const reach_val: i8 = @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x))));
            if (reach_val >= 0) {
                const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
                const count = mem.readI16(cur_slot +% types.ProcSlot.timer_1e_off);
                const entry = buf_ptr +% @as(u32, @bitCast(@as(i32, count) << 3));
                mem.writeU16(entry +% 0, tx_target << 4);
                mem.writeU16(entry +% 2, ty_target << 4);
                mem.writeU16(entry +% 4, @truncate(@as(u32, @bitCast((x - @as(i32, tx_target)) << 1))));
                mem.writeU16(entry +% 6, @truncate(@as(u32, @bitCast((y - @as(i32, ty_target)) << 1))));
                mem.writeU16(cur_slot +% types.ProcSlot.timer_1e_off, @bitCast(count +% 1));
            }
        }
    }
}

/// Initialize move-range OAM burst proc (`0x08028E24`).
pub fn initMoveRangeArrowOamProc() callconv(.c) void {
    if (!abi.enter(0x08028E24)) return;
    if (comptime hal.config.is_native) {
        initMoveRangeArrowOamProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[6] = abi.read32(0x08028F68);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            if (!abi.call(low_peel_3.func_08012D8C, 0x08028E3B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(26);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[4] = abi.read32(0x08028F6C);
            rt.r[5] = abi.read32(0x08028F70);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x08028F74);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[10] = rt.r[6];
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.r[12] = rt.r[3];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(0x08028F78);
            rt.r[9] = rt.r[3];
            rt.r[6] = rt.r[12];
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.r[5] = abi.read32(0x08028F6C);
            rt.r[4] = abi.read32(0x08028F70);
            rt.r[7] = abi.read32(0x08028F7C);
            rt.r[0] = abi.read32(0x08028F68);
            rt.r[8] = rt.r[0];
            continue :blk 7;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.r[1] +%= rt.r[12];
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[6] = abi.read32(0x08028F74);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        7 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(70);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            rt.r[1] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[6] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[6], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[7] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Step move-range OAM burst particles and show reachability overlay on frame 8 (`0x08028F94`).
pub fn stepMoveRangeArrowOamProcNative() void {
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const timer20 = mem.readU16(slot_addr +% types.ProcSlot.param_20_off);
    if (timer20 == 8) {
        map.showReachabilityOverlayNative(
            mem.readU16(types.addr.unit_move_target),
            mem.readU16(types.addr.unit_move_target +% 2),
            1,
        );
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x08028FD9);
        return;
    }

    mem.writeU16(slot_addr +% types.ProcSlot.param_20_off, timer20 +% 1);
    const count = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
    if (count > 0x10 or count <= 0) return;
    if (@as(i32, mem.readU16(types.addr.oam_debug_count_2f60)) + 1 > 0x80) return;

    const buf = mem.readU32(types.addr.move_range_oam_buf_ptr);
    const cam = mem.cameraStateAddr();
    const t0 = mem.readU16(0x0808_19D8);
    const t1 = mem.readU16(0x0808_19DA);
    const t2 = mem.readU16(0x0808_19DC);

    var i: i16 = 0;
    while (true) {
        const entry = buf +% @as(u32, @bitCast(@as(i32, i) << 3));
        const nx = mem.readU16(entry +% 0) +% mem.readU16(entry +% 4);
        mem.writeU16(entry +% 0, nx);
        const ny = mem.readU16(entry +% 2) +% mem.readU16(entry +% 6);
        mem.writeU16(entry +% 2, ny);

        const oam_idx = mem.readU16(types.addr.oam_debug_count_2f60);
        const oam_ptr = types.addr.oam_attr_table +% (@as(u32, oam_idx) << 3);
        mem.writeU16(oam_ptr +% 0, t0 +% ((ny -% mem.readU16(cam +% types.CameraState.cam_px_y_off)) & 0xFF));
        mem.writeU16(oam_ptr +% 2, t1 +% ((nx -% mem.readU16(cam +% types.CameraState.cam_px_x_off)) & 0x1FF));
        mem.writeU16(oam_ptr +% 4, t2);
        mem.writeU16(types.addr.oam_debug_count_2f60, oam_idx +% 1);

        i += 1;
        const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
        const cur_count = mem.readI16(cur_slot +% types.ProcSlot.timer_1e_off);
        if (i >= cur_count) break;
        if (@as(i32, mem.readU16(types.addr.oam_debug_count_2f60)) + 1 > 0x80) break;
    }
}

/// Step move-range OAM burst proc (`0x08028F94`).
pub fn stepMoveRangeArrowOamProc() callconv(.c) void {
    if (!abi.enter(0x08028F94)) return;
    if (comptime hal.config.is_native) {
        stepMoveRangeArrowOamProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[3] = abi.read32(0x08028FDC);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(0x08028FE0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read32(0x08028FE4);
            rt.r[2] = abi.read32(0x08028FE8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08028FEC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(map.showReachabilityOverlay, 0x08028FCF)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(low_peel_6.func_08013248, 0x08028FD9)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 4;
        },
        8 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x080290B4);
            rt.r[12] = rt.r[3];
            rt.r[6] = abi.read32(0x080290B8);
            rt.r[7] = abi.read16(rt.r[6] +% 0x4);
            rt.r[10] = rt.r[7];
            continue :blk 9;
        },
        9 => {
            abi.fetches(62);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[5] = abi.read16(rt.r[0] +% 0x2);
            rt.r[7] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.r[5] = abi.read32(0x080290BC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[7] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read32(0x080290C0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[5] = abi.read16(rt.r[6] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[7] = rt.r[10];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.r[1] = abi.read32(0x080290C4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[7] = abi.read32(0x080290C8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Initialize camera pan proc ramp table in `camera_pan_ramp_buf` (`0x080290EC`).
pub fn initCameraPanProcNative(proc_ptr: u32) void {
    const cam = mem.cameraStateAddr();
    const cam_x = mem.readU16(cam +% types.CameraState.cam_px_x_off);
    const cam_y = mem.readU16(cam +% types.CameraState.cam_px_y_off);
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, cam_x);
    mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, cam_y);

    const dx: i16 = @truncate(@as(i32, mem.readI16(proc_ptr +% types.ProcSlot.param_22_off)) - @as(i32, @as(i16, @bitCast(cam_x))));
    const dy: i16 = @truncate(@as(i32, mem.readI16(proc_ptr +% types.ProcSlot.param_24_off)) - @as(i32, @as(i16, @bitCast(cam_y))));
    mem.writeU16(proc_ptr +% types.ProcSlot.delta_x_26_off, @bitCast(dx));
    mem.writeU16(proc_ptr +% types.ProcSlot.delta_y_28_off, @bitCast(dy));

    const abs_dx: i32 = if (dx >= 0) dx else -@as(i32, dx);
    const abs_dy: i32 = if (dy >= 0) dy else -@as(i32, dy);
    const raw_max: i32 = if (abs_dx > abs_dy) dx else dy;
    const max_dist: i32 = if (raw_max >= 0) raw_max else -raw_max;
    var rem: u16 = @truncate(@as(u32, @bitCast(max_dist)));
    var step_size: u16 = 1;
    mem.writeU16(proc_ptr +% types.ProcSlot.step_2a_off, 0);

    if (@as(i32, rem) - 1 >= 0) {
        while (true) {
            rem -%= step_size;
            const step_idx = mem.readU16(proc_ptr +% types.ProcSlot.step_2a_off);
            mem.writeU8(types.addr.camera_pan_ramp_buf +% step_idx, @truncate(step_size));
            if (step_size <= 7) step_size +%= 1;
            mem.writeU16(proc_ptr +% types.ProcSlot.step_2a_off, step_idx +% 1);
            if (@as(i32, rem) - @as(i32, step_size) < 0) break;
        }
    }

    const final_idx = mem.readU16(proc_ptr +% types.ProcSlot.step_2a_off);
    mem.writeU8(types.addr.camera_pan_ramp_buf +% final_idx, @truncate(rem));
    mem.writeU16(proc_ptr +% types.ProcSlot.accum_2c_off, 0);
}

/// Initialize camera pan proc (`0x080290EC`).
pub fn initCameraPanProc() callconv(.c) void {
    if (!abi.enter(0x080290EC)) return;
    if (comptime hal.config.is_native) {
        initCameraPanProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08029178);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x6);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[2] +% 0x22);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x26, @truncate(rt.r[0]));
            rt.r[6] = abi.read16(rt.r[2] +% 0x24);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x28, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x26);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], 0, rt.r[1], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[3], 0, rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.r[5] = abi.read32(0x0802917C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        11 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[6] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Step camera pan interpolation toward goal coordinates (`0x08029180`).
pub fn stepCameraPanProcNative(proc_ptr: u32) void {
    const dx = mem.readI16(proc_ptr +% types.ProcSlot.delta_x_26_off);
    const dy = mem.readI16(proc_ptr +% types.ProcSlot.delta_y_28_off);
    const abs_dx: i32 = if (dx >= 0) dx else -@as(i32, dx);
    const abs_dy: i32 = if (dy >= 0) dy else -@as(i32, dy);

    const step_idx = mem.readU16(proc_ptr +% types.ProcSlot.step_2a_off);
    const accum = mem.readU16(proc_ptr +% types.ProcSlot.accum_2c_off) +% mem.readU8(types.addr.camera_pan_ramp_buf +% step_idx);
    mem.writeU16(proc_ptr +% types.ProcSlot.accum_2c_off, accum);

    var px_q16: i32 = 0;
    var py_q16: i32 = 0;
    if (abs_dx > abs_dy) {
        const signed_accum: i32 = if (dx > 0) @as(i32, accum) else if (dx >= 0) 0 else -@as(i32, accum);
        const slope = math.divSigned32(@as(i32, dy) << 16, dx);
        px_q16 = (@as(i32, mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off)) + signed_accum) << 16;
        py_q16 = (@as(i32, mem.readU16(proc_ptr +% types.ProcSlot.param_20_off)) << 16) +% (signed_accum *% slope);
    } else {
        const signed_accum: i32 = if (dy > 0) @as(i32, accum) else if (dy >= 0) 0 else -@as(i32, accum);
        const slope = math.divSigned32(@as(i32, dx) << 16, dy);
        px_q16 = (@as(i32, mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off)) << 16) +% (signed_accum *% slope);
        py_q16 = (@as(i32, mem.readI16(proc_ptr +% types.ProcSlot.param_20_off)) + signed_accum) << 16;
    }

    const ws = mem.cameraStateAddr();
    const px: i16 = @truncate((if (px_q16 < 0) px_q16 +% 0xFFFF else px_q16) >> 16);
    const py: i16 = @truncate((if (py_q16 < 0) py_q16 +% 0xFFFF else py_q16) >> 16);
    mem.writeU16(ws +% types.CameraState.cam_px_x_off, @bitCast(px));
    mem.writeU16(ws +% types.CameraState.cam_px_y_off, @bitCast(py));

    const rem_steps = mem.readU16(proc_ptr +% types.ProcSlot.step_2a_off);
    if (rem_steps == 0) {
        mem.writeU16(ws +% types.CameraState.cam_px_x_off, mem.readU16(proc_ptr +% types.ProcSlot.param_22_off));
        mem.writeU16(ws +% types.CameraState.cam_px_y_off, mem.readU16(proc_ptr +% types.ProcSlot.param_24_off));
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x08029269);
        _ = callAbiPreservingLr(turn.func_08035230, 0x0802926D);
    } else {
        mem.writeU16(proc_ptr +% types.ProcSlot.step_2a_off, rem_steps -% 1);
    }
    map.syncCameraScrollRegistersNative();
}

/// Step camera pan proc (`0x08029180`).
pub fn stepCameraPanProc() callconv(.c) void {
    if (!abi.enter(0x08029180)) return;
    if (comptime hal.config.is_native) {
        stepCameraPanProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x26);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080291C0);
            rt.r[3] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0802920C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x2C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[5], 0, rt.r[1], true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[3] = abi.read16(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.divSigned32Call(0x080291D3)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[5], 0, rt.r[1], true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read16(rt.r[4] +% 0x26);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.divSigned32Call(0x0802921F)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 16);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 17;
        },
        16 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08029270);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x08029274);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08029274);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[4] +% 0x22);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x24);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08029278);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!abi.call(low_peel_6.func_08013248, 0x08029269)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(turn.func_08035230, 0x0802926D)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(map.syncCameraScrollRegisters, 0x08029285)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(3);
            continue :blk 25;
        },
        27 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Move cursor to `(tx, ty)` and spawn camera pan proc if cursor lies near/outside viewport margin (`0x0802928C`).
pub fn focusCursorAndPanCameraNative(tx: i16, ty: i16) void {
    map.setMapCursorTileAndPixelNative(@bitCast(tx), @bitCast(ty));
    const ws = mem.cameraStateAddr();
    const cam_px_x: i32 = mem.readI16(ws +% types.CameraState.cam_px_x_off);
    const cam_px_y: i32 = mem.readI16(ws +% types.CameraState.cam_px_y_off);
    const cam_tx: i16 = @truncate((if (cam_px_x < 0) cam_px_x +% 0xF else cam_px_x) >> 4);
    const cam_ty: i16 = @truncate((if (cam_px_y < 0) cam_px_y +% 0xF else cam_px_y) >> 4);

    var off_x: i16 = 0;
    if (@as(i32, tx) < @as(i32, cam_tx) + 2) {
        if (cam_tx != 0) off_x = -2;
    } else if (@as(i32, tx) > @as(i32, cam_tx) + 0xC) {
        if (@as(i32, cam_tx) + 0xF < @as(i32, mem.readU16(ws +% types.CameraState.width_off))) {
            off_x = -12;
        }
    }

    var off_y: i16 = 0;
    if (@as(i32, ty) < @as(i32, cam_ty) + 2) {
        if (cam_ty != 0) off_y = -2;
    } else if (@as(i32, ty) > @as(i32, cam_ty) + 7) {
        if (@as(i32, cam_ty) + 0xA < @as(i32, mem.readU16(ws +% types.CameraState.height_off))) {
            off_y = -7;
        }
    }

    if (off_x == 0 and off_y == 0) return;

    mem.writeU16(ws +% types.CameraState.flags_10_off, 0);
    var goal_tx: i16 = if (off_x != 0) tx +% off_x else cam_tx;
    var goal_ty: i16 = if (off_y != 0) ty +% off_y else cam_ty;

    rt.r[0] = types.addr.co_power_wait_proc_def;
    rt.r[1] = 0;
    _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x08029391);
    const pan_proc = rt.r[0];

    if (goal_tx < 0) goal_tx = 0;
    if (goal_ty < 0) goal_ty = 0;
    const ws2 = mem.cameraStateAddr();
    const map_w: i32 = mem.readU16(ws2 +% types.CameraState.width_off);
    const map_h: i32 = mem.readU16(ws2 +% types.CameraState.height_off);
    if (@as(i32, goal_tx) + 0xF > map_w) goal_tx = @truncate(map_w - 0xF);
    if (@as(i32, goal_ty) + 0xA > map_h) goal_ty = @truncate(map_h - 0xA);

    mem.writeU16(pan_proc +% types.ProcSlot.param_22_off, @bitCast(@as(i16, goal_tx *% 16)));
    mem.writeU16(pan_proc +% types.ProcSlot.param_24_off, @bitCast(@as(i16, goal_ty *% 16)));
    _ = callAbiPreservingLr(state_mod.func_08035220, 0x080293DB);
}

/// Move cursor to `(i16(r0), i16(r1))` and pan camera if needed (`0x0802928C`).
pub fn focusCursorAndPanCamera() callconv(.c) void {
    if (!abi.enter(0x0802928C)) return;
    if (comptime hal.config.is_native) {
        focusCursorAndPanCameraNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(map.setMapCursorTileAndPixel, 0x080292AD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08029360);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x2, true);
            rt.r[12] = rt.r[0];
            rt.cpuSub(null, rt.r[4], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08029364);
            rt.r[8] = rt.r[0];
            continue :blk 7;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            rt.r[1] = abi.read32(0x08029360);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08029368);
            rt.r[8] = rt.r[2];
            continue :blk 10;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[7], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x7, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x08029364);
            rt.r[9] = rt.r[3];
            continue :blk 13;
        },
        15 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            rt.r[1] = abi.read32(0x08029360);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802936C);
            rt.r[9] = rt.r[0];
            continue :blk 16;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08029360);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        21 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 16));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 26;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[7] >> 16);
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080293E8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc_mod.spawnProcCall(0x08029391)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 31;
        },
        31 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            rt.r[1] = abi.read32(0x080293EC);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xF, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            abi.write16(rt.r[3] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[6] << 4);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[0]));
            if (!abi.call(state_mod.func_08035220, 0x080293DB)) return;
            continue :blk 20;
        },
        else => unreachable,
    }
}

/// Initialize attack target selector proc and count candidate targets (`0x080293F4`).
pub fn initAttackTargetCursorProcNative() void {
    mem.writeU16(types.addr.unload_dir_idx, 0);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, 0);

    const cand_base = mem.readU32(types.addr.ai_attack_candidates_ptr);
    var cur = cand_base;
    while (mem.readU16(cur) != 0) : (cur +%= 8) {}

    const slot_addr2 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const count: i32 = @as(i32, @bitCast(cur -% cand_base)) >> 3;
    mem.writeU16(slot_addr2 +% types.ProcSlot.param_20_off, @truncate(@as(u32, @bitCast(count))));

    _ = callAbiPreservingLr(unit.func_080290CC, 0x08029449);
    _ = sound.playSfxCall(0x77, 0x0802944F);
}

/// Initialize attack target cursor proc (`0x080293F4`).
pub fn initAttackTargetCursorProc() callconv(.c) void {
    if (!abi.enter(0x080293F4)) return;
    if (comptime hal.config.is_native) {
        initAttackTargetCursorProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x08029418);
            rt.r[5] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0802941C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08029420);
            rt.r[4] = abi.read32(0x08029424);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x8, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            if (!abi.call(unit.func_080290CC, 0x08029449)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x77, 0x0802944F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step attack target selector proc (cycle targets, confirm A, cancel B) (`0x08029454`).
pub fn stepAttackTargetSelectProcNative() void {
    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x0802945D);
    const pan_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (pan_slot != -1) return;

    rt.r[0] = types.addr.move_range_oam_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x08029471);
    const burst_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (burst_slot != pan_slot) return;

    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const pressed = mem.readU16(input_ptr +% 4);
    if ((pressed & 2) != 0) {
        const tx: i16 = @bitCast(mem.readU16(types.addr.unit_move_target));
        const ty: i16 = @bitCast(mem.readU16(types.addr.unit_move_target +% 2));
        mem.writeU16(types.addr.cursor_tile_x, @bitCast(tx));
        mem.writeU16(types.addr.cursor_tile_x +% 2, @bitCast(ty));
        mem.writeU16(types.addr.unload_dir_idx, 0xFFFF);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x080294A5);
        _ = callAbiPreservingLr(unit.func_080290E0, 0x080294A9);
        focusCursorAndPanCameraNative(tx, ty);
        return;
    }

    if ((pressed & 1) != 0) {
        rt.r[0] = 0xF;
        _ = callAbiPreservingLr(low_peel_10.func_08018BA8, 0x080294E3);
        if (rt.r[0] == 2) return;
        const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
        const idx = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
        const cand_ptr = mem.readU32(types.addr.ai_attack_candidates_ptr) +% @as(u32, @bitCast(@as(i32, idx) << 3));
        mem.writeU16(types.addr.unload_dir_idx, mem.readU16(cand_ptr));
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x08029513);
        _ = callAbiPreservingLr(unit.func_080290E0, 0x08029517);
        return;
    }

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const old_idx = mem.readU16(slot_addr +% types.ProcSlot.timer_1e_off);
    const held = mem.readU16(input_ptr +% 2);
    if ((held & 0x90) != 0) {
        const next_idx = old_idx +% 1;
        mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, next_idx);
        if (next_idx == mem.readU16(slot_addr +% types.ProcSlot.param_20_off)) {
            mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, 0);
        }
    }
    const held2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2);
    if ((held2 & 0x60) != 0) {
        const cur_idx = mem.readI16(slot_addr +% types.ProcSlot.timer_1e_off);
        if (cur_idx <= 0) {
            mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, mem.readU16(slot_addr +% types.ProcSlot.param_20_off));
        }
        mem.writeU16(slot_addr +% types.ProcSlot.timer_1e_off, mem.readU16(slot_addr +% types.ProcSlot.timer_1e_off) -% 1);
    }

    const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride)));
    const new_idx = mem.readI16(cur_slot +% types.ProcSlot.timer_1e_off);
    if (old_idx != @as(u16, @bitCast(new_idx))) {
        _ = sound.playSfxCall(0x77, 0x080295B3);
    }

    const cand_ptr = mem.readU32(types.addr.ai_attack_candidates_ptr) +% @as(u32, @bitCast(@as(i32, new_idx) << 3));
    const unit_idx = mem.readU16(cand_ptr);
    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    const ux = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const uy = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
    mem.writeU16(types.addr.cursor_tile_x, ux);
    mem.writeU16(types.addr.cursor_tile_x +% 2, uy);
    focusCursorAndPanCameraNative(ux, uy);

    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x080295F1);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) == -1) {
        rt.r[0] = 2;
        _ = callAbiPreservingLr(map.func_08020D14, 0x08029623);
        enableBattleInfoOverlayNative();
    } else {
        _ = callAbiPreservingLr(battle.func_0802EFD8, 0x08029601);
    }
}

/// Step attack target selection proc (`0x08029454`).
pub fn stepAttackTargetSelectProc() callconv(.c) void {
    if (!abi.enter(0x08029454)) return;
    if (comptime hal.config.is_native) {
        stepAttackTargetSelectProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x080294B8);
            if (!proc_mod.allocProcSlotCall(0x0802945D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080294BC);
            if (!proc_mod.allocProcSlotCall(0x08029471)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 5;
        },
        7 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080294C0);
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[12] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x080294C4);
            rt.r[1] = abi.read32(0x080294C8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080294CC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x080294D0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(low_peel_6.func_08013248, 0x080294A5)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(unit.func_080290E0, 0x080294A9)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xF);
            if (!abi.call(low_peel_10.func_08018BA8, 0x080294E3)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(18);
            rt.r[3] = abi.read32(0x08029604);
            rt.r[2] = abi.read32(0x08029608);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], 0x90);
            rt.r[5] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            if (!abi.call(focusCursorAndPanCamera, 0x080294B5)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(9);
            rt.r[2] = rt.r[12];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x60);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(3);
            continue :blk 5;
        },
        18 => {
            abi.fetches(3);
            continue :blk 5;
        },
        19 => {
            abi.fetches(23);
            rt.r[4] = abi.read32(0x08029518);
            rt.r[2] = abi.read32(0x0802951C);
            rt.r[3] = abi.read32(0x08029520);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(0x08029524);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            if (!abi.call(low_peel_6.func_08013248, 0x08029513)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 16;
        },
        21 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(unit.func_080290E0, 0x08029517)) return;
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 25;
        },
        25 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 22;
        },
        26 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x77, 0x080295B3)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(0x0802960C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.r[0] = abi.read32(0x08029610);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x08029614);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x3);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(focusCursorAndPanCamera, 0x080295EB)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            continue :blk 5;
        },
        29 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08029618);
            if (!proc_mod.allocProcSlotCall(0x080295F1)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(battle.func_0802EFD8, 0x08029601)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.func_08020D14, 0x08029623)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(3);
            continue :blk 5;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(enableBattleInfoOverlay, 0x08029627)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Step free-target cursor selection proc (silently confirm/cancel) (`0x080296C0`).
pub fn stepFreeTargetSelectProcNative() void {
    map.stepCameraTargetTowardsGoalNative();
    map.stepPathDpadCursorNative();
    map.updateCameraFollowCursorNative();

    const can_select = unit.canSelectFreeTargetTileNative();
    if (can_select) {
        rt.r[0] = 2;
        _ = callAbiPreservingLr(map.func_08020D14, 0x080296DF);
        const pressed = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
        if ((pressed & 1) != 0) {
            rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
            _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x080296F7);
            const cx = mem.readU16(types.addr.cursor_tile_x);
            const cy = mem.readU16(types.addr.cursor_tile_x +% 2);
            mem.writeU16(types.addr.free_target_cursor_tile, cx);
            mem.writeU16(types.addr.free_target_cursor_tile +% 2, cy);
            const ws = mem.cameraStateAddr();
            const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, cy))) +% cx;
            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
            mem.writeU16(types.addr.unload_dir_idx, occ);
            _ = callAbiPreservingLr(unit.func_080290E0, 0x08029727);
            return;
        }
    } else {
        rt.r[0] = 1;
        _ = callAbiPreservingLr(map.func_08020D14, 0x0802974F);
    }

    const pressed_b = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((pressed_b & 2) != 0) {
        mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_target));
        mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_target +% 2));
        mem.writeU16(types.addr.unload_dir_idx, 0xFFFF);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x0802977D);
        _ = callAbiPreservingLr(unit.func_080290E0, 0x08029781);
    }
}

/// Step free target selection proc (`0x080296C0`).
pub fn stepFreeTargetSelectProc() callconv(.c) void {
    if (!abi.enter(0x080296C0)) return;
    if (comptime hal.config.is_native) {
        stepFreeTargetSelectProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(map.stepCameraTargetTowardsGoal, 0x080296C7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.stepPathDpadCursor, 0x080296CB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.updateCameraFollowCursor, 0x080296CF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.canSelectFreeTargetTile, 0x080296D3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(map.func_08020D14, 0x0802974F)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.func_08020D14, 0x080296DF)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08029788);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08029728);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x0802978C);
            rt.r[1] = abi.read32(0x08029790);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08029794);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08029798);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(low_peel_6.func_08013248, 0x0802977D)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802972C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(low_peel_6.func_08013248, 0x080296F7)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(unit.func_080290E0, 0x08029781)) return;
            continue :blk 10;
        },
        13 => {
            abi.fetches(26);
            rt.r[1] = abi.read32(0x08029730);
            rt.r[3] = abi.read32(0x08029734);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08029738);
            rt.r[0] = abi.read32(0x0802973C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[5] = abi.read32(0x08029740);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read32(0x08029744);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(unit.func_080290E0, 0x08029727)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Return true if tile `(tx, ty)` lies inside the visible 15x10 camera viewport (`0x0802A104`).
pub fn isTileInViewportNative(tx: i32, ty: i32) bool {
    const cam = mem.cameraStateAddr();
    const cam_tx: i32 = @as(i32, mem.readI16(cam +% types.CameraState.cam_px_x_off)) >> 4;
    if (tx < cam_tx) return false;
    const cam_ty: i32 = @as(i32, mem.readI16(cam +% types.CameraState.cam_px_y_off)) >> 4;
    if (ty < cam_ty) return false;
    if (tx > cam_tx + 0xE) return false;
    return ty <= cam_ty + 0x9;
}

/// Return `1` in `r0` if tile `(i32(r0), i32(r1))` is in camera viewport (`0x0802A104`).
pub fn isTileInViewport() callconv(.c) void {
    if (!abi.enter(0x0802A104)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isTileInViewportNative(@bitCast(rt.r[0]), @bitCast(rt.r[1])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802A134);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Advance cargo unload direction selection to next valid clockwise direction (`0x0802979C`).
pub fn cycleUnloadDirNextNative() void {
    const slot_init = mem.readI16(types.addr.active_proc_idx);
    const proc_init = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_init) *% @as(i32, types.proc_slot_stride)));
    const orig_dir: u8 = @truncate(mem.readU16(proc_init +% 0x20));

    var final_dir: i16 = undefined;
    while (true) {
        const slot = mem.readI16(types.addr.active_proc_idx);
        const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot) *% @as(i32, types.proc_slot_stride)));
        const next_dir: u16 = (mem.readU16(proc_ptr +% 0x20) +% 1) & 3;
        mem.writeU16(proc_ptr +% 0x20, next_dir);

        const check_slot = mem.readI16(types.addr.active_proc_idx);
        const check_proc = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, check_slot) *% @as(i32, types.proc_slot_stride)));
        const mask = mem.readI16(check_proc +% 0x1E);
        final_dir = mem.readI16(check_proc +% 0x20);
        const dir_bit: i8 = @bitCast(mem.readU8(types.addr.unload_dir_table_aad4 +% @as(u32, @bitCast(@as(i32, final_dir) *% 5))));
        if ((@as(i32, mask) & @as(i32, dir_bit)) != 0) break;
    }

    if (@as(i32, orig_dir) != @as(i32, final_dir)) {
        rt.r[0] = 0x6A;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x080297FF);
    }
}

/// Cycle cargo unload direction forward (`0x0802979C`).
pub fn cycleUnloadDirNext() callconv(.c) void {
    if (!abi.enter(0x0802979C)) return;
    if (comptime hal.config.is_native) {
        cycleUnloadDirNextNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[2] = abi.read32(0x08029804);
            rt.r[3] = abi.read32(0x08029808);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x0802980C);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[7], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x080297FF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Advance cargo unload direction selection to previous valid counter-clockwise direction (`0x08029810`).
pub fn cycleUnloadDirPrevNative() void {
    const slot_init = mem.readI16(types.addr.active_proc_idx);
    const proc_init = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_init) *% @as(i32, types.proc_slot_stride)));
    const orig_dir: u8 = @truncate(mem.readU16(proc_init +% 0x20));

    var final_dir: i16 = undefined;
    while (true) {
        const slot = mem.readI16(types.addr.active_proc_idx);
        const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot) *% @as(i32, types.proc_slot_stride)));
        const prev_dir: u16 = (mem.readU16(proc_ptr +% 0x20) -% 1) & 3;
        mem.writeU16(proc_ptr +% 0x20, prev_dir);

        const check_slot = mem.readI16(types.addr.active_proc_idx);
        const check_proc = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, check_slot) *% @as(i32, types.proc_slot_stride)));
        const mask = mem.readI16(check_proc +% 0x1E);
        final_dir = mem.readI16(check_proc +% 0x20);
        const dir_bit: i8 = @bitCast(mem.readU8(types.addr.unload_dir_table_aad4 +% @as(u32, @bitCast(@as(i32, final_dir) *% 5))));
        if ((@as(i32, mask) & @as(i32, dir_bit)) != 0) break;
    }

    if (@as(i32, orig_dir) != @as(i32, final_dir)) {
        rt.r[0] = 0x6A;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08029873);
    }
}

/// Cycle cargo unload direction backward (`0x08029810`).
pub fn cycleUnloadDirPrev() callconv(.c) void {
    if (!abi.enter(0x08029810)) return;
    if (comptime hal.config.is_native) {
        cycleUnloadDirPrevNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[2] = abi.read32(0x08029878);
            rt.r[3] = abi.read32(0x0802987C);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x08029880);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[7], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x08029873)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Initialize cargo unload direction selection proc (`0x08029884`).
pub fn initCargoUnloadDirProcNative() void {
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const slot_0 = mem.readI16(types.addr.active_proc_idx);
    const proc_0 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_0) *% @as(i32, types.proc_slot_stride)));
    const cargo_slot = mem.readI16(proc_0 +% 0x22);
    const cargo_unit_idx = mem.readU8(active_unit +% 7 +% @as(u32, @bitCast(@as(i32, cargo_slot))));
    const mask = map.getCargoUnloadDirectionMaskNative(tx, ty, cargo_unit_idx);

    const slot_1 = mem.readI16(types.addr.active_proc_idx);
    const proc_1 = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_1) *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(proc_1 +% 0x1E, mask);
    mem.writeU16(proc_1 +% 0x20, 3);
    mem.writeU16(proc_1 +% 0x24, 0);

    if (mem.readU8(types.addr.battle_ui_state +% 0x32) != 0) {
        _ = callAbiPreservingLr(turn.commitUnitMoveActionPacket, 0x080298EF);
    }
    cycleUnloadDirNextNative();
}

/// Init cargo unload direction proc (`0x08029884`).
pub fn initCargoUnloadDirProc() callconv(.c) void {
    if (!abi.enter(0x08029884)) return;
    if (comptime hal.config.is_native) {
        initCargoUnloadDirProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x080298F8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.r[2] = abi.read32(0x080298FC);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.r[6] = abi.read32(0x08029900);
            rt.r[5] = abi.read32(0x08029904);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x7, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(map.getCargoUnloadDirectionMask, 0x080298AF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08029908);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(cycleUnloadDirNext, 0x080298F3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(turn.commitUnitMoveActionPacket, 0x080298EF)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step cargo unload direction selection proc (`0x0802990C`).
pub fn stepCargoUnloadDirProcNative() void {
    const input_ptr_0 = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    if ((mem.readU16(input_ptr_0 +% 2) & 0x50) != 0) {
        cycleUnloadDirNextNative();
    } else if ((mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2) & 0xA0) != 0) {
        cycleUnloadDirPrevNative();
    }

    const slot = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot) *% @as(i32, types.proc_slot_stride)));
    const dir_idx = mem.readI16(proc_ptr +% 0x20);
    const dir_off: u32 = @bitCast(@as(i32, dir_idx) *% 5);
    const dx: i32 = @as(i8, @bitCast(mem.readU8(types.addr.unload_dir_table_aad4 +% dir_off +% 1)));
    const dy: i32 = @as(i8, @bitCast(mem.readU8(types.addr.unload_dir_table_aad4 +% dir_off +% 2)));
    const target_x: i32 = mem.readU16(types.addr.unit_move_target);
    const target_y: i32 = mem.readU16(types.addr.unit_move_target +% 2);
    mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(target_x +% dx))));
    mem.writeU16(types.addr.cursor_tile_x +% 2, @truncate(@as(u32, @bitCast(target_y +% dy))));

    rt.r[0] = 1;
    _ = callAbiPreservingLr(map.func_08020D14, 0x0802999B);

    const btn = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((btn & 0x2) != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x080299B1);
        _ = callAbiPreservingLr(turn.func_08035230, 0x080299B5);
        _ = callAbiPreservingLr(battle.openUnitActionMenu, 0x080299B9);
        mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_origin));
        mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_origin +% 2));
        return;
    }

    if ((btn & 0x1) == 0) return;

    const confirm_slot = mem.readI16(types.addr.active_proc_idx);
    const confirm_proc = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, confirm_slot) *% @as(i32, types.proc_slot_stride)));
    const chosen_dir: u16 = mem.readU16(confirm_proc +% 0x20);
    mem.writeU16(types.addr.unload_dir_idx, chosen_dir);

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const cargo_slot = mem.readI16(confirm_proc +% 0x22);
    const cargo_unit_idx = mem.readU8(active_unit +% 7 +% @as(u32, @bitCast(@as(i32, cargo_slot))));
    const cargo_rec_ptr = mem.unitRecordAddr(mem.unitListBase(), cargo_unit_idx);

    const ui_slot = mem.readU8(types.addr.action_cursor_slot_0070);
    mem.writeU8(types.addr.action_selected_dir_pair +% ui_slot, @truncate(chosen_dir +% 1));

    const chosen_dir_off: u32 = @bitCast(@as(i32, @as(i16, @bitCast(chosen_dir))) *% 5);
    mem.writeU8(types.addr.path_step_buf, mem.readU8(types.addr.unload_dir_table_aad4 +% chosen_dir_off +% 3));
    mem.writeU8(types.addr.path_step_buf +% 1, mem.readU8(types.addr.unload_dir_table_aad4 +% chosen_dir_off +% 4));

    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.cursor_tile_x)));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(types.addr.cursor_tile_x +% 2)));
    rt.r[2] = types.addr.path_step_buf;
    rt.r[3] = 0xFFFF_FFFF;
    _ = callAbiPreservingLr(battle.validateAndTruncatePath, 0x08029A81);
    if (@as(u8, @truncate(rt.r[0])) == 1) {
        const update_slot = mem.readI16(types.addr.active_proc_idx);
        const update_proc = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, update_slot) *% @as(i32, types.proc_slot_stride)));
        mem.writeU16(update_proc +% 0x24, 1);
        mem.writeU8(types.addr.action_selected_dir_pair +% ui_slot, 5);
    }

    const active_u = mem.readU32(types.addr.active_unit_ptr);
    const list_base = mem.unitListBase();
    const diff: i32 = @bitCast(active_u -% list_base);
    const div12_hi: i32 = -%(diff *% @as(i32, 0x5555_5555));
    const unit_idx_est: u32 = @bitCast(div12_hi >> 2);
    const army_idx: u32 = (unit_idx_est & 0xC0) >> 6;

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    mem.writeU32(rt.r[13], types.addr.path_step_buf);
    rt.r[0] = mem.readU16(types.addr.cursor_tile_x);
    rt.r[1] = mem.readU16(types.addr.cursor_tile_x +% 2);
    rt.r[2] = army_idx;
    rt.r[3] = mem.readU8(cargo_rec_ptr);
    _ = callAbiPreservingLr(low_peel_8.func_080367BC, 0x08029AD3);

    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08029AD9);
    unit.playFootUnitUnloadSfxNative(mem.readU8(cargo_rec_ptr));
}

/// Step cargo unload direction proc (`0x0802990C`).
pub fn stepCargoUnloadDirProc() callconv(.c) void {
    if (!abi.enter(0x0802990C)) return;
    if (comptime hal.config.is_native) {
        stepCargoUnloadDirProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[7] = abi.read32(0x080299C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(cycleUnloadDirNext, 0x0802992B)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(cycleUnloadDirPrev, 0x0802993B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(50);
            rt.r[6] = abi.read32(0x080299C8);
            rt.r[0] = abi.read32(0x080299CC);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(0x080299D0);
            rt.r[4] = abi.read32(0x080299D4);
            rt.r[5] = abi.read32(0x080299D8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[6] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            if (!abi.call(map.func_08020D14, 0x0802999B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(low_peel_6.func_08013248, 0x080299B1)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(turn.func_08035230, 0x080299B5)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(78);
            rt.r[2] = abi.read32(0x08029AF0);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08029AF4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[6], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[6] = abi.read32(0x08029AF8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x08029AFC);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x08029B00);
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[1] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x08029B04);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[6] +% 0x1, @truncate(rt.r[0]));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(battle.validateAndTruncatePath, 0x08029A81)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(battle.openUnitActionMenu, 0x080299B9)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080299DC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[6] +% 0x2, @truncate(rt.r[0]));
            continue :blk 10;
        },
        14 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[2]));
            rt.r[4] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(27);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.r[2] = abi.read32(0x08029AF4);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = abi.read32(0x08029AF8);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 2));
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 6);
            rt.r[3] = abi.read8(rt.r[7] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            if (!abi.call(low_peel_8.func_080367BC, 0x08029AD3)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08029AD9)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            if (!abi.call(unit.playFootUnitUnloadSfx, 0x08029ADF)) return;
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Initialize funds-delta tick proc, panning camera and computing per-frame step (`0x08029F34`).
pub fn initFundsDeltaTickProcNative(proc_ptr: u32) void {
    const tx = mem.readI16(proc_ptr +% 0x20);
    const ty = mem.readI16(proc_ptr +% 0x22);
    focusCursorAndPanCameraNative(tx, ty);

    const delta = mem.readI32(proc_ptr +% 0x24);
    const step: u32 = if (delta <= 999) blk: {
        const s: u32 = @bitCast(delta >> 4);
        break :blk if (s == 0) 1 else s;
    } else 0x32;
    mem.writeU32(proc_ptr +% 0x2C, step);

    rt.r[0] = 0x6B;
    _ = callAbiPreservingLr(sound.func_0803D880, 0x08029F67);
}

/// Init funds delta tick proc (`0x08029F34`).
pub fn initFundsDeltaTickProc() callconv(.c) void {
    if (!abi.enter(0x08029F34)) return;
    if (comptime hal.config.is_native) {
        initFundsDeltaTickProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(focusCursorAndPanCamera, 0x08029F45)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.r[0] = abi.read32(0x08029F50);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 4));
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x32);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6B, 0x08029F67)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            continue :blk 5;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step per-frame army funds decrement tick proc (`0x08029F84`).
pub fn stepFundsDeltaTickProcNative(proc_ptr: u32) void {
    const step = mem.readU32(proc_ptr +% 0x2C);
    const rem = mem.readI32(proc_ptr +% 0x24) -% @as(i32, @bitCast(step));
    mem.writeU32(proc_ptr +% 0x24, @bitCast(rem));

    const apply_to_army = mem.readU8(proc_ptr +% 0x30);
    if (rem <= 0) {
        if (apply_to_army == 1) {
            const army_slot = mem.readU16(types.addr.active_cursor_state);
            const rec_base = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, army_slot) *% 0x68);
            mem.writeU32(rec_base, mem.readU32(proc_ptr +% 0x28));
        }
        _ = callAbiPreservingLr(unit.func_08026814, 0x08029FDD);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x08029FE7);
        rt.r[0] = 0x6C;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08029FED);
    } else if (apply_to_army == 1) {
        const army_slot = mem.readU16(types.addr.active_cursor_state);
        const rec_base = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, army_slot) *% 0x68);
        mem.writeU32(rec_base, mem.readU32(rec_base) -% step);
    }
}

/// Step funds delta tick proc (`0x08029F84`).
pub fn stepFundsDeltaTickProc() callconv(.c) void {
    if (!abi.enter(0x08029F84)) return;
    if (comptime hal.config.is_native) {
        stepFundsDeltaTickProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x24);
            rt.r[4] = abi.read32(rt.r[3] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08029FF4);
            rt.r[0] = abi.read32(0x08029FF8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.func_08026814, 0x08029FDD)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08029FB4);
            rt.r[0] = abi.read32(0x08029FB8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08029FFC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(low_peel_6.func_08013248, 0x08029FE7)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6C, 0x08029FED)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Spawn a funds-delta tick proc targeting tile `(tx, ty)` (`0x0802A000`).
pub fn spawnFundsDeltaTickProcNative(tx: u16, ty: u16, delta: u32, apply_to_army: u8) void {
    rt.r[0] = types.addr.funds_delta_tick_proc_def;
    rt.r[1] = 0;
    _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x0802A013);
    const proc_ptr = rt.r[0];

    mem.writeU32(proc_ptr +% 0x24, delta);
    const army_slot = mem.readU16(types.addr.active_cursor_state);
    const rec_base = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, army_slot) *% 0x68);
    mem.writeU32(proc_ptr +% 0x28, mem.readU32(rec_base) -% delta);
    mem.writeU16(proc_ptr +% 0x20, tx);
    mem.writeU16(proc_ptr +% 0x22, ty);

    const ui_flag = mem.readU8(types.addr.battle_ui_state +% 0x47);
    mem.writeU8(proc_ptr +% 0x30, if (ui_flag == 0) apply_to_army else 0);
}

/// Spawn funds delta tick proc (`0x0802A000`).
pub fn spawnFundsDeltaTickProc() callconv(.c) void {
    if (!abi.enter(0x0802A000)) return;
    if (comptime hal.config.is_native) {
        spawnFundsDeltaTickProcNative(
            mem.readU16(rt.r[0]),
            mem.readU16(rt.r[0] +% 2),
            rt.r[2],
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 24);
            rt.r[0] = abi.read32(0x0802A048);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc_mod.spawnProcCall(0x0802A013)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.write32(rt.r[3] +% 0x24, rt.r[4]);
            rt.r[2] = abi.read32(0x0802A04C);
            rt.r[0] = abi.read32(0x0802A050);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[3] +% 0x28, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.write16(rt.r[3] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            abi.write16(rt.r[3] +% 0x22, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802A054);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Return HUD panel width mode at tile `(x, y)`: `0` (empty), `1` (unit), `2` (transport/cargo) (`0x0802BAA4`).
pub fn getHudUnitPanelModeAtTileNative(x: u8, y: u8) u8 {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const row_off = mem.readU16(cam +% 0x4682 +% (@as(u32, y) << 1));
    const unit_idx = mem.readU8(cam +% 0x12 +% row_off +% x);
    if (unit_idx == 0) return 0;

    const unit_list_base = mem.unitListBase();
    const urec = mem.unitRecordAddr(unit_list_base, unit_idx);
    const diff: i32 = @bitCast(urec -% unit_list_base);
    const div12_hi: i32 = -%(diff *% @as(i32, 0x5555_5555));
    const unit_army_1based: u8 = @truncate(@as(u32, @bitCast((div12_hi >> 8) +% 1)));
    if (unit.canArmyTransportUnitNative(mem.readU8(urec), unit_army_1based)) {
        return 2;
    }
    if ((mem.readU8(urec +% 8) | mem.readU8(urec +% 7)) != 0) {
        return 2;
    }
    return 1;
}

/// Get HUD unit panel mode at tile (`0x0802BAA4`).
pub fn getHudUnitPanelModeAtTile() callconv(.c) void {
    if (!abi.enter(0x0802BAA4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getHudUnitPanelModeAtTileNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.r[2] = abi.read32(0x0802BACC);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 23);
            rt.r[4] = abi.read32(0x0802BAD0);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x12, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(28);
            rt.r[1] = abi.read32(0x0802BB1C);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0802BB20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            if (!abi.call(unit.canArmyTransportUnit, 0x0802BB09)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.r[1] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 4;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Copy current cursor tile coordinates into HUD panel cached tile (`0x0802BB2C`).
pub fn syncHudCursorTileNative() void {
    mem.writeU8(types.addr.hud_panel_state +% 0x10, @truncate(mem.readU16(types.addr.cursor_tile_x)));
    mem.writeU8(types.addr.hud_panel_state +% 0x11, @truncate(mem.readU16(types.addr.cursor_tile_y)));
}

/// Sync HUD cursor tile (`0x0802BB2C`).
pub fn syncHudCursorTile() callconv(.c) void {
    if (!abi.enter(0x0802BB2C)) return;
    if (comptime hal.config.is_native) {
        syncHudCursorTileNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[2] = abi.read32(0x0802BB3C);
    rt.r[1] = abi.read32(0x0802BB40);
    rt.r[0] = abi.read16(rt.r[1] +% 0x0);
    abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
    rt.r[0] = abi.read16(rt.r[1] +% 0x2);
    abi.write8(rt.r[2] +% 0x11, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
    return;
}

/// Slide battle-info HUD panel toward the right side (`x = 0x94`) (`0x0802BB44`).
pub fn slideHudPanelLeftNative() void {
    const mode = getHudUnitPanelModeAtTileNative(
        mem.readU8(types.addr.hud_panel_state +% 0x10),
        mem.readU8(types.addr.hud_panel_state +% 0x11),
    );
    const width: i32 = mem.readI16(types.addr.hud_panel_widths_table +% (@as(u32, mode) << 1));
    const neg_w: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(-%width))))));

    const cur_x = mem.readI32(types.addr.hud_panel_state +% 0xC);
    if (cur_x <= 3) {
        mem.writeU8(types.addr.hud_panel_state +% 0x8, 1);
        const next_x: i32 = if (cur_x > neg_w +% 1)
            cur_x -% @divTrunc(cur_x -% neg_w, 2)
        else
            0xF2;
        mem.writeU32(types.addr.hud_panel_state +% 0xC, @bitCast(next_x));
    }

    const x_after = mem.readI32(types.addr.hud_panel_state +% 0xC);
    if (x_after > 0x94) {
        const slide_in_x: i32 = if (x_after > 0x95)
            x_after -% @divTrunc(x_after -% 0x94, 2)
        else
            0x94;
        mem.writeU32(types.addr.hud_panel_state +% 0xC, @bitCast(slide_in_x));
        syncHudCursorTileNative();
    }

    if (mem.readI32(types.addr.hud_panel_state +% 0xC) == 0x94) {
        syncHudCursorTileNative();
    }
}

/// Slide HUD panel right (`0x0802BB44`).
pub fn slideHudPanelLeft() callconv(.c) void {
    if (!abi.enter(0x0802BB44)) return;
    if (comptime hal.config.is_native) {
        slideHudPanelLeftNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0802BB78);
            rt.r[5] = abi.read32(0x0802BB7C);
            rt.r[0] = abi.read8(rt.r[5] +% 0x10);
            rt.r[1] = abi.read8(rt.r[5] +% 0x11);
            if (!abi.call(getHudUnitPanelModeAtTile, 0x0802BB53)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[2] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0802BB9C);
            rt.r[2] = abi.read32(rt.r[3] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x94, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x95, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802BBC4);
            rt.r[0] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x94, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xF2);
            continue :blk 12;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x94);
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x94, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(syncHudCursorTile, 0x0802BBBF)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        12 => {
            abi.fetches(3);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            continue :blk 2;
        },
        13 => {
            abi.fetches(5);
            abi.write32(rt.r[3] +% 0xC, rt.r[0]);
            if (!abi.call(syncHudCursorTile, 0x0802BBB3)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Slide battle-info HUD panel toward the left side (`x = 3`) (`0x0802BBC8`).
pub fn slideHudPanelRightNative() void {
    const mode = getHudUnitPanelModeAtTileNative(
        mem.readU8(types.addr.hud_panel_state +% 0x10),
        mem.readU8(types.addr.hud_panel_state +% 0x11),
    );
    const width_sum: i32 = @as(i16, @bitCast(@as(u16, mem.readU16(types.addr.hud_panel_widths_table +% (@as(u32, mode) << 1)) +% 0x98)));

    const cur_x = mem.readI32(types.addr.hud_panel_state +% 0xC);
    if (cur_x > 0x93) {
        mem.writeU8(types.addr.hud_panel_state +% 0x8, 0);
        const next_x: i32 = if (cur_x < width_sum -% 1)
            cur_x -% @divTrunc(cur_x -% width_sum, 2)
        else
            -@as(i32, 0x5A);
        mem.writeU32(types.addr.hud_panel_state +% 0xC, @bitCast(next_x));
    }

    const x_after = mem.readI32(types.addr.hud_panel_state +% 0xC);
    if (x_after < 3) {
        const slide_in_x: i32 = if (x_after <= 1)
            x_after -% @divTrunc(x_after -% 3, 2)
        else
            3;
        mem.writeU32(types.addr.hud_panel_state +% 0xC, @bitCast(slide_in_x));
        syncHudCursorTileNative();
    }

    if (mem.readI32(types.addr.hud_panel_state +% 0xC) == 3) {
        syncHudCursorTileNative();
    }
}

/// Slide HUD panel left (`0x0802BBC8`).
pub fn slideHudPanelRight() callconv(.c) void {
    if (!abi.enter(0x0802BBC8)) return;
    if (comptime hal.config.is_native) {
        slideHudPanelRightNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0802BC00);
            rt.r[0] = abi.read8(rt.r[4] +% 0x10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x11);
            if (!abi.call(getHudUnitPanelModeAtTile, 0x0802BBD5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0802BC04);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x98, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[2] = abi.read32(rt.r[4] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x93, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0802BC24);
            rt.r[2] = abi.read32(rt.r[3] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802BC4C);
            rt.r[0] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5A);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 12;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 13;
        },
        9 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x3, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(syncHudCursorTile, 0x0802BC45)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        12 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            continue :blk 2;
        },
        13 => {
            abi.fetches(5);
            abi.write32(rt.r[3] +% 0xC, rt.r[0]);
            if (!abi.call(syncHudCursorTile, 0x0802BC39)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Update which screen side the battle-info HUD panel slides toward based on cursor position (`0x0802BC50`).
pub fn updateHudPanelSideNative() void {
    const cx = mem.readU16(types.addr.cursor_tile_x);
    const cy = mem.readU16(types.addr.cursor_tile_y);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const rel_x: i16 = @bitCast(@as(u16, @truncate((cx << 4) -% mem.readU16(cam +% 4))));
    const rel_y: i16 = @bitCast(@as(u16, @truncate((cy << 4) -% mem.readU16(cam +% 6))));

    if (rel_y <= 0x30) {
        if (mem.readU8(types.addr.hud_panel_state +% 8) == 1) {
            slideHudPanelLeftNative();
        } else {
            slideHudPanelRightNative();
        }
    } else if (rel_x <= 0x7F) {
        slideHudPanelLeftNative();
    } else {
        slideHudPanelRightNative();
    }
}

/// Update HUD panel screen side (`0x0802BC50`).
pub fn updateHudPanelSide() callconv(.c) void {
    if (!abi.enter(0x0802BC50)) return;
    if (comptime hal.config.is_native) {
        updateHudPanelSideNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            abi.pushLr();
            rt.r[2] = abi.read32(0x0802BC84);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.r[1] = abi.read32(0x0802BC88);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802BC9C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(slideHudPanelLeft, 0x0802BC99)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(slideHudPanelRight, 0x0802BCA5)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(slideHudPanelRight, 0x0802BC81)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}

/// Draw a 1- or 2-digit number onto the HUD at `(x, y)` (`0x0802BEC8`).
pub fn drawHudTwoDigitNumberNative(x: u16, y: u16, val: i16) void {
    const oam_x: u32 = @as(u32, x) & 0x1FF;
    const oam_y: u32 = @bitCast(@as(i32, @as(i16, @bitCast(y | 0x400))));

    const ones = math.modSigned32(@as(i32, val), 10);
    const tile_ones: u16 = @truncate(@as(u32, @bitCast(ones +% 0x10)));
    rt.r[0] = oam_x;
    rt.r[1] = oam_y;
    rt.r[2] = types.addr.hud_digit_oam_table;
    rt.r[3] = tile_ones;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x0802BF11);

    const tens: i16 = @truncate(math.divSigned32(@as(i32, val), 10));
    if (tens != 0) {
        const tens_x: u32 = @as(u32, @bitCast(@as(i32, x) -% 7)) & 0x1FF;
        const tile_tens: u16 = @truncate(@as(u32, @bitCast(@as(i32, tens) +% 0x10)));
        rt.r[0] = tens_x;
        rt.r[1] = oam_y;
        rt.r[2] = types.addr.hud_digit_oam_table;
        rt.r[3] = tile_tens;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x0802BF35);
    }
}

/// Draw HUD two-digit number (`0x0802BEC8`).
pub fn drawHudTwoDigitNumber() callconv(.c) void {
    if (!abi.enter(0x0802BEC8)) return;
    if (comptime hal.config.is_native) {
        drawHudTwoDigitNumberNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0802BF40);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(0x0802BF44);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x0802BEFF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!hw.drawDispatchCall(0x0802BF11)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x0802BF19)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x7, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!hw.drawDispatchCall(0x0802BF35)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Draw a unit mini-card badge + sprite at HUD card slot `card_slot` (`0x0802BCFC`).
pub fn drawHudUnitMiniCardNative(
    x: u16,
    y: u16,
    unit_type: u16,
    army_slot: u16,
    has_cargo: u8,
    hp_val: u8,
    status_flags: u8,
    card_slot: u16,
) void {
    const slot_i32: i32 = @as(i16, @bitCast(card_slot));
    const army_i32: i32 = @as(i16, @bitCast(army_slot));
    const badge_vram_dst = types.addr.vram_obj_base +% (@as(u32, @bitCast((slot_i32 << 2) +% (army_i32 & 1) +% 0x15D)) << 5);

    var badge_count: u32 = 0;
    const can_transport = unit.canArmyTransportUnitNative(@truncate(unit_type), army_slot);
    if (can_transport) {
        rt.r[0] = types.addr.hud_badge_transport_tiles;
        rt.r[1] = badge_vram_dst;
        rt.r[2] = 0x20;
        _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BD81);
        badge_count = 1;
    } else {
        if (has_cargo != 0) {
            rt.r[0] = types.addr.hud_badge_cargo_tiles;
            rt.r[1] = badge_vram_dst;
            rt.r[2] = 0x20;
            _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BDBB);
            badge_count = 1;
        }
        if (hp_val != 0) {
            rt.r[0] = types.addr.hud_badge_hp_tiles;
            rt.r[1] = badge_vram_dst;
            rt.r[2] = 0x20;
            _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BDE1);
            badge_count +%= 1;
        }
        if ((status_flags & 0x20) != 0) {
            rt.r[0] = types.addr.hud_badge_sub_tiles;
            rt.r[1] = badge_vram_dst;
            rt.r[2] = 0x20;
            _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BE0B);
            badge_count +%= 1;
        }
    }

    const entity_base = mem.readU32(types.addr.entity_table_ptr);
    const co_id = mem.readU8(entity_base +% @as(u32, @bitCast(army_i32 *% 0x68)) +% 0x1A);
    rt.r[0] = co_id;
    _ = callAbiPreservingLr(unit.getUnitDescriptorEntry, 0x0802BE21);
    const gfx_base = rt.r[0];

    rt.r[0] = @bitCast(army_i32);
    _ = callAbiPreservingLr(low_peel_1.func_0801BD04, 0x0802BE29);
    const palette_variant: i32 = @as(u8, @truncate(rt.r[0]));

    const unit_type_i32: i32 = @as(i16, @bitCast(unit_type));
    const lut_off: u32 = @bitCast((unit_type_i32 << 1) +% ((palette_variant +% 1) *% 0x32));
    const tile_idx = mem.readU16(types.addr.unit_map_tile_base_table +% lut_off);
    const sprite_src = gfx_base +% (@as(u32, tile_idx) << 7);
    const sprite_dst = types.addr.vram_hud_minicard_dst +% @as(u32, @bitCast(slot_i32 << 7));
    rt.r[0] = sprite_src;
    rt.r[1] = sprite_dst;
    rt.r[2] = 0x80;
    _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802BE53);

    const oam_table = if (badge_count != 0) types.addr.hud_minicard_oam_badge else types.addr.hud_minicard_oam_plain;
    const oam_ptr = mem.readU32(oam_table +% @as(u32, @bitCast((army_i32 -% 1) << 2)));
    const attr_tile: u16 = @truncate(@as(u32, @bitCast(slot_i32 << 2)) | 0xFFFF_F000);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(x))));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(y))) | 0x400);
    rt.r[2] = oam_ptr;
    rt.r[3] = attr_tile;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x0802BEB1);
}

/// Draw HUD unit mini-card (`0x0802BCFC`).
pub fn drawHudUnitMiniCard() callconv(.c) void {
    if (!abi.enter(0x0802BCFC)) return;
    if (comptime hal.config.is_native) {
        drawHudUnitMiniCardNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
            @truncate(mem.readU32(rt.r[13])),
            @truncate(mem.readU32(rt.r[13] +% 4)),
            @truncate(mem.readU32(rt.r[13] +% 8)),
            @truncate(mem.readU32(rt.r[13] +% 0xC)),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(39);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.r[5] = abi.read32(rt.r[13] +% 0x30);
            rt.r[6] = abi.read32(rt.r[13] +% 0x34);
            rt.r[7] = abi.read32(rt.r[13] +% 0x38);
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[7], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[5], rt.r[5] << 24);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 24);
            rt.r[10] = rt.r[5];
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            rt.r[9] = rt.r[6];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x0802BD88);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            if (!abi.call(unit.canArmyTransportUnit, 0x0802BD5B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0802BD8C);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802BD90);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0802BD94);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x0802BD81)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802BE5C);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 14));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802BE60);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0802BE64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x0802BDBB)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[0] = abi.read32(0x0802BE70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            if (!abi.call(unit.getUnitDescriptorEntry, 0x0802BE21)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] = rt.r[0];
            continue :blk 8;
        },
        11 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802BE68);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 14));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802BE60);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0802BE64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x0802BDE1)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_1.func_0801BD04, 0x0802BE29)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] +%= rt.r[0];
            continue :blk 12;
        },
        15 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802BE6C);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 14));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802BE60);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0802BE64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x0802BE0B)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(23);
            rt.r[3] = abi.read32(0x0802BE74);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x32);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 9));
            rt.r[3] = abi.read32(0x0802BE78);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x0802BE53)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] +%= rt.r[0];
            continue :blk 9;
        },
        18 => {
            abi.fetches(5);
            rt.r[7] = rt.r[8];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0802BE7C);
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x0802BEC0);
            continue :blk 21;
        },
        21 => {
            abi.fetches(25);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[6], 14));
            rt.r[7] = abi.read32(0x0802BEC4);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0802BEB1)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Initialize HUD panel slide state and cursor tile side (`0x0802BF70`).
pub fn initHudPanelStateNative() void {
    const cx = mem.readU16(types.addr.cursor_tile_x);
    const cy = mem.readU16(types.addr.cursor_tile_y);
    if (cx > 7) {
        mem.writeU8(types.addr.hud_panel_state +% 8, 0);
        mem.writeU32(types.addr.hud_panel_state +% 4, 3);
        mem.writeU32(types.addr.hud_panel_state +% 0xC, 3);
    } else {
        mem.writeU8(types.addr.hud_panel_state +% 0, 1);
        mem.writeU32(types.addr.hud_panel_state +% 4, 0xA0);
        mem.writeU32(types.addr.hud_panel_state +% 0xC, 0x94);
    }
    mem.writeU8(types.addr.hud_panel_state +% 0x10, @truncate(cx));
    mem.writeU8(types.addr.hud_panel_state +% 0x11, @truncate(cy));
}

/// Init HUD panel state (`0x0802BF70`).
pub fn initHudPanelState() callconv(.c) void {
    if (!abi.enter(0x0802BF70)) return;
    if (comptime hal.config.is_native) {
        initHudPanelStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802BF8C);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802BFAC);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write32(rt.r[0] +% 0x4, rt.r[1]);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0802BF90);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x94);
            abi.write32(rt.r[1] +% 0xC, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write8(rt.r[1] +% 0x11, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

/// Draw battle preview damage percentage text on HUD when attack-target cursor is active (`0x0802B7D4`).
pub fn drawHudUnitPreviewTextNative(x: i16, y: i16, side: i16) void {
    _ = callAbiPreservingLr(low_peel_3.func_08010EDC, 0x0802B7EF);
    const rank_off: i8 = @bitCast(@as(u8, @truncate(rt.r[0])));

    rt.r[0] = types.addr.attack_target_cursor_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x0802B7FB);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) == -1) return;

    const selected_idx = mem.readU8(types.addr.selected_unit_idx);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const cx = mem.readU16(types.addr.cursor_tile_x);
    const cy = mem.readU16(types.addr.cursor_tile_y);
    const row_off = mem.readU16(cam +% 0x4682 +% (@as(u32, cy) << 1));
    const target_idx = mem.readU8(cam +% 0x12 +% row_off +% cx);

    rt.r[0] = selected_idx;
    rt.r[1] = target_idx;
    rt.r[2] = types.addr.unit_move_target;
    _ = callAbiPreservingLr(battle.func_08023888, 0x0802B82D);

    const card_off = mem.readI16(types.addr.hud_card_x_offsets_table +% 2 +% @as(u32, @bitCast(@as(i32, side) *% 6)));
    const text_x: i32 = @as(i32, x) +% @as(i32, card_off) +% 0x1B;
    const text_y: i32 = @as(i32, y) -% (@as(i32, rank_off) +% 0x14);
    const dmg_pct = mem.readI16(types.addr.battle_ctx_attacker +% 0x14);

    rt.r[0] = @bitCast(text_x);
    rt.r[1] = @bitCast(text_y);
    rt.r[2] = @bitCast(@as(i32, dmg_pct));
    rt.r[3] = 0x127;
    _ = callAbiPreservingLr(campaign.func_08038D60, 0x0802B865);
}

/// Draw HUD unit preview text (`0x0802B7D4`).
pub fn drawHudUnitPreviewText() callconv(.c) void {
    if (!abi.enter(0x0802B7D4)) return;
    if (comptime hal.config.is_native) {
        drawHudUnitPreviewTextNative(
            @truncate(@as(i32, @bitCast(rt.r[0]))),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            if (!abi.call(low_peel_3.func_08010EDC, 0x0802B7EF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0802B870);
            if (!proc_mod.allocProcSlotCall(0x0802B7FB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x0802B874);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0802B878);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read32(0x0802B87C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.r[7] = abi.read32(0x0802B880);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = abi.read32(0x0802B884);
            if (!abi.call(battle.func_08023888, 0x0802B82D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(30);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0802B888);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1B, true);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[7] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(0x0802B88C);
            abi.setRegNz(&rt.r[3], 0x14);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[3] = abi.read32(0x0802B890);
            if (!abi.call(campaign.func_08038D60, 0x0802B865)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Draw army summary icons and unit counts onto HUD overlay when attack cursor is inactive (`0x0802B894`).
pub fn drawHudArmySummaryNative(x: i16, y: i16, side: i16) void {
    rt.r[0] = types.addr.attack_target_cursor_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x0802B8B5);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    const remaining_cap = mem.readU8(types.addr.battle_ui_state +% 0x31);
    const summary_enabled = mem.readU8(types.addr.battle_ui_state +% 0x30);
    if (remaining_cap == 0 and summary_enabled == 0) return;

    var y_off: i8 = 7;
    var army_i: i8 = 4;
    const x_i32: i32 = x;
    const y_i32: i32 = y;
    const side_x_off = mem.readU16(types.addr.hud_card_x_offsets_table +% @as(u32, @bitCast(@as(i32, side) *% 6)));

    while (army_i >= 1) : (army_i -= 1) {
        if (unit.isArmyAliveNative(@bitCast(army_i)) == 0) continue;

        const icon_x: u32 = @as(u32, @bitCast(@as(i32, side_x_off) +% x_i32 +% 4)) & 0x1FF;
        const icon_y: u32 = @as(u32, @bitCast(y_i32 -% @as(i32, y_off))) & 0xFF;
        const tile: u16 = @truncate(((@as(u32, @intCast(army_i)) +% 8) << 12) | 0x302);
        rt.r[0] = icon_x;
        rt.r[1] = icon_y;
        rt.r[2] = types.addr.hud_summary_icon_oam;
        rt.r[3] = tile;
        _ = callAbiPreservingLr(hw.func_0801B888, if (remaining_cap != 0) @as(u32, 0x0802B93F) else @as(u32, 0x0802BA47));

        const num_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, side_x_off) +% x_i32 +% 0x15)));
        const entity_rec = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, @intCast(army_i)) *% 0x68);
        const raw_cnt: i32 = mem.readU8(entity_rec +% 0x10);
        const count_val: i16 = if (remaining_cap != 0)
            @truncate(@as(i32, mem.readU8(types.addr.battle_ui_state +% 0x31)) -% raw_cnt)
        else
            @truncate(raw_cnt);
        const num_y: u16 = @truncate(@as(u32, @bitCast(y_i32 -% @as(i32, y_off))));
        drawHudTwoDigitNumberNative(num_x, num_y, count_val);

        y_off +%= 7;
    }

    if (remaining_cap != 0) {
        const hdr_x: u32 = @as(u32, @bitCast(@as(i32, side_x_off) +% x_i32 +% 1)) & 0x1FF;
        const hdr_y: u32 = @as(u32, @bitCast(y_i32 -% @as(i32, y_off))) & 0xFF;
        rt.r[0] = hdr_x;
        rt.r[1] = hdr_y;
        rt.r[2] = types.addr.hud_summary_header_oam;
        rt.r[3] = 0x1304;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x0802B9B3);
    }
}

/// Draw HUD army summary (`0x0802B894`).
pub fn drawHudArmySummary() callconv(.c) void {
    if (!abi.enter(0x0802B894)) return;
    if (comptime hal.config.is_native) {
        drawHudArmySummaryNative(
            @truncate(@as(i32, @bitCast(rt.r[0]))),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x0802B9B4);
            if (!proc_mod.allocProcSlotCall(0x0802B8B5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802B9B8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[10] = rt.r[5];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[9] = rt.r[4];
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 24);
            if (!abi.call(unit.isArmyAlive, 0x0802B8F3)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 24);
            if (!abi.call(unit.isArmyAlive, 0x0802B9FB)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(37);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[1] << 1);
            rt.r[4] +%= rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.r[2] = abi.read32(0x0802B9BC);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[3] = abi.read32(0x0802B9C0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 24));
            abi.write32(rt.r[13] +% 0x10, rt.r[6]);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[6], 16));
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[7], 24));
            rt.r[8] = rt.r[2];
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x8, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.r[6] = abi.read32(0x0802B9C4);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0802B9C8);
            if (!hw.drawDispatchCall(0x0802B93F)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(24);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x15, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.r[2] = abi.read32(0x0802B9B8);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            rt.r[1] = abi.read32(0x0802B9CC);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x10);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802B96B)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(28);
            rt.r[2] = abi.read32(0x0802B9BC);
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = abi.read32(0x0802B9C0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[6] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 16));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0802B9D0);
            rt.r[3] = abi.read32(0x0802B9D4);
            if (!hw.drawDispatchCall(0x0802B9B3)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(37);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[5], rt.r[4] << 1);
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.r[0] = abi.read32(0x0802BA90);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[2] = abi.read32(0x0802BA94);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 24));
            abi.write32(rt.r[13] +% 0x10, rt.r[6]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[7], 24));
            rt.r[8] = rt.r[6];
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x8, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.r[6] = abi.read32(0x0802BA98);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0802BA9C);
            if (!hw.drawDispatchCall(0x0802BA47)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 6;
        },
        19 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x7, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            continue :blk 13;
        },
        20 => {
            abi.fetches(3);
            continue :blk 6;
        },
        21 => {
            abi.fetches(20);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x15, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[1] = abi.read32(0x0802BAA0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802BA6B)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x7, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            continue :blk 18;
        },
        else => unreachable,
    }
}

/// Update and render the terrain/unit battle-info HUD panel overlay (`0x0802AD80`).
pub fn renderBattleInfoHudNative() void {
    updateHudPanelSideNative();

    const hud_tx = mem.readU8(types.addr.hud_panel_state +% 0x10);
    const hud_ty = mem.readU8(types.addr.hud_panel_state +% 0x11);
    const mode = getHudUnitPanelModeAtTileNative(hud_tx, hud_ty);

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const row_off = mem.readU16(cam +% 0x4682 +% (@as(u32, hud_ty) << 1));
    const unit_idx = mem.readU8(cam +% 0x12 +% row_off +% hud_tx);
    const unit_list_base = mem.unitListBase();
    const urec = mem.unitRecordAddr(unit_list_base, unit_idx);
    const diff: i32 = @bitCast(urec -% unit_list_base);
    const div12_hi: i32 = -%(diff *% @as(i32, 0x5555_5555));
    const unit_army_1based: u8 = @truncate(@as(u32, @bitCast((div12_hi >> 8) +% 1)));

    const hud_px_x = mem.readI16(types.addr.hud_panel_state +% 0xC);
    const y_bounds = types.addr.hud_panel_y_bounds_table;
    const is_top = hud_px_x > mem.readI16(y_bounds);
    const side: i16 = @intFromBool(is_top);
    var panel_y: u16 = if (is_top) mem.readU16(y_bounds +% 6) else mem.readU16(y_bounds +% 2);
    if (mem.readU16(types.addr.battle_split_mode_3280) == 1) {
        panel_y = panel_y -% (mem.readU16(types.addr.hud_split_y_off_334c) +% 0xA0);
    }

    const tile_off: u32 = @as(u32, row_off) +% hud_tx;
    const raw_terrain = mem.readU8(cam +% 0x1432 +% tile_off);
    const terrain_id: u8 = raw_terrain & 0x1F;
    const terrain_gfx_idx = mem.readU16(types.addr.hud_terrain_gfx_index_table +% (@as(u32, terrain_id) << 2));
    rt.r[0] = types.addr.hud_terrain_tiles_rom +% (@as(u32, terrain_gfx_idx) << 5);
    rt.r[1] = types.addr.vram_hud_terrain_dst;
    rt.r[2] = 0xC0;
    _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802AE7D);

    const layout = types.addr.hud_layout_offsets_table;
    const card_x_tbl = types.addr.hud_card_x_offsets_table;
    const side_x_off_main = mem.readU16(card_x_tbl +% @as(u32, @bitCast(@as(i32, side) *% 6)));
    const side_x_off_unit = mem.readU16(card_x_tbl +% 2 +% @as(u32, @bitCast(@as(i32, side) *% 6)));
    const side_x_off_cargo = mem.readU16(card_x_tbl +% 4 +% @as(u32, @bitCast(@as(i32, side) *% 6)));

    rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x14)) +% @as(i32, side_x_off_main) +% @as(i32, hud_px_x))) & 0x1FF;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast((mem.readU8(layout +% 0x15) +% panel_y) | 0x400))));
    rt.r[2] = types.addr.hud_terrain_card_oam;
    rt.r[3] = 0x1000;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x0802AEBF);

    const owner_raw: u8 = (raw_terrain & 0xE0) >> 5;
    var owner_co_id: u16 = if (owner_raw != 0)
        mem.readU8(mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, owner_raw) *% 0x68) +% 0x1A)
    else
        0;
    if (mem.readU8(cam +% 0x234A +% tile_off) == 0 and terrain_id != 8) {
        owner_co_id = 0;
    }

    const pal_src = if (owner_co_id != 0)
        types.addr.hud_terrain_pal_rom +% (@as(u32, @bitCast(@as(i32, @as(i16, @bitCast(owner_co_id))) +% 4)) << 5)
    else
        types.addr.hud_terrain_pal_rom +% mem.readU16(types.addr.hud_terrain_gfx_index_table +% (@as(u32, terrain_id) << 2) +% 2);
    rt.r[0] = pal_src;
    rt.r[1] = 0xB0 << 2;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0802AFBB);

    rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x12)) +% @as(i32, side_x_off_main) +% @as(i32, hud_px_x))) & 0x1FF;
    rt.r[1] = ((@as(u32, mem.readU8(layout +% 0x13)) +% panel_y) & 0xFF) | 0x400;
    rt.r[2] = types.addr.hud_terrain_box_oam;
    rt.r[3] = 0x6000;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x0802AFF9);

    const def_src = if (terrain_id == 8)
        types.addr.hud_defense_tiles_rom +% @as(u32, @bitCast((@as(i32, @as(i16, @bitCast(owner_co_id))) << 8) +% 0x1200))
    else
        types.addr.hud_defense_tiles_rom +% ((@as(u32, terrain_id) -% 1) << 8);
    rt.r[0] = def_src;
    rt.r[1] = types.addr.vram_hud_defense_dst;
    rt.r[2] = 0x100;
    _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, if (terrain_id == 8) @as(u32, 0x0802B019) else @as(u32, 0x0802B04F));

    const def_stars: i16 = @truncate(math.divSigned32(@as(i8, @bitCast(mem.readU8(types.addr.ai_terrain_defense_bonus_table +% terrain_id))), 10));
    const def_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x18)) +% @as(i32, side_x_off_main) +% @as(i32, hud_px_x))));
    const def_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0x19)) +% panel_y);
    drawHudTwoDigitNumberNative(def_x, def_y, def_stars);

    var cap_pts: i16 = switch (terrain_id) {
        6, 8, 10, 11, 14, 17, 18 => 0x14,
        else => 0,
    };

    if (mode != 0) {
        const unit_gfx_idx = mem.readU16(types.addr.hud_unit_gfx_index_table +% (@as(u32, mem.readU8(urec)) << 2));
        rt.r[0] = types.addr.hud_terrain_tiles_rom +% (@as(u32, unit_gfx_idx) << 5);
        rt.r[1] = types.addr.vram_hud_unit_dst;
        rt.r[2] = 0x100;
        _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802B16D);

        rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 2)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))) & 0x1FF;
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast((mem.readU8(layout +% 3) +% panel_y) | 0x400))));
        rt.r[2] = types.addr.hud_unit_card_oam;
        rt.r[3] = 0x1000;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x0802B1B1);

        const entity_base = mem.readU32(types.addr.entity_table_ptr);
        const unit_co_id = mem.readU8(entity_base +% (@as(u32, unit_army_1based) *% 0x68) +% 0x1A);
        rt.r[0] = types.addr.blink_pal_slot14_a +% ((@as(u32, unit_co_id) -% 1) << 5);
        rt.r[1] = 0xF8 << 2;
        rt.r[2] = 0x20;
        _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0802B1D7);

        const mini0_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))) & 0x1FF);
        const mini0_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 1)) +% panel_y);
        const has_cargo = mem.readU8(urec +% 8) | mem.readU8(urec +% 7);
        const hp_raw = mem.readU8(urec +% 5) >> 3;
        drawHudUnitMiniCardNative(mini0_x, mini0_y, mem.readU8(urec), unit_army_1based, has_cargo, hp_raw, mem.readU8(urec +% 1), 0);

        rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 4)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))) & 0x1FF;
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast((mem.readU8(layout +% 5) +% panel_y) | 0x400))));
        rt.r[2] = types.addr.hud_cap_slash_oam;
        rt.r[3] = 0x2000;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x0802B23B);

        const show_unit_stats: bool = if (!unit.areArmiesHostileNative(mem.readU16(types.addr.active_cursor_state), unit_army_1based)) blk: {
            const army_next_ptr = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, unit_army_1based) *% 0x68);
            const fog_bit = mem.readU8(army_next_ptr +% 0x1E);
            const co_off: u32 = (@as(u32, fog_bit) << 7) +% if (mem.readU8(types.addr.battle_ui_state +% 8) != 0)
                @as(u32, mem.readU8(army_next_ptr +% 0x1D)) *% types.co_data_stride
            else
                types.co_data_stride;
            if (mem.readU8(types.addr.co_data_table +% co_off +% 0x24) == 0) {
                rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 6)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))) & 0xFFFF;
                rt.r[1] = (@as(u32, mem.readU8(layout +% 7)) +% panel_y) & 0xFFFF;
                _ = callAbiPreservingLr(battle.func_0802BF48, 0x0802B329);
                break :blk false;
            }
            break :blk true;
        } else true;

        if (show_unit_stats) {
            const hp_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 6)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))));
            const hp_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 7)) +% panel_y);
            const raw_hp7 = mem.readU8(urec +% 4) & 0x7F;
            const disp_hp: i16 = if (raw_hp7 != 0)
                @truncate(bios.div(@as(i32, raw_hp7) -% 1, 10) +% 1)
            else
                0;
            drawHudTwoDigitNumberNative(hp_x, hp_y, disp_hp);
        }

        const ammo_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 8)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))));
        const ammo_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 9)) +% panel_y);
        const ammo_val: i16 = @intCast((mem.readU16(urec +% 4) & 0x0780) >> 7);
        drawHudTwoDigitNumberNative(ammo_x, ammo_y, ammo_val);

        const fuel_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xA)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))));
        const fuel_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0xB)) +% panel_y);
        const fuel_val: i16 = @intCast(mem.readU8(urec +% 6) & 0x7F);
        drawHudTwoDigitNumberNative(fuel_x, fuel_y, fuel_val);

        const utype = mem.readU8(urec);
        if (unit.canArmyTransportUnitNative(utype, unit_army_1based)) {
            const icon_ptr = mem.readU32(types.addr.unit_stats_table +% (@as(u32, utype) *% types.unit_stats_stride) +% 0x20);
            if (mem.readU8(icon_ptr) == 1) {
                rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xC)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF;
                rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, mem.readU8(layout +% 0xD)) +% panel_y))))));
                rt.r[2] = 1;
                _ = callAbiPreservingLr(func_0802BCA8, 0x0802B4B7);
            } else {
                rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xE)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF;
                rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, mem.readU8(layout +% 0xF)) +% panel_y))))));
                rt.r[2] = 2;
                _ = callAbiPreservingLr(func_0802BCA8, 0x0802B49D);

                rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x10)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF;
                rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, mem.readU8(layout +% 0x11)) +% panel_y))))));
                rt.r[2] = 1;
                _ = callAbiPreservingLr(func_0802BCA8, 0x0802B4B7);
            }
        } else {
            const cargo0_idx = mem.readU8(urec +% 7);
            const cargo1_idx = mem.readU8(urec +% 8);
            if (cargo1_idx != 0) {
                const c0 = mem.unitRecordAddr(unit_list_base, cargo0_idx);
                const c0_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xE)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF);
                const c0_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0xF)) +% panel_y);
                drawHudUnitMiniCardNative(c0_x, c0_y, mem.readU8(c0), unit_army_1based, mem.readU8(c0 +% 8) | mem.readU8(c0 +% 7), 0, 0, 1);

                const c1 = mem.unitRecordAddr(unit_list_base, cargo1_idx);
                const c1_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x10)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF);
                const c1_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0x11)) +% panel_y);
                drawHudUnitMiniCardNative(c1_x, c1_y, mem.readU8(c1), unit_army_1based, mem.readU8(c1 +% 8) | mem.readU8(c1 +% 7), 0, 0, 2);
            } else if (cargo0_idx != 0) {
                const c0 = mem.unitRecordAddr(unit_list_base, cargo0_idx);
                const c0_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xC)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF);
                const c0_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0xD)) +% panel_y);
                drawHudUnitMiniCardNative(c0_x, c0_y, mem.readU8(c0), unit_army_1based, mem.readU8(c0 +% 8) | mem.readU8(c0 +% 7), 0, 0, 1);
            }
        }

        cap_pts = @bitCast(@as(u16, @bitCast(cap_pts)) -% @as(u16, hp_raw));
    }

    drawHudArmySummaryNative(hud_px_x, @bitCast(panel_y), side);
    drawHudUnitPreviewTextNative(hud_px_x, @bitCast(panel_y), side);

    mem.writeU8(types.addr.dispcnt_shadow +% 1, mem.readU8(types.addr.dispcnt_shadow +% 1) | 0x20);
    mem.writeU8(types.addr.hud_win_x_lo, 0);
    mem.writeU8(types.addr.hud_win_x_hi, 0);

    const win_tbl = types.addr.hud_win_x_offsets_table;
    const win_off = mem.readU16(win_tbl +% (@as(u32, mode) << 1) +% @as(u32, @bitCast(@as(i32, side) *% 6)));
    const win_x: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(@as(i32, hud_px_x) +% @as(i32, win_off) +% 1))))));
    if (win_x >= 0xEF) {
        mem.writeU8(types.addr.hud_win_x_lo, 0xEF);
    } else if (win_x > 0) {
        mem.writeU8(types.addr.hud_win_x_lo, @truncate(@as(u32, @bitCast(win_x))));
    }

    const panel_w = mem.readU16(types.addr.hud_panel_widths_table +% (@as(u32, mode) << 1));
    const win_right: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(@as(i32, hud_px_x) +% @as(i32, win_off) +% @as(i32, panel_w) +% 1))))));
    if (win_right >= 0xEF) {
        mem.writeU8(types.addr.hud_win_x_hi, 0xEF);
    } else if (win_right > 0) {
        mem.writeU8(types.addr.hud_win_x_hi, @truncate(@as(u32, @bitCast(win_right))));
    }

    mem.writeU8(types.addr.hud_win_y_lo, @truncate(panel_y));
    mem.writeU8(types.addr.hud_win_y_hi, @truncate(panel_y +% 0x38));
    mem.writeU8(types.addr.bldcnt_shadow, mem.readU8(types.addr.bldcnt_shadow) | 0x3F);
    mem.writeU8(types.addr.bldalpha_shadow, (mem.readU8(types.addr.bldalpha_shadow) | 0x1F) & 0xDF);

    const cap_x_base: i32 = @as(i32, side_x_off_main) +% @as(i32, hud_px_x);
    const cap_y_raw: i32 = @as(i32, @as(i16, @bitCast(@as(u16, @truncate((@as(u32, mem.readU8(layout +% 0x17)) +% panel_y) | 0x400)))));
    if (cap_pts == 0) {
        rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x16)) +% cap_x_base)) & 0x1FF;
        rt.r[1] = @bitCast(cap_y_raw);
        rt.r[2] = types.addr.hud_def_icon_oam;
        rt.r[3] = 0x2000;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x0802B717);
    } else {
        rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x16)) +% cap_x_base)) & 0x1FF;
        rt.r[1] = @bitCast(cap_y_raw);
        rt.r[2] = types.addr.hud_cap_icon_oam;
        rt.r[3] = 0x2000;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x0802B77B);

        const cap_u16: u16 = @truncate(@as(u32, @bitCast(@as(i32, cap_pts) -% 1)));
        const blink_show = cap_u16 > 0x12 or math.modUnsigned32(mem.readU32(types.addr.frame_gate_mask), 0x1E) > 9;
        if (blink_show) {
            const num_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x1A)) +% cap_x_base)));
            const num_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0x1B)) +% panel_y);
            drawHudTwoDigitNumberNative(num_x, num_y, cap_pts);
        }
    }
}

/// Render battle info HUD (`0x0802AD80`).
pub fn renderBattleInfoHud() callconv(.c) void {
    if (!abi.enter(0x0802AD80)) return;
    if (comptime hal.config.is_native) {
        renderBattleInfoHudNative();
        abi.retLr();
        return;
    }
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x44;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            if (!abi.call(updateHudPanelSide, 0x0802AD99)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0802AE08);
            rt.r[5] = abi.read8(rt.r[4] +% 0x10);
            rt.r[7] = abi.read8(rt.r[4] +% 0x11);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(getHudUnitPanelModeAtTile, 0x0802ADA7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(45);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            rt.r[3] = abi.read32(0x0802AE0C);
            rt.r[0] = abi.read32(0x0802AE10);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[6] = abi.read32(0x0802AE14);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            rt.r[6] = abi.read16(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[3], 0xC);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.r[4] = abi.read32(0x0802AE18);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[4] = abi.read16(rt.r[4] +% 0x6);
            abi.write32(rt.r[13] +% 0x1C, rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[10] = rt.r[3];
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[4] = abi.read16(rt.r[4] +% 0x2);
            abi.write32(rt.r[13] +% 0x1C, rt.r[4]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[10] = rt.r[2];
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802AF18);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0802AF1C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA0, true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(34);
            rt.r[0] = abi.read32(0x0802AF20);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 16);
            abi.write32(rt.r[13] +% 0x2C, rt.r[2]);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 15);
            rt.r[4] = abi.read32(0x0802AF24);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.write32(rt.r[13] +% 0x30, rt.r[5]);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read32(0x0802AF28);
            rt.r[9] = rt.r[3];
            rt.r[1] +%= rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x0802AF2C);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0802AF30);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0802AF34);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x0802AE7D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(35);
            rt.r[2] = abi.read32(0x0802AF38);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x0802AF3C);
            rt.r[3] = abi.read8(rt.r[2] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read32(0x0802AF40);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read8(rt.r[2] +% 0x15);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0802AF44);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            if (!hw.drawDispatchCall(0x0802AEBF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(39);
            rt.r[0] = abi.read32(0x0802AF20);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[7], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[3] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.r[2] = rt.r[13] +% 0x10;
            rt.r[0] = abi.read32(0x0802AF48);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x5, @truncate(rt.r[0]));
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], 0xE0);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.r[2] = abi.read32(rt.r[13] +% 0x30);
            rt.r[9] = rt.r[2];
            abi.write32(rt.r[13] +% 0x34, rt.r[6]);
            rt.r[3] = rt.r[10];
            abi.write32(rt.r[13] +% 0x3C, rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 29);
            rt.r[0] = abi.read32(0x0802AF4C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 12;
        },
        12 => {
            abi.fetches(20);
            abi.write32(rt.r[13] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(0x0802AF94);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 15);
            rt.r[5] = abi.read32(0x0802AF98);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x0802AF9C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[7] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            continue :blk 14;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0802AFA0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802B01C);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802B020);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0802AFBB)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(33);
            rt.r[2] = abi.read32(0x0802B024);
            rt.r[3] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[6] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x0802B028);
            rt.r[7] = abi.read8(rt.r[2] +% 0x12);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(0x0802B02C);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read8(rt.r[2] +% 0x13);
            rt.r[6] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            rt.r[2] = abi.read32(0x0802B030);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            if (!hw.drawDispatchCall(0x0802AFF9)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(0x0802B034);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0802B038);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x0802B019)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(11);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read32(0x0802B0E8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0802B0EC);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x0802B04F)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(3);
            continue :blk 24;
        },
        24 => {
            abi.fetches(51);
            rt.r[3] = abi.read32(0x0802B0F0);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[7], rt.r[4] >> 15);
            rt.r[4] = abi.read32(0x0802B0F4);
            rt.r[8] = rt.r[4];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[9] = rt.r[5];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[9];
            rt.r[6] = abi.read32(0x0802B0F8);
            rt.r[10] = rt.r[6];
            rt.r[2] +%= rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[6], 0x1F);
            rt.r[3] = abi.read32(0x0802B0FC);
            rt.r[0] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(0x0802B100);
            rt.r[3] = abi.read8(rt.r[0] +% 0x18);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[0] = abi.read8(rt.r[0] +% 0x19);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.r[1] = abi.read32(0x0802B104);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x0802B0B1)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802B0BF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x24, rt.r[2]);
            rt.r[3] = abi.read32(0x0802B0F0);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[8] +%= rt.r[0];
            rt.r[8] +%= rt.r[7];
            rt.r[4] = rt.r[8];
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.r[9] +%= rt.r[4];
            rt.r[0] +%= rt.r[10];
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0802B108);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0802B140 => continue :blk 29,
                0x0802B144 => continue :blk 28,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        28 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(rt.r[13] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.write32(rt.r[13] +% 0x38, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x14);
            abi.write32(rt.r[13] +% 0x24, rt.r[5]);
            continue :blk 28;
        },
        30 => {
            abi.fetches(3);
            continue :blk 32;
        },
        31 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0802B2B0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x18);
            rt.r[7] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0802B2B4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0802B2B8);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x0802B16D)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[2], 16));
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[7], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(drawHudArmySummary, 0x0802B5D9)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(36);
            rt.r[1] = abi.read32(0x0802B2BC);
            rt.r[2] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[3], 16));
            rt.r[6] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.r[6] = abi.read32(0x0802B2C0);
            rt.r[7] = abi.read8(rt.r[6] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = abi.read32(0x0802B2C4);
            rt.r[8] = rt.r[1];
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[3] = abi.read8(rt.r[6] +% 0x3);
            rt.r[7] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.r[9] = rt.r[2];
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0802B2C8);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            if (!hw.drawDispatchCall(0x0802B1B1)) return;
            continue :blk 35;
        },
        34 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(drawHudUnitPreviewText, 0x0802B5E3)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(21);
            rt.r[7] = abi.read32(0x0802B2CC);
            rt.r[10] = rt.r[7];
            rt.r[0] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0802B2D0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0802B1D7)) return;
            continue :blk 37;
        },
        36 => {
            abi.fetches(28);
            rt.r[1] = abi.read32(0x0802B620);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x0802B624);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0802B628);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x0802B62C);
            rt.r[4] = abi.read32(rt.r[13] +% 0x38);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 15);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[7], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(null, rt.r[5], 0xEF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(33);
            rt.r[7] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            rt.r[7] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x18);
            rt.r[7] = abi.read8(rt.r[3] +% 0x8);
            rt.r[3] = abi.read8(rt.r[3] +% 0x7);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[3]);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[7] = abi.read32(rt.r[13] +% 0x18);
            rt.r[2] = abi.read8(rt.r[7] +% 0x5);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 3);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[3] = abi.read8(rt.r[7] +% 0x1);
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x40);
            rt.r[3] = abi.read32(rt.r[13] +% 0x28);
            if (!abi.call(drawHudUnitMiniCard, 0x0802B215)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xEF);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 41;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 41;
            }
            continue :blk 42;
        },
        40 => {
            abi.fetches(21);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[6] +% 0x4);
            rt.cpuAdd(&rt.r[5], rt.r[3], rt.r[5], true);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            rt.r[6] = abi.read8(rt.r[6] +% 0x5);
            rt.r[7] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[7], true);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0802B2D4);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0802B23B)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(26);
            rt.r[5] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[4] = abi.read32(0x0802B670);
            rt.r[6] = abi.read32(rt.r[13] +% 0x38);
            abi.setRegNz(&rt.r[3], rt.r[6] >> 15);
            rt.r[7] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[7], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x0802B674);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[0], 0xEF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        42 => {
            abi.fetches(3);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[7]));
            continue :blk 41;
        },
        43 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x0802B2D8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0802B2DC);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(unit.areArmiesHostile, 0x0802B265)) return;
            continue :blk 46;
        },
        44 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0802B678);
            abi.setRegNz(&rt.r[0], 0xEF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 47;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 47;
            }
            continue :blk 48;
        },
        46 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        47 => {
            abi.fetches(44);
            rt.r[0] = abi.read32(0x0802B71C);
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0802B720);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x0802B724);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[8] = rt.r[2];
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[5], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[2], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802B728);
            rt.r[6] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[6]);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        48 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802B718);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            continue :blk 47;
        },
        49 => {
            abi.fetches(29);
            rt.r[3] = abi.read32(0x0802B2E0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[4] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[6] << 7);
            rt.r[0] = abi.read32(0x0802B2E4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        50 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(0x0802B380);
            rt.r[5] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[6] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0802B384);
            rt.r[7] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[1] = abi.read8(rt.r[1] +% 0x7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[3] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        51 => {
            abi.fetches(33);
            rt.r[2] = abi.read32(0x0802B72C);
            rt.r[3] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x0802B730);
            rt.r[5] = abi.read8(rt.r[2] +% 0x16);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[6] = abi.read32(0x0802B734);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read8(rt.r[2] +% 0x17);
            rt.r[7] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[7], true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0802B738);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            if (!hw.drawDispatchCall(0x0802B717)) return;
            continue :blk 57;
        },
        52 => {
            abi.fetches(33);
            rt.r[2] = abi.read32(0x0802B7C0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[4] = abi.read32(0x0802B7C4);
            rt.r[2] = abi.read8(rt.r[4] +% 0x16);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[3] = abi.read32(0x0802B7C8);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x17);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0802B7CC);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            if (!hw.drawDispatchCall(0x0802B77B)) return;
            continue :blk 58;
        },
        53 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 59;
        },
        54 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x92);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            continue :blk 59;
        },
        55 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802B379)) return;
            continue :blk 60;
        },
        56 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 61;
        },
        57 => {
            abi.fetches(3);
            continue :blk 62;
        },
        58 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        59 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 65;
        },
        60 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            continue :blk 61;
        },
        61 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802B393)) return;
            continue :blk 66;
        },
        62 => {
            abi.fetches(10);
            rt.r[13] +%= 0x44;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        63 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802B7D0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1E);
            if (!math.modUnsigned32Call(0x0802B78F)) return;
            continue :blk 67;
        },
        64 => {
            abi.fetches(16);
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.r[5] = abi.read8(rt.r[4] +% 0x1A);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1B);
            rt.r[6] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802B7AF)) return;
            continue :blk 62;
        },
        65 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(0x0802B32C);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0802B330);
            rt.r[3] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[1] = abi.read8(rt.r[1] +% 0x7);
            rt.r[4] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(battle.func_0802BF48, 0x0802B329)) return;
            continue :blk 68;
        },
        66 => {
            abi.fetches(32);
            rt.r[4] = abi.read32(0x0802B460);
            rt.r[10] = rt.r[4];
            rt.r[5] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[4], true);
            rt.r[6] = abi.read32(rt.r[13] +% 0x34);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            rt.r[8] = rt.r[6];
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[6] = abi.read32(0x0802B464);
            rt.r[7] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[6] +% 0x9);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[7] = abi.read32(rt.r[13] +% 0x18);
            rt.r[7] = abi.read16(rt.r[7] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[7] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 28);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802B3CF)) return;
            continue :blk 69;
        },
        67 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 64;
        },
        68 => {
            abi.fetches(3);
            continue :blk 66;
        },
        69 => {
            abi.fetches(19);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read8(rt.r[6] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[6] +% 0xB);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.r[4] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[2], rt.r[4] << 25);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 25);
            if (!abi.call(drawHudTwoDigitNumber, 0x0802B3F1)) return;
            continue :blk 70;
        },
        70 => {
            abi.fetches(25);
            rt.r[7] = abi.read32(rt.r[13] +% 0x18);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.r[1] = abi.read32(0x0802B468);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0802B46C);
            rt.r[9] = rt.r[2];
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            if (!abi.call(unit.canArmyTransportUnit, 0x0802B41F)) return;
            continue :blk 71;
        },
        71 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        72 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802B470);
            rt.r[3] = abi.read32(rt.r[13] +% 0x18);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        73 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[4] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        74 => {
            abi.fetches(16);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[5] = abi.read8(rt.r[6] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[7] = abi.read32(0x0802B474);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[6] = abi.read8(rt.r[6] +% 0xD);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            continue :blk 78;
        },
        75 => {
            abi.fetches(20);
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[3] = abi.read8(rt.r[6] +% 0xE);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read32(0x0802B4B8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.r[2] = abi.read8(rt.r[6] +% 0xF);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(func_0802BCA8, 0x0802B49D)) return;
            continue :blk 79;
        },
        76 => {
            abi.fetches(42);
            rt.r[1] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.r[2] = abi.read8(rt.r[2] +% 0x7);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[5] = abi.read8(rt.r[6] +% 0xE);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read32(0x0802B55C);
            rt.r[10] = rt.r[1];
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[5] = abi.read8(rt.r[6] +% 0xF);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            rt.r[12] = rt.r[5];
            rt.r[2] = abi.read8(rt.r[3] +% 0x8);
            rt.r[5] = abi.read8(rt.r[3] +% 0x7);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            abi.write32(rt.r[13] +% 0x8, rt.r[7]);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.r[2] = rt.r[12];
            rt.r[3] = abi.read32(rt.r[13] +% 0x28);
            if (!abi.call(drawHudUnitMiniCard, 0x0802B515)) return;
            continue :blk 80;
        },
        77 => {
            abi.fetches(6);
            rt.r[7] = abi.read32(rt.r[13] +% 0x18);
            rt.r[0] = abi.read8(rt.r[7] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        78 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(func_0802BCA8, 0x0802B4B7)) return;
            continue :blk 83;
        },
        79 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[4] = abi.read8(rt.r[6] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.r[6] = abi.read8(rt.r[6] +% 0x11);
            rt.r[5] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[5], true);
            continue :blk 78;
        },
        80 => {
            abi.fetches(36);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[4] = abi.read8(rt.r[6] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.r[6] = abi.read8(rt.r[6] +% 0x11);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x8);
            rt.r[5] = abi.read8(rt.r[3] +% 0x7);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            abi.write32(rt.r[13] +% 0x8, rt.r[7]);
            abi.setRegNz(&rt.r[3], 0x2);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x28);
            if (!abi.call(drawHudUnitMiniCard, 0x0802B559)) return;
            continue :blk 84;
        },
        81 => {
            abi.fetches(38);
            rt.r[1] = abi.read8(rt.r[7] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[5] = abi.read8(rt.r[6] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[7] = abi.read32(0x0802B61C);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[6] = abi.read8(rt.r[6] +% 0xD);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x8);
            rt.r[6] = abi.read8(rt.r[3] +% 0x7);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[6]);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x28);
            if (!abi.call(drawHudUnitMiniCard, 0x0802B5B1)) return;
            continue :blk 82;
        },
        82 => {
            abi.fetches(10);
            rt.r[7] = abi.read32(rt.r[13] +% 0x18);
            rt.r[7] = abi.read8(rt.r[7] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 3);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x24, rt.r[0]);
            continue :blk 32;
        },
        83 => {
            abi.fetches(3);
            continue :blk 82;
        },
        84 => {
            abi.fetches(3);
            continue :blk 82;
        },
        else => unreachable,
    }
}

/// Enable battle-info HUD overlay callback and configure blend/window state (`0x0802AD0C`).
pub fn enableBattleInfoOverlayNative() void {
    if (mem.readU8(types.addr.battle_ui_state +% 5) == 0) return;

    rt.r[0] = 0x0802_AD81;
    rt.r[1] = 1;
    _ = callAbiPreservingLr(low_peel_6.func_08015824, 0x0802AD1F);
    _ = callAbiPreservingLr(hw.clearWindowShadows, 0x0802AD23);

    mem.writeU8(types.addr.ui_blend_ctrl, mem.readU8(types.addr.ui_blend_ctrl) | 0xDF);
    mem.writeU8(types.addr.ui_blend_ctrl +% 1, mem.readU8(types.addr.ui_blend_ctrl +% 1) | 0x1F);
    mem.writeU16(types.addr.ui_blend_step_1e40, 8);
    mem.writeU16(types.addr.co_fade_level_1e60, 0x10);
    mem.writeU16(types.addr.co_fade_inv_2f30, 0);
}

/// Enable battle info overlay (`0x0802AD0C`).
pub fn enableBattleInfoOverlay() callconv(.c) void {
    if (!abi.enter(0x0802AD0C)) return;
    if (comptime hal.config.is_native) {
        enableBattleInfoOverlayNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x0802AD68);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802AD6C);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(low_peel_6.func_08015824, 0x0802AD1F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x0802AD23)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(33);
            rt.r[2] = abi.read32(0x0802AD70);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[6], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.setRegNz(&rt.r[5], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[6]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0802AD74);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0802AD78);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0802AD7C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

// ---------------------------------------------------------------------------
// 9I.4 (B2) — Link Lobby & Sync Debug UI (0x08031E70..0x080329F8)
// ---------------------------------------------------------------------------

/// Draw 4 link player sync counters (`turn_mode_ptr+0x16..0x19`) and desync counter (`+0x1B`) (`0x08031E70`).
pub fn drawLinkSyncDebugCountersNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    for (0..4) |i| {
        const y: u8 = @intCast((i +% 10) << 3);
        const val = mem.readU8(tm +% 0x16 +% @as(u32, @intCast(i)));
        battle.drawHudAltDecimalDigitsNative(0xA0, y, val);
    }
    battle.drawHudAltDecimalDigitsNative(0xA0, 0x78, mem.readU8(tm +% 0x1B));
}

/// Draw link sync debug counters (`0x08031E70`).
pub fn drawLinkSyncDebugCounters() callconv(.c) void {
    if (!abi.enter(0x08031E70)) return;
    if (comptime hal.config.is_native) {
        drawLinkSyncDebugCountersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[4], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[5] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA0);
            if (!abi.call(battle.drawHudAltDecimalDigits, 0x08031E91)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x1B);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!abi.call(battle.drawHudAltDecimalDigits, 0x08031EA9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Fill 32x32 `ai_map_overlay_buf` with checkerboard tiles from `link_lobby_bg_tiles_a` offset by `tile_base` (`0x08032130`).
pub fn initLinkLobbyCheckerboardBgNative(tile_base: u16) void {
    const buf = types.addr.ai_map_overlay_buf;
    const tbl = types.addr.link_lobby_bg_tiles_a;
    var row: u32 = 0;
    while (row <= 0x1F) : (row += 2) {
        const row_off = row << 5;
        const dst0 = buf +% (row << 6);
        const dst1 = dst0 +% 0x40;
        var col: u32 = 0;
        while (col <= 0x1F) : (col += 1) {
            const idx = (col -% row) & 7;
            const t0 = mem.readU16(tbl +% (idx << 1)) +% tile_base;
            const t1 = mem.readU16(tbl +% 0x10 +% (idx << 1)) +% tile_base;
            mem.writeU16(dst0 +% (col << 1), t0);
            mem.writeU16(dst1 +% (col << 1), t1);
        }
        if ((row & 3) == 0) {
            const parity = (row >> 2) & 1;
            const x_base = mem.readU8(tbl +% 0x40 +% parity);
            for (0..8) |k| {
                const pos = x_base +% row_off +% @as(u32, @intCast(k));
                const t_top = mem.readU16(tbl +% 0x20 +% (@as(u32, @intCast(k)) << 1)) +% tile_base;
                const t_bot = mem.readU16(tbl +% 0x30 +% (@as(u32, @intCast(k)) << 1)) +% tile_base;
                mem.writeU16(buf +% (pos << 1), t_top);
                mem.writeU16(buf +% (pos << 1) +% 0x40, t_bot);
            }
        }
    }
    _ = callAbiPreservingLr(low_peel_1.func_08011834, 0x080321D9);
}

/// Initialize link lobby checkerboard BG (`0x08032130`).
pub fn initLinkLobbyCheckerboardBg() callconv(.c) void {
    if (!abi.enter(0x08032130)) return;
    if (comptime hal.config.is_native) {
        initLinkLobbyCheckerboardBgNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.r[8] = types.addr.ai_map_overlay_buf;
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 5);
            rt.r[12] = rt.r[1];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x2, true);
            rt.r[10] = rt.r[2];
            abi.setRegNz(&rt.r[1], rt.r[5] << 6);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[6], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(21);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[6] = types.addr.link_lobby_bg_tiles_a;
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = types.addr.link_lobby_bg_tiles_a +% 0x10;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x1F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 2);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[9] = types.addr.link_lobby_bg_tiles_a +% 0x30;
            rt.r[1] = types.addr.link_lobby_bg_tiles_a +% 0x40;
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[6] = types.addr.link_lobby_bg_tiles_a +% 0x20;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[5] = rt.r[10];
            rt.cpuSub(null, rt.r[5], 0x1F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(27);
            rt.r[3] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[4] << 1);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[3] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.r[3] +%= rt.r[9];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x080321D9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Initialize the full Link Lobby UI graphics, palettes, tilemaps, and overlay state (`0x080322EC`).
pub fn initLinkLobbyUiScreenNative() void {
    rt.r[0] = 0x082E_21D8;
    _ = callAbiPreservingLr(low_peel_14.func_08010D00, 0x080322FD);
    rt.r[0] = 0x70;
    _ = callAbiPreservingLr(unit.func_0801B8D4, 0x08032303);
    _ = callAbiPreservingLr(low_peel_3.func_08011910, 0x08032307);
    _ = callAbiPreservingLr(low_peel_3.func_0801193C, 0x0803230B);
    _ = callAbiPreservingLr(low_peel_3.func_08011968, 0x0803230F);
    _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x08032313);
    _ = callAbiPreservingLr(low_peel_1.func_08011814, 0x08032317);
    _ = callAbiPreservingLr(low_peel_1.func_08011824, 0x0803231B);
    _ = callAbiPreservingLr(low_peel_1.func_08011834, 0x0803231F);
    _ = callAbiPreservingLr(dma.copyBgTilemapBlockA, 0x08032323);
    _ = callAbiPreservingLr(map.func_080204B4, 0x08032327);

    rt.r[0] = 0;
    rt.r[1] = 0x21A;
    _ = callAbiPreservingLr(func_080402D4, 0x0803232F);

    rt.r[0] = 0;
    _ = callAbiPreservingLr(co.func_0801BEE4, 0x08032335);
    rt.r[1] = 0xB8 << 2;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803233F);

    rt.r[0] = 0x080E_B5F0;
    rt.r[1] = 0x0601_2BA0;
    rt.r[2] = 0xC0 << 1;
    _ = callAbiPreservingLr(dma.copyAutoAbi, 0x0803234B);

    rt.r[0] = 0x080E_B770;
    rt.r[1] = 0x0601_2D20;
    rt.r[2] = 0xE0;
    _ = callAbiPreservingLr(dma.copyAutoAbi, 0x08032355);

    rt.r[0] = 0x080E_B850;
    rt.r[1] = 0x0601_2E00;
    rt.r[2] = 0x90 << 1;
    _ = callAbiPreservingLr(dma.copyAutoAbi, 0x08032361);

    rt.r[0] = 0x0809_4E8C;
    rt.r[1] = 0xA8 << 2;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803236D);

    var tile_idx: u16 = 0x179;
    var pal_dst: u32 = 0x300;
    var vram_slot: u32 = 0x62;
    for (0..4) |slot| {
        rt.r[0] = tile_idx;
        rt.r[1] = vram_slot;
        _ = callAbiPreservingLr(battle.func_0802FC70, 0x0803238B);
        tile_idx +%= @truncate(rt.r[0]);

        const pal_idx = mem.readU8(types.addr.battle_menu_icon_gfx_table +% (0xD2 << 2) +% (@as(u32, @intCast(slot)) *% 8) +% 4);
        rt.r[0] = 0x080E_9328 +% (@as(u32, pal_idx) << 5);
        rt.r[1] = pal_dst;
        rt.r[2] = 0x20;
        _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080323A3);

        pal_dst +%= 0x20;
        vram_slot +%= 1;
    }

    rt.r[0] = types.addr.link_lobby_panel_tiles;
    rt.r[1] = 0xE8 << 2;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080323C7);

    const local_slot: i8 = @bitCast(mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
    const local_slot_arg: u32 = @as(u32, @bitCast((@as(i32, local_slot) << 16) +% (0xD2 << 15))) >> 16;
    rt.r[0] = 0x14D;
    rt.r[1] = local_slot_arg;
    _ = callAbiPreservingLr(battle.func_0802FC70, 0x080323DF);

    const local_gfx_off: u32 = @bitCast((@as(i32, local_slot) << 3) +% (0xD2 << 2));
    const local_pal_idx = mem.readU8(types.addr.battle_menu_icon_gfx_table +% local_gfx_off +% 4);
    rt.r[0] = 0x080E_9328 +% (@as(u32, local_pal_idx) << 5);
    rt.r[1] = (0xD2 << 2) -% 0x88;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080323FF);

    var banner_tile: u16 = 0x1B1;
    inline for (.{ .{ @as(u32, 0x43), @as(u32, 0x08032409) }, .{ @as(u32, 0x44), @as(u32, 0x08032417) }, .{ @as(u32, 0x45), @as(u32, 0x08032425) } }) |step| {
        rt.r[0] = banner_tile;
        rt.r[1] = step[0];
        _ = callAbiPreservingLr(battle.func_0802FC70, step[1]);
        banner_tile +%= @truncate(rt.r[0]);
    }

    const tail_pal_idx = mem.readU8(types.addr.battle_menu_icon_gfx_table +% (0xCA << 1));
    rt.r[0] = 0x080E_9328 +% (@as(u32, tail_pal_idx) << 5);
    rt.r[1] = 0xE0 << 2;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803243B);

    rt.r[0] = 0x0808_D57C;
    rt.r[1] = 0x0601_3920;
    _ = callAbiPreservingLr(low_peel_3.func_0800FE24, 0x08032443);

    rt.r[0] = types.addr.blink_pal_slot14_a;
    rt.r[1] = 0xA0 << 2;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08032451);

    rt.r[0] = 0x127;
    _ = callAbiPreservingLr(map.func_08038C70, 0x08032457);

    rt.r[0] = 0x0811_6AE8;
    rt.r[1] = 0x60;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08032461);

    rt.r[0] = types.addr.link_lobby_panel_pal_b;
    rt.r[1] = 0xE0;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803246B);

    rt.r[0] = 0;
    _ = callAbiPreservingLr(map.func_080199A0, 0x08032471);

    rt.r[0] = types.addr.blink_pal_slot14_a;
    rt.r[1] = 0xC0 << 1;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803247D);

    rt.r[0] = 0x080E_9E48;
    rt.r[1] = 0x0600_8000;
    rt.r[2] = 0x80 << 1;
    _ = callAbiPreservingLr(dma.copyAutoAbi, 0x0803248B);

    rt.r[0] = 0x080E_A148;
    rt.r[1] = types.addr.vram_obj_base;
    rt.r[2] = 0x80 << 1;
    _ = callAbiPreservingLr(dma.copyAutoAbi, 0x08032495);

    rt.r[0] = 0x0811_6BA8;
    rt.r[1] = 0x20;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803249F);

    {
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        abi.write32(rt.r[13], 0x80 << 5);
        rt.r[0] = types.addr.link_lobby_bg_overlay_buf;
        rt.r[1] = 0x0810_2E48;
        rt.r[2] = 0;
        rt.r[3] = 1;
        _ = callAbiPreservingLr(low_peel_6.func_08010C18, 0x080324B3);

        abi.write32(rt.r[13], 0x80 << 5);
        rt.r[0] = types.addr.link_lobby_bg_overlay_buf;
        rt.r[1] = 0x0812_C1F8;
        rt.r[2] = 1;
        rt.r[3] = 0x10;
        _ = callAbiPreservingLr(low_peel_6.func_08010C18, 0x080324C1);
    }

    rt.r[0] = 0x080F_0DE0;
    rt.r[1] = 0x0601_36A0;
    _ = callAbiPreservingLr(hw.func_0800FE18, 0x080324C9);

    rt.r[0] = 0x0812_82CC;
    rt.r[1] = 0x0600_8100;
    _ = callAbiPreservingLr(low_peel_3.func_0800FE24, 0x080324D1);

    rt.r[0] = 0x0812_8CA4;
    rt.r[1] = 0xE0 << 1;
    rt.r[2] = 0x20;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080324DD);

    initLinkLobbyCheckerboardBgNative(8);

    mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1E, 0x10);
    mem.writeU16(mem.readU32(types.addr.map_overlay_ptr), 0x10);
}

/// Initialize Link Lobby UI screen (`0x080322EC`).
pub fn initLinkLobbyUiScreen() callconv(.c) void {
    if (!abi.enter(0x080322EC)) return;
    if (comptime hal.config.is_native) {
        initLinkLobbyUiScreenNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[0] = 0x082E_21D8;
            if (!abi.call(low_peel_14.func_08010D00, 0x080322FD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x70);
            if (!unit.lookupUnitRecordCall(0x08032303)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011910, 0x08032307)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x0803230B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x0803230F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08032313)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08032317)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x0803231B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x0803231F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(dma.copyBgTilemapBlockA, 0x08032323)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.func_080204B4, 0x08032327)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = 0x21A;
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_080402D4, 0x0803232F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(co.func_0801BEE4, 0x08032335)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803233F)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = 0x080E_B5F0;
            rt.r[1] = 0x0601_2BA0;
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x0803234B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = 0x080E_B770;
            rt.r[1] = 0x0601_2D20;
            abi.setRegNz(&rt.r[2], 0xE0);
            if (!dma.copyAutoAbiCall(0x08032355)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            rt.r[0] = 0x080E_B850;
            rt.r[1] = 0x0601_2E00;
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x08032361)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = 0x0809_4E8C;
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803236D)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(13);
            rt.r[5] = 0x179;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[0] = types.addr.battle_menu_icon_gfx_table;
            abi.setRegNz(&rt.r[7], 0xC0);
            abi.setRegNz(&rt.r[7], rt.r[7] << 18);
            abi.setRegNz(&rt.r[1], 0xD2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0xC4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 15);
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!battle.resolveCombatStateCall(0x0803238B)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            rt.r[1] = 0x080E_9328;
            rt.r[9] = rt.r[1];
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[7] >> 16);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080323A3)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 14);
            rt.cpuAdd(&rt.r[7], rt.r[7], rt.r[2], true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x8, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[8] +%= rt.r[1];
            rt.r[2] = rt.r[8];
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = types.addr.link_lobby_panel_tiles;
            abi.setRegNz(&rt.r[1], 0xE8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080323C7)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(14);
            rt.r[0] = 0x14D;
            rt.r[6] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            abi.setRegNz(&rt.r[2], 0xD2);
            abi.setRegNz(&rt.r[2], rt.r[2] << 15);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!battle.resolveCombatStateCall(0x080323DF)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(18);
            rt.r[4] = types.addr.battle_menu_icon_gfx_table;
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 21));
            abi.setRegNz(&rt.r[1], 0xD2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[0] +%= rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[1], 0x88, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080323FF)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.r[5] = 0x1B1;
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x43);
            if (!battle.resolveCombatStateCall(0x08032409)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x44);
            if (!battle.resolveCombatStateCall(0x08032417)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x45);
            if (!battle.resolveCombatStateCall(0x08032425)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0xCA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803243B)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.r[0] = 0x0808_D57C;
            rt.r[1] = 0x0601_3920;
            if (!dma.copyVramCheckedCall(0x08032443)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(9);
            rt.r[4] = types.addr.blink_pal_slot14_a;
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08032451)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = 0x127;
            if (!abi.call(map.func_08038C70, 0x08032457)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            rt.r[0] = 0x0811_6AE8;
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08032461)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = types.addr.link_lobby_panel_pal_b;
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803246B)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.func_080199A0, 0x08032471)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803247D)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(9);
            rt.r[0] = 0x080E_9E48;
            rt.r[1] = 0x0600_8000;
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803248B)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(7);
            rt.r[0] = 0x080E_A148;
            rt.r[1] = types.addr.vram_obj_base;
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x08032495)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(7);
            rt.r[0] = 0x0811_6BA8;
            abi.setRegNz(&rt.r[1], 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803249F)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(12);
            rt.r[5] = types.addr.link_lobby_bg_overlay_buf;
            rt.r[1] = 0x0810_2E48;
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x080324B3)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(9);
            rt.r[1] = 0x0812_C1F8;
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x10);
            if (!hw.copyTileRectCall(0x080324C1)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = 0x080F_0DE0;
            rt.r[1] = 0x0601_36A0;
            if (!hw.syncDisplayRegCall(0x080324C9)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(6);
            rt.r[0] = 0x0812_82CC;
            rt.r[1] = 0x0600_8100;
            if (!dma.copyVramCheckedCall(0x080324D1)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(8);
            rt.r[0] = 0x0812_8CA4;
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080324DD)) return;
            continue :blk 44;
        },
        44 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            if (!abi.call(initLinkLobbyCheckerboardBg, 0x080324E3)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1E);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.write8(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step Link Lobby status badge animations and player status icon updates (`0x0803269C`).
pub fn stepLinkLobbyStatusUiProcNative(proc_ptr: u32) void {
    const frame: u32 = mem.readU32(types.addr.frame_gate_mask) & 0x3F;
    const cur_y: i16 = @bitCast(mem.readU16(proc_ptr +% 0x1C));
    const banner_y: i16 = @truncate(@as(i32, cur_y) +% 0x174);
    rt.r[0] = @bitCast(@as(i32, banner_y));
    rt.r[1] = 0x20;
    rt.r[2] = 0x082E_B08A;
    rt.r[3] = 0x7E1A;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x080326CD);

    const ov_ptr = mem.readU32(types.addr.map_overlay_ptr);
    const ov_mode = mem.readU16(ov_ptr +% 2);
    if (ov_mode != 3) {
        var slot: i32 = 0;
        while (slot <= 3) : (slot += 1) {
            const cur_ov_mode = mem.readU16(mem.readU32(types.addr.map_overlay_ptr) +% 2);
            if (cur_ov_mode == 1) {
                if (!state_mod.isLinkPlayerConnectedNative(@intCast(slot))) continue;
            }
            const tm = mem.readU32(types.addr.turn_mode_ptr);
            const local_slot: i8 = @bitCast(mem.readU8(tm +% 6));
            const s_u32: u32 = @intCast(slot);
            const tile_attr: u16 = @truncate((s_u32 *% 4 +% 0x179) | ((s_u32 +% 8) << 12));

            if (slot == @as(i32, local_slot)) {
                const slot_y: i16 = if (mem.readU8(tm) == 2)
                    @truncate((slot *% 16) +% 0x30)
                else blk: {
                    const dot_idx = @mod(frame, 30);
                    const dot_off = @as(i32, mem.readU8(types.addr.link_lobby_dot_anim_table +% dot_idx)) -% 8;
                    break :blk @truncate(((slot *% 16) +% 0x28) -% dot_off);
                };
                rt.r[0] = 0x54;
                rt.r[1] = @bitCast(@as(i32, slot_y));
                rt.r[2] = types.addr.link_lobby_slot_oam_table;
                rt.r[3] = tile_attr;
                _ = callAbiPreservingLr(hw.func_0801B888, if (mem.readU8(tm) == 2) @as(u32, 0x0803272F) else @as(u32, 0x08032787));

                const src = types.addr.link_lobby_dot_tiles +% (s_u32 << 5) +% ((frame >> 2) << 1);
                const dst_base: u16 = @truncate((s_u32 +% 0x18) << 5);
                rt.r[0] = src;
                rt.r[1] = dst_base +% 2;
                rt.r[2] = 2;
                _ = callAbiPreservingLr(dma.copyMaskedVramHalfwordsB, 0x08032827);
                rt.r[0] = src;
                rt.r[1] = dst_base +% 4;
                rt.r[2] = 2;
                _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08032837);
            } else {
                const slot_y: i16 = @truncate((slot *% 16) +% 0x30);
                rt.r[0] = 0x54;
                rt.r[1] = @bitCast(@as(i32, slot_y));
                rt.r[2] = types.addr.link_lobby_slot_oam_table;
                rt.r[3] = tile_attr;
                _ = callAbiPreservingLr(hw.func_0801B888, 0x080327C9);

                const status = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 0xA +% s_u32);
                const dst_base: u16 = @truncate((s_u32 +% 0x18) << 5);
                switch (status) {
                    0 => {
                        const src = types.addr.link_lobby_panel_tiles +% ((s_u32 +% 9) << 1);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 2;
                        rt.r[2] = 2;
                        _ = callAbiPreservingLr(dma.copyMaskedVramHalfwordsB, 0x08032827);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 4;
                        rt.r[2] = 2;
                        _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08032837);
                    },
                    1, 2 => {
                        const src = types.addr.link_lobby_panel_tiles +% ((s_u32 +% 5) << 1);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 2;
                        rt.r[2] = 2;
                        _ = callAbiPreservingLr(dma.copyMaskedVramHalfwordsB, 0x08032827);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 4;
                        rt.r[2] = 2;
                        _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08032837);
                    },
                    3, 5 => {
                        const src = types.addr.link_lobby_panel_tiles +% ((s_u32 +% 1) << 1);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 2;
                        rt.r[2] = 2;
                        _ = callAbiPreservingLr(dma.copyMaskedVramHalfwordsB, 0x0803285D);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 4;
                        rt.r[2] = 2;
                        _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x0803286D);
                    },
                    else => {},
                }
            }
        }
        const final_mode: i16 = @bitCast(mem.readU16(mem.readU32(types.addr.map_overlay_ptr) +% 2));
        drawLinkLobbyPlayerStatusIconsNative(final_mode);
    }

    const after_y = mem.readU16(proc_ptr +% 0x1C);
    if (after_y <= 0x7F) {
        mem.writeU16(proc_ptr +% 0x1C, after_y +% 4);
    }
}

/// Step Link Lobby status UI proc (`0x0803269C`).
pub fn stepLinkLobbyStatusUiProc() callconv(.c) void {
    if (!abi.enter(0x0803269C)) return;
    if (comptime hal.config.is_native) {
        stepLinkLobbyStatusUiProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[9] = rt.r[0];
            rt.r[0] = types.addr.frame_gate_mask;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[8] = rt.r[1];
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read16(rt.r[2] +% 0x1C);
            abi.setRegNz(&rt.r[3], 0xBA);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = 0x082E_B08A;
            rt.r[3] = 0x7E1A;
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x080326CD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[2] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state_mod.isLinkPlayerConnected, 0x080326ED)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(9);
            rt.r[4] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[1], rt.r[7] << 20);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = types.addr.link_lobby_slot_oam_table;
            abi.setRegNz(&rt.r[3], rt.r[7] << 2);
            rt.r[0] = 0x179;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x54);
            if (!hw.drawDispatchCall(0x080327C9)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(3);
            continue :blk 17;
        },
        14 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[1], rt.r[7] << 20);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = types.addr.link_lobby_slot_oam_table;
            abi.setRegNz(&rt.r[3], rt.r[7] << 2);
            rt.r[0] = 0x179;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x54);
            if (!hw.drawDispatchCall(0x0803272F)) return;
            continue :blk 18;
        },
        15 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], rt.r[7] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x28, true);
            rt.r[5] = types.addr.link_lobby_dot_anim_table;
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            if (!math.modUnsigned32Call(0x0803275B)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(3);
            continue :blk 23;
        },
        19 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[2] = types.addr.link_lobby_slot_oam_table;
            abi.setRegNz(&rt.r[3], rt.r[7] << 2);
            rt.r[1] = 0x179;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x54);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08032787)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = 0x0803_27EC;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08032804 => continue :blk 24,
                0x0803280A => continue :blk 25,
                0x08032840 => continue :blk 26,
                0x0803286C => continue :blk 17,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(drawLinkLobbyPlayerStatusIcons, 0x08032881)) return;
            continue :blk 5;
        },
        22 => {
            abi.fetches(3);
            continue :blk 4;
        },
        23 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], rt.r[7] << 5);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[2] >> 2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = types.addr.link_lobby_dot_tiles;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 27;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x9, true);
            continue :blk 28;
        },
        25 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x5, true);
            continue :blk 28;
        },
        26 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[6] << 1);
            rt.r[0] = types.addr.link_lobby_panel_tiles;
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x18, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedVramHalfwordsB, 0x0803285D)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x18, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedVramHalfwordsB, 0x08032827)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.r[0] = types.addr.link_lobby_panel_tiles;
            continue :blk 27;
        },
        29 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0803286D)) return;
            continue :blk 17;
        },
        30 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08032837)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            continue :blk 17;
        },
        else => unreachable,
    }
}

/// Draw Link Lobby player status icons and names onto `bg2_reach_tilemap_buf` (`0x080329F8`).
pub fn drawLinkLobbyPlayerStatusIconsNative(mode: i16) void {
    if (mode == 2) return;
    const tilemap = types.addr.bg2_reach_tilemap_buf;
    var y_pos: u32 = 6;
    var slot: i32 = 0;
    while (slot <= 3) : ({
        slot += 1;
        y_pos +%= 2;
    }) {
        {
            rt.r[13] -%= 8;
            defer rt.r[13] +%= 8;
            abi.write32(rt.r[13], 2);
            abi.write32(rt.r[13] +% 4, 0xBA << 1);
            rt.r[0] = tilemap;
            rt.r[1] = 0xE;
            rt.r[2] = y_pos;
            rt.r[3] = 8;
            _ = callAbiPreservingLr(hw.func_08010C70, 0x08032A41);
        }
        if (mode != 0) {
            if (!state_mod.isLinkPlayerConnectedNative(@intCast(slot))) continue;
        }
        const status = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 0xA +% @as(u32, @intCast(slot)));
        if (status <= 4) {
            const icon_ptr = mem.readU32(types.addr.link_lobby_icon_oam_table +% (@as(u32, status) << 2));
            rt.r[13] -%= 8;
            defer rt.r[13] +%= 8;
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, 0);
            rt.r[0] = 0xE;
            rt.r[1] = y_pos;
            rt.r[2] = tilemap;
            rt.r[3] = icon_ptr;
            _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x08032A87);
        } else {
            const name_ptr = types.addr.link_lobby_player_names +% (@as(u32, @intCast(slot)) *% 13);
            {
                rt.r[13] -%= 8;
                defer rt.r[13] +%= 8;
                abi.write32(rt.r[13], 0x8000);
                abi.write32(rt.r[13] +% 4, 0);
                rt.r[0] = 0xE;
                rt.r[1] = y_pos;
                rt.r[2] = tilemap;
                rt.r[3] = name_ptr;
                _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x08032AB9);
            }
            if (mode == 1) {
                const ready_cnt = mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @intCast(slot)));
                rt.r[13] -%= 8;
                defer rt.r[13] +%= 8;
                if (ready_cnt != 0) {
                    abi.write32(rt.r[13], 0x8000);
                    abi.write32(rt.r[13] +% 4, 0);
                    rt.r[0] = 0xE;
                    rt.r[1] = y_pos;
                    rt.r[2] = tilemap;
                    rt.r[3] = name_ptr;
                    _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x08032ADB);
                } else {
                    abi.write32(rt.r[13], 0xE0 << 7);
                    abi.write32(rt.r[13] +% 4, 0);
                    rt.r[0] = 0xE;
                    rt.r[1] = y_pos;
                    rt.r[2] = tilemap;
                    rt.r[3] = name_ptr;
                    _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x08032AF9);
                }
            }
        }
    }
    _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x08032B0D);
}

/// Draw Link Lobby player status icons (`0x080329F8`).
pub fn drawLinkLobbyPlayerStatusIcons() callconv(.c) void {
    if (!abi.enter(0x080329F8)) return;
    if (comptime hal.config.is_native) {
        drawLinkLobbyPlayerStatusIconsNative(@truncate(@as(i32, @bitCast(rt.r[0]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x24;
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[1] = types.addr.link_lobby_icon_oam_table;
            ldmRegs(1, &.{ 3, 4, 5 });
            stmRegs(2, &.{ 3, 4, 5 });
            ldmRegs(1, &.{ 3, 4 });
            stmRegs(2, &.{ 3, 4 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0x24;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[8] = rt.r[5];
            rt.r[1] = types.addr.bg2_reach_tilemap_buf;
            rt.r[10] = rt.r[1];
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 11);
            rt.r[9] = rt.r[3];
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[3], 0x8);
            if (!hw.fillTileRectCall(0x08032A41)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[5] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state_mod.isLinkPlayerConnected, 0x08032A51)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        8 => {
            abi.fetches(18);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x08032A87)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(20);
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xD);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = types.addr.link_lobby_player_names;
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08032AB9)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 10);
            rt.r[9] +%= rt.r[1];
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[8] +%= rt.r[3];
            rt.r[4] = rt.r[8];
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 10;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08032B0D)) return;
            continue :blk 1;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = types.addr.link_player_ready_counts;
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08032ADB)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08032AF9)) return;
            continue :blk 10;
        },
        17 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Copy 16 bytes from `src` to `dst` and write a NUL byte at `dst + 16` (`0x08033094`).
pub fn copyFixed16NullTerminatedNative(dst: u32, src: u32) void {
    for (0..16) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(dst +% off, mem.readU8(src +% off));
    }
    mem.writeU8(dst +% 16, 0);
}

/// Copy 16 bytes from `r1` to `r0` and NUL-terminate at `+16` (`0x08033094`).
pub fn copyFixed16NullTerminated() callconv(.c) void {
    if (!abi.enter(0x08033094)) return;
    if (comptime hal.config.is_native) {
        copyFixed16NullTerminatedNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(4 +% 16 * 9 +% 5);
    copyFixed16NullTerminatedNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

/// Draw 10-segment map loading progress bar and percentage from `map_overlay_ptr->+0xA` (`0x08033188`).
pub fn drawMapLoadingProgressBarProcNative() void {
    const pct: u16 = mem.readU16(mem.readU32(types.addr.map_overlay_ptr) +% 0xA);
    const segs: u32 = pct / 10;
    {
        rt.r[0] = 0x66;
        rt.r[1] = 0x38;
        rt.r[2] = types.addr.link_progress_bar_left_oam;
        rt.r[3] = 0x515D;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x080331A9);
    }
    if (segs != 0) {
        rt.r[0] = 0x6E;
        rt.r[1] = 0x38;
        rt.r[2] = mem.readU32(types.addr.link_progress_bar_fill_oam_table +% (segs << 2));
        rt.r[3] = 0x515D;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x080331BF);
    }
    if (segs != 10) {
        const x_i32: i32 = @as(i32, @bitCast((segs << 19) +% (0xDC << 15))) >> 16;
        rt.r[0] = @bitCast(x_i32);
        rt.r[1] = 0x38;
        rt.r[2] = mem.readU32(types.addr.link_progress_bar_empty_oam_table +% ((10 -% segs) << 2));
        rt.r[3] = 0x515D;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x080331E1);
    }
    {
        rt.r[0] = 0xBE;
        rt.r[1] = 0x38;
        rt.r[2] = types.addr.link_progress_bar_right_oam;
        rt.r[3] = 0x515D;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x080331ED);
    }
    {
        rt.r[0] = 0xA0;
        rt.r[1] = 0x20;
        rt.r[2] = pct;
        rt.r[3] = 0x127;
        _ = callAbiPreservingLr(campaign.func_08038D0C, 0x080331FB);
    }
}

/// Draw map loading progress bar (`0x08033188`).
pub fn drawMapLoadingProgressBarProc() callconv(.c) void {
    if (!abi.enter(0x08033188)) return;
    if (comptime hal.config.is_native) {
        drawMapLoadingProgressBarProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08033197)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[2] = types.addr.link_progress_bar_left_oam;
            rt.r[5] = 0x515D;
            abi.setRegNz(&rt.r[0], 0x66);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x080331A9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) continue :blk 3;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0xA, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = types.addr.link_progress_bar_fill_oam_table;
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6E);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x080331BF)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[4] << 19);
            abi.setRegNz(&rt.r[1], 0xDC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 15);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = types.addr.link_progress_bar_empty_oam_table;
            abi.setRegNz(&rt.r[1], 0xA);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x080331E1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[2] = types.addr.link_progress_bar_right_oam;
            abi.setRegNz(&rt.r[0], 0xBE);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x080331ED)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0xA);
            rt.r[3] = 0x127;
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!abi.call(campaign.func_08038D0C, 0x080331FB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Advance save progress bar X toward `map_overlay_ptr->+0xA + 100` and draw spinner (`0x0803329C`).
pub fn tickSaveProgressBarProcNative(proc_ptr: u32) void {
    const target: u16 = mem.readU16(mem.readU32(types.addr.map_overlay_ptr) +% 0xA) +% 100;
    mem.writeU16(proc_ptr +% 0x22, target);
    var cur_x: u16 = mem.readU16(proc_ptr +% 0x1E);
    const frame_mask = mem.readU32(types.addr.frame_gate_mask);
    if (cur_x != target and (frame_mask & 1) == 0) {
        cur_x +%= 1;
        mem.writeU16(proc_ptr +% 0x1E, cur_x);
    }
    const x: i32 = mem.readI16(proc_ptr +% 0x1E);
    const y: i32 = mem.readI16(proc_ptr +% 0x20);
    const frame_idx: u32 = (frame_mask >> 3) % 3;
    const oam_ptr = mem.readU32(types.addr.link_progress_spinner_oam +% (frame_idx << 2));
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    rt.r[2] = oam_ptr;
    rt.r[3] = 0x41C9;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x080332E9);
}

/// Tick save progress bar proc (`0x0803329C`).
pub fn tickSaveProgressBarProc() callconv(.c) void {
    if (!abi.enter(0x0803329C)) return;
    if (comptime hal.config.is_native) {
        tickSaveProgressBarProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.write16(rt.r[2] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[4] = abi.read16(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            rt.r[3] = types.addr.frame_gate_mask;
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[5] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[6] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[4] = types.addr.link_progress_spinner_oam;
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.modUnsigned32Call(0x080332D9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = 0x41C9;
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x080332E9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 1;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step link palette fade every 4th frame, decrementing `proc->+0x1C` and clearing proc at `0` (`0x080333D0`).
pub fn tickLinkPaletteFadeOutProcNative(proc_ptr: u32) void {
    if ((mem.readU32(types.addr.frame_gate_mask) & 3) == 0) {
        _ = callAbiPreservingLr(tail_low.func_080796A4, 0x080333E5);
        _ = callAbiPreservingLr(hw.flushShadowPalette, 0x080333E9);
        mem.writeU16(proc_ptr +% 0x1C, mem.readU16(proc_ptr +% 0x1C) -% 1);
    }
    if (mem.readU16(proc_ptr +% 0x1C) == 0) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080333FD);
    }
}

/// Tick link palette fade out proc (`0x080333D0`).
pub fn tickLinkPaletteFadeOutProc() callconv(.c) void {
    if (!abi.enter(0x080333D0)) return;
    if (comptime hal.config.is_native) {
        tickLinkPaletteFadeOutProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.frame_gate_mask;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(tail_low.func_080796A4, 0x080333E5)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x080333FD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x080333E9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Step link palette fade every frame, decrementing `i16(proc->+0x1E)` and clearing proc when `< 0` (`0x08033420`).
pub fn tickLinkPaletteFadeStepProcNative(proc_ptr: u32) void {
    _ = callAbiPreservingLr(tail_low.func_080796A4, 0x08033429);
    _ = callAbiPreservingLr(hw.flushShadowPalette, 0x0803342D);
    const next_t: i16 = @bitCast(mem.readU16(proc_ptr +% 0x1E) -% 1);
    mem.writeU16(proc_ptr +% 0x1E, @bitCast(next_t));
    if (next_t < 0) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08033441);
    }
}

/// Tick link palette fade step proc (`0x08033420`).
pub fn tickLinkPaletteFadeStepProc() callconv(.c) void {
    if (!abi.enter(0x08033420)) return;
    if (comptime hal.config.is_native) {
        tickLinkPaletteFadeStepProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(tail_low.func_080796A4, 0x08033429)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x0803342D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08033441)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Open Link Map Select confirmation screen and spawn host or client confirm proc (`0x08033918`).
pub fn openLinkMapSelectConfirmScreenProcNative() void {
    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;

    const bg2 = types.addr.bg2_reach_tilemap_buf;
    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = bg2;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x20;
    _ = callAbiPreservingLr(hw.func_08010C70, 0x08033935);

    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = types.addr.bg_tilemap_buffer;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x20;
    _ = callAbiPreservingLr(hw.func_08010C70, 0x08033945);

    abi.write32(rt.r[13], 4);
    abi.write32(rt.r[13] +% 4, 0x33F);
    rt.r[0] = types.addr.bg_overlay_tilemap_buf;
    rt.r[1] = 0xD;
    rt.r[2] = 1;
    rt.r[3] = 0xD;
    _ = callAbiPreservingLr(hw.func_08010C70, 0x08033959);

    rt.r[0] = 0xB;
    rt.r[1] = 5;
    rt.r[2] = 0xE;
    rt.r[3] = 7;
    _ = callAbiPreservingLr(low_peel_10.func_080197D8, 0x08033965);

    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0xC;
    rt.r[1] = 6;
    rt.r[2] = bg2;
    rt.r[3] = types.addr.link_confirm_prompt_oam_a;
    _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x0803397B);

    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0xC;
    rt.r[1] = 8;
    rt.r[2] = bg2;
    rt.r[3] = types.addr.link_confirm_prompt_oam_b;
    _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x0803398B);

    _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x0803398F);
    _ = callAbiPreservingLr(low_peel_1.func_08011814, 0x08033993);
    _ = callAbiPreservingLr(low_peel_1.func_08011824, 0x08033997);

    rt.r[0] = 2;
    _ = callAbiPreservingLr(turn.func_08032240, 0x0803399D);

    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov, turn.switchTurnOverlayStageNative(mem.readU16(ov), 8, 2));
    mem.writeU8(types.addr.link_player_ack_mask, 0);

    const ov_slot: u32 = mem.readU8(ov +% 9);
    const local_slot: u32 = @bitCast(@as(i32, mem.readI8(mem.readU32(types.addr.turn_mode_ptr) +% 6)));
    const proc_def: u32 = if (ov_slot != local_slot)
        types.addr.link_map_select_host_proc_def
    else blk: {
        rt.r[0] = @as(u8, mem.readU8(ov +% 8) +% 5);
        rt.r[1] = types.addr.link_map_preview_buf;
        _ = callAbiPreservingLr(low_peel_10.func_0801AC1C, 0x080339D3);
        break :blk types.addr.link_map_select_client_proc_def;
    };
    rt.r[0] = proc_def;
    rt.r[1] = 0;
    _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x08033A0D);
    mem.writeU16(rt.r[0] +% 0x1C, mem.readU8(mem.readU32(types.addr.map_overlay_ptr) +% 8));
}

/// Open Link Map Select confirmation screen (`0x08033918`).
pub fn openLinkMapSelectConfirmScreenProc() callconv(.c) void {
    if (!abi.enter(0x08033918)) return;
    if (comptime hal.config.is_native) {
        openLinkMapSelectConfirmScreenProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[6] = types.addr.bg2_reach_tilemap_buf;
            abi.setRegNz(&rt.r[5], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0xBA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            if (!hw.fillTileRectCall(0x08033935)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = types.addr.bg_tilemap_buffer;
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            if (!hw.fillTileRectCall(0x08033945)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            rt.r[0] = types.addr.bg_overlay_tilemap_buf;
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = 0x33F;
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xD);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0xD);
            if (!hw.fillTileRectCall(0x08033959)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.setRegNz(&rt.r[2], 0xE);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!abi.call(low_peel_10.func_080197D8, 0x08033965)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[3] = types.addr.link_confirm_prompt_oam_a;
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0803397B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[3] = types.addr.link_confirm_prompt_oam_b;
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0803398B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0803398F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08033993)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08033997)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(turn.func_08032240, 0x0803399D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(turn.switchTurnOverlayStage, 0x080339AB)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = types.addr.link_player_ack_mask;
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            rt.r[0] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            rt.r[0] = types.addr.link_map_select_host_proc_def;
            continue :blk 14;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = types.addr.link_map_preview_buf;
            if (!abi.call(low_peel_10.func_0801AC1C, 0x080339D3)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc_mod.spawnProcCall(0x08033A0D)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = types.addr.link_map_select_client_proc_def;
            continue :blk 14;
        },
        16 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.write16(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Initialize link slot slide-in proc (`0x08033A60`).
pub fn initLinkSlotSlideInProcNative() void {
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov +% 0xA, 15);
    const dir = mem.readU8(ov +% 0x10);
    if (dir == 1) {
        mem.writeU16(ov +% 0xE, 0 -% mem.readU16(types.addr.link_slide_ramp_table +% 0x1E));
    } else if (dir == 2) {
        mem.writeU16(ov +% 0xE, mem.readU16(types.addr.link_slide_ramp_table +% (15 << 1)));
    }
    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(ov +% 0xE) -% 0x60);
}

/// Init link slot slide-in proc (`0x08033A60`).
pub fn initLinkSlotSlideInProc() callconv(.c) void {
    if (!abi.enter(0x08033A60)) return;
    if (comptime hal.config.is_native) {
        initLinkSlotSlideInProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.r[3] = types.addr.map_overlay_ptr;
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[4] = abi.read8(rt.r[2] +% 0x10);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = types.addr.link_slide_ramp_table;
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = types.addr.link_slide_ramp_table;
            rt.r[4] = abi.read16(rt.r[2] +% 0xA);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[1] = types.addr.bg0_vofs_shadow;
            rt.r[2] = 0xFFD8;
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.bg0_hofs_shadow;
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x60, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step link slot slide-in proc (`0x08033AB8`).
pub fn stepLinkSlotSlideInProcNative() void {
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    const step: u16 = mem.readU16(ov +% 0xA) -% 1;
    mem.writeU16(ov +% 0xA, step);
    const dir = mem.readU8(ov +% 0x10);
    if (dir == 1) {
        mem.writeU16(ov +% 0xE, 0 -% mem.readU16(types.addr.link_slide_ramp_table +% (@as(u32, step) << 1)));
    } else if (dir == 2) {
        mem.writeU16(ov +% 0xE, mem.readU16(types.addr.link_slide_ramp_table +% (@as(u32, step) << 1)));
    }
    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(ov +% 0xE) -% 0x60);
    if (step == 0) {
        rt.r[0] = 0x76;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08033B0B);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08033B13);
    }
}

/// Step link slot slide-in proc (`0x08033AB8`).
pub fn stepLinkSlotSlideInProc() callconv(.c) void {
    if (!abi.enter(0x08033AB8)) return;
    if (comptime hal.config.is_native) {
        stepLinkSlotSlideInProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 14 });
            rt.r[3] = types.addr.map_overlay_ptr;
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0xA);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = types.addr.link_slide_ramp_table;
            rt.r[4] = abi.read16(rt.r[2] +% 0xA);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = types.addr.link_slide_ramp_table;
            rt.r[4] = abi.read16(rt.r[2] +% 0xA);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[1] = types.addr.bg0_vofs_shadow;
            rt.r[2] = 0xFFD8;
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = types.addr.bg0_hofs_shadow;
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x60, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x76, 0x08033B0B)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08033B13)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Initialize link slot slide-out proc (`0x08033B30`).
pub fn initLinkSlotSlideOutProcNative() void {
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov +% 0xA, 0);
    const dir = mem.readU8(ov +% 0x10);
    if (dir == 1) {
        mem.writeU16(ov +% 0xE, mem.readU16(types.addr.link_slide_ramp_table));
    } else if (dir == 2) {
        mem.writeU16(ov +% 0xE, 0 -% mem.readU16(types.addr.link_slide_ramp_table));
    }
    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(ov +% 0xE) -% 0x60);
}

/// Init link slot slide-out proc (`0x08033B30`).
pub fn initLinkSlotSlideOutProc() callconv(.c) void {
    if (!abi.enter(0x08033B30)) return;
    if (comptime hal.config.is_native) {
        initLinkSlotSlideOutProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.r[3] = types.addr.map_overlay_ptr;
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[4] = abi.read8(rt.r[2] +% 0x10);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = types.addr.link_slide_ramp_table;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = types.addr.link_slide_ramp_table;
            rt.r[4] = abi.read16(rt.r[2] +% 0xA);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[1] = types.addr.bg0_vofs_shadow;
            rt.r[2] = 0xFFD8;
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.bg0_hofs_shadow;
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x60, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step link slot slide-out proc (`0x08033B88`).
pub fn stepLinkSlotSlideOutProcNative() void {
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    const step: u16 = mem.readU16(ov +% 0xA) +% 1;
    mem.writeU16(ov +% 0xA, step);
    const dir = mem.readU8(ov +% 0x10);
    if (dir == 1) {
        mem.writeU16(ov +% 0xE, mem.readU16(types.addr.link_slide_ramp_table +% (@as(u32, step) << 1)));
    } else if (dir == 2) {
        mem.writeU16(ov +% 0xE, 0 -% mem.readU16(types.addr.link_slide_ramp_table +% (@as(u32, step) << 1)));
    }
    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(ov +% 0xE) -% 0x60);
    if (step == 15) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08033BDD);
    }
}

/// Step link slot slide-out proc (`0x08033B88`).
pub fn stepLinkSlotSlideOutProc() callconv(.c) void {
    if (!abi.enter(0x08033B88)) return;
    if (comptime hal.config.is_native) {
        stepLinkSlotSlideOutProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 14 });
            rt.r[3] = types.addr.map_overlay_ptr;
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = types.addr.link_slide_ramp_table;
            rt.r[4] = abi.read16(rt.r[2] +% 0xA);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = types.addr.link_slide_ramp_table;
            rt.r[4] = abi.read16(rt.r[2] +% 0xA);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[1] = types.addr.bg0_vofs_shadow;
            rt.r[2] = 0xFFD8;
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = types.addr.bg0_hofs_shadow;
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x60, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x08033BDD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Clear BG1 header and draw link player name from `link_player_name_buf + slot * 19` (`0x08033BFC`).
pub fn drawLinkPlayerNameHeaderNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    rt.r[0] = mem.readU8(mem.readU32(ov_ptr) +% 4);
    _ = callAbiPreservingLr(low_peel_8.func_0803F158, 0x08033C0B);
    const ok: u8 = @truncate(rt.r[0]);
    if (ok != 0) return;

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const bg1 = types.addr.bg_tilemap_buffer;
    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = bg1;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x20;
    _ = callAbiPreservingLr(hw.func_08010C70, 0x08033C2B);

    const ov = mem.readU32(ov_ptr);
    const ov_slot: u32 = mem.readU8(ov +% 9);
    const local_slot: u32 = @bitCast(@as(i32, mem.readI8(mem.readU32(types.addr.turn_mode_ptr) +% 6)));
    if (ov_slot != local_slot) {
        abi.write32(rt.r[13], 2);
        abi.write32(rt.r[13] +% 4, 0xBA << 1);
        rt.r[0] = bg1;
        rt.r[1] = 3;
        rt.r[2] = 4;
        rt.r[3] = 9;
        _ = callAbiPreservingLr(hw.func_08010C70, 0x08033C4F);

        const slot: i32 = mem.readI16(mem.readU32(ov_ptr) +% 4);
        const name_ptr = types.addr.link_player_name_buf +% @as(u32, @bitCast(slot *% 19));
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[0] = 3;
        rt.r[1] = 4;
        rt.r[2] = bg1;
        rt.r[3] = name_ptr;
        _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x08033C73);
    }
    _ = callAbiPreservingLr(low_peel_1.func_08011814, 0x08033C77);
}

/// Draw link player name header (`0x08033BFC`).
pub fn drawLinkPlayerNameHeader() callconv(.c) void {
    if (!abi.enter(0x08033BFC)) return;
    if (comptime hal.config.is_native) {
        drawLinkPlayerNameHeaderNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            if (!abi.call(low_peel_8.func_0803F158, 0x08033C0B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(14);
            rt.r[5] = types.addr.bg_tilemap_buffer;
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[6], 0xBA);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            if (!hw.fillTileRectCall(0x08033C2B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.r[0] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x9);
            if (!hw.fillTileRectCall(0x08033C4F)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08033C77)) return;
            continue :blk 2;
        },
        7 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = types.addr.link_player_name_buf;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08033C73)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Handle Left/Right slot page switch in Link Player List screen (`0x08033C90`).
pub fn stepLinkSlotPageSwitchNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    var slot: u32 = mem.readU16(mem.readU32(ov_ptr) +% 4);
    rt.r[0] = types.addr.link_slot_slide_out_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x08033C9F);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 0x20) != 0) {
        while (true) {
            slot = (slot -% 1) & 3;
            if (mem.readU8(types.addr.link_player_ready_counts +% slot) != 0) break;
        }
        mem.writeU8(mem.readU32(ov_ptr) +% 0x10, 1);
    }
    if ((keys & 0x10) != 0) {
        while (true) {
            slot = (slot +% 1) & 3;
            if (mem.readU8(types.addr.link_player_ready_counts +% slot) != 0) break;
        }
        mem.writeU8(mem.readU32(ov_ptr) +% 0x10, 2);
    }
    const ov = mem.readU32(ov_ptr);
    const prev = mem.readU16(ov +% 4);
    mem.writeU16(ov +% 6, prev);
    mem.writeU16(ov +% 4, @truncate(slot));
    if (prev != @as(u16, @truncate(slot))) {
        rt.r[0] = types.addr.link_slot_slide_out_proc_def;
        _ = callAbiPreservingLr(low_peel_6.func_0801329C, 0x08033D09);
        rt.r[0] = types.addr.link_slot_slide_in_proc_def;
        _ = callAbiPreservingLr(low_peel_6.func_0801329C, 0x08033D0F);
        rt.r[0] = types.addr.link_slot_slide_out_proc_def;
        rt.r[1] = 0;
        _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x08033D17);
        rt.r[0] = 0x67;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08033D1D);
    }
}

/// Step link slot page switch (`0x08033C90`).
pub fn stepLinkSlotPageSwitch() callconv(.c) void {
    if (!abi.enter(0x08033C90)) return;
    if (comptime hal.config.is_native) {
        stepLinkSlotPageSwitchNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[5] = abi.read16(rt.r[0] +% 0x4);
            rt.r[0] = types.addr.link_slot_slide_out_proc_def;
            if (!proc_mod.allocProcSlotCall(0x08033C9F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(9);
            rt.r[2] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.r[1] = types.addr.link_player_ready_counts;
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x3);
            rt.r[1] = types.addr.link_player_ready_counts;
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            continue :blk 5;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 10;
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[4] = types.addr.link_slot_slide_out_proc_def;
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08033D09)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            continue :blk 8;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = types.addr.link_slot_slide_in_proc_def;
            if (!proc_mod.killProcByCallbackCall(0x08033D0F)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc_mod.spawnProcCall(0x08033D17)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08033D1D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Render Link Slot Panel (L/R arrows, slot label, player name, and BG0 scroll) (`0x08033D38`).
pub fn renderLinkSlotPanelNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    const ov = mem.readU32(ov_ptr);
    if (mem.readU8(ov +% 0xC) > 1) {
        const osc_idx = (mem.readU32(types.addr.frame_gate_mask) >> 3) & 3;
        const osc = mem.readU8(types.addr.link_slot_arrow_osc_table +% osc_idx);
        rt.r[0] = 0x58 -% osc;
        rt.r[1] = 0x4C;
        rt.r[2] = types.addr.link_slot_arrow_right_oam;
        rt.r[3] = 0;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x08033D6D);

        const osc2 = mem.readU8(types.addr.link_slot_arrow_osc_table +% ((mem.readU32(types.addr.frame_gate_mask) >> 3) & 3));
        rt.r[0] = 0xD8 +% osc2;
        rt.r[1] = 0x4C;
        rt.r[2] = types.addr.link_slot_arrow_left_oam;
        rt.r[3] = 0;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x08033D83);
    }

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const bg2 = types.addr.bg2_reach_tilemap_buf;
    abi.write32(rt.r[13], 2);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = bg2;
    rt.r[1] = 0xE;
    rt.r[2] = 2;
    rt.r[3] = 0xC;
    _ = callAbiPreservingLr(hw.func_08010C70, 0x08033D9B);

    const slot0: i32 = mem.readI16(mem.readU32(ov_ptr) +% 4);
    const label_oam = mem.readU32(types.addr.link_slot_label_oam_table +% @as(u32, @bitCast(slot0 << 2)));
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0xE;
    rt.r[1] = 2;
    rt.r[2] = bg2;
    rt.r[3] = label_oam;
    _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x08033DBD);

    const slot1: i32 = mem.readI16(mem.readU32(ov_ptr) +% 4);
    const name_ptr = types.addr.link_player_name_buf +% @as(u32, @bitCast(slot1 *% 19));
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0x10;
    rt.r[1] = 2;
    rt.r[2] = bg2;
    rt.r[3] = name_ptr;
    _ = callAbiPreservingLr(low_peel_10.func_08012A68, 0x08033DDD);

    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(mem.readU32(ov_ptr) +% 0xE) -% 0x60);
    _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x08033DF3);
}

/// Render Link Slot Panel (`0x08033D38`).
pub fn renderLinkSlotPanel() callconv(.c) void {
    if (!abi.enter(0x08033D38)) return;
    if (comptime hal.config.is_native) {
        renderLinkSlotPanelNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x14;
            rt.r[0] = rt.r[13] +% 0x8;
            rt.r[1] = types.addr.link_slot_label_oam_table;
            ldmRegs(1, &.{ 2, 3, 4 });
            stmRegs(0, &.{ 2, 3, 4 });
            rt.r[7] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(14);
            rt.r[4] = types.addr.bg2_reach_tilemap_buf;
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.fillTileRectCall(0x08033D9B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.r[6] = types.addr.link_slot_arrow_osc_table;
            rt.r[5] = types.addr.frame_gate_mask;
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 3);
            abi.setRegNz(&rt.r[4], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0x58);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = types.addr.link_slot_arrow_right_oam;
            abi.setRegNz(&rt.r[1], 0x4C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08033D6D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08033DBD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xD8, true);
            rt.r[2] = types.addr.link_slot_arrow_left_oam;
            abi.setRegNz(&rt.r[1], 0x4C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08033D83)) return;
            continue :blk 1;
        },
        5 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = types.addr.link_player_name_buf;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08033DDD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(13);
            rt.r[1] = types.addr.bg0_vofs_shadow;
            rt.r[3] = 0xFFD8;
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.bg0_hofs_shadow;
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x60, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!hw.markDisplayDirtyCall(0x08033DF3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Initialize link player list screen, load 3 player names, and spawn slide-in proc (`0x08033EB4`).
pub fn openLinkPlayerListScreenProcNative() void {
    rt.r[13] -%= 0x3C;
    defer rt.r[13] +%= 0x3C;

    for (0..4) |i| {
        mem.writeU8(types.addr.link_player_ready_counts +% @as(u32, @intCast(i)), 0);
    }
    const ov_ptr = types.addr.map_overlay_ptr;
    mem.writeU8(mem.readU32(ov_ptr) +% 0xC, 0);

    abi.write32(rt.r[13], 0xA);
    abi.write32(rt.r[13] +% 4, 0x33F);
    rt.r[0] = types.addr.bg_overlay_tilemap_buf;
    rt.r[1] = 0xA;
    rt.r[2] = 5;
    rt.r[3] = 0xC;
    _ = callAbiPreservingLr(hw.func_08010C70, 0x08033EE9);

    abi.write32(rt.r[13], 0xA);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = types.addr.bg2_reach_tilemap_buf;
    rt.r[1] = 0xA;
    rt.r[2] = 5;
    rt.r[3] = 0xC;
    _ = callAbiPreservingLr(hw.func_08010C70, 0x08033EFD);

    rt.r[0] = 0xD;
    rt.r[1] = 1;
    rt.r[2] = 0xD;
    rt.r[3] = 4;
    _ = callAbiPreservingLr(low_peel_10.func_080197D8, 0x08033F09);

    rt.r[0] = 1;
    _ = callAbiPreservingLr(turn.func_08032240, 0x08033F0F);
    _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x08033F13);
    _ = callAbiPreservingLr(low_peel_1.func_08011824, 0x08033F17);

    const tmp_buf = rt.r[13] +% 8;
    var name_off: u32 = 0;
    for (0..3) |slot| {
        const s_u32: u32 = @intCast(slot);
        rt.r[0] = @as(u8, @truncate(s_u32));
        rt.r[1] = tmp_buf;
        _ = callAbiPreservingLr(low_peel_4.func_0803F0FC, 0x08033F25);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            copyFixed16NullTerminatedNative(types.addr.link_player_name_buf +% name_off, tmp_buf);
            const cnt_addr = types.addr.link_player_ready_counts +% s_u32;
            mem.writeU8(cnt_addr, mem.readU8(cnt_addr) +% 1);
            const ov = mem.readU32(ov_ptr);
            mem.writeU8(ov +% 0xC, mem.readU8(ov +% 0xC) +% 1);
        } else {
            const ov = mem.readU32(ov_ptr);
            const ov_slot: u32 = mem.readU8(ov +% 9);
            const local_slot: u32 = @bitCast(@as(i32, mem.readI8(mem.readU32(types.addr.turn_mode_ptr) +% 6)));
            if (ov_slot != local_slot) {
                rt.r[0] = types.addr.link_player_name_buf +% name_off;
                rt.r[1] = types.addr.link_empty_slot_name_str;
                _ = callAbiPreservingLr(low_peel_2.func_0807A830, 0x08033F81);
                const cnt_addr = types.addr.link_player_ready_counts +% s_u32;
                mem.writeU8(cnt_addr, mem.readU8(cnt_addr) +% 1);
                const ov2 = mem.readU32(ov_ptr);
                mem.writeU8(ov2 +% 0xC, mem.readU8(ov2 +% 0xC) +% 1);
            }
        }
        name_off +%= 19;
    }

    var s: i32 = 2;
    while (s >= 0) : (s -= 1) {
        if (mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @intCast(s))) != 0) {
            const ov = mem.readU32(ov_ptr);
            mem.writeU16(ov +% 4, @intCast(s));
            mem.writeU16(ov +% 6, @intCast(s));
        }
    }

    const ov = mem.readU32(ov_ptr);
    mem.writeU8(ov +% 0x10, 0);
    mem.writeU16(mem.readU32(ov_ptr) +% 0xE, 0);
    _ = callAbiPreservingLr(map.func_08033E28, 0x08033FC7);
    drawLinkPlayerNameHeaderNative();
    mem.writeU16(mem.readU32(ov_ptr) +% 0xA, 0);
    rt.r[0] = types.addr.link_slot_slide_in_proc_def;
    rt.r[1] = 0;
    _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x08033FD7);
}

/// Open link player list screen (`0x08033EB4`).
pub fn openLinkPlayerListScreenProc() callconv(.c) void {
    if (!abi.enter(0x08033EB4)) return;
    if (comptime hal.config.is_native) {
        openLinkPlayerListScreenProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x3C;
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[6] = types.addr.map_overlay_ptr;
            rt.r[5] = types.addr.bg_overlay_tilemap_buf;
            rt.r[3] = types.addr.link_player_ready_counts;
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[0] = 0x33F;
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.fillTileRectCall(0x08033EE9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = types.addr.bg2_reach_tilemap_buf;
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.fillTileRectCall(0x08033EFD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0xD);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(low_peel_10.func_080197D8, 0x08033F09)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(turn.func_08032240, 0x08033F0F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08033F13)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08033F17)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = rt.r[13] +% 0x8;
            if (!abi.call(low_peel_4.func_0803F0FC, 0x08033F25)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = types.addr.link_player_name_buf;
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = rt.r[13] +% 0x8;
            if (!abi.call(copyFixed16NullTerminated, 0x08033F37)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(13);
            rt.r[1] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x9);
            rt.r[0] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        13 => {
            abi.fetches(11);
            rt.r[1] = types.addr.link_player_ready_counts;
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = types.addr.link_player_name_buf;
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = types.addr.link_empty_slot_name_str;
            if (!abi.call(low_peel_2.func_0807A830, 0x08033F81)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x13, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 9;
            continue :blk 18;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            continue :blk 15;
        },
        17 => {
            abi.fetches(9);
            rt.r[1] = types.addr.link_player_ready_counts;
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            continue :blk 16;
        },
        18 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x2);
            rt.r[6] = types.addr.map_overlay_ptr;
            rt.r[2] = types.addr.link_player_ready_counts;
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 21;
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[4]));
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 19;
            continue :blk 22;
        },
        22 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write8(rt.r[0] +% 0x10, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[4]));
            if (!abi.call(map.func_08033E28, 0x08033FC7)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(drawLinkPlayerNameHeader, 0x08033FCB)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[4]));
            rt.r[0] = types.addr.link_slot_slide_in_proc_def;
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc_mod.spawnProcCall(0x08033FD7)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[13] +%= 0x3C;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Handle link slot confirmation input (`0x0803402C`).
pub fn handleLinkSlotConfirmProcNative() void {
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x68;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08034043);
    }
    if ((keys & 9) == 0) return;

    rt.r[0] = types.addr.link_slot_slide_out_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x08034057);
    const out_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (out_slot != -1) return;

    rt.r[0] = types.addr.link_slot_slide_in_proc_def;
    _ = callAbiPreservingLr(proc_mod.func_08013B70, 0x0803406B);
    const in_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (in_slot != out_slot) return;

    _ = callAbiPreservingLr(func_0803401C, 0x08034077);
    rt.r[0] = types.addr.link_slot_slide_out_proc_def;
    _ = callAbiPreservingLr(low_peel_6.func_0801329C, 0x0803407D);
    rt.r[0] = types.addr.link_slot_slide_in_proc_def;
    _ = callAbiPreservingLr(low_peel_6.func_0801329C, 0x08034083);

    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU8(ov +% 8, @truncate(mem.readU16(ov +% 4)));
    mem.writeU8(types.addr.link_player_ready_mask, 0);
    mem.writeU8(types.addr.link_player_ack_mask, mem.readU8(types.addr.link_player_ready_mask));
    rt.r[0] = 0x71;
    _ = callAbiPreservingLr(sound.func_0803D880, 0x0803409D);
    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080340A5);
}

/// Handle link slot confirm proc (`0x0803402C`).
pub fn handleLinkSlotConfirmProc() callconv(.c) void {
    if (!abi.enter(0x0803402C)) return;
    if (comptime hal.config.is_native) {
        handleLinkSlotConfirmProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[4] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08034043)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[6] = types.addr.link_slot_slide_out_proc_def;
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!proc_mod.allocProcSlotCall(0x08034057)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[5] = types.addr.link_slot_slide_in_proc_def;
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!proc_mod.allocProcSlotCall(0x0803406B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(func_0803401C, 0x08034077)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x0803407D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!proc_mod.killProcByCallbackCall(0x08034083)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(15);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            rt.r[1] = types.addr.link_player_ack_mask;
            rt.r[0] = types.addr.link_player_ready_mask;
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x71, 0x0803409D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc_mod.clearProcSlotCall(0x080340A5)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Load rain OBJ tiles to VRAM and seed 32 rain particles (`0x08035488`).
pub fn initRainWeatherParticlesNative() void {
    rt.r[0] = types.addr.rain_tiles_rom;
    rt.r[1] = types.addr.vram_rain_dst;
    rt.r[2] = 0x60;
    _ = callAbiPreservingLr(dma.copyAutoAbi, 0x08035495);

    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const slot = types.addr.rain_particle_buf +% (i *% 12);
        const rx: u16 = @truncate((math.nextRngNative() % 255) << 8);
        mem.writeU16(slot +% 0x0, rx);
        const ry: u16 = @truncate((math.nextRngNative() % 255) << 8);
        mem.writeU16(slot +% 0x2, ry);
        const tbl_off = (i & 0xF) *% 6;
        mem.writeU16(slot +% 0x4, mem.readU16(types.addr.weather_particle_table +% tbl_off +% 0));
        mem.writeU16(slot +% 0x6, mem.readU16(types.addr.weather_particle_table +% tbl_off +% 2));
        mem.writeU16(slot +% 0x8, mem.readU16(types.addr.weather_particle_table +% tbl_off +% 4));
    }
}

/// Initialize rain weather particles (`0x08035488`).
pub fn initRainWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x08035488)) return;
    if (comptime hal.config.is_native) {
        initRainWeatherParticlesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = types.addr.rain_tiles_rom;
            rt.r[1] = types.addr.vram_rain_dst;
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyAutoAbiCall(0x08035495)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = types.addr.rain_particle_buf;
            rt.r[6] = types.addr.weather_particle_table;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(math.func_08010A84, 0x0803549F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            if (!math.modUnsigned32Call(0x080354B1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(math.func_08010A84, 0x080354B9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0xFF);
            if (!math.modUnsigned32Call(0x080354BF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.sext16(@truncate(rt.r[0])));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[5] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[5] +% 0x8, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Advance 32 rain particles and emit 16 OAM sprites per frame (`0x08035518`).
pub fn stepRainWeatherParticlesNative() void {
    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const slot = types.addr.rain_particle_buf +% (i *% 12);
        mem.writeU16(slot +% 0x0, mem.readU16(slot +% 0x0) +% mem.readU16(slot +% 0x4));
        mem.writeU16(slot +% 0x2, mem.readU16(slot +% 0x2) +% mem.readU16(slot +% 0x6));
    }

    const half = mem.readU32(types.addr.frame_gate_mask) & 1;
    const start = half << 4;
    const end = start +% 16;
    var j: u32 = start;
    while (j < end) : (j += 1) {
        const slot = types.addr.rain_particle_buf +% (j *% 12);
        const cam = mem.readU32(types.addr.camera_state_ptr);
        const sx = ((mem.readU16(slot +% 0x0) >> 8) -% mem.readU16(cam +% types.CameraState.cam_px_x_off)) & 0xFF;
        const sy = ((mem.readU16(slot +% 0x2) >> 8) -% mem.readU16(cam +% types.CameraState.cam_px_y_off)) & 0xFF;
        const attr = mem.readU16(slot +% 0x8);
        rt.r[0] = sx;
        rt.r[1] = sy;
        rt.r[2] = types.addr.rain_particle_oam;
        rt.r[3] = attr;
        _ = callAbiPreservingLr(low_peel_10.func_080158E4, 0x08035591);
    }
}

/// Step rain weather particles (`0x08035518`).
pub fn stepRainWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x08035518)) return;
    if (comptime hal.config.is_native) {
        stepRainWeatherParticlesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{7});
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = types.addr.frame_gate_mask;
            rt.r[3] = types.addr.rain_particle_buf;
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[2], rt.sext16(@truncate(rt.r[0])));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[6] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[7] = abi.read16(rt.r[0] +% 0x2);
            rt.r[5] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x1F, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[0] << 20);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[6] = types.addr.rain_particle_buf;
            rt.r[8] = rt.r[6];
            abi.setRegNz(&rt.r[5], 0xFF);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[2] +%= rt.r[8];
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 8);
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.r[7] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 8);
            rt.r[3] = abi.read16(rt.r[3] +% 0x6);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[3] = abi.read16(rt.r[2] +% 0x8);
            rt.r[2] = types.addr.rain_particle_oam;
            if (!abi.call(low_peel_10.func_080158E4, 0x08035591)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Load snow OBJ tiles to VRAM and seed 32 snow particles (`0x080355B4`).
pub fn initSnowWeatherParticlesNative() void {
    rt.r[0] = types.addr.snow_tiles_rom;
    rt.r[1] = types.addr.vram_snow_dst;
    rt.r[2] = 0x60;
    _ = callAbiPreservingLr(dma.copyAutoAbi, 0x080355C1);

    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const slot = types.addr.snow_particle_buf +% (i *% 12);
        const rx: u16 = @truncate((math.nextRngNative() % 255) << 8);
        mem.writeU16(slot +% 0x0, rx);
        const ry: u16 = @truncate((math.nextRngNative() % 255) << 8);
        mem.writeU16(slot +% 0x2, ry);
        const tbl_off = (i & 0xF) *% 6;
        const vx = mem.readU16(types.addr.weather_particle_table +% tbl_off +% 0);
        mem.writeU16(slot +% 0x4, vx *% 3);
        const vy = mem.readU16(types.addr.weather_particle_table +% tbl_off +% 2);
        mem.writeU16(slot +% 0x6, vy << 3);
        mem.writeU16(slot +% 0x8, mem.readU16(types.addr.weather_particle_table +% tbl_off +% 4));
    }
}

/// Initialize snow weather particles (`0x080355B4`).
pub fn initSnowWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x080355B4)) return;
    if (comptime hal.config.is_native) {
        initSnowWeatherParticlesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = types.addr.snow_tiles_rom;
            rt.r[1] = types.addr.vram_snow_dst;
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyAutoAbiCall(0x080355C1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = types.addr.snow_particle_buf;
            rt.r[6] = types.addr.weather_particle_table;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(math.func_08010A84, 0x080355CB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            if (!math.modUnsigned32Call(0x080355DD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(math.func_08010A84, 0x080355E5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0xFF);
            if (!math.modUnsigned32Call(0x080355EB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.sext16(@truncate(rt.r[0])));
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[5] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.write16(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[5] +% 0x8, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Advance 32 snow particles and emit 16 OAM sprites per frame (`0x08035648`).
pub fn stepSnowWeatherParticlesNative() void {
    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const slot = types.addr.snow_particle_buf +% (i *% 12);
        mem.writeU16(slot +% 0x0, mem.readU16(slot +% 0x0) +% mem.readU16(slot +% 0x4));
        mem.writeU16(slot +% 0x2, mem.readU16(slot +% 0x2) +% mem.readU16(slot +% 0x6));
    }

    const half = mem.readU32(types.addr.frame_gate_mask) & 1;
    const start = half << 4;
    const end = start +% 16;
    var j: u32 = start;
    while (j < end) : (j += 1) {
        const slot = types.addr.snow_particle_buf +% (j *% 12);
        const cam = mem.readU32(types.addr.camera_state_ptr);
        const sx = ((mem.readU16(slot +% 0x0) >> 8) -% mem.readU16(cam +% types.CameraState.cam_px_x_off)) & 0xFF;
        const sy = ((mem.readU16(slot +% 0x2) >> 8) -% mem.readU16(cam +% types.CameraState.cam_px_y_off)) & 0xFF;
        const oam_idx = mem.readU16(slot +% 0x8);
        rt.r[0] = sx;
        rt.r[1] = sy;
        rt.r[2] = types.addr.snow_particle_oam_table +% (@as(u32, oam_idx) << 3);
        rt.r[3] = 0;
        _ = callAbiPreservingLr(low_peel_10.func_080158E4, 0x080356C7);
    }
}

/// Step snow weather particles (`0x08035648`).
pub fn stepSnowWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x08035648)) return;
    if (comptime hal.config.is_native) {
        stepSnowWeatherParticlesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{7});
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = types.addr.frame_gate_mask;
            rt.r[3] = types.addr.snow_particle_buf;
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[2], rt.sext16(@truncate(rt.r[0])));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[6] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[7] = abi.read16(rt.r[0] +% 0x2);
            rt.r[5] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x1F, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[0] << 20);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[6] = types.addr.snow_particle_buf;
            rt.r[8] = rt.r[6];
            abi.setRegNz(&rt.r[5], 0xFF);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[2] +%= rt.r[8];
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 8);
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.r[7] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 8);
            rt.r[3] = abi.read16(rt.r[3] +% 0x6);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.r[3] = types.addr.snow_particle_oam_table;
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_10.func_080158E4, 0x080356C7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Step active weather particles (rain if weather==1, snow if weather==2) (`0x080357D8`).
pub fn stepActiveWeatherParticlesNative() void {
    const w = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    if (w == 1) {
        stepRainWeatherParticlesNative();
    } else if (w == 2) {
        stepSnowWeatherParticlesNative();
    }
}

/// Step active weather particles (`0x080357D8`).
pub fn stepActiveWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x080357D8)) return;
    if (comptime hal.config.is_native) {
        stepActiveWeatherParticlesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(stepRainWeatherParticles, 0x080357F9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(stepSnowWeatherParticles, 0x080357FF)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Allocate free map anim slot (`0..2`) in `map_anim_slot_pool` and spawn `map_anim_slot_proc_def` (`0x08035834`).
pub fn spawnMapAnimSlotProcNative(tx: u16, ty: u16, anim_type: u8) void {
    var i: u32 = 0;
    while (i < 3) : (i += 1) {
        const slot = types.addr.map_anim_slot_pool +% (i *% types.map_anim_slot_stride);
        if (mem.readU8(slot +% 8) == 0) {
            mem.writeU16(slot +% 0x14, tx << 4);
            mem.writeU16(slot +% 0x16, ty << 4);
            mem.writeU8(slot +% 8, 2);
            mem.writeU8(slot +% 9, anim_type);
            rt.r[0] = types.addr.map_anim_slot_proc_def;
            rt.r[1] = 0;
            _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x08035875);
            mem.writeU16(rt.r[0] +% 0x1E, @truncate(i));
            return;
        }
    }
}

/// Spawn map anim slot proc (`0x08035834`).
pub fn spawnMapAnimSlotProc() callconv(.c) void {
    if (!abi.enter(0x08035834)) return;
    if (comptime hal.config.is_native) {
        spawnMapAnimSlotProcNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = types.addr.map_anim_slot_pool;
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            abi.write16(rt.r[1] +% 0x14, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[6] << 4);
            abi.write16(rt.r[1] +% 0x16, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[2]));
            rt.r[0] = types.addr.map_anim_slot_proc_def;
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc_mod.spawnProcCall(0x08035875)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 4;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Clamp and pan camera target if `(px_x, px_y)` lies outside viewport deadzone (`0x080358C0`).
pub fn panCameraToPixelPosNative(px_x: i16, px_y: i16) void {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const cur_x: i32 = mem.readI16(cam +% types.CameraState.cam_px_x_off);
    const cur_y: i32 = mem.readI16(cam +% types.CameraState.cam_px_y_off);
    const px_x32: i32 = px_x;
    const px_y32: i32 = px_y;

    var target_x: i32 = 10000;
    const dx: i32 = px_x32 -% cur_x;
    if (dx <= 31) {
        target_x = @as(i16, @truncate(px_x32 -% 32));
    } else if (dx > 192) {
        target_x = @as(i16, @truncate(px_x32 -% 192));
    }

    var target_y: i32 = 10000;
    const dy: i32 = px_y32 -% cur_y;
    if (dy <= 31) {
        target_y = @as(i16, @truncate(px_y32 -% 32));
    } else if (dy > 112) {
        target_y = @as(i16, @truncate(px_y32 -% 112));
    }

    if (target_x == 10000 and target_y == 10000) return;

    var out_x: i16 = undefined;
    if (target_x == 10000) {
        out_x = @truncate(cur_x);
    } else if (target_x < 0) {
        out_x = 0;
    } else {
        const max_tx: i32 = @as(i32, mem.readU16(cam +% types.CameraState.width_off)) -% 15;
        const max_px_x: i32 = max_tx << 4;
        out_x = if (target_x > max_px_x) @truncate(max_px_x) else @truncate(target_x);
    }

    var out_y: i16 = undefined;
    if (target_y == 10000) {
        out_y = @truncate(cur_y);
    } else if (target_y < 0) {
        out_y = 0;
    } else {
        const max_ty: i32 = @as(i32, mem.readU16(cam +% types.CameraState.height_off)) -% 10;
        const max_px_y: i32 = max_ty << 4;
        out_y = if (target_y > max_px_y) @truncate(max_px_y) else @truncate(target_y);
    }

    mem.writeU16(cam +% types.CameraState.cam_px_x_off, @bitCast(out_x));
    mem.writeU16(cam +% types.CameraState.cam_px_y_off, @bitCast(out_y));
    map.syncCameraScrollRegistersNative();
}

/// Pan camera to pixel position (`0x080358C0`).
pub fn panCameraToPixelPos() callconv(.c) void {
    if (!abi.enter(0x080358C0)) return;
    if (comptime hal.config.is_native) {
        panCameraToPixelPosNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            rt.r[5] = 0x2710;
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.r[12] = rt.r[1];
            rt.cpuSub(null, rt.r[3], 0x1F, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0xC0, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xC0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], 0x1F, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x70, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x70, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[0] = 0x2710;
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 10;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 14;
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.r[6] = abi.read16(rt.r[4] +% 0x4);
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            continue :blk 15;
        },
        14 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xF, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 15;
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 16));
            rt.r[0] = 0x2710;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 18;
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[1] << 20);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 15;
        },
        17 => {
            abi.fetches(5);
            rt.r[3] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[5] = abi.read16(rt.r[0] +% 0x6);
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 21;
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            rt.r[3] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[6]));
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[5]));
            if (!abi.call(map.syncCameraScrollRegisters, 0x0803598B)) return;
            continue :blk 12;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 19;
        },
        21 => {
            abi.fetches(8);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[2], rt.r[2], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 19;
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[2] << 20);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 19;
        },
        else => unreachable,
    }
}

/// Update unit anim slot sprite visibility and pan camera if active (`0x08035990`).
pub fn updateUnitAnimSlotVisibilityNative(slot_idx: i16) void {
    const slot_off: u32 = @bitCast(@as(i32, slot_idx) *% @as(i32, types.proc_slot_stride));
    const slot_ptr = mem.readU32(types.addr.proc_table +% slot_off +% 0x18);
    var cam = mem.readU32(types.addr.camera_state_ptr);
    const py: i32 = mem.readI16(slot_ptr +% 0x16);
    const cy: i32 = mem.readI16(cam +% types.CameraState.cam_px_y_off);
    const rel_y: u32 = @bitCast((py -% cy) +% 8);
    if (rel_y > 0xA8) {
        rt.r[0] = @bitCast(@as(i32, slot_idx));
        rt.r[1] = 0;
        rt.r[2] = 0xF0;
        _ = callAbiPreservingLr(sprite_anim.func_08013550, 0x080359DD);
        return;
    }
    const px: i32 = mem.readI16(slot_ptr +% 0x14);
    const cx: i32 = mem.readI16(cam +% types.CameraState.cam_px_x_off);
    const rel_x: i32 = px -% cx;
    if (rel_x < -8 or rel_x > 0xF0) {
        rt.r[0] = @bitCast(@as(i32, slot_idx));
        rt.r[1] = 0;
        rt.r[2] = 0xF0;
        _ = callAbiPreservingLr(sprite_anim.func_08013550, 0x080359DD);
        return;
    }
    if (mem.readU8(slot_ptr +% 8) == 2) {
        if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) == 0 or
            mem.readU16(types.addr.turn_phase) != 0x10)
        {
            panCameraToPixelPosNative(@truncate(px), @truncate(py));
        }
    }
    cam = mem.readU32(types.addr.camera_state_ptr);
    const sx: i16 = @truncate((mem.readI16(slot_ptr +% 0x14) -% mem.readI16(cam +% types.CameraState.cam_px_x_off)) +% 8);
    const sy: i16 = @truncate((mem.readI16(slot_ptr +% 0x16) -% mem.readI16(cam +% types.CameraState.cam_px_y_off)) +% 5);
    rt.r[0] = @bitCast(@as(i32, slot_idx));
    rt.r[1] = @bitCast(@as(i32, sx));
    rt.r[2] = @bitCast(@as(i32, sy));
    _ = callAbiPreservingLr(sprite_anim.func_08013550, 0x08035A2B);
}

/// Update unit anim slot visibility (`0x08035990`).
pub fn updateUnitAnimSlotVisibility() callconv(.c) void {
    if (!abi.enter(0x08035990)) return;
    if (comptime hal.config.is_native) {
        updateUnitAnimSlotVisibilityNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[2] = types.addr.proc_table;
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x18, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(null, rt.r[0], 0xA8, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.sext16(@truncate(rt.r[5])));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xF0);
            if (!sprite_anim.updateSpriteAnimCall(0x080359DD)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[6], 0x14);
            rt.r[3] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[6], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            rt.cpuSub(&rt.r[2], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xF0, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 6;
            continue :blk 1;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 10;
            continue :blk 9;
        },
        8 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.sext16(@truncate(rt.r[5])));
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[4] +% 0x14);
            rt.r[5] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.sext16(@truncate(rt.r[1])));
            rt.r[4] = abi.read16(rt.r[4] +% 0x16);
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(&rt.r[2], rt.r[4], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5, true);
            abi.setRegNz(&rt.r[2], rt.sext16(@truncate(rt.r[2])));
            if (!sprite_anim.updateSpriteAnimCall(0x08035A2B)) return;
            continue :blk 5;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = types.addr.turn_phase;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(panCameraToPixelPos, 0x08035A07)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Spawn map effect marker sprite at `(px_x, px_y)` if inside visible viewport (`0x08035B18`).
pub fn spawnMapEffectMarkerNative(px_x: i16, px_y: i16, unk: u16) void {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const cam_x = mem.readI16(cam +% types.CameraState.cam_px_x_off);
    const cam_y = mem.readI16(cam +% types.CameraState.cam_px_y_off);
    const dx: u32 = @bitCast(@as(i32, px_x) -% @as(i32, cam_x));
    if (dx > 0xEF) return;
    const dy: i32 = @as(i32, px_y) -% @as(i32, cam_y);
    if (dy < 0 or dy > 0x9F) return;

    rt.r[13] -%= 12;
    defer rt.r[13] +%= 12;
    mem.writeU32(rt.r[13], 2);
    rt.r[0] = types.addr.map_effect_marker_oam;
    rt.r[1] = 0xFF;
    rt.r[2] = types.addr.map_effect_marker_anim;
    rt.r[3] = unk;
    _ = callAbiPreservingLr(low_peel_10.func_080133C0, 0x08035B63);

    const slot_idx: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(slot_idx *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(proc_ptr +% 0x1E, @bitCast(px_x));
    mem.writeU16(proc_ptr +% 0x20, @bitCast(px_y));

    const cam2 = mem.readU32(types.addr.camera_state_ptr);
    const sx: i32 = @as(i16, @truncate(@as(i32, px_x) -% @as(i32, mem.readI16(cam2 +% types.CameraState.cam_px_x_off))));
    const sy: i32 = @as(i16, @truncate(@as(i32, px_y) -% @as(i32, mem.readI16(cam2 +% types.CameraState.cam_px_y_off))));
    rt.r[0] = @bitCast(slot_idx);
    rt.r[1] = @bitCast(sx);
    rt.r[2] = @bitCast(sy);
    _ = callAbiPreservingLr(sprite_anim.func_08013550, 0x08035B93);

    rt.r[0] = rt.r[13] +% 4;
    rt.r[1] = @bitCast(slot_idx);
    _ = callAbiPreservingLr(sprite_anim.func_080135C8, 0x08035B9B);

    const v0 = mem.readU32(rt.r[13] +% 4);
    const v1 = mem.readU32(rt.r[13] +% 8);
    const patched_v1 = (v1 & 0xFFFF_0C00) | 0x80EC;
    rt.r[0] = @bitCast(slot_idx);
    rt.r[1] = v0;
    rt.r[2] = patched_v1;
    _ = callAbiPreservingLr(sprite_anim.func_08013598, 0x08035BB9);
}

/// Spawn map effect marker (`0x08035B18`).
pub fn spawnMapEffectMarker() callconv(.c) void {
    if (!abi.enter(0x08035B18)) return;
    if (comptime hal.config.is_native) {
        spawnMapEffectMarkerNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @truncate(rt.r[2]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            rt.r[2] = types.addr.camera_state_ptr;
            rt.r[9] = rt.r[2];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0xEF, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9F, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = types.addr.map_effect_marker_oam;
            rt.r[2] = types.addr.map_effect_marker_anim;
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xFF);
            if (!abi.call(low_peel_10.func_080133C0, 0x08035B63)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            rt.r[1] = types.addr.proc_table;
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[7]));
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(&rt.r[1], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.sext16(@truncate(rt.r[1])));
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuSub(&rt.r[2], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.sext16(@truncate(rt.r[2])));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x08035B93)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_080135C8, 0x08035B9B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.r[0] = 0xFFFFFC00;
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[3], 0xEC);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            rt.r[3] = 0xFFFF0FFF;
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013598, 0x08035BB9)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

test "encodeScreenEntry packs tile, palette bank, and flip flags" {
    try std.testing.expectEqual(@as(u16, 0x2015), encodeScreenEntry(0x15, 2, 0));
    try std.testing.expectEqual(@as(u16, 0x2415), encodeScreenEntry(0x15, 2, 1));
    try std.testing.expectEqual(@as(u32, 0x0300_48D4), types.addr.ui_dialog_state_ptr);
    try std.testing.expect(@TypeOf(stepBannerBounceInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepBannerBounceOutProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepDayBannerZoomProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepDayBannerFadeInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepCoFadeOutProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepCoFadeInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepDayBannerShrinkProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepDayBannerExpandProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepDayBannerSequenceProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(drawDayBannerDigitsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(destroyProcChild18IfSetNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(isCoStatusProcActiveNative) == fn () u8);
    try std.testing.expect(@TypeOf(stepDebugBattleSettingsProcNative) == fn () void);
    try std.testing.expect(@TypeOf(tickFogDebugMenuProcNative) == fn () void);
    try std.testing.expect(@TypeOf(tickUnitDebugStatusProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initMoveRangeArrowOamProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepMoveRangeArrowOamProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initCameraPanProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepCameraPanProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(focusCursorAndPanCameraNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(initAttackTargetCursorProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepAttackTargetSelectProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepFreeTargetSelectProcNative) == fn () void);
    try std.testing.expect(@TypeOf(isTileInViewportNative) == fn (i32, i32) bool);
    try std.testing.expect(@TypeOf(cycleUnloadDirNextNative) == fn () void);
    try std.testing.expect(@TypeOf(cycleUnloadDirPrevNative) == fn () void);
    try std.testing.expect(@TypeOf(initCargoUnloadDirProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepCargoUnloadDirProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initFundsDeltaTickProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepFundsDeltaTickProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(spawnFundsDeltaTickProcNative) == fn (u16, u16, u32, u8) void);
    try std.testing.expect(@TypeOf(getHudUnitPanelModeAtTileNative) == fn (u8, u8) u8);
    try std.testing.expect(@TypeOf(syncHudCursorTileNative) == fn () void);
    try std.testing.expect(@TypeOf(slideHudPanelLeftNative) == fn () void);
    try std.testing.expect(@TypeOf(slideHudPanelRightNative) == fn () void);
    try std.testing.expect(@TypeOf(updateHudPanelSideNative) == fn () void);
    try std.testing.expect(@TypeOf(drawHudTwoDigitNumberNative) == fn (u16, u16, i16) void);
    try std.testing.expect(@TypeOf(drawHudUnitMiniCardNative) == fn (u16, u16, u16, u16, u8, u8, u8, u16) void);
    try std.testing.expect(@TypeOf(initHudPanelStateNative) == fn () void);
    try std.testing.expect(@TypeOf(drawHudUnitPreviewTextNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(drawHudArmySummaryNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(renderBattleInfoHudNative) == fn () void);
    try std.testing.expect(@TypeOf(enableBattleInfoOverlayNative) == fn () void);
    try std.testing.expect(@TypeOf(drawLinkSyncDebugCountersNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkLobbyCheckerboardBgNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(initLinkLobbyUiScreenNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkLobbyStatusUiProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(drawLinkLobbyPlayerStatusIconsNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(copyFixed16NullTerminatedNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(drawMapLoadingProgressBarProcNative) == fn () void);
    try std.testing.expect(@TypeOf(tickSaveProgressBarProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(tickLinkPaletteFadeOutProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(tickLinkPaletteFadeStepProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(openLinkMapSelectConfirmScreenProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkSlotSlideInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkSlotSlideInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkSlotSlideOutProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkSlotSlideOutProcNative) == fn () void);
    try std.testing.expect(@TypeOf(drawLinkPlayerNameHeaderNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkSlotPageSwitchNative) == fn () void);
    try std.testing.expect(@TypeOf(renderLinkSlotPanelNative) == fn () void);
    try std.testing.expect(@TypeOf(openLinkPlayerListScreenProcNative) == fn () void);
    try std.testing.expect(@TypeOf(handleLinkSlotConfirmProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initRainWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(stepRainWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(initSnowWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(stepSnowWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(stepActiveWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(spawnMapAnimSlotProcNative) == fn (u16, u16, u8) void);
    try std.testing.expect(@TypeOf(panCameraToPixelPosNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(updateUnitAnimSlotVisibilityNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(spawnMapEffectMarkerNative) == fn (i16, i16, u16) void);
}
