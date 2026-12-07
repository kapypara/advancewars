//! Lifted Advance Wars Battle Maps / Hachi Shop screens & animations.

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const link = @import("../link.zig");
const proc = @import("../proc.zig");
const dialogs = @import("dialogs.zig");
const hud = @import("hud.zig");
const intel = @import("intel.zig");
const screens = @import("screens.zig");
const clusters = @import("../clusters.zig");
const crt = @import("../crt.zig");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const proc_mod = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const unit = @import("../unit.zig");

const facade = @import("../ui.zig");
const shared = @import("shared.zig");



fn runShopTilemapAndAnimStep(skip_first_prefix: bool) bool {
    var skip = skip_first_prefix;
    while (true) {
        if (!skip) {
            const slot_idx = abi.read8(abi.read32(0x08041410) +% abi.read8(abi.read32(abi.read32(0x08041414)) +% 0x54) +% rt.r[7]);
            rt.r[5] = slot_idx;
            const entry_base = abi.read32(abi.read32(0x08041418)) +% (rt.r[10] *% abi.read16(abi.read32(0x0804141C))) +% slot_idx;
            if (abi.read8(entry_base +% 0x36) != 0) {
                rt.r[4] = (rt.r[7] << 17) +% (0xB0 << 12);
                abi.write32(rt.r[13] +% 0x0, abi.read16(abi.read32(0x08041420)));
                abi.write32(rt.r[13] +% 0x4, rt.r[6]);
                abi.write32(rt.r[13] +% 0x8, rt.r[6]);
                rt.r[0] = rt.r[8];
                rt.r[1] = 1;
                rt.r[2] = rt.r[4] >> 16;
                rt.r[3] = slot_idx;
                if (!abi.call(map.overlay.mapWritePackedTilemapDefaultAbi, 0x0804138D)) return false;

                rt.r[4] = rt.asrConst(rt.r[4], 16);
                abi.write32(rt.r[13] +% 0x0, rt.r[9]);
                abi.write32(rt.r[13] +% 0x4, rt.r[6]);
                rt.r[0] = 4;
                rt.r[1] = rt.r[4];
                rt.r[2] = rt.r[8];
                rt.r[3] = abi.read32(abi.read32(0x08041424) +% ((slot_idx *% 7) << 4));
                if (!sprite_anim.spawnSpriteAnimCall(0x080413AB)) return false;

                const entry_b = abi.read32(abi.read32(0x08041418)) +% (rt.r[10] *% abi.read16(abi.read32(0x0804141C))) +% slot_idx;
                abi.write32(rt.r[13] +% 0x0, rt.r[9]);
                abi.write32(rt.r[13] +% 0x4, rt.r[6]);
                rt.r[0] = 0x17;
                rt.r[1] = rt.r[4];
                rt.r[2] = rt.r[8];
                rt.r[3] = abi.read8(entry_b +% 0x36);
                if (!sprite_anim.spawnSpriteAnimExCall(0x080413CF)) return false;

                const entry_c = abi.read32(abi.read32(0x08041418)) +% (rt.r[10] *% abi.read16(abi.read32(0x0804141C))) +% slot_idx;
                abi.write32(rt.r[13] +% 0x0, rt.r[9]);
                abi.write32(rt.r[13] +% 0x4, rt.r[6]);
                rt.r[0] = 0x1C;
                rt.r[1] = rt.r[4];
                rt.r[2] = rt.r[8];
                rt.r[3] = abi.read8(entry_c +% 0x4F);
                if (!sprite_anim.spawnSpriteAnimExCall(0x080413F3)) return false;
            }
        } else {
            skip = false;
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            rt.r[0] = 0x1C;
            rt.r[1] = rt.r[4];
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080413F3)) return false;
        }
        rt.r[7] = (rt.r[7] +% 1) & 0xFFFF;
        if (rt.r[7] > 3) break;
    }
    return true;
}

pub fn uiShopWriteTilemapAndAnimAAbi() callconv(.c) void {
    if (!abi.enter(0x08041328)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0xC;
    rt.r[7] = 0;
    rt.r[10] = 0x68;
    rt.r[8] = abi.read32(0x0804140C);
    rt.r[6] = 0;
    rt.r[9] = 0x80 << 8;
    if (!runShopTilemapAndAnimStep(false)) return;
    rt.r[13] +%= 0xC;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiShopWriteTilemapAndAnimBAbi() callconv(.c) void {
    if (!abi.enter(0x080413E6)) return;
    if (!runShopTilemapAndAnimStep(true)) return;
    rt.r[13] +%= 0xC;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiShopSpawnParticleAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x080416E4)) return;
    const saved_lr = rt.r[14];
    var changed = false;
    const obj_holder = abi.read32(0x080417A0);
    const obj0 = abi.read32(obj_holder);
    if (abi.read8(obj0 +% 0x54) != 0) {
        rt.r[0] = 0x10;
        rt.r[1] = 0x57;
        rt.r[2] = 4;
        if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x080416FF)) return;
    }
    const obj1 = abi.read32(obj_holder);
    const v55 = abi.read8(obj1 +% 0x55);
    if (v55 > 3) {
        const s54: i32 = @as(i32, abi.read8(obj1 +% 0x54));
        const limit: i32 = @as(i32, v55) - 4;
        if (s54 < limit) {
            rt.r[0] = 0x10;
            rt.r[1] = 0x98;
            rt.r[2] = 5;
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08041723)) return;
        }
    }

    const keys = abi.read16(abi.read32(abi.read32(0x080417A4)) +% 0x2);
    if ((keys & 0x40) != 0) {
        const cur = abi.read32(obj_holder);
        const v53 = abi.read8(cur +% 0x53);
        if (v53 == 0) {
            rt.recompReturn(saved_lr);
            return;
        }
        abi.write8(cur +% 0x53, v53 -% 1);
        const p54 = abi.read32(obj_holder) +% 0x54;
        abi.write8(p54, abi.read8(p54) -% 1);
        changed = true;
        if (!sound.playSfxCall(0x67, 0x08041755)) return;
    }

    const keys2 = abi.read16(abi.read32(abi.read32(0x080417A4)) +% 0x2);
    if ((keys2 & 0x80) != 0) {
        const cur = abi.read32(obj_holder);
        const cur55 = abi.read8(cur +% 0x55);
        if (cur55 > 3) {
            const v53 = abi.read8(cur +% 0x53);
            if (@as(i32, v53) < @as(i32, cur55) - 4) {
                abi.write8(cur +% 0x53, v53 +% 1);
                const p54 = abi.read32(obj_holder) +% 0x54;
                abi.write8(p54, abi.read8(p54) +% 1);
                changed = true;
                if (!sound.playSfxCall(0x67, 0x08041793)) return;
            }
        }
    }

    if (changed) {
        if (!abi.call(dialogs.uiDlgBgTileSetup11Abi, 0x0804179B)) return;
    }
    rt.recompReturn(saved_lr);
}


fn runShopDrawPackedObjTail(init_val: i32) bool {
    var val = init_val;
    if (val < 0) val += 3;
    while (true) {
        rt.r[0] = @bitCast(@as(i32, val >> 2) +% @as(i32, @bitCast(rt.r[4])));
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x08042C65)) return false;
        rt.r[0] = (rt.r[0] << 1) +% abi.read32(0x08042D60);
        rt.r[1] = ((rt.r[4] << 17) +% abi.read32(0x08042D64)) >> 16;
        rt.r[2] = 2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08042C79)) return false;

        rt.r[4] = (rt.r[4] +% 1) & 0xFFFF;
        if (rt.r[4] > 4) break;
        rt.r[5] = abi.read32(0x08042D5C);
        val = @bitCast(rt.sext16(abi.read16(abi.read32(rt.r[5]) +% 0x3E)));
        if (val < 0) val += 3;
    }

    const s_ptr = abi.read32(0x08042D5C);
    const obj0 = abi.read32(s_ptr);
    const mode38: i32 = @bitCast(rt.sext16(abi.read16(obj0 +% 0x38)));
    if (mode38 == 1) {
        abi.write16(obj0 +% 0x34, 0x10);
    } else if (mode38 == 2) {
        abi.write16(obj0 +% 0x36, 0x10);
    }

    const obj1 = abi.read32(s_ptr);
    const v34: i32 = @bitCast(rt.sext16(abi.read16(obj1 +% 0x34)));
    if (v34 != 0) abi.write16(obj1 +% 0x34, @truncate(@as(u32, @bitCast(v34 - 1))));
    const obj2 = abi.read32(s_ptr);
    const v36: i32 = @bitCast(rt.sext16(abi.read16(obj2 +% 0x36)));
    if (v36 != 0) abi.write16(obj2 +% 0x36, @truncate(@as(u32, @bitCast(v36 - 1))));

    const draw_obj = abi.read32(0x08042D68);
    rt.r[0] = rt.sext16(0x54 -% abi.read16(abi.read32(s_ptr) +% 0x34));
    rt.r[1] = 0x85;
    rt.r[2] = draw_obj;
    rt.r[3] = abi.read32(0x08042D6C);
    if (!hw.drawDispatchCall(0x08042CDB)) return false;

    rt.r[0] = rt.sext16(abi.read16(abi.read32(s_ptr) +% 0x36) +% 0x8C);
    rt.r[1] = 0x85;
    rt.r[2] = draw_obj;
    rt.r[3] = abi.read32(0x08042D70);
    if (!hw.drawDispatchCall(0x08042CEF)) return false;

    const flag44 = abi.read8(abi.read32(s_ptr) +% 0x44);
    if (flag44 != 0) {
        rt.r[0] = 0x68;
        rt.r[1] = 0x4E;
        rt.r[2] = abi.read32(0x08042D74);
        rt.r[3] = abi.read32(0x08042D78);
        if (!hw.drawDispatchCall(0x08042D05)) return false;

        var v3e: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(s_ptr) +% 0x3E)));
        if (v3e < 0) v3e += 3;
        rt.r[0] = @bitCast(@as(i32, v3e >> 2));
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x08042D23)) return false;
        rt.r[0] = ((flag44 -% 1) << 5) +% rt.asrConst(rt.r[0] << 16, 15) +% abi.read32(0x08042D7C);
        rt.r[1] = abi.read32(0x08042D80);
        rt.r[2] = 2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08042D35)) return false;
    }

    abi.write32(rt.r[13], 0xA);
    rt.r[0] = 0xAC;
    rt.r[1] = 0x70;
    rt.r[2] = abi.read8(abi.read32(0x08042D84) +% rt.sext16(abi.read16(abi.read32(0x08042D5C) +% 0x22)));
    rt.r[3] = 0x38;
    if (!abi.call(hw.drawPackedObj5ArgAbi, 0x08042D51)) return false;
    if (!abi.call(uiShopKillProcAndQueueOamAbi, 0x08042D55)) return false;
    return true;
}

pub fn uiShopDrawPackedObjModAbi() callconv(.c) void {
    if (!abi.enter(0x08042C58)) return;
    if (!runShopDrawPackedObjTail(@bitCast(rt.r[0]))) return;
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


fn findShopMaxPrio(prio_tbl: u32) i32 {
    var max_prio: i32 = 0;
    var i: u32 = 0;
    while (i <= 0x18) : (i += 1) {
        const p: i32 = @bitCast(rt.sext8(abi.read8(prio_tbl +% i)));
        if (p > 0 and max_prio < p) {
            max_prio = p;
        }
    }
    return max_prio;
}

pub fn uiShopTilemapStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08041428)) return;
    const saved_lr = rt.r[14];
    const slot_holder = abi.read32(0x08041544);
    abi.write8(abi.read32(slot_holder) +% 0x55, 0);

    const prio_tbl = abi.read32(0x08041548);
    const max_prio_limit: i32 = findShopMaxPrio(prio_tbl) + 1;
    const entry_tbl_ptr = abi.read32(0x08041550);
    const wave_ptr = abi.read32(0x0804154C);
    const out_tbl = abi.read32(0x08041554);

    var ceil_cost: u32 = 0xFA << 2;
    var out_idx: u32 = 0;
    while (true) {
        const entry_base = abi.read32(entry_tbl_ptr) +% (0x68 *% abi.read16(wave_ptr));
        var best_cost: u32 = 0;
        var i: u32 = 0;
        while (i <= 0x18) : (i += 1) {
            const c: u32 = abi.read8(entry_base +% 0x36 +% i);
            if (c < ceil_cost and best_cost < c) {
                best_cost = c;
            }
        }
        ceil_cost = best_cost;

        var prio: i32 = 1;
        while (prio < max_prio_limit) : (prio += 1) {
            var j: u32 = 0;
            while (j <= 0x18) : (j += 1) {
                const p: i32 = @bitCast(rt.sext8(abi.read8(prio_tbl +% j)));
                if (p == prio) {
                    const cur_base = abi.read32(entry_tbl_ptr) +% (0x68 *% abi.read16(wave_ptr));
                    if (abi.read8(cur_base +% 0x36 +% j) == best_cost) {
                        abi.write8(out_tbl +% out_idx, @truncate(j));
                        out_idx = (out_idx +% 1) & 0xFFFF;
                        if (best_cost != 0) {
                            const p55 = abi.read32(slot_holder) +% 0x55;
                            abi.write8(p55, abi.read8(p55) +% 1);
                        }
                    }
                }
            }
        }
        if (best_cost == 0) break;
    }

    if (!abi.call(uiShopWriteTilemapAndAnimAAbi, 0x08041533)) return;
    rt.recompReturn(saved_lr);
}

pub fn uiShopTilemapDivStepAbi() callconv(.c) void {
    if (!abi.enter(0x08041558)) return;
    const saved_lr = rt.r[14];
    const slot_holder = abi.read32(0x080416A4);
    abi.write8(abi.read32(slot_holder) +% 0x55, 0);

    const prio_tbl = abi.read32(0x080416A8);
    const max_prio_limit: i32 = findShopMaxPrio(prio_tbl) + 1;
    const entry_tbl_ptr = abi.read32(0x080416AC);
    const wave_ptr = abi.read32(0x080416B0);
    const out_tbl = abi.read32(0x080416B4);

    var ceil_val: u32 = 0xFA << 2;
    var out_idx: u32 = 0;
    while (true) {
        const entry_base = abi.read32(entry_tbl_ptr) +% (0x68 *% abi.read16(wave_ptr));
        var best_val: u32 = 0;
        var i: u32 = 0;
        while (i <= 0x18) : (i += 1) {
            const cost = abi.read8(entry_base +% 0x36 +% i);
            if (cost != 0) {
                rt.r[0] = @as(u32, abi.read8(entry_base +% 0x4F +% i)) << 8;
                rt.r[1] = cost;
                if (!math.divSigned32Call(0x080415E5)) return;
                const metric = ((0x80 << 1) -% rt.r[0]) & 0xFFFF;
                if (metric < ceil_val and best_val < metric) {
                    best_val = metric;
                }
            }
        }
        ceil_val = best_val;

        var prio: i32 = 1;
        while (prio < max_prio_limit) : (prio += 1) {
            var j: u32 = 0;
            while (j <= 0x18) : (j += 1) {
                const p: i32 = @bitCast(rt.sext8(abi.read8(prio_tbl +% j)));
                if (p == prio) {
                    const cur_base = abi.read32(entry_tbl_ptr) +% (0x68 *% abi.read16(wave_ptr));
                    const cost = abi.read8(cur_base +% 0x36 +% j);
                    if (cost != 0) {
                        rt.r[0] = @as(u32, abi.read8(cur_base +% 0x4F +% j)) << 8;
                        rt.r[1] = cost;
                        if (!math.divSigned32Call(0x0804164F)) return;
                        const metric = (0x80 << 1) -% rt.r[0];
                        if (metric == best_val) {
                            abi.write8(out_tbl +% out_idx, @truncate(j));
                            out_idx = (out_idx +% 1) & 0xFFFF;
                            if (best_val != 0) {
                                const p55 = abi.read32(slot_holder) +% 0x55;
                                abi.write8(p55, abi.read8(p55) +% 1);
                            }
                        }
                    }
                }
            }
        }
        if (best_val == 0) break;
    }

    if (!abi.call(uiShopWriteTilemapAndAnimAAbi, 0x08041693)) return;
    rt.recompReturn(saved_lr);
}


fn runShopDrawDispatchLoop(from_mid: bool) bool {
    if (!from_mid) {
        const idx0_ptr = abi.read32(0x080418B4);
        const wave_ptr = abi.read32(0x080418B8);
        const tbl_ptr = abi.read32(0x080418BC);
        const entry_base = abi.read32(tbl_ptr) +% (0x68 *% abi.read16(wave_ptr));
        const cost0 = abi.read8(entry_base +% 0x36 +% abi.read8(idx0_ptr));
        if (cost0 == 0) return true;

        rt.r[0] = 0x80 << 1;
        rt.r[1] = cost0;
        if (!math.divSigned32Call(0x080417DF)) return false;

        const scale_u16 = rt.r[0] & 0xFFFF;
        abi.write32(rt.r[13] +% 0x4, 0x5D);
        abi.write32(rt.r[13] +% 0x0, 0);
        const slot = abi.read8(abi.read32(abi.read32(0x080418C0)) +% 0x54 +% idx0_ptr);
        rt.r[5] = slot;
        if (abi.read8(entry_base +% 0x36 +% slot) == 0) return true;

        abi.write32(rt.r[13] +% 0x8, rt.asrConst(scale_u16 << 16, 16));
        rt.r[10] = abi.read32(0x080418C4);
        const e_base2 = abi.read32(tbl_ptr) +% (0x68 *% abi.read16(wave_ptr));
        rt.r[1] = e_base2 +% 0x36 +% slot;
        rt.r[0] = e_base2 +% 0x4F +% slot;
    }

    while (true) {
        const v4f = abi.read8(rt.r[0]);
        const v36 = abi.read8(rt.r[1]);
        const diff = v36 -% v4f;
        const scale = abi.read32(rt.r[13] +% 0x8);
        const prod_shifted = (scale *% diff) << 16;
        const r7_val = prod_shifted >> 16;
        rt.r[9] = ((scale *% v4f) << 16) >> 16;
        rt.r[6] = rt.asrConst(abi.read32(rt.r[13] +% 0x4) << 16, 16);

        rt.r[0] = 0x4C;
        rt.r[1] = rt.r[6];
        rt.r[2] = abi.read32(0x080418C8);
        rt.r[3] = rt.r[10];
        if (!hw.drawDispatchCall(0x08041851)) return false;

        rt.r[8] = 0x54;
        const hi_digits = prod_shifted >> 21;
        if (hi_digits != 0) {
            rt.r[0] = 0x54;
            rt.r[1] = rt.r[6];
            rt.r[2] = abi.read32(abi.read32(0x080418CC) +% (hi_digits << 2));
            rt.r[3] = abi.read32(0x080418C4);
            if (!hw.drawDispatchCall(0x0804186D)) return false;
            rt.r[8] = ((hi_digits << 19) +% (0xA8 << 15)) >> 16;
        }

        const rem_shifted = (r7_val & 0x1F) << 16;
        abi.write32(rt.r[13] +% 0xC, rem_shifted >> 16);
        const mid_digit = rem_shifted >> 17;
        const e_base = abi.read32(abi.read32(0x080418BC)) +% (0x68 *% abi.read16(abi.read32(0x080418B8)));
        const cur_v4f = abi.read8(e_base +% 0x4F +% rt.r[5]);
        if (cur_v4f == 0) {
            rt.r[0] = rt.asrConst(rt.r[8] << 16, 16);
            rt.r[1] = rt.r[6];
            rt.r[2] = if (mid_digit != 0)
                abi.read32(abi.read32(0x080418D0) +% (mid_digit << 2))
            else
                abi.read32(0x080418E8);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x080418E5)) return false;
        } else {
            if (mid_digit != 0) {
                rt.r[0] = rt.asrConst(rt.r[8] << 16, 16);
                rt.r[1] = rt.r[6];
                rt.r[2] = abi.read32(abi.read32(0x080419A8) +% (mid_digit << 2));
                rt.r[3] = rt.r[10];
                if (!hw.drawDispatchCall(0x08041907)) return false;
            }
            const r5_sum = abi.read32(rt.r[13] +% 0xC) +% rt.r[9];
            const frac_hi = rt.asrConst(r5_sum, 5);
            if (frac_hi != 0) {
                rt.r[0] = rt.asrConst(rt.r[8] << 16, 16);
                rt.r[1] = rt.r[6];
                rt.r[2] = abi.read32(abi.read32(0x080419AC) +% (frac_hi << 2));
                rt.r[3] = rt.r[10];
                if (!hw.drawDispatchCall(0x0804192B)) return false;
                rt.r[8] = ((frac_hi << 3) +% rt.r[8]) & 0xFFFF;
            }
            const frac_lo = ((r5_sum -% (frac_hi << 5)) << 15) >> 16;
            rt.r[0] = rt.asrConst(rt.r[8] << 16, 16);
            rt.r[1] = rt.r[6];
            rt.r[2] = abi.read32(abi.read32(0x080419B0) +% (frac_lo << 2));
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041953)) return false;
        }

        const next_y = (abi.read32(rt.r[13] +% 0x4) +% 0x10) & 0xFFFF;
        abi.write32(rt.r[13] +% 0x4, next_y);
        const next_idx = (abi.read32(rt.r[13] +% 0x0) +% 1) & 0xFFFF;
        abi.write32(rt.r[13] +% 0x0, next_idx);
        if (next_idx > 3) break;

        const next_slot = abi.read8(abi.read32(0x080419B4) +% abi.read8(abi.read32(abi.read32(0x080419B8)) +% 0x54) +% next_idx);
        rt.r[5] = next_slot;
        const next_base = abi.read32(abi.read32(0x080419BC)) +% (0x68 *% abi.read16(abi.read32(0x080419C0)));
        if (abi.read8(next_base +% 0x36 +% next_slot) == 0) break;

        const loop_base = abi.read32(abi.read32(0x080418BC)) +% (0x68 *% abi.read16(abi.read32(0x080418B8)));
        rt.r[1] = loop_base +% 0x36 +% next_slot;
        rt.r[0] = loop_base +% 0x4F +% next_slot;
    }
    return true;
}

pub fn uiShopDrawDispatchDivAbi() callconv(.c) void {
    if (!abi.enter(0x080417A8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0x10;
    if (!runShopDrawDispatchLoop(false)) return;
    rt.r[13] +%= 0x10;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiShopDrawDispatchOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x08041824)) return;
    if (!runShopDrawDispatchLoop(true)) return;
    rt.r[13] +%= 0x10;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiShopFillRectAndCommitAbi() callconv(.c) void {
    if (!abi.enter(0x08041D00)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(uiShopCopyMaskedPaletteAbi, 0x08041D09)) return;

    const obj_holder = abi.read32(0x08041D4C);
    const obj = abi.read32(obj_holder);
    if (abi.read8(obj +% 0x50) != 0) {
        if (abi.read8(obj +% 0x57) != 0) {
            if (!abi.call(dialogs.uiDlgDmaPaletteUpload4Abi, 0x08041E19)) return;
        } else {
            if (!abi.call(intel.uiIntelCopyAutoAndDispatchAbi, 0x08041E13)) return;
        }
        if (!hw.markDisplayDirtyCall(0x08041E1D)) return;
        if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08041E21)) return;
        abi.write8(abi.read32(abi.read32(0x08041E6C)) +% 0x50, 0);
    } else {
        const input_holder = abi.read32(0x08041D50);
        const keys = abi.read16(abi.read32(input_holder) +% 0x4);
        if ((keys & 0x3) != 0) {
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08041D29)) return;
            if (!sound.playSfxCall(0x66, 0x08041D2F)) return;
            rt.r[0] = abi.read8(abi.read32(0x08041D54));
            if (!proc.clearProcSlotCall(0x08041D37)) return;
            if ((abi.read16(abi.read32(input_holder) +% 0x4) & 0x2) != 0) {
                abi.write16(abi.read32(0x08041D58), 1);
            }
            rt.recompReturn(saved_lr);
            return;
        }
        if ((keys & 0x30) != 0) {
            const v57 = abi.read8(obj +% 0x57);
            if ((keys & 0x20) != 0) {
                abi.write8(obj +% 0x57, if (v57 == 0) 1 else v57 -% 1);
            } else {
                abi.write8(obj +% 0x57, if (v57 != 0) 0 else v57 +% 1);
            }
            if (!sound.playSfxCall(0x67, 0x08041D9F)) return;
            if (!abi.call(uiShopStateStubAbi, 0x08041DA3)) return;
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08041DA7)) return;

            rt.r[13] -%= 8;
            const base_rect = abi.read32(0x08041DF4);
            abi.write32(rt.r[13] +% 0x0, 4);
            abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
            rt.r[0] = base_rect;
            rt.r[1] = 0x11;
            rt.r[2] = 0;
            rt.r[3] = 0xD;
            if (!hw.fillTileRectCall(0x08041DBF)) return;

            abi.write32(rt.r[13] +% 0x0, 0x10);
            abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
            rt.r[0] = base_rect;
            rt.r[1] = 0;
            rt.r[2] = 4;
            rt.r[3] = 0x1E;
            if (!hw.fillTileRectCall(0x08041DD1)) return;

            abi.write32(rt.r[13] +% 0x0, 4);
            abi.write32(rt.r[13] +% 0x4, abi.read32(0x08041DFC));
            rt.r[0] = abi.read32(0x08041DF8);
            rt.r[1] = 0x10;
            rt.r[2] = 0;
            rt.r[3] = 0xE;
            if (!hw.fillTileRectCall(0x08041DE3)) return;
            rt.r[13] +%= 8;

            if (!hw.markDisplayDirtyCall(0x08041DE7)) return;
            const p50 = abi.read32(abi.read32(0x08041E00)) +% 0x50;
            abi.write8(p50, abi.read8(p50) +% 1);
        }
    }

    const draws = [_]struct { x: u32, y: u32, p2: u32, p3: u32, ret: u32 }{
        .{ .x = 8, .y = 0, .p2 = 0x08041E70, .p3 = 0x08041E74, .ret = 0x08041E37 },
        .{ .x = 8, .y = 0xA, .p2 = 0x08041E78, .p3 = 0x08041E7C, .ret = 0x08041E43 },
        .{ .x = 0x38, .y = 0xA, .p2 = 0x08041E80, .p3 = 0x08041E84, .ret = 0x08041E4F },
    };
    inline for (draws) |d| {
        rt.r[0] = d.x;
        rt.r[1] = d.y;
        rt.r[2] = abi.read32(d.p2);
        rt.r[3] = abi.read32(d.p3);
        if (!hw.drawDispatchCall(d.ret)) return;
    }

    const cur = abi.read32(abi.read32(0x08041E6C));
    if (abi.read8(cur +% 0x50) == 0) {
        if (abi.read8(cur +% 0x57) != 0) {
            if (!abi.call(uiShopDrawItemRowStepAbi, 0x08041E8D)) return;
        } else {
            if (!abi.call(intel.uiIntelDrawMapMetaPanelAbi, 0x08041E6B)) return;
        }
    }
    rt.recompReturn(saved_lr);
}


pub fn uiShopDrawDivMenuGridAbi() callconv(.c) void {
    if (!abi.enter(0x08042560)) return;
    const saved_lr = rt.r[14];
    var x_off: u32 = 0;
    const obj_holder = abi.read32(0x08042580);
    const obj = abi.read32(obj_holder);
    const timer40: i32 = @bitCast(rt.sext16(abi.read16(obj +% 0x40)));

    if (timer40 <= 9) {
        abi.write16(obj +% 0x40, @truncate(@as(u32, @bitCast(timer40 + 1))));
    } else if (timer40 <= 0x19) {
        var i: u32 = 0;
        while (i <= 6) : (i += 1) {
            const cur = abi.read32(abi.read32(0x08042604));
            const ch = abi.read8(cur +% 0x2C +% i);
            const target_x: i32 = @as(i32, abi.read16(abi.read32(0x08042608) +% (i << 1))) - 0xD;
            const dt: i32 = @as(i32, @bitCast(rt.sext16(abi.read16(cur +% 0x40)))) - 0xA;
            const prod: u32 = @bitCast(dt *% target_x);
            x_off = ((prod +% (prod >> 31)) << 15) >> 16;
            if (i != 3 or x_off != 0) {
                rt.r[0] = (x_off +% 0x68) & abi.read32(0x0804260C);
                rt.r[1] = 0x80;
                rt.r[2] = abi.read32(0x08042610);
                const ch_u: u32 = ch;
                rt.r[3] = (((ch_u << 4) +% 0x54) | ((ch_u +% 2) << 12)) & 0xFFFF;
                if (!hw.drawDispatchCall(0x080425DB)) return;
            }
        }
        const cur_h = abi.read32(0x08042604);
        const next40 = abi.read16(abi.read32(cur_h) +% 0x40) +% 1;
        abi.write16(abi.read32(cur_h) +% 0x40, next40);
        if (@as(i32, @bitCast(rt.sext16(next40))) == 0x1A) {
            abi.write16(abi.read32(cur_h) +% 0x40, 0xFF);
        }
    } else {
        var i: u32 = 0;
        while (i <= 6) : (i += 1) {
            const cur = abi.read32(obj_holder);
            const mode38 = abi.read16(cur +% 0x38);
            if (mode38 == 0xB) {
                const v3a: i32 = @bitCast(rt.sext16(abi.read16(cur +% 0x3A)));
                rt.r[0] = @bitCast(v3a << 5);
                rt.r[1] = 0xC;
                if (!math.divSigned32Call(0x0804262B)) return;
                x_off = rt.r[0] & 0xFFFF;
                if (i > 1 and i <= 3) {
                    x_off = @as(u32, @bitCast(v3a << 2)) & 0xFFFF;
                }
            } else if (mode38 == 0xC) {
                const v3a: i32 = @bitCast(rt.sext16(abi.read16(cur +% 0x3A)));
                rt.r[0] = @bitCast(-(v3a << 5));
                rt.r[1] = 0xC;
                if (!math.divSigned32Call(0x08042651)) return;
                x_off = rt.r[0] & 0xFFFF;
                if (i > 2 and i <= 4) {
                    rt.r[0] = @bitCast(-((v3a *% 3) << 4));
                    rt.r[1] = 0xC;
                    if (!math.divSigned32Call(0x0804266B)) return;
                    x_off = rt.r[0] & 0xFFFF;
                }
            }
            const cur2 = abi.read32(abi.read32(0x08042774));
            const ch = abi.read8(cur2 +% 0x2C +% i);
            if (i != 3 or x_off != 0 or rt.sext16(abi.read16(cur2 +% 0x3C)) != 0) {
                rt.r[0] = (x_off +% (abi.read16(abi.read32(0x08042778) +% (i << 1)) << 3)) & abi.read32(0x0804277C);
                rt.r[1] = 0x80;
                rt.r[2] = abi.read32(0x08042780);
                const ch_u: u32 = ch;
                rt.r[3] = (((ch_u << 4) +% 0x54) | ((ch_u +% 2) << 12)) & 0xFFFF;
                if (!hw.drawDispatchCall(0x080426B3)) return;
            }
        }
    }

    const cur = abi.read32(obj_holder);
    const mode38: i32 = @bitCast(rt.sext16(abi.read16(cur +% 0x38)));
    if (mode38 >= 0xB) {
        const ch = abi.read8(cur +% 0x33);
        const dx = abi.read16(abi.read32(0x08042784) +% (@as(u32, @bitCast(mode38 - 0xB)) << 1)) << 3;
        rt.r[0] = (x_off +% dx) & abi.read32(0x0804277C);
        rt.r[1] = 0x80;
        rt.r[2] = abi.read32(0x08042780);
        const ch_u: u32 = ch;
        rt.r[3] = (((ch_u << 4) +% 0x54) | ((ch_u +% 2) << 12)) & 0xFFFF;
        if (!hw.drawDispatchCall(0x080426FF)) return;
    }

    const cur2 = abi.read32(obj_holder);
    abi.write8(cur2 +% 0x42, 0);
    if (rt.sext16(abi.read16(cur2 +% 0x38)) == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const v3a_init: i32 = @bitCast(rt.sext16(abi.read16(cur2 +% 0x3A)));
    abi.write8(cur2 +% 0x42, @truncate(@as(u32, @bitCast((v3a_init *% 5) << 3))));
    if (abi.read16(cur2 +% 0x3A) == 3) {
        const tbl = abi.read32(0x08042788);
        rt.r[0] = abi.read8(tbl +% rt.sext16(abi.read16(cur2 +% 0x22)));
        rt.r[1] = 0x38;
        rt.r[2] = 0;
        if (!abi.call(uiShopCopyVramCheckedAbi, 0x0804273B)) return;

        rt.r[0] = abi.read8(tbl +% rt.sext16(abi.read16(abi.read32(obj_holder) +% 0x22)));
        rt.r[1] = 0x8A << 1;
        rt.r[2] = 0xD;
        if (!abi.call(dialogs.uiDlgDmaPaletteUpload7Abi, 0x0804274F)) return;
        if (!abi.call(dialogs.uiDlgBgTileSetup12Abi, 0x08042753)) return;
    }

    const cur3 = abi.read32(obj_holder);
    const v3a_end: i32 = @bitCast(rt.sext16(abi.read16(cur3 +% 0x3A)));
    if (v3a_end > 3) {
        abi.write8(cur3 +% 0x42, @truncate(@as(u32, @bitCast(0x78 -% ((v3a_end -% 3) *% 0xD)))));
    }
    rt.recompReturn(saved_lr);
}


pub fn uiShopRefreshCombatAndTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08042850)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 8;

    const obj_holder = abi.read32(0x08042A34);
    const obj = abi.read32(obj_holder);
    const zero_offsets = [_]u32{ 0x3E, 0x36, 0x34, 0x38, 0x3A, 0x3C };
    inline for (zero_offsets) |off| {
        abi.write16(obj +% off, 0);
    }
    const mode44 = abi.read8(abi.read32(0x08042A38));
    abi.write8(obj +% 0x44, mode44);

    const tbl_len: u32 = abi.read8(mode44 +% abi.read32(0x08042A3C));
    const tbl40 = abi.read32(0x08042A40);
    var idx: u32 = 0;
    while (idx < tbl_len) : (idx += 1) {
        if (abi.read8(tbl40 +% idx) != 0xFF) break;
    }
    abi.write16(abi.read32(obj_holder) +% 0x22, @truncate(idx));

    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x080428A9)) return;
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x080428AD)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x080428B1)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x080428B5)) return;

    abi.write8(abi.read32(obj_holder) +% 0x43, 0);
    const tbl44 = abi.read32(0x08042A44);
    var cnt: u32 = 0;
    while (abi.read8(tbl44 +% cnt) != 0xFF) : (cnt += 1) {
        const p43 = abi.read32(obj_holder) +% 0x43;
        abi.write8(p43, abi.read8(p43) +% 1);
    }

    rt.r[0] = 0x28;
    rt.r[1] = 0x4A;
    if (!battle.damage.resolveCombatStateCall(0x080428E7)) return;

    rt.r[0] = (rt.r[0] +% 0x28) & 0xFFFF;
    rt.r[1] = 0x4B;
    if (!battle.damage.resolveCombatStateCall(0x080428F3)) return;

    const v44 = abi.read8(abi.read32(obj_holder) +% 0x44);
    if (v44 != 0) {
        rt.r[0] = 0x44;
        rt.r[1] = v44 +% 0x68;
        if (!battle.damage.resolveCombatStateCall(0x0804290B)) return;
    }

    const pal_idx = abi.read8(abi.read32(0x08042A48) +% (0xD3 << 2));
    rt.r[0] = (@as(u32, pal_idx) << 5) +% abi.read32(0x08042A4C);
    rt.r[1] = 0xD8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08042925)) return;

    rt.r[0] = abi.read32(0x08042A50);
    rt.r[1] = 0x80;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804292F)) return;

    rt.r[0] = 8;
    rt.r[1] = 0;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload10Abi, 0x08042937)) return;

    const bg_dst = abi.read32(0x08042A54);
    const tile_flag: u32 = 0x80 << 7;
    const copy_rects = [_]struct { p1: u32, r2: u32, r3: u32, ret: u32 }{
        .{ .p1 = 0x08042A58, .r2 = 0, .r3 = 1, .ret = 0x0804294B },
        .{ .p1 = 0x08042A5C, .r2 = 0, .r3 = 4, .ret = 0x08042959 },
        .{ .p1 = 0x08042A60, .r2 = 0x12, .r3 = 0xE, .ret = 0x08042967 },
    };
    inline for (copy_rects) |cr| {
        abi.write32(rt.r[13], tile_flag);
        rt.r[0] = bg_dst;
        rt.r[1] = abi.read32(cr.p1);
        rt.r[2] = cr.r2;
        rt.r[3] = cr.r3;
        if (!hw.copyTileRectCall(cr.ret)) return;
    }

    const pal_src = abi.read32(0x08042A64);
    rt.r[0] = pal_src;
    rt.r[1] = 0xD0 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08042975)) return;

    rt.r[0] = abi.read8(tbl44 +% rt.sext16(abi.read16(abi.read32(obj_holder) +% 0x22)));
    rt.r[1] = 0x38;
    rt.r[2] = 0;
    if (!abi.call(uiShopCopyVramCheckedAbi, 0x08042989)) return;

    rt.r[0] = abi.read8(tbl44 +% rt.sext16(abi.read16(abi.read32(obj_holder) +% 0x22)));
    rt.r[1] = 0x8A << 1;
    rt.r[2] = 0xD;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload7Abi, 0x0804299D)) return;

    rt.r[0] = 2;
    rt.r[1] = 0;
    rt.r[2] = 0xE;
    rt.r[3] = 0;
    if (!abi.call(dialogs.uiDlgResultMenuStep32Abi, 0x080429A9)) return;

    rt.r[0] = abi.read32(0x08042A68);
    rt.r[1] = 0xF8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080429B5)) return;

    rt.r[0] = pal_src;
    rt.r[1] = 0x60;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080429BF)) return;

    var slot_idx: u32 = 0;
    while (slot_idx <= 4) : (slot_idx += 1) {
        const v3e: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(obj_holder) +% 0x3E)));
        const rem: i32 = @rem(v3e + @as(i32, @bitCast(slot_idx)), 8);
        rt.r[0] = @as(u32, @bitCast(rem << 1)) +% abi.read32(0x08042A6C);
        rt.r[1] = ((slot_idx << 17) +% abi.read32(0x08042A70)) >> 16;
        rt.r[2] = 2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080429ED)) return;
    }

    if (!hw.markDisplayDirtyCall(0x080429FB)) return;
    if (!hw.markBgDirtyCall(0x080429FF)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08042A03)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08042A07)) return;

    abi.write16(rt.r[13] +% 0x4, 0);
    const holder = abi.read32(0x08042A74);
    abi.write32(holder +% 0x0, rt.r[13] +% 0x4);
    abi.write32(holder +% 0x4, abi.read32(0x08042A78));
    const r0_val = abi.read32(0x08042A7C);
    abi.write32(holder +% 0x8, r0_val);
    rt.r[0] = r0_val;
    if (!abi.call(uiShopUploadCoTagAndPalAAbi, 0x08042A21)) return;
    if (!abi.call(dialogs.uiDlgBgTileSetup12Abi, 0x08042A25)) return;

    rt.r[0] = 0x30;
    rt.r[1] = 0xC;
    if (!abi.call(screens.uiScreenRunCopyPalSyncBAbi, 0x08042A2D)) return;

    rt.r[13] +%= 8;
    rt.recompReturn(saved_lr);
}


pub fn uiShopDrawPackedObjPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08042B7C)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 4;

    var dirty = false;
    const obj_holder = abi.read32(0x08042BE4);
    const obj0 = abi.read32(obj_holder);
    const v3c: i32 = @bitCast(rt.sext16(abi.read16(obj0 +% 0x3C)));
    if (v3c > 0) {
        const next3c = abi.read16(obj0 +% 0x3C) -% 1;
        abi.write16(obj0 +% 0x3C, next3c);
        if ((next3c & 0xFFFF) == 0) {
            if (!abi.call(uiShopCopyCoTagOverlayAutoAbi, 0x08042B9F)) return;
        }
    }

    const obj1 = abi.read32(obj_holder);
    if (rt.sext16(abi.read16(obj1 +% 0x38)) == 0 and abi.read16(obj1 +% 0x40) == 0xFF) {
        const keys = abi.read16(abi.read32(abi.read32(0x08042BE8)) +% 0x2);
        if ((keys & (0xCC << 2)) != 0) {
            const count43 = abi.read8(obj1 +% 0x43);
            if ((keys & (0x88 << 1)) != 0) {
                const v22: i32 = @bitCast(rt.sext16(abi.read16(obj1 +% 0x22)));
                abi.write16(obj1 +% 0x22, if (v22 < @as(i32, count43) - 1) abi.read16(obj1 +% 0x22) +% 1 else 0);
                abi.write16(abi.read32(abi.read32(0x08042BFC)) +% 0x38, 2);
            } else {
                const v22 = abi.read16(obj1 +% 0x22);
                abi.write16(obj1 +% 0x22, if (v22 != 0) v22 -% 1 else @truncate(@as(u32, count43) -% 1));
                abi.write16(abi.read32(abi.read32(0x08042D5C)) +% 0x38, 1);
            }
            dirty = true;
            if (!sound.playSfxCall(0x67, 0x08042C29)) return;
        }
        if (dirty) {
            if (!abi.call(uiShopUploadCoTagAndPalBAbi, 0x08042C31)) return;
        }
    }

    rt.r[0] = 0;
    rt.r[1] = 0xE;
    if (!abi.call(dialogs.uiDlgResultMenuStep33Abi, 0x08042C39)) return;

    const cur = abi.read32(abi.read32(0x08042D5C));
    rt.r[0] = rt.sext16(abi.read16(cur +% 0x3E)) +% 1;
    rt.r[1] = 0x3C;
    if (!math.modSigned32Call(0x08042C49)) return;
    abi.write16(cur +% 0x3E, @truncate(rt.r[0]));

    rt.r[4] = 0;
    const v3e: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(abi.read32(0x08042D5C)) +% 0x3E)));
    if (!runShopDrawPackedObjTail(v3e)) return;
    rt.r[13] +%= 4;
    rt.recompReturn(saved_lr);
}


pub fn uiShopStateStubAbi() callconv(.c) void {
    if (!abi.enter(0x08041C58)) return;
    abi.fetches(12);
    rt.r[2] = abi.read32(0x08041C6C);
    rt.r[0] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
    abi.setRegNz(&rt.r[1], 0x1C);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}


pub fn uiShopCopyVramCheckedAbi() callconv(.c) void {
    if (!abi.enter(0x08042284)) return;
    const saved_lr = rt.r[14];
    const idx = rt.r[0] & 0xFFFF;
    const dst_tile = rt.r[1] & 0xFFFF;
    const use_default: u8 = @truncate(rt.r[2]);
    rt.r[0] = if (use_default == 0)
        abi.read32(abi.read32(0x080422BC) +% 4 +% ((idx *% 9) << 2))
    else
        abi.read32(0x08042298);
    rt.r[1] = (dst_tile << 5) +% abi.read32(0x080422C0);
    if (!dma.copyVramCheckedCall(0x080422B5)) return;
    rt.recompReturn(saved_lr);
}

pub fn uiShopDrawItemRowStepAbi() callconv(.c) void {
    if (!abi.enter(0x080419C4)) return;
    const saved_lr = rt.r[14];
    const r4_a = abi.read32(0x08041A4C);
    rt.r[0] = 0x6E;
    rt.r[1] = 0x2E;
    rt.r[2] = abi.read32(0x08041A48);
    rt.r[3] = r4_a;
    if (!hw.drawDispatchCall(0x080419D5)) return;

    rt.r[0] = 0xAE;
    rt.r[1] = 0x2E;
    rt.r[2] = abi.read32(0x08041A50);
    rt.r[3] = r4_a;
    if (!hw.drawDispatchCall(0x080419E1)) return;

    if (abi.read8(abi.read32(abi.read32(0x08041A54)) +% 0x55) != 0) {
        if (!abi.call(uiShopSpawnParticleAndSfxAbi, 0x080419F1)) return;
    }

    const r4_b = abi.read32(0x08041A58);
    rt.r[0] = 4;
    rt.r[1] = 0x28;
    rt.r[2] = r4_b;
    rt.r[3] = abi.read32(0x08041A5C);
    if (!hw.drawDispatchCall(0x080419FF)) return;

    rt.r[0] = 0x1C;
    rt.r[1] = 0x40;
    rt.r[2] = r4_b;
    rt.r[3] = abi.read32(0x08041A60);
    if (!hw.drawDispatchCall(0x08041A0B)) return;

    rt.r[0] = 0x64;
    rt.r[1] = 0x40;
    rt.r[2] = abi.read32(0x08041A64);
    rt.r[3] = abi.read32(0x08041A68);
    if (!hw.drawDispatchCall(0x08041A17)) return;

    const r4_c = abi.read32(0x08041A6C);
    rt.r[0] = 0x9E;
    rt.r[1] = 0x40;
    rt.r[2] = r4_c;
    rt.r[3] = abi.read32(0x08041A70);
    if (!hw.drawDispatchCall(0x08041A25)) return;

    rt.r[0] = 0xC8;
    rt.r[1] = 0x40;
    rt.r[2] = r4_c;
    rt.r[3] = abi.read32(0x08041A74);
    if (!hw.drawDispatchCall(0x08041A31)) return;

    rt.r[0] = 8;
    rt.r[1] = 0x20;
    rt.r[2] = abi.read32(0x08041A78);
    rt.r[3] = abi.read32(0x08041A7C);
    if (!hw.drawDispatchCall(0x08041A3D)) return;

    if (!abi.call(uiShopDrawDispatchDivAbi, 0x08041A41)) return;
    rt.recompReturn(saved_lr);
}

pub fn uiShopCopyMaskedPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x08041C70)) return;
    const saved_lr = rt.r[14];
    const obj_holder = abi.read32(0x08041C98);
    const p59 = abi.read32(obj_holder) +% 0x59;
    if (abi.read8(p59) > 0x37) {
        abi.write8(p59, 0);
    }

    const cur_obj = abi.read32(obj_holder);
    const cur59 = abi.read8(cur_obj +% 0x59);
    const frame: u32 = if (cur59 > 0x1B) (0x38 -% @as(u32, cur59)) & 0xFFFF else cur59;
    const tbl_idx = abi.read8(abi.read32(abi.read32(0x08041CEC)) +% (0x68 *% abi.read8(cur_obj +% 0x5F)) +% 0x1A) -% 1;
    rt.r[0] = abi.read32(abi.read32(0x08041CE8) +% (@as(u32, tbl_idx) << 2)) +% ((frame >> 2) << 1);
    rt.r[1] = abi.read32(0x08041CF0);
    rt.r[2] = 2;
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08041CD1)) return;

    const end_obj = abi.read32(obj_holder);
    const v5a = abi.read8(end_obj +% 0x5A);
    if (v5a != 0) {
        abi.write8(end_obj +% 0x5A, v5a -% 1);
    } else {
        abi.write8(end_obj +% 0x59, abi.read8(end_obj +% 0x59) +% 1);
    }
    rt.recompReturn(saved_lr);
}

pub fn uiShopActionForward41F90Abi() callconv(.c) void {
    if (!abi.enter(0x08042048)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    const v1e: i32 = @bitCast(rt.sext16(abi.read16(obj +% 0x1E)));
    if (v1e < 0 or v1e > 5) {
        rt.recompReturn(saved_lr);
        return;
    }
    if (v1e <= 4) {
        abi.write16(obj +% 0x1E, @truncate(@as(u32, @bitCast(v1e + 1))));
    }
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], (5 -% abi.read16(obj +% 0x1E)) & 0xFFFF);
    rt.r[0] = 0x58;
    rt.r[1] = 0x66;
    rt.r[2] = 0x30;
    rt.r[3] = 0xC;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload5Abi, 0x0804207F)) return;
    rt.r[13] +%= 4;
    rt.recompReturn(saved_lr);
}


fn finishShopCoordStep(ptr: u32, x_out: u32, clear_target: u32, comptime anim_ret: u32, comptime clear_ret: u32) void {
    rt.r[0] = rt.sext16(abi.read16(ptr));
    rt.r[1] = rt.asrConst(x_out << 16, 16);
    if (!abi.call(sprite_anim.animSetCoordXAbi, anim_ret)) return;
    if (x_out == clear_target) {
        rt.r[0] = abi.read8(ptr);
        if (!proc.clearProcSlotCall(clear_ret)) return;
    }
    abi.retLr();
}

pub fn uiShopClearProcAndCoordAAbi() callconv(.c) void {
    if (!abi.enter(0x0804214C)) return;
    const ptr = abi.read32(0x08042198);
    rt.r[0] = rt.sext16(abi.read16(ptr));
    if (!abi.call(proc.procAnimPosXSetAbi, 0x08042159)) return;
    const pos: i32 = @bitCast(rt.asrConst(rt.r[0] << 16, 16));
    const rem_x: u32 = @as(u32, @bitCast(pos - @divTrunc(pos, 2))) & 0xFFFF;
    const rem_signed: i32 = @bitCast(rt.asrConst(rem_x << 16, 16));
    const x_out: u32 = if (@divTrunc(rem_signed, 2) != 0) rem_x else 0;
    finishShopCoordStep(ptr, x_out, 0, 0x08042187, 0x08042191);
}

pub fn uiShopClearProcAndCoordBAbi() callconv(.c) void {
    if (!abi.enter(0x0804219C)) return;
    const ptr = abi.read32(0x080421E8);
    rt.r[0] = rt.sext16(abi.read16(ptr));
    if (!abi.call(proc.procAnimPosXSetAbi, 0x080421A9)) return;
    const pos: i32 = @bitCast(rt.asrConst(rt.r[0] << 16, 16));
    const nx_signed: i32 = pos + @divTrunc(@as(i32, 0x100) - pos, 2);
    const nx_u16: u32 = @as(u32, @bitCast(nx_signed)) & 0xFFFF;
    const nx_sext: i32 = @bitCast(rt.asrConst(nx_u16 << 16, 16));
    const x_out: u32 = if (@as(i32, 0x100) - nx_sext > 8) nx_u16 else 0x100;
    finishShopCoordStep(ptr, x_out, 0x100, 0x080421D7, 0x080421E1);
}

pub fn uiShopCopyCoSubtableAutoAbi() callconv(.c) void {
    if (!abi.enter(0x0804231C)) return;
    const idx = abi.read8(abi.read32(0x08042364) +% rt.sext16(abi.read16(abi.read32(abi.read32(0x08042368)) +% 0x22)));
    rt.r[0] = idx;
    rt.r[1] = 0;
    if (!abi.call(co.coSubtableEntryReadAbi, 0x08042333)) return;
    const dst_holder = abi.read32(0x0804236C);
    rt.r[1] = abi.read32(dst_holder);
    if (!dma.copyVramCheckedCall(0x0804233B)) return;
    const base = abi.read32(0x08042370);
    var i: u32 = 0;
    while (i <= 5) : (i += 1) {
        rt.r[0] = abi.read32(dst_holder) +% ((i * 3) << 6);
        rt.r[1] = (i << 8) +% base;
        rt.r[2] = 0xC0;
        if (!dma.copyAutoAbiCall(0x08042353)) return;
    }
    abi.retLr();
}

pub fn uiShopCopyCoTagOverlayAutoAbi() callconv(.c) void {
    if (!abi.enter(0x08042374)) return;
    rt.r[13] -%= 4;
    abi.write16(rt.r[13], 0);
    const holder = abi.read32(0x080423D0);
    abi.write32(holder, rt.r[13]);
    abi.write32(holder +% 4, abi.read32(0x080423D4));
    abi.write32(holder +% 8, abi.read32(0x080423D8));
    const co_table = abi.read32(0x080423DC);
    const base = abi.read32(0x080423E4);
    var i: u32 = 0;
    while (i <= 3) : (i += 1) {
        rt.r[0] = abi.read8(co_table +% rt.sext16(abi.read16(abi.read32(abi.read32(0x080423E0)) +% 0x22)));
        if (!abi.call(co.coTagOverlayPtrAbi, 0x080423A3)) return;
        rt.r[0] = rt.r[0] +% (i << 7);
        rt.r[1] = (i << 8) +% base;
        rt.r[2] = 0x80;
        if (!dma.copyAutoAbiCall(0x080423B3)) return;
    }
    rt.r[0] = 0x78;
    rt.r[1] = 0x88;
    rt.r[2] = 0;
    if (!abi.call(dialogs.uiDlgAnimSlotSpawn2Abi, 0x080423C7)) return;
    rt.r[13] +%= 4;
    abi.retLr();
}


fn uploadCoTagAndPalSlot(co_id: u32, slot: u32, comptime tiles_ret: u32, comptime pal_ret: u32) bool {
    rt.r[0] = co_id;
    rt.r[1] = ((slot << 20) +% (@as(u32, 0xA8) << 15)) >> 16;
    if (!abi.call(co.coTagTilesUploadAbi, tiles_ret)) return false;
    rt.r[0] = co_id;
    rt.r[1] = slot +% 2;
    return abi.call(co.coUnitPaletteUploadSlotAbi, pal_ret);
}

pub fn uiShopUploadCoTagAndPalAAbi() callconv(.c) void {
    if (!abi.enter(0x080423E8)) return;
    const holder = abi.read32(0x0804245C);
    const st = abi.read32(holder);
    rt.r[0] = (abi.read8(st +% 0x43) +% rt.sext16(abi.read16(st +% 0x22))) -% 3;
    if (!math.modSigned32Call(0x080423FF)) return;
    var idx: u32 = rt.r[0] & 0xFF;
    const co_table = abi.read32(0x08042460);
    var slot: u32 = 0;
    while (slot <= 7) : (slot += 1) {
        const limit_m1: u32 = abi.read8(abi.read32(holder) +% 0x43) -% 1;
        if (@as(i32, @bitCast(idx)) > @as(i32, @bitCast(limit_m1))) idx = 0;
        const co_id = abi.read8(co_table +% idx);
        if (!uploadCoTagAndPalSlot(co_id, slot, 0x0804242B, 0x08042433)) return;
        const cur_st = abi.read32(holder);
        abi.write8(cur_st +% 0x24 +% slot, @truncate(co_id));
        abi.write8(cur_st +% 0x2C +% slot, @truncate(slot));
        idx = (idx +% 1) & 0xFF;
    }
    if (!abi.call(uiShopCopyCoTagOverlayAutoAbi, 0x08042457)) return;
    abi.retLr();
}

pub fn uiShopUploadCoTagAndPalBAbi() callconv(.c) void {
    if (!abi.enter(0x08042464)) return;
    const st = abi.read32(abi.read32(0x08042484));
    const slot = abi.read8(st +% 0x33);
    const count = abi.read8(st +% 0x43);
    const base_idx = rt.sext16(abi.read16(st +% 0x22));
    rt.r[0] = if (abi.read16(st +% 0x38) != 1)
        base_idx +% 3
    else
        (count +% base_idx) -% 3;
    rt.r[1] = count;
    if (!math.modSigned32Call(0x08042497)) return;
    const co_id = abi.read8(abi.read32(0x080424C8) +% (rt.r[0] & 0xFF));
    if (!uploadCoTagAndPalSlot(co_id, slot, 0x080424B1, 0x080424B9)) return;
    abi.write8(abi.read32(abi.read32(0x080424CC)) +% 0x2B, @truncate(co_id));
    abi.retLr();
}

pub fn uiShopPanelHelperAbi() callconv(.c) void {
    if (!abi.enter(0x080424D0)) return;
    const holder = abi.read32(0x08042524);
    const st = abi.read32(holder);
    if (abi.read16(st +% 0x38) != 0xB) {
        const saved = abi.read8(st +% 0x2C);
        var idx: u32 = 0;
        while (idx <= 6) {
            const nxt = idx +% 1;
            const cur_st = abi.read32(holder);
            abi.write8(cur_st +% 0x24 +% idx, abi.read8(cur_st +% 0x24 +% nxt));
            abi.write8(cur_st +% 0x2C +% idx, abi.read8(cur_st +% 0x2C +% nxt));
            idx = nxt & 0xFFFF;
        }
        abi.write8(abi.read32(holder) +% 0x33, saved);
    } else {
        const saved = abi.read8(st +% 0x32);
        var idx: u32 = 6;
        while (idx != 0) {
            const prev = idx -% 1;
            const cur_st = abi.read32(holder);
            abi.write8(cur_st +% 0x24 +% idx, abi.read8(cur_st +% 0x24 +% prev));
            abi.write8(cur_st +% 0x2C +% idx, abi.read8(cur_st +% 0x2C +% prev));
            idx = prev & 0xFFFF;
        }
        const cur_st = abi.read32(holder);
        abi.write8(cur_st +% 0x24, abi.read8(cur_st +% 0x2B));
        abi.write8(cur_st +% 0x2C, abi.read8(cur_st +% 0x33));
        abi.write8(cur_st +% 0x33, saved);
    }
    abi.retLr();
}

pub fn uiShopKillProcAndQueueOamAbi() callconv(.c) void {
    if (!abi.enter(0x080427D0)) return;
    const holder = abi.read32(0x080427F0);
    const st = abi.read32(holder);
    const state_val: i32 = @bitCast(rt.sext16(abi.read16(st +% 0x38)));
    if (state_val >= 1 and (state_val <= 2 or state_val == 0xB or state_val == 0xC)) {
        if (state_val <= 2) {
            abi.write16(st +% 0x38, @truncate(abi.read16(st +% 0x38) +% 0xA));
            abi.write16(st +% 0x3A, 0);
        }
        const st2 = abi.read32(holder);
        const cnt: u32 = abi.read16(st2 +% 0x3A) +% 1;
        abi.write16(st2 +% 0x3A, @truncate(cnt));
        const cnt_s: i32 = @bitCast(rt.asrConst(cnt << 16, 16));
        if (cnt_s > 0xB) {
            if (!abi.call(uiShopPanelHelperAbi, 0x08042813)) return;
            const st3 = abi.read32(holder);
            abi.write16(st3 +% 0x38, 0);
            abi.write16(st3 +% 0x3C, 4);
        }
        rt.r[0] = abi.read32(0x08042840);
        if (!proc.killProcByCallbackCall(0x08042823)) return;
        rt.r[0] = abi.read32(0x08042844);
        if (!proc.killProcByCallbackCall(0x08042829)) return;
    }
    rt.r[0] = abi.read32(0x08042848);
    rt.r[1] = 0x7E;
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x08042831)) return;
    rt.r[0] = abi.read32(0x0804284C);
    rt.r[1] = 0x7F;
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x08042839)) return;
    abi.retLr();
}

pub fn uiShopPlaySfxCueAbi() callconv(.c) void {
    if (!abi.enter(0x08042A80)) return;
    const ctx = rt.r[0];
    const flags = abi.read16(abi.read32(abi.read32(0x08042AC0)) +% 4);
    if ((flags & 0x9) != 0) {
        abi.write32(ctx +% 8, 0);
        const p4 = abi.read32(0x08042AC4);
        const p2 = abi.read32(0x08042AC8);
        const st = abi.read32(abi.read32(0x08042ACC));
        const val = abi.read8(abi.read32(0x08042AD0) +% rt.sext16(abi.read16(st +% 0x22)));
        abi.write8(p2 +% abi.read8(st +% 0x44), val);
        abi.write8(p4, val);
        if (!sound.playSfxCall(0x71, 0x08042ABD)) return;
    } else {
        const flag32 = abi.read8(abi.read32(0x08042B14) +% 0x32);
        if (flag32 == 0 and (flags & 0x2) != 0) {
            const p2 = abi.read32(0x08042B18);
            const st = abi.read32(abi.read32(0x08042B1C));
            const val = abi.read8(abi.read32(0x08042B20) +% rt.sext16(abi.read16(st +% 0x22)));
            abi.write8(p2 +% abi.read8(st +% 0x44), val);
            if (!sound.playSfxCall(0x66, 0x08042B07)) return;
            abi.write16(abi.read32(0x08042B24), 1);
            abi.write32(ctx +% 8, flag32);
        }
    }
    abi.retLr();
}

