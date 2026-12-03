//! Lifted Advance Wars entity/unit overlay, palette & badge helpers (`0x08019970..0x08021DF8`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("../legacy/low_peel_1.zig");
const low_peel_10 = @import("../legacy/low_peel_10.zig");
const low_peel_11 = @import("../legacy/low_peel_11.zig");
const low_peel_12 = @import("../legacy/low_peel_12.zig");
const low_peel_16 = @import("../legacy/low_peel_16.zig");
const low_peel_18 = @import("../legacy/low_peel_18.zig");
const low_peel_3 = @import("../legacy/low_peel_3.zig");
const low_peel_4 = @import("../legacy/low_peel_4.zig");
const low_peel_6 = @import("../legacy/low_peel_6.zig");
const low_peel_8 = @import("../legacy/low_peel_8.zig");
const low_peel_9 = @import("../legacy/low_peel_9.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const tail_low = @import("../legacy/tail_low.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const turn = @import("../turn.zig");

const facade = @import("../unit.zig");


pub fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}


pub fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}


pub fn stmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs) |r| {
        abi.write32(addr, rt.r[r]);
        addr +%= 4;
    }
    rt.r[base] = addr;
}


pub fn ldmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(addr) else rt.bus_read32s(addr);
        addr +%= 4;
    }
    rt.r[base] = addr;
}


pub fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}


pub fn spawnProcDefZero(comptime def_pool_ref: u32, comptime ret_addr: u32) bool {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_pool_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.func_0801320C, ret_addr)) return false;
    return true;
}


pub fn spawnProc131E0Zero(comptime def_pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_pool_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.func_080131E0, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn runScript18400FromPool(comptime def_pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_pool_ref);
    if (!abi.call(state.legacy_wrap.func_08018400, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn popReturnR1Unit() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn adjustMapFocusMetric(
    comptime tbl_ref: u32,
    comptime idx_ref: u32,
    comptime cam_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) void {
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tbl = abi.read32(tbl_ref);
    const slot_idx: i32 = abi.signExtend16(abi.read16(abi.read32(idx_ref)));
    const slot_off: u32 = @bitCast((slot_idx *% 3) << 5);
    const saved = abi.read32(slot_off +% tbl +% 0x18);
    rt.r[4] = saved;
    rt.r[0] = saved;
    if (!abi.call(facade.legacy_wrap.func_08028D64, ret1)) return;

    abi.fetches(17);
    const diff = saved -% abi.read32(abi.read32(cam_ref));
    rt.r[4] = diff;
    var scaled = (diff << 2) +% diff;
    scaled +%= scaled << 4;
    scaled +%= scaled << 8;
    scaled +%= scaled << 16;
    const neg_scaled = 0 -% scaled;
    const res: u32 = @bitCast(@as(i32, @bitCast(neg_scaled)) >> 2);
    abi.setRegNz(&rt.r[0], res);
    if (!abi.call(facade.actions.destroyUnitAndCargo, ret2)) return;

    abi.fetches(4);
    if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, ret3)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn spawnUnitAnimEffect(
    comptime tbl_ref: u32,
    comptime obj_ref: u32,
    init_mode: u32,
    scale_x: u32,
    tile_ref: u32,
    oam_layer: u32,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
    comptime r3: u32,
    comptime r4: u32,
) void {
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const px = rt.r[0] & 0xFFFF;
    const py = rt.r[1] & 0xFFFF;
    rt.r[5] = px;
    rt.r[6] = py;
    abi.write32(rt.r[13], 0);
    rt.r[0] = abi.read32(tbl_ref);
    rt.r[2] = abi.read32(obj_ref);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[3], init_mode);
    if (!abi.call(proc.func_080133C0, r0)) return;

    abi.fetches(8);
    const slot_id: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    rt.r[4] = slot_id;
    rt.updateNz(slot_id);
    abi.copyRegFlags(&rt.r[0], slot_id);
    if (!abi.call(proc.func_080147B8, r1)) return;

    abi.fetches(if (scale_x >= 0x100) 8 else 7);
    abi.copyRegFlags(&rt.r[0], slot_id);
    abi.setRegNz(&rt.r[1], scale_x);
    abi.setRegNz(&rt.r[2], 0x10);
    if (!abi.call(sprite_anim.func_080137E4, r2)) return;

    abi.fetches(11);
    rt.r[5] = @bitCast(abi.signExtend16(@truncate(px)));
    rt.r[6] = @bitCast(abi.signExtend16(@truncate(py)));
    abi.copyRegFlags(&rt.r[0], slot_id);
    rt.r[1] = rt.r[5];
    rt.r[2] = rt.r[6];
    if (!abi.call(sprite_anim.func_08013550, r3)) return;

    abi.fetches(7);
    abi.copyRegFlags(&rt.r[0], slot_id);
    rt.r[1] = abi.read32(tile_ref);
    abi.setRegNz(&rt.r[2], oam_layer);
    if (!abi.call(proc.func_0801381C, r4)) return;

    abi.fetches(7);
    abi.copyRegFlags(&rt.r[0], slot_id);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnR1Unit();
}


pub fn drawEntityPairMarker(unit_ptr: u32, hdr_base: u32, tile_off: u32, ret_addr: u32) bool {
    const oam_base = rt.r[13] +% 8;
    const idx_val: u32 = @bitCast(abi.signExtend16(abi.read16(hdr_base +% tile_off)));
    const tile_bits = ((idx_val << 2) +% abi.read32(0x0802CD24)) & abi.read32(0x0802CD28);
    const new_oam4 = (abi.read32(0x0802CD2C) & abi.read16(oam_base +% 4)) | tile_bits;
    abi.write16(oam_base +% 4, @truncate(new_oam4));
    abi.write8(oam_base +% 5, @truncate((@as(u32, abi.read8(oam_base +% 5)) & 0xF) | 0x20));

    const cam = abi.read32(abi.read32(0x0802CD30));
    const sx = (((@as(u32, abi.read8(unit_ptr +% 2)) << 1) +% 1) << 3) -% @as(u32, @bitCast(abi.signExtend16(abi.read16(cam +% 4))));
    const sy = (@as(u32, abi.read8(unit_ptr +% 3)) << 4) -% @as(u32, @bitCast(abi.signExtend16(abi.read16(cam +% 6))));
    abi.write32(rt.r[13] +% 4, 0);
    abi.write32(rt.r[13] +% 0, abi.read32(rt.r[13] +% 0xC));
    rt.r[0] = sx;
    rt.r[1] = sy;
    rt.r[2] = abi.read32(0x0802CD34);
    rt.r[3] = abi.read32(rt.r[13] +% 8);
    return abi.call(sprite_anim.func_080157E4, ret_addr);
}


pub fn lookupCoUnitTilePtr(
    slot_id: u32,
    co_tbl_pool: u32,
    co_meta_pool: u32,
    tile_tbl_pool: u32,
) u32 {
    const slot_base = abi.read32(co_tbl_pool) +% 2 +% (slot_id << 4);
    const co_idx = abi.read16(slot_base);
    const co_entry = (@as(u32, co_idx) *% 20) +% abi.read32(co_meta_pool);
    const row = abi.read16(co_entry +% 2);
    const entry_addr = (slot_id << 1) +% (@as(u32, row) << 1) +% abi.read32(tile_tbl_pool);
    return abi.read16(entry_addr);
}


pub fn uploadUnitCardTiles(
    pools: [5]u32,
    mode: enum { full_portrait, badge_icon, mini_icon },

    dma_len: u32,
    ret_addr: u32,
) void {
    abi.fetches(if (mode == .mini_icon) 54 else 61);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (mode != .mini_icon) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[8]);
    }

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const tile_off = switch (mode) {
        .full_portrait => (((rt.r[2] & 0xFFFF) *% 9) << 23) >> 16,
        .badge_icon => ((rt.r[2] << 24) +% (@as(u32, 0xB4) << 22)) >> 16,
        .mini_icon => (rt.r[2] << 25) >> 16,
    };

    const co_idx = abi.read16((a0 << 4) +% abi.read32(pools[0]) +% 2);
    const co_param = abi.read16((@as(u32, co_idx) *% 20) +% abi.read32(pools[1]) +% 0x12);
    const extra: u32 = if (mode == .badge_icon) 0x28 else 0;
    const dst_off = (((a0 << 8) +% (@as(u32, co_param) *% a1) +% extra) << 21) >> 16;

    const map_idx = abi.read8((a1 *% 0x24) +% (a0 *% 0xB4) +% abi.read32(pools[3]));
    const frame = abi.read16((@as(u32, map_idx) << 1) +% abi.read32(pools[2]));
    const base_ptr = abi.read32((@as(u32, frame) << 2) +% (a0 << 5) +% abi.read32(pools[4]) +% 0x18);

    rt.r[0] = base_ptr +% tile_off;
    rt.r[1] = dst_off +% abi.read32(pools[4] + 4);
    rt.r[2] = dma_len;
    if (!abi.call(dma.enqueueOrCopyVblank, ret_addr)) return;

    abi.fetches(if (mode == .mini_icon) 5 else 7);
    if (mode != .mini_icon) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
    }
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


pub fn finishStackWindow12AndSetFlag(flag_pool: u32) void {
    abi.fetches(9);
    abi.write16(abi.read32(flag_pool), 1);
    rt.r[13] +%= 0xC;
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


pub const UnitDetailRowCfg = struct {
    x_pool: u32,
    lut_pool: u32,
    state_pool: u32,
    pal_pool: u32,
    tile_pool: u32,
    flag_pool: u32,
    state_off: u32,
    lut_x_off: u32,
    pal_off: u32,
    x_mul2_add1: bool,
    step0_is_offset8: bool,
    ret_addrs: [16]u32,
};


pub fn drawUnitDetailRowPairs(comptime cfg: UnitDetailRowCfg) void {
    abi.fetches(if (cfg.step0_is_offset8) 46 else 42);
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
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r10);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const a0 = rt.r[0] & 0xFFFF;
    const base_slot: u32 = if (cfg.step0_is_offset8)
        (((a0 >> 1) << 4) +% 8) & 0xFFFF
    else
        ((a0 >> 1) & 0xFFF) << 4;

    const x_base = abi.read32(cfg.x_pool);
    const lut_base = abi.read32(cfg.lut_pool);
    const state_val = abi.read16(abi.read32(cfg.state_pool) +% cfg.state_off);
    const lut_idx = abi.read16(lut_base +% (state_val *% 20) +% cfg.lut_x_off);
    var cur_x: u32 = abi.read16(x_base +% (lut_idx << 2) +% @as(u32, if (cfg.x_mul2_add1) 2 else 0));
    const pal: u32 = abi.read16(abi.read32(cfg.pal_pool) +% cfg.pal_off);
    const tile_base = abi.read32(cfg.tile_pool);

    inline for (0..8) |iter| {
        if (iter == 1) abi.fetches(18);
        if (iter >= 2 and iter <= 6) abi.fetches(19);
        if (iter == 7) abi.fetches(18);
        const slot_idx: u32 = if (iter == 0) base_slot else ((base_slot +% @as(u32, @intCast(iter))) & 0xFFFF);
        if (iter > 0) cur_x = (cur_x +% 1) & 0xFFFF;
        const tile_ptr = tile_base +% (slot_idx << 1);
        const flag: u32 = if (cfg.step0_is_offset8)
            (if (iter < 7) 1 else 0)
        else
            (if (iter == 0) 1 else 0);

        rt.r[0] = (abi.read16(tile_ptr) +% 0xDC) & 0xFFFF;
        rt.r[1] = cur_x;
        rt.r[2] = pal;
        rt.r[3] = flag;
        if (!abi.call(ui.legacy_wrap_1.func_0805E908, cfg.ret_addrs[iter * 2])) return;

        abi.fetches(14);
        rt.r[0] = (abi.read16(tile_ptr) +% 0xE5) & 0xFFFF;
        rt.r[1] = (cur_x +% 0x20) & 0xFFFF;
        rt.r[2] = pal;
        rt.r[3] = flag;
        if (!abi.call(ui.legacy_wrap_1.func_0805E908, cfg.ret_addrs[iter * 2 + 1])) return;
    }

    abi.fetches(12);
    abi.write16(abi.read32(cfg.flag_pool), 1);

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
    abi.popReturn();
}


pub fn joinUnitDispHp(hp7: u32) u32 {
    if (hp7 == 0) return 0;
    return @as(u32, @intCast(@divTrunc(@as(i32, @intCast(hp7)) - 1, 10) + 1));
}


pub inline fn unitIdAtMoveTarget() u8 {
    const ws = mem.cameraStateAddr();
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    return mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row_off) +% tx));
}
