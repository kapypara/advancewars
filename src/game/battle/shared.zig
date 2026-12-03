//! Lifted Advance Wars battle damage computation, combat overlays & turn phase helpers (`0x08022220..0x0802C4B4`).

const std = @import("std");
const scene = @import("scene.zig");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("../legacy/low_peel_1.zig");
const low_peel_10 = @import("../legacy/low_peel_10.zig");
const low_peel_11 = @import("../legacy/low_peel_11.zig");
const low_peel_12 = @import("../legacy/low_peel_12.zig");
const low_peel_13 = @import("../legacy/low_peel_13.zig");
const low_peel_15 = @import("../legacy/low_peel_15.zig");
const low_peel_16 = @import("../legacy/low_peel_16.zig");
const low_peel_17 = @import("../legacy/low_peel_17.zig");
const low_peel_18 = @import("../legacy/low_peel_18.zig");
const low_peel_2 = @import("../legacy/low_peel_2.zig");
const low_peel_3 = @import("../legacy/low_peel_3.zig");
const low_peel_4 = @import("../legacy/low_peel_4.zig");
const low_peel_5 = @import("../legacy/low_peel_5.zig");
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
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

const facade = @import("../battle.zig");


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


pub fn scaleWeaponBaseByCo(base_val: u32, atk_army: u16, atk_type: u8, def_army: u16, def_type: u8) u16 {
    const atk_off = co.armyCoTableOffsetNative(atk_army);
    const atk_unit_pct: i32 = mem.readU8(co.unitModifierPtrNative(atk_army, atk_type) +% types.CoPower.mod_attack_pct_off);
    const step1 = @divTrunc(atk_unit_pct *% @as(i32, @intCast(base_val)), 100);
    const atk_global_pct: i32 = mem.readU8(
        types.addr.co_data_table +% atk_off.co_off +% atk_off.active_off +% types.CoPower.global_attack_off,
    );
    const step2: i32 = @as(u16, @truncate(@as(u32, @bitCast(@divTrunc(atk_global_pct *% step1, 100)))));

    const def_off = co.armyCoTableOffsetNative(def_army);
    const def_global_pct: i32 = mem.readU8(
        types.addr.co_data_table +% def_off.co_off +% def_off.active_off +% types.CoPower.global_defense_off,
    );
    const def_unit_pct: i32 = mem.readU8(co.unitModifierPtrNative(def_army, def_type) +% types.CoPower.mod_defense_pct_off);
    const def_combined = @divTrunc(def_unit_pct *% def_global_pct, 100);
    return @truncate(@as(u32, @bitCast(@divTrunc(def_combined *% step2, 100))));
}


pub fn computePrimaryWeaponDamage(def_unit: u32, atk_army: u16, def_army: u16, atk_type: u8, def_type: u8) u32 {
    const is_submerged = (mem.readU8(def_unit +% 1) & types.UnitRecord.status_submerged_mask) != 0;
    const pri_base: u32 = if (is_submerged)
        mem.readU8(types.addr.submerged_damage_table +% (@as(u32, atk_type) -% 1))
    else
        mem.readU8(
            types.addr.primary_damage_table +% ((@as(u32, atk_type) -% 1) *% types.damage_table_stride) +% (@as(u32, def_type) -% 1),
        );
    if (pri_base == 0) return 0;
    return scaleWeaponBaseByCo(pri_base, atk_army, atk_type, def_army, def_type);
}


pub fn callWith26C88Arg(comptime flag: u8, comptime tbl_off: u32, comptime state_ref: u32, comptime tbl_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(12);
    abi.pushLr();
    const state = abi.read32(state_ref);
    abi.write8(state, flag);
    const val: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(tbl_ref) +% tbl_off)));
    abi.write32(state +% 4, val);
    rt.r[0] = val;
    rt.r[1] = state;
    rt.r[2] = tbl_off;
    if (!abi.call(facade.damage.setupBattlePreview, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn call2C368WithId(comptime id: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], id);
    if (!abi.call(facade.combat_flow.spawnMapBattleOutcomeSprite, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn call2E508WithPool(comptime pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(pool_ref);
    if (!abi.call(facade.legacy_wrap.func_0802E508, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn writeArg1Byte19608AndThen(
    comptime pool_ref: u32,
    comptime ret1: u32,
    comptime next_fn: fn () callconv(.c) void,
    comptime ret2: u32,
) void {
    abi.fetches(9);
    abi.pushLr();
    const val = rt.r[1] & 0xFF;
    rt.updateNz(val);
    rt.r[1] = val;
    rt.r[0] = abi.read32(pool_ref);
    abi.write32(rt.r[0], val);
    if (!abi.call(proc.func_08019608, ret1)) return;
    abi.fetches(4);
    if (!abi.call(next_fn, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn runBattleAction19A1C(comptime next_fn: fn () callconv(.c) void, comptime r0: u32, comptime r1: u32, comptime r2: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state_mod.legacy_wrap.func_08019A1C, r0)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08019608, r1)) return;
    abi.fetches(4);
    if (!abi.call(next_fn, r2)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn popReturnR1Battle() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn enterBattleSubmenu(
    comptime flag_ref: u32,
    comptime tail_proc_ref: u32,
    comptime tail_fn: ?fn () callconv(.c) void,
    comptime r1: u32,
    comptime r2: u32,
    comptime r3: u32,
    comptime r4: u32,
) void {
    abi.fetches(9);
    abi.pushLr();
    const val = rt.r[1] & 0xFF;
    rt.updateNz(val);
    abi.write32(abi.read32(flag_ref), val);
    if (!abi.call(state_mod.legacy_wrap.func_08019A1C, r1)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08019608, r2)) return;
    abi.fetches(4);
    if (!abi.call(turn.missions.enterTurnPhase17, r3)) return;
    if (tail_fn) |fn_ptr| {
        abi.fetches(4);
        if (!abi.call(fn_ptr, r4)) return;
    } else {
        abi.fetches(6);
        rt.r[0] = abi.read32(tail_proc_ref);
        abi.setRegNz(&rt.r[1], 0);
        if (!abi.call(proc.func_0801320C, r4)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}


pub inline fn packOamFlipFlag(slot: u32, cur_oam3: u8) u8 {
    const bit: u8 = @truncate(((slot ^ 1) & 1) << 4);
    return (cur_oam3 & @as(u8, 0xEF)) | bit;
}


pub inline fn packOamHighTileBits(val: u32, cur_oam5: u8) u8 {
    return (cur_oam5 & 0x0F) | @as(u8, @truncate((val << 4) & 0xF0));
}


pub inline fn packOamPrioBits(prio: u32, cur_oam5: u8) u8 {
    return (cur_oam5 & @as(u8, 0xF3)) | @as(u8, @truncate((prio & 3) << 2));
}


pub fn popCalleeRegs(comptime has_r7: bool, comptime high_regs: u8) void {
    if (high_regs == 1) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
    } else if (high_regs == 2) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[4] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
        rt.r[9] = rt.r[4];
    } else if (high_regs == 3) {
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
    if (has_r7) {
        rt.r[7] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
}


pub const CombatPortraitOamCfg = struct {
    slot_pool: u32,
    anim_pool: u32,
    side_pool: u32,
    other_pool: u32,
    pal_tbl_pool: u32,
    tile_mask_pool: u32,
    oam4_mask_pool: u32,
    prio_tbl_pool: u32,
    prio_idx_pool: u32,
    pos_tbl_pool: u32,
    end_arg_pool: u32,
    tile_add: u32,
    ret_get: u32,
    ret_set_oam: u32,
    ret_set_pos: u32,
    ret_end: u32,
};


pub fn initCombatPortraitOam(comptime cfg: CombatPortraitOamCfg) void {
    abi.fetches(13);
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

    const slot_ref = abi.read32(cfg.slot_pool);
    const oam_buf = rt.r[13];
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = oam_buf;
    if (!abi.call(sprite_anim.func_080135FC, cfg.ret_get)) return;

    abi.fetches(104);
    const anim_base = abi.read32(cfg.anim_pool);
    const side_ref = abi.read32(cfg.side_pool);
    const other_ref = abi.read32(cfg.other_pool);
    const slot_sx: u32 = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    const anim_off = anim_base +% (slot_sx *% 0x60);
    abi.write32(anim_off +% 0x28, 0);
    abi.write32(anim_off +% 0x2C, 0);
    abi.write32(anim_off +% 0x30, abi.read16(side_ref));
    abi.write32(anim_off +% 0x34, abi.read16(other_ref));

    const side = abi.read16(side_ref);
    abi.write8(oam_buf +% 3, packOamFlipFlag(side, abi.read8(oam_buf +% 3)));
    const pal_idx = abi.read16(abi.read32(cfg.pal_tbl_pool) +% (@as(u32, side) *% 6));
    abi.write8(oam_buf +% 5, packOamHighTileBits(pal_idx, abi.read8(oam_buf +% 5)));

    const tile_bits = ((@as(u32, side) << 8) +% cfg.tile_add) & abi.read32(cfg.tile_mask_pool);
    const cur_oam4 = abi.read16(oam_buf +% 4);
    abi.write16(oam_buf +% 4, @truncate((cur_oam4 & abi.read32(cfg.oam4_mask_pool)) | tile_bits));

    const other_idx = abi.read16(abi.read32(cfg.prio_idx_pool));
    const prio = abi.read16(abi.read32(cfg.prio_tbl_pool) +% ((side ^ other_idx) << 1));
    abi.write8(oam_buf +% 5, packOamPrioBits(prio, abi.read8(oam_buf +% 5)));

    rt.r[0] = slot_sx;
    rt.r[1] = abi.read32(oam_buf);
    rt.r[2] = abi.read32(oam_buf +% 4);
    if (!abi.call(sprite_anim.func_08013598, cfg.ret_set_oam)) return;

    abi.fetches(23);
    const pos_tbl = abi.read32(cfg.pos_tbl_pool);
    const entry_off = (abi.read16(other_ref) *% 0x24) +% (abi.read16(side_ref) *% 0xB4);
    const entry = pos_tbl +% entry_off;
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(entry +% 8)));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(entry +% 0xA)));
    if (!abi.call(sprite_anim.func_08013550, cfg.ret_set_pos)) return;

    abi.fetches(7);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = abi.read32(cfg.end_arg_pool);
    if (!abi.call(sprite_anim.func_080138CC, cfg.ret_end)) return;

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


pub const CombatStatIconOamCfg = struct {
    anim_pool: u32,
    slot_pool: u32,
    stat_pool: u32,
    pal_tbl_pool: u32,
    ret_sub: u32,
    ret_get: u32,
    ret_set: u32,
};


pub fn initCombatStatIconOam(comptime cfg: CombatStatIconOamCfg) void {
    abi.fetches(24);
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

    const anim_base = abi.read32(cfg.anim_pool);
    const slot_ref = abi.read32(cfg.slot_pool);
    const slot_sx: u32 = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    const a_off = slot_sx *% 0x60;
    const v0 = abi.read16(anim_base +% a_off +% 0x30);
    const v1 = abi.read16(anim_base +% a_off +% 0x34);
    rt.r[0] = v0;
    rt.r[1] = v1;
    if (!abi.call(ui.legacy_wrap_2.func_08054BA8, cfg.ret_sub)) return;

    abi.fetches(8);
    const oam_buf = rt.r[13];
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = oam_buf;
    if (!abi.call(sprite_anim.func_080135FC, cfg.ret_get)) return;

    abi.fetches(39);
    const stat_base = abi.read32(cfg.stat_pool) +% (v0 *% 0x90) +% (v1 << 1);
    const s0 = abi.read16(stat_base +% 0x26);
    const s1 = abi.read16(stat_base +% 0x30);
    const shifted: u32 = @bitCast(@as(i32, @bitCast((@as(u32, s0) +% s1) << 16)) >> 15);
    const pal = abi.read16(abi.read32(cfg.pal_tbl_pool) +% shifted +% (v0 *% 12));
    abi.write8(oam_buf +% 5, packOamHighTileBits(pal, abi.read8(oam_buf +% 5)));

    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = abi.read32(oam_buf);
    rt.r[2] = abi.read32(oam_buf +% 4);
    if (!abi.call(sprite_anim.func_08013598, cfg.ret_set)) return;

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


pub const CombatHudBadgeOamCfg = struct {
    clear_zero_fields: bool,
    slot_pool: u32,
    anim_pool: u32,
    side_pool: u32,
    other_pool: u32,
    pal_tbl_pool: u32,
    tile_mask_pool: u32,
    oam4_mask_pool: u32,
    prio_tbl_pool: u32,
    prio_idx_pool: u32,
    end_arg_pool: u32 = 0,
    tile_add: u32,
    ret_get: u32,
    ret_set: u32,
    ret_end: u32 = 0,
};


pub fn initCombatHudBadgeOam(comptime cfg: CombatHudBadgeOamCfg) void {
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const slot_ref = abi.read32(cfg.slot_pool);
    const oam_buf = rt.r[13];
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = oam_buf;
    if (!abi.call(sprite_anim.func_080135FC, cfg.ret_get)) return;

    abi.fetches(if (cfg.clear_zero_fields) 103 else 83);
    const anim_base = abi.read32(cfg.anim_pool);
    const side_ref = abi.read32(cfg.side_pool);
    const other_ref = abi.read32(cfg.other_pool);
    const slot_sx: u32 = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    const a_off = slot_sx *% 0x60;
    if (cfg.clear_zero_fields) {
        abi.write32(anim_base +% a_off +% 0x28, 0);
        abi.write32(anim_base +% a_off +% 0x2C, 0);
    }
    abi.write32(anim_base +% a_off +% 0x30, abi.read16(side_ref));
    abi.write32(anim_base +% a_off +% 0x34, abi.read16(other_ref));

    const side = abi.read16(side_ref);
    abi.write8(oam_buf +% 3, packOamFlipFlag(side, abi.read8(oam_buf +% 3)));
    const pal_idx = abi.read16(abi.read32(cfg.pal_tbl_pool) +% (@as(u32, side) *% 6));
    abi.write8(oam_buf +% 5, packOamHighTileBits(pal_idx, abi.read8(oam_buf +% 5)));

    const tile_bits = ((@as(u32, side) << 8) +% cfg.tile_add) & abi.read32(cfg.tile_mask_pool);
    const cur_oam4 = abi.read16(oam_buf +% 4);
    abi.write16(oam_buf +% 4, @truncate((cur_oam4 & abi.read32(cfg.oam4_mask_pool)) | tile_bits));

    const other_idx = abi.read16(abi.read32(cfg.prio_idx_pool));
    const prio = abi.read16(abi.read32(cfg.prio_tbl_pool) +% ((side ^ other_idx) << 1));
    abi.write8(oam_buf +% 5, packOamPrioBits(prio, abi.read8(oam_buf +% 5)));

    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = abi.read32(oam_buf);
    rt.r[2] = abi.read32(oam_buf +% 4);
    if (!abi.call(sprite_anim.func_08013598, cfg.ret_set)) return;

    if (cfg.ret_end != 0) {
        abi.fetches(7);
        rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
        rt.r[1] = abi.read32(cfg.end_arg_pool);
        if (!abi.call(sprite_anim.func_080138CC, cfg.ret_end)) return;
    }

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


pub const CombatUnitPanelCfg = struct {
    xor_prio: bool,
    slot_pool: u32,
    anim_pool: u32,
    unit_idx_pool: u32,
    other_idx_pool: u32,
    pal_tbl_pool: u32,
    tile_mask_pool: u32,
    oam4_mask_pool: u32,
    prio_tbl_pool: u32,
    prio_ref_pool: u32,
    anim_ptr_tbl_pool: u32,
    unit_arr_pool: u32,
    lookup0_pool: u32,
    lookup1_pool: u32,
    pos_tbl_pool: u32,
    off_x_tbl_pool: u32,
    off_y_tbl_pool: u32,
    end_tbl_pool: u32,
    ret_get: u32,
    ret_set_anim: u32,
    ret_set_oam: u32,
    ret_set_pos: u32,
    ret_end: u32,
};


pub fn initCombatUnitPanelSprites(comptime cfg: CombatUnitPanelCfg) void {
    abi.fetches(16);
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
    rt.r[13] -%= 0xC;

    const slot_ref = abi.read32(cfg.slot_pool);
    const oam_buf = rt.r[13];
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = oam_buf;
    if (!abi.call(sprite_anim.func_080135FC, cfg.ret_get)) return;

    abi.fetches(if (cfg.xor_prio) 191 else 190);
    const anim_base = abi.read32(cfg.anim_pool);
    const unit_ref = abi.read32(cfg.unit_idx_pool);
    const other_ref = abi.read32(cfg.other_idx_pool);
    const slot_sx: u32 = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    const a_off = slot_sx *% 0x60;
    abi.write32(anim_base +% a_off +% 0x2C, 0);
    abi.write32(anim_base +% a_off +% 0x30, abi.read16(unit_ref));
    abi.write32(anim_base +% a_off +% 0x34, abi.read16(other_ref));

    const u_idx = abi.read16(unit_ref);
    abi.write8(oam_buf +% 3, packOamFlipFlag(u_idx, abi.read8(oam_buf +% 3)));
    const pal = abi.read16(abi.read32(cfg.pal_tbl_pool) +% (@as(u32, u_idx) *% 6));
    abi.write8(oam_buf +% 5, packOamHighTileBits(pal, abi.read8(oam_buf +% 5)));

    const tile_bits = (@as(u32, u_idx) << 8) & abi.read32(cfg.tile_mask_pool);
    abi.write16(oam_buf +% 4, @truncate((abi.read16(oam_buf +% 4) & abi.read32(cfg.oam4_mask_pool)) | tile_bits));

    const prio_ref = abi.read16(abi.read32(cfg.prio_ref_pool));
    const prio_idx = if (cfg.xor_prio) (prio_ref ^ u_idx) << 1 else (prio_ref +% (u_idx << 1)) << 1;
    const prio = abi.read16(abi.read32(cfg.prio_tbl_pool) +% prio_idx);
    abi.write8(oam_buf +% 5, packOamPrioBits(prio, abi.read8(oam_buf +% 5)));

    const unit_arr = abi.read32(cfg.unit_arr_pool);
    const arr_off = @as(u32, u_idx) << 4;
    const sub0 = abi.read16(unit_arr +% arr_off +% 6);
    const sub1 = abi.read16(unit_arr +% arr_off +% abi.read32(cfg.lookup1_pool));
    const sub1_tbl = abi.read16(abi.read32(cfg.lookup0_pool) +% (sub1 *% 20));
    const anim_ptr_tbl = abi.read32(cfg.anim_ptr_tbl_pool) +% (((sub0 *% 0x18) +% sub1_tbl) << 2);
    const anim_ptr = abi.read32(anim_ptr_tbl);

    const pos_tbl = abi.read32(cfg.pos_tbl_pool);
    const o_idx = abi.read16(other_ref);
    const p_entry = pos_tbl +% (o_idx *% 0x24) +% (u_idx *% 0xB4);
    const src_a_off = ((u_idx *% 5) +% o_idx) << 2;
    abi.write16(p_entry +% 4, abi.read16(anim_ptr +% src_a_off));
    abi.write16(p_entry +% 8, abi.read16(p_entry +% 4));
    abi.write16(p_entry +% 6, abi.read16(anim_ptr +% src_a_off +% 2));
    abi.write16(p_entry +% 0xA, abi.read16(p_entry +% 6));
    abi.write16(p_entry +% 0x1E, 0);

    rt.r[0] = u_idx;
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(scene.func_08052C3C, cfg.ret_set_anim)) return;

    abi.fetches(9);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = abi.read32(oam_buf);
    rt.r[2] = abi.read32(oam_buf +% 4);
    if (!abi.call(sprite_anim.func_08013598, cfg.ret_set_oam)) return;

    abi.fetches(37);
    const u_idx2 = abi.read16(unit_ref);
    const off_x_ptr = abi.read32(abi.read32(cfg.off_x_tbl_pool) +% (@as(u32, u_idx2) << 2));
    const off_y_ptr = abi.read32(abi.read32(cfg.off_y_tbl_pool) +% (@as(u32, u_idx2) << 2));
    const p_entry2 = pos_tbl +% (abi.read16(other_ref) *% 0x24) +% (u_idx2 *% 0xB4);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(p_entry2 +% 8) -% abi.read16(off_x_ptr)));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(p_entry2 +% 0xA) -% abi.read16(off_y_ptr)));
    if (!abi.call(sprite_anim.func_08013550, cfg.ret_set_pos)) return;

    abi.fetches(29);
    const u_idx3 = abi.read16(unit_ref);
    const arr_off3 = @as(u32, u_idx3) << 4;
    const s3 = abi.read16(unit_arr +% arr_off3 +% 4);
    const s4 = abi.read16(unit_arr +% arr_off3 +% abi.read32(cfg.lookup1_pool));
    const end_idx = (s4 *% 9) +% (s3 *% 3);
    const end_base = abi.read32(cfg.end_tbl_pool) +% 8;
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = abi.read32(end_base +% (end_idx << 2));
    if (!abi.call(sprite_anim.func_080138CC, cfg.ret_end)) return;

    abi.fetches(10);
    rt.r[13] +%= 0xC;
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


pub const CombatGaugeHudCfg = struct {
    clear_zero28: bool,
    pal_tbl_mode: bool,
    pre_hook_9d30: bool,
    has_unit_arr4: bool,
    prio_bit: u8,
    slot_pool: u32,
    anim_pool: u32,
    side_pool: u32,
    other_pool: u32,
    pal_tbl_pool: u32 = 0,
    tbl6c_pool: u32,
    tile_mask_pool: u32,
    oam4_mask_pool: u32,
    pos_tbl_pool: u32,
    off_tbl_pool: u32,
    arr_off_pool: u32 = 0,
    arr_base_pool: u32 = 0,
    ret_get: u32,
    ret_hook: u32 = 0,
    ret_set_oam: u32,
    ret_hud: u32,
};


pub fn initCombatGaugeHud(comptime cfg: CombatGaugeHudCfg) void {
    abi.fetches(16);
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

    const slot_ref = abi.read32(cfg.slot_pool);
    const oam_buf = rt.r[13];
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = oam_buf;
    if (!abi.call(sprite_anim.func_080135FC, cfg.ret_get)) return;

    abi.fetches(if (cfg.pre_hook_9d30) 115 else if (cfg.pal_tbl_mode) 150 else if (cfg.clear_zero28) 137 else 131);
    const anim_base = abi.read32(cfg.anim_pool);
    const side_ref = abi.read32(cfg.side_pool);
    const other_ref = abi.read32(cfg.other_pool);
    const slot_sx: u32 = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    const a_off = slot_sx *% 0x60;
    if (cfg.clear_zero28) abi.write32(anim_base +% a_off +% 0x28, 0);
    abi.write32(anim_base +% a_off +% 0x30, abi.read16(side_ref));
    abi.write32(anim_base +% a_off +% 0x34, abi.read16(other_ref));

    if (cfg.pal_tbl_mode) {
        const pal = abi.read16(abi.read32(cfg.pal_tbl_pool) +% ((abi.read16(other_ref) *% 2 +% abi.read16(side_ref)) << 1));
        abi.write8(oam_buf +% 5, packOamHighTileBits(pal, abi.read8(oam_buf +% 5)));
    } else {
        abi.write8(oam_buf +% 5, (abi.read8(oam_buf +% 5) & 0x0F) | 0x80);
    }

    const side = abi.read16(side_ref);
    const tbl6c = abi.read32(cfg.tbl6c_pool);
    const tbl_side_off = @as(u32, side) *% 0x6C;
    const sub_idx = abi.read16(tbl6c +% tbl_side_off +% 0x2E);
    const tile_word = abi.read16(tbl6c +% tbl_side_off +% 0x3A +% (@as(u32, sub_idx) << 1));
    const tile_bits = tile_word & abi.read32(cfg.tile_mask_pool);
    abi.write16(oam_buf +% 4, @truncate((abi.read16(oam_buf +% 4) & abi.read32(cfg.oam4_mask_pool)) | tile_bits));
    abi.write8(oam_buf +% 5, (abi.read8(oam_buf +% 5) & @as(u8, 0xF3)) | cfg.prio_bit);

    const other = abi.read16(other_ref);
    const pos_base = abi.read32(cfg.pos_tbl_pool) +% (other *% 0x24) +% (@as(u32, side) *% 0xB4);
    const off_tbl = abi.read32(cfg.off_tbl_pool);
    const unit_sub = abi.read16(tbl6c +% tbl_side_off +% 0x30 +% (@as(u32, other) << 1));
    const unit_sub28 = @as(u32, unit_sub) *% 28;
    const x_base = (abi.read16(pos_base +% 8) +% abi.read16(off_tbl +% (side << 1) +% unit_sub28 +% 2)) & 0xFFFF;
    const y_base = (abi.read16(pos_base +% 0xA) +% abi.read16(off_tbl +% unit_sub28 +% 6)) & 0xFFFF;

    var hud_x = x_base;
    var hud_y = y_base;
    if (cfg.has_unit_arr4) {
        const unit_arr4 = abi.read32(cfg.arr_off_pool);
        const side_arr = abi.read32(cfg.arr_base_pool);
        const sub_w = abi.read16(side_arr +% (@as(u32, side) << 4) +% 2);
        const sub_off = @as(u32, sub_w) *% 24;
        const arr_x = abi.read16(unit_arr4 +% (side << 1) +% (other << 3) +% sub_off);
        const arr_y = abi.read16(unit_arr4 +% (other << 3) +% sub_off +% 4);
        hud_x = (hud_x +% arr_x) & 0xFFFF;
        hud_y = (hud_y +% arr_y) & 0xFFFF;
    }

    if (cfg.pre_hook_9d30) {
        rt.r[0] = hud_x;
        rt.r[1] = hud_y;
        abi.setRegNz(&rt.r[2], 0);
        if (!abi.call(scene.func_08059D30, cfg.ret_hook)) return;
        abi.fetches(9);
    }

    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[1] = abi.read32(oam_buf);
    rt.r[2] = abi.read32(oam_buf +% 4);
    if (!abi.call(sprite_anim.func_08013598, cfg.ret_set_oam)) return;

    abi.fetches(if (cfg.pre_hook_9d30) 14 else 15);
    rt.r[0] = abi.read16(other_ref);
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(slot_ref)));
    rt.r[2] = @bitCast(abi.signExtend16(@truncate(hud_x)));
    rt.r[3] = @bitCast(abi.signExtend16(@truncate(hud_y)));
    if (!abi.call(scene.func_080574BC, cfg.ret_hud)) return;

    abi.fetches(10);
    rt.r[13] +%= 8;
    popCalleeRegs(true, 3);
    abi.popReturn();
}


pub const BattleCueEffectCfg = struct {
    has_sfx: bool,
    write_flag: bool,
    entry_fetches: u32,
    slot_pool0: u32,
    slot_pool1: u32,
    tbl6c_pool: u32,
    tbl24_pool: u32,
    param_tbl_pool: u32,
    flag_pool: u32 = 0,
    tail_scale: u32,
    ret_render: u32,
    ret_anim: u32,
    ret_mid0: u32,
    ret_mid1: u32 = 0,
    ret_mid2: u32 = 0,
    ret_f0: u32,
    ret_f1: u32,
    ret_t0: u32,
    ret_t1: u32,
    ret_end: u32,
};


pub fn spawnBattleCueEffect(comptime cfg: BattleCueEffectCfg) void {
    abi.fetches(cfg.entry_fetches);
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
    if (cfg.write_flag) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], saved_r10);
    }
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 4;

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(cfg.slot_pool0), @truncate(a0));
    abi.write16(abi.read32(cfg.slot_pool1), @truncate(a1));

    const tbl6c_off = a0 *% 0x6C;
    const tbl24_base = abi.read32(cfg.tbl24_pool);
    const sub_idx = abi.read16(tbl24_base +% tbl6c_off +% 0x2E);
    const rec_off = (@as(u32, sub_idx) << 2) +% tbl6c_off;
    rt.r[0] = abi.read32(cfg.tbl6c_pool);
    abi.setRegNz(&rt.r[1], 1);
    rt.r[2] = abi.read32(tbl24_base +% rec_off +% 0x44);
    rt.r[3] = abi.read32(tbl24_base +% rec_off +% 0x58);
    abi.write32(rt.r[13], 0);
    if (!abi.call(proc.func_08013330, cfg.ret_render)) return;

    abi.fetches(13);
    const slot_ptr = tbl24_base +% tbl6c_off +% 0x24 +% (a1 << 1);
    abi.write16(slot_ptr, @truncate(@as(u32, @bitCast(abi.signExtend8(@truncate(rt.r[0]))))));
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ptr)));
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(sprite_anim.func_08013494, cfg.ret_anim)) return;

    if (cfg.has_sfx) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[0], 0x3B);
        if (!abi.call(sound.func_080783BC, cfg.ret_mid0)) return;
        abi.fetches(5);
        abi.setRegNz(&rt.r[0], 0x3C);
        if (!abi.call(sound.func_080783BC, cfg.ret_mid1)) return;
        abi.fetches(5);
        abi.setRegNz(&rt.r[0], 0x51);
        if (!abi.call(sound.playBgmOrSpawnWait, cfg.ret_mid2)) return;
        abi.fetches(11);
    } else {
        abi.fetches(6);
        rt.r[0] = a0;
        abi.setRegNz(&rt.r[1], 0x23);
        if (!abi.call(scene.func_0805743C, cfg.ret_mid0)) return;
        abi.fetches(10);
    }

    const p_val = abi.read16(abi.read32(cfg.param_tbl_pool) +% (a0 << 1));
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ptr)));
    if (!abi.call(proc.func_080147B8, cfg.ret_f0)) return;

    abi.fetches(6);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ptr)));
    if (!abi.call(sprite_anim.func_080148DC, cfg.ret_f1)) return;

    abi.fetches(9);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ptr)));
    rt.r[1] = @bitCast(abi.signExtend16(p_val));
    if (!abi.call(sprite_anim.func_08013744, cfg.ret_t0)) return;

    abi.fetches(8);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ptr)));
    rt.r[1] = cfg.tail_scale;
    if (!abi.call(sprite_anim.func_08013794, cfg.ret_t1)) return;

    abi.fetches(if (cfg.write_flag) 11 else 6);
    if (cfg.write_flag) {
        abi.write16((a0 << 2) +% abi.read32(cfg.flag_pool), 1);
    }
    rt.r[0] = a0;
    rt.r[1] = a1;
    if (!abi.call(scene.func_08059748, cfg.ret_end)) return;

    abi.fetches(if (cfg.write_flag) 10 else 9);
    rt.r[13] +%= 4;
    popCalleeRegs(false, if (cfg.write_flag) 3 else 2);
    abi.popReturn();
}


pub const CombatTileBankCfg = struct {
    invert_sides: bool,
    write_one_flag: bool,
    entry_fetches: u32,
    head_lut_pool: ?u32,
    side_pool: u32,
    flag_pool: u32 = 0,
    bank0_pool: u32,
    lut_pool: u32,
    bank1_pool: u32,
    bank2_pool: u32,
    bank3_pool: u32,
    ret_head: u32,
    ret_items: [40]u32,
};


pub fn uploadCombatUiTileBank(comptime cfg: CombatTileBankCfg) void {
    abi.fetches(cfg.entry_fetches);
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

    const side_ptr = abi.read32(cfg.side_pool);
    const side = abi.read16(side_ptr);
    rt.r[0] = if (cfg.head_lut_pool) |hlp| abi.read16(abi.read32(hlp) +% (@as(u32, side) << 1)) else side;
    if (!abi.call(ui.legacy_wrap_1.func_0805EC38, cfg.ret_head)) return;

    const lut_base = abi.read32(cfg.lut_pool);
    if (cfg.write_one_flag) {
        abi.fetches(18);
        abi.write16(abi.read32(cfg.flag_pool), 1);
    } else {
        abi.fetches(12);
    }

    const offsets = [40]u32{
        // bank 0
        0x18, 0x3C, 0x60, 0x84, 0xA8, 0xCC, 0xF0, 0x114, 0x138, 0x15C,
        // bank 1
        0x00, 0x02, 0x04, 0x06, 0x08, 0x0A, 0x0C, 0x0E, 0x10, 0x12,
        // bank 2
        0x24, 0x26, 0x28, 0x2A, 0x2C, 0x90, 0x92, 0x94, 0x96, 0x98,
        // bank 3
        0x02, 0x04, 0x06, 0x08, 0x0A, 0x2A, 0x2C, 0x2E, 0x30, 0x32,
    };
    const banks = [4]u32{ cfg.bank0_pool, cfg.bank1_pool, cfg.bank2_pool, cfg.bank3_pool };

    inline for (0..40) |k| {
        const bank_idx = k / 10;
        const pos_in_bank = k % 10;
        const xor_side = (pos_in_bank >= 5) != cfg.invert_sides;
        if (k != 0) {
            if (pos_in_bank == 0) {
                abi.fetches(if (xor_side) 13 else 11);
            } else {
                const f: u32 = if (xor_side)
                    (if (bank_idx == 0 and pos_in_bank >= 8 and !cfg.invert_sides) 15 else if (bank_idx == 0 or bank_idx == 2) 14 else 12)
                else
                    (if ((bank_idx == 0 and pos_in_bank >= 8) or (bank_idx == 0 and cfg.invert_sides and pos_in_bank >= 8)) 13 else if (bank_idx == 0 or bank_idx == 2) 12 else 10);
                abi.fetches(f);
            }
        }
        const cur_side = abi.read16(side_ptr);
        const eff_side = if (xor_side) (cur_side ^ 1) else cur_side;
        const src_base = abi.read32(banks[bank_idx]);
        rt.r[0] = @bitCast(abi.signExtend16(abi.read16(src_base +% offsets[k])));
        rt.r[1] = abi.read16(lut_base +% (@as(u32, eff_side) << 1));
        if (!abi.call(scene.func_0805A568, cfg.ret_items[k])) return;
    }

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


pub fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}


pub inline fn callCampaignFlagQuery(flag_id: u32, ret_addr: u32) u8 {
    rt.r[0] = flag_id;
    _ = callAbiPreservingLr(campaign.save_flags.func_0803F048, ret_addr);
    return @truncate(rt.r[0]);
}


pub inline fn procSlotAddrSigned(idx: i32) u32 {
    return types.addr.proc_table +% @as(u32, @bitCast(idx *% @as(i32, types.proc_slot_stride)));
}


pub fn visualHpU16(raw: u16) u16 {
    if (raw == 0) return 0;
    return @truncate(@as(u32, @bitCast(bios.div(@as(i32, raw) - 1, 10) +% 1)));
}


pub fn computeUnitCoAdjustedCost(unit_ptr: u32, army_slot: u8) i32 {
    const entity_base = mem.entityTableBase();
    const unit_type = mem.readU8(unit_ptr);
    const base_cost: i32 = mem.readU16(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.repair_cost_1hp_off);
    const ent = mem.entitySlotAddr(entity_base, army_slot);
    const co_active = mem.readU8(ent +% types.UnitEntity.active_flag_off);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(ent +% types.UnitEntity.co_id_off), co_enabled);
    const active_off: u32 = @as(u32, co_active) << 7;
    const mod_ptr = mem.readU32(
        types.addr.co_data_table +% types.CoPower.unit_mod_table_off +% co_off +% active_off +% (@as(u32, unit_type) << 2),
    );
    const mod_val: i32 = mem.readI16(mod_ptr);
    const cost_scale: i32 = mem.readU8(
        types.addr.co_data_table +% co_off +% active_off +% types.CoPower.deploy_cost_scale_pct_off,
    );
    return math.divSigned32(cost_scale *% (base_cost +% mod_val), 100);
}


pub fn computeCombatHpLostVisual(unit_ptr: u32, rem_hp: i16) i32 {
    const hp_raw = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F;
    const vis_before: i32 = facade.damage.visualHp(hp_raw);
    if (rem_hp == 0) return vis_before;
    return vis_before - 1 - bios.div(@as(i32, rem_hp) - 1, 10);
}


pub inline fn readCurrentMapParam1E() u16 {
    const map_id = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off);
    return mem.readU16(types.addr.tile_info_table +% (@as(u32, map_id) *% types.tile_info_stride) +% types.tile_info_param_1e_off);
}


pub fn canSelectAnimMode(target_mode: u8) u8 {
    if (facade.combat_flow.menuIsSkipFuelEnabledNative() == 1) return 1;
    if (facade.combat_flow.menuIsMapParam1EZeroNative() != 0) return 1;
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off) != target_mode) 1 else 0;
}


pub inline fn menuLeftOrRightColumn() u16 {
    const cursor_x: i32 = @intCast(mem.readU16(types.addr.cursor_tile_x));
    const cam_px: i32 = mem.readI16(mem.cameraStateAddr() +% types.CameraState.cam_px_x_off);
    const cam_tile_x: i32 = (if (cam_px < 0) cam_px +% 15 else cam_px) >> 4;
    return if ((cursor_x -% cam_tile_x) > 6) 1 else 0x14;
}


pub fn initBattleTilemapBufferHelper(buf_addr: u32) void {
    const raw_w_init = mem.readU16(mem.readU32(types.addr.tile_info_proc_ptr));
    const clamped_w: u32 = if (raw_w_init > 0x20) 0x20 else raw_w_init;
    const half_w: u16 = @truncate(clamped_w >> 1);

    var clear_idx: u16 = 0;
    while (clear_idx <= 0x3FF) : (clear_idx +%= 1) {
        mem.writeU16(buf_addr +% (@as(u32, clear_idx) << 1), 0x0174);
    }

    if (half_w > 0) {
        var col: u16 = 0;
        while (col < half_w) : (col +%= 1) {
            const half_h: i32 = @intCast(mem.readU16(mem.readU32(types.addr.tile_info_proc_ptr) +% 2) >> 1);
            if (half_h != 0) {
                var row_off: u16 = 0;
                const row_limit: i32 = half_h << 4;
                while (@as(i32, row_off) < row_limit) {
                    const dst_idx: u32 = (@as(u32, row_off) << 1) +% @as(u32, col);
                    mem.writeU16(buf_addr +% (dst_idx << 1), @truncate(@as(u32, row_off) +% @as(u32, col) +% 0x5000));
                    row_off +%= 0x10;
                }
            }
        }
    }

    const raw_w_post = mem.readU16(mem.readU32(types.addr.tile_info_proc_ptr));
    if (raw_w_post > 0x1F) {
        const extra_half: i32 = @as(i32, @bitCast(@as(u32, raw_w_post) -% clamped_w)) >> 1;
        if (extra_half > 0) {
            var col: u16 = 0;
            while (true) {
                const half_h: i32 = @intCast(mem.readU16(mem.readU32(types.addr.tile_info_proc_ptr) +% 2) >> 1);
                if (half_h != 0) {
                    var row_off: u16 = 0;
                    const row_limit: i32 = half_h << 4;
                    while (@as(i32, row_off) < row_limit) {
                        const dst_idx: u32 = (@as(u32, row_off) << 1) +% (@as(u32, col) +% 0x10);
                        mem.writeU16(buf_addr +% (dst_idx << 1), @truncate(@as(u32, col) +% @as(u32, row_off) +% 0x5100));
                        row_off +%= 0x10;
                    }
                }
                col +%= 1;
                const cur_w = mem.readU16(mem.readU32(types.addr.tile_info_proc_ptr));
                const cur_extra: i32 = @as(i32, @bitCast(@as(u32, cur_w) -% clamped_w)) >> 1;
                if (@as(i32, col) >= cur_extra) break;
            }
        }
    }
}
