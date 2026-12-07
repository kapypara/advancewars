//! CO-Power & Battle Cutscene FX (relocated from `link.zig`).

const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
const scene_bg = @import("scene_bg.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const save_flash = @import("../save_flash.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

pub fn linkFxCursorOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x0806A7EC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const ctx = rt.r[0];
    const tbl = abi.read32(0x0806A85C);
    const idx_ptr = ctx +% 0x44;

    const off0 = rt.sext16(abi.read16(tbl +% (rt.sext16(abi.read16(idx_ptr)) << 1)));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(off0 +% abi.read32(ctx +% 0x24)))))));
    rt.r[1] = rt.sext16(abi.read16(ctx +% 0x28));
    rt.r[2] = abi.read32(ctx +% 0x3C);
    rt.r[3] = abi.read16(ctx +% 0x40);
    if (!hw.drawDispatchCall(0x0806A819)) return;

    const off1 = rt.sext16(abi.read16(tbl +% (rt.sext16(abi.read16(idx_ptr)) << 1)));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(off1 +% 0x7D))))));
    rt.r[1] = rt.sext16(abi.read16(ctx +% 0x28));
    rt.r[2] = abi.read32(0x0806A860);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x0806A835)) return;

    rt.r[0] = rt.sext16(abi.read16(tbl +% (rt.sext16(abi.read16(idx_ptr)) << 1)));
    rt.r[1] = abi.read32(ctx +% 0x28);
    if (!abi.call(linkFxSpriteDrawDispatchAbi, 0x0806A847)) return;

    const timer_ptr = ctx +% 0x42;
    const timer = abi.read16(timer_ptr);
    if (rt.sext16(timer) == 0) {
        if (rt.sext16(abi.read16(idx_ptr)) == 0) {
            if (!scene_bg.call643CF(proc.bg2OffsetShadowSetAbi, 0x0806A871)) return;
        }
        const next = abi.read16(idx_ptr) +% 2;
        abi.write16(idx_ptr, next);
        if (next == 0x12) {
            rt.r[0] = abi.read8(abi.read32(0x0806A88C));
            if (!scene_bg.call643CF(proc.procSlotFlagsClearBit1Abi, 0x0806A887)) return;
        }
    } else {
        abi.write16(timer_ptr, @truncate(timer -% 1));
    }

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn scaleOrbitTrig(raw: u32) u32 {
    const s: i32 = @as(i16, @truncate(@as(i32, @bitCast(raw)))) *% 5;
    var scaled: i32 = @bitCast(@as(u32, @bitCast(s)) << 4);
    if (scaled < 0) scaled +%= @bitCast(abi.read32(0x0806AC3C));
    return @bitCast(scaled >> 14);
}

pub fn linkFxOrbitProcSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806ABA8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    var r8_cur: u32 = 0;
    var r7: u32 = 0;
    while (r7 <= 0xF) : (r7 +%= 1) {
        rt.r[0] = abi.read32(0x0806AC38);
        rt.r[1] = 1;
        if (!proc.spawnProcCall(0x0806ABBD)) return;
        const p = rt.r[0];

        const angle_raw: i32 = @bitCast(r8_cur << 3);
        const angle_biased: i32 = if (angle_raw < 0) angle_raw +% 0xF else angle_raw;
        const angle: u32 = @bitCast(angle_biased >> 4);

        rt.r[0] = angle;
        if (!math.cosDegCall(0x0806ABD3)) return;
        abi.write32(p +% 0x24, scaleOrbitTrig(rt.r[0]));
        abi.write32(p +% 0x28, 0);

        rt.r[0] = angle;
        if (!math.sinDegCall(0x0806ABF3)) return;
        abi.write32(p +% 0x2C, scaleOrbitTrig(rt.r[0]));

        rt.r[0] = r7;
        rt.r[1] = 0xA;
        if (!math.modSigned32Call(0x0806AC11)) return;
        abi.write16(p +% 0x46, @truncate(rt.r[0]));
        abi.write16(p +% 0x44, @truncate(r7));
        r8_cur +%= 0x2D;
    }

    rt.r[0] = abi.read32(0x0806AC40);
    rt.r[1] = 1;
    if (!proc.spawnProcCall(0x0806AC2F)) return;

    rt.r[8] = saved_r8;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxKillAndAllocSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806AC44)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const flag_ptr = abi.read32(0x0806AC8C);
    abi.write8(flag_ptr, 1);
    abi.write16(flag_ptr +% 2, @truncate(rt.r[0]));

    const script_primary = abi.read32(0x0806AC90);
    rt.r[0] = script_primary;
    if (!proc.allocProcSlotCall(0x0806AC57)) return;
    const slot_a: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
    if (slot_a == -1) {
        rt.r[0] = abi.read32(0x0806AC94);
        if (!proc.allocProcSlotCall(0x0806AC69)) return;
        const slot_b: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
        if (slot_b == slot_a) {
            rt.r[0] = abi.read32(0x0806AC98);
            if (!scene_bg.call643CF(proc.procKillByScriptDefAbi, 0x0806AC77)) return;
            rt.r[0] = script_primary;
            if (!scene_bg.call643CF(proc.procKillByScriptDefAbi, 0x0806AC7D)) return;
            rt.r[0] = script_primary;
            rt.r[1] = 1;
            if (!scene_bg.call643CF(proc.procSpawnChildAbi, 0x0806AC85)) return;
        }
    }

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxTriggerCosTransformAbi() callconv(.c) void {
    if (!abi.enter(0x0806B0AC)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[13] -%= 4;
    const ctx = rt.r[0];
    const timer_ptr = ctx +% 0x42;
    const timer = abi.read16(timer_ptr);
    if (rt.sext16(timer) == 0) {
        const step_ptr = ctx +% 0x44;
        const step = abi.read16(step_ptr);
        if (@as(i16, @bitCast(step)) > 0) {
            abi.write16(step_ptr, step -% 1);
            const val: i32 = @bitCast(abi.read32(ctx +% 0x2C) *% 3);
            const biased: i32 = if (val < 0) val +% 3 else val;
            abi.write32(ctx +% 0x2C, @bitCast(biased >> 2));
            if (abi.read16(step_ptr) == 0xA) {
                const p1 = abi.read32(0x0806B114);
                abi.write16(p1 +% 4, abi.read16(p1 +% 4) -% 1);
            }
        }
        rt.r[0] = abi.read32(ctx +% 0x24);
        rt.r[1] = abi.read32(ctx +% 0x28);
        rt.r[2] = abi.read32(ctx +% 0x2C);
        rt.r[3] = abi.read8(ctx +% 0x48);
        abi.write32(rt.r[13], abi.read16(ctx +% 0x1C));
        if (!scene_bg.call643CF(linkFxCosTransformDrawAbi, 0x0806B10B)) return;
    } else {
        abi.write16(timer_ptr, timer -% 1);
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn divBy64Signed(raw: u32) u32 {
    const s: i32 = @as(i16, @truncate(@as(i32, @bitCast(raw))));
    const biased: i32 = if (s < 0) s +% 0x3F else s;
    return @bitCast(biased >> 6);
}

pub fn linkFxPanelAdvanceStepAbi() callconv(.c) void {
    if (!abi.enter(0x0806B13C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    const ctx = rt.r[0];

    if (rt.sext16(abi.read16(abi.read32(0x0806B15C) +% 4)) != 0) {
        rt.r[0] = abi.read8(abi.read32(0x0806B160));
        if (!proc.clearProcSlotCall(0x0806B159)) return;
    } else {
        const step_ptr = ctx +% 0x44;
        abi.write16(step_ptr, abi.read16(step_ptr) -% 1);

        rt.r[0] = 0;
        if (!math.cosDegCall(0x0806B175)) return;
        const r8_val = divBy64Signed(rt.r[0]);

        rt.r[0] = 0;
        if (!math.sinDegCall(0x0806B189)) return;
        const sin0_s: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
        rt.r[0] = @bitCast(-(sin0_s << 2));
        rt.r[1] = rt.sext16(abi.read16(step_ptr)) << 5;
        if (!math.divSigned32Call(0x0806B199)) return;
        const d0 = rt.sext16(@truncate(rt.r[0]));

        rt.r[0] = 0;
        if (!math.sinDegCall(0x0806B1A3)) return;
        const d1 = divBy64Signed(rt.r[0]);

        rt.r[0] = 0;
        if (!math.cosDegCall(0x0806B1B5)) return;
        const cos1_s: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
        rt.r[0] = @bitCast(cos1_s << 2);
        rt.r[1] = rt.sext16(abi.read16(step_ptr)) << 5;
        if (!math.divSigned32Call(0x0806B1C3)) return;
        abi.write32(rt.r[13], rt.sext16(@truncate(rt.r[0])));

        rt.r[0] = 0;
        rt.r[1] = r8_val;
        rt.r[2] = d0;
        rt.r[3] = d1;
        if (!sprite_anim.stepSpriteAnimCall(0x0806B1D5)) return;

        const x: i32 = @as(i16, @truncate(@as(i32, @bitCast(abi.read32(ctx +% 0x24) +% 0x78))));
        const y_raw = abi.read32(ctx +% 0x28) -% (abi.read16(step_ptr) -% 0x58);
        const y: i32 = @as(i16, @truncate(@as(i32, @bitCast(y_raw))));
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        rt.r[2] = abi.read32(0x0806B210);
        rt.r[3] = (@as(u32, abi.read16(ctx +% 0x1C)) << 18) >> 16;
        if (!hw.drawDispatchCall(0x0806B1F5)) return;

        if (@as(i16, @bitCast(abi.read16(step_ptr))) <= 1) {
            rt.r[0] = abi.read8(abi.read32(0x0806B214));
            if (!proc.clearProcSlotCall(0x0806B205)) return;
        }
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPanelProcSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806B2EC)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 0x10;
    const tbl_base = abi.read32(0x0806B398);
    const state_ptr = abi.read32(0x0806B39C);

    const grid_slots = [_]struct { field_off: u32, stack_off: u32, ret_addr: u32 }{
        .{ .field_off = 0x04, .stack_off = 0x0, .ret_addr = 0x0806B311 },
        .{ .field_off = 0x0C, .stack_off = 0x3, .ret_addr = 0x0806B32D },
        .{ .field_off = 0x14, .stack_off = 0x6, .ret_addr = 0x0806B349 },
        .{ .field_off = 0x1C, .stack_off = 0x9, .ret_addr = 0x0806B367 },
        .{ .field_off = 0x24, .stack_off = 0xC, .ret_addr = 0x0806B383 },
    };
    inline for (grid_slots) |slot| {
        const idx = abi.read16(state_ptr +% 2) -% 0x60;
        const entry = tbl_base +% ((idx *% 5) << 3);
        rt.r[0] = abi.read16(entry +% slot.field_off);
        rt.r[1] = rt.r[13] +% slot.stack_off;
        rt.r[2] = rt.r[13] +% (slot.stack_off + 1);
        rt.r[3] = rt.r[13] +% (slot.stack_off + 2);
        if (!abi.call(linkFxDivModGridCalcAbi, slot.ret_addr)) return;
    }

    abi.write16(state_ptr +% 4, 0);
    const meta_tbl = abi.read32(0x0806B404);
    var i: u32 = 0;
    while (i <= 0xE) : (i +%= 1) {
        const val = abi.read8(rt.r[13] +% i);
        if (val != 0xFF) {
            rt.r[0] = if (val == 0xA) abi.read32(0x0806B3A4) else abi.read32(0x0806B400);
            rt.r[1] = 0;
            if (!proc.spawnProcCall(0x0806B3B1)) return;
            const child = rt.r[0];
            const meta = meta_tbl +% (i << 2);
            abi.write32(child +% 0x24, rt.sext8(abi.read8(meta +% 0)));
            abi.write32(child +% 0x28, rt.sext8(abi.read8(meta +% 1)));
            abi.write32(child +% 0x2C, 0xC8);
            abi.write16(child +% 0x1C, abi.read8(rt.r[13] +% i));
            abi.write8(child +% 0x48, @truncate(i));
            abi.write16(child +% 0x44, 0x10);
            const delay = rt.sext8(abi.read8(meta +% 2)) *% 3;
            abi.write16(child +% 0x42, @truncate(delay));
            const counter_ptr = abi.read32(0x0806B408);
            abi.write16(counter_ptr +% 4, abi.read16(counter_ptr +% 4) +% 1);
        }
    }

    rt.r[13] +%= 0x10;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPlaySignedSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806BC6C)) return;
    abi.pushRegs(&.{ 4, 14 });
    const ctx = rt.r[0];
    const timer_ptr = ctx +% 0x42;
    var timer_s: i16 = @bitCast(abi.read16(timer_ptr) -% 1);
    if (timer_s < 0) timer_s = 0;
    abi.write16(timer_ptr, @bitCast(timer_s));

    if (timer_s == 1) {
        rt.r[0] = if ((abi.read16(ctx +% 0x46) & 1) != 0) @as(u32, 0x7F) else @as(u32, 0x7E);
        if (!abi.call(sound.playSignedSfxAbi, 0x0806BCA1)) return;
    }

    if (rt.sext16(abi.read16(timer_ptr)) == 0) {
        const idx_ptr = ctx +% 0x44;
        const idx = rt.sext16(abi.read16(idx_ptr));
        if ((abi.read16(ctx +% 0x46) & 1) != 0) {
            const v = rt.sext16(abi.read16(abi.read32(0x0806BCD8) +% (idx << 1)));
            rt.r[0] = (0x30 -% v) & abi.read32(0x0806BCDC);
        } else {
            rt.r[0] = rt.sext16(abi.read16(abi.read32(0x0806BD14) +% (idx << 1)));
        }
        abi.write32(ctx +% 0x24, rt.r[0]);
        const y_base: i32 = @bitCast(abi.read32(ctx +% 0x2C));
        const y_off = abi.read16(abi.read32(0x0806BD18));
        abi.write32(ctx +% 0x28, @as(u32, @bitCast(y_base >> 8)) -% y_off);
        const cur = abi.read16(idx_ptr);
        if (rt.sext16(cur) != 0) {
            abi.write16(idx_ptr, cur -% 1);
        }
    }

    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxDivAndPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806BE2C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const ctx = rt.r[0];
    const timer_ptr = ctx +% 0x42;
    var timer_s: i16 = @bitCast(abi.read16(timer_ptr) -% 1);
    if (timer_s < 0) timer_s = 0;
    abi.write16(timer_ptr, @bitCast(timer_s));

    if (timer_s == 0) {
        const r1 = abi.read32(ctx +% 0x34) +% abi.read32(ctx +% 0x38);
        abi.write32(ctx +% 0x34, r1);
        const r0_s: i32 = @bitCast(abi.read32(ctx +% 0x30) +% r1);
        abi.write32(ctx +% 0x30, @bitCast(r0_s));
        const limit: i32 = 0xC0 << 5;
        if (r0_s <= limit) {
            abi.write32(ctx +% 0x30, @bitCast(limit));
            rt.r[0] = 0 -% r1;
            rt.r[1] = 6;
            if (!math.divSigned32Call(0x0806BE6D)) return;
            abi.write32(ctx +% 0x34, rt.r[0]);
            const flag_ptr = ctx +% 0x48;
            if (abi.read8(flag_ptr) == 0) {
                rt.r[0] = 0x79;
                if (!scene_bg.call643CF(sound.playSignedSfxAbi, 0x0806BE7F)) return;
                abi.write8(flag_ptr, 1);
            }
        }
        abi.write32(ctx +% 0x24, @bitCast(@as(i32, @bitCast(abi.read32(ctx +% 0x30))) >> 8));
        abi.write32(ctx +% 0x28, @bitCast(@as(i32, @bitCast(abi.read32(ctx +% 0x2C))) >> 8));
    }

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxSpawnChildAndCheckTeamAbi() callconv(.c) void {
    if (!abi.enter(0x0806C21C)) return;
    abi.pushRegs(&.{ 4, 14 });
    const dst = abi.read32(0x0806C250);
    const src = abi.read32(0x0806C254);
    abi.write16(dst +% 2, abi.read8(src +% 2));
    if (!abi.call(linkFxSlotStateCheckAbi, 0x0806C22B)) return;

    if (abi.read8(src +% 1) == 2) {
        if (!abi.call(campaign.world_map.campaignFlowCheckArmyAliveAbi, 0x0806C235)) return;
        if (rt.r[0] != 0) {
            if (!scene_bg.call643CF(linkFxActiveMaskQueryAbi, 0x0806C23D)) return;
            if (@as(i32, @bitCast(rt.r[0])) >= 0) {
                rt.r[0] = abi.read32(0x0806C258);
                rt.r[1] = 1;
                if (!scene_bg.call643CF(proc.procSpawnChildAbi, 0x0806C249)) return;
            }
        }
    }

    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxSpawnDamageBurstDivAbi() callconv(.c) void {
    if (!abi.enter(0x0806C430)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const base_x = rt.r[0];
    const base_y = rt.r[1];
    const dmg_state = abi.read32(0x0806C45C);

    rt.r[0] = abi.read32(dmg_state +% 0x14);
    rt.r[1] = 0x14;
    if (!bios.divSwiCall(0x0806C441)) return;

    var count: i32 = undefined;
    if (@as(i32, @bitCast(rt.r[0] +% 1)) > 0x5F) {
        count = 0x10;
    } else {
        rt.r[0] = abi.read32(dmg_state +% 0x14);
        rt.r[1] = 0x14;
        if (!bios.divSwiCall(0x0806C44F)) return;
        rt.r[0] +%= 1;
        rt.r[1] = 6;
        if (!math.divSigned32Call(0x0806C457)) return;
        count = @bitCast(rt.r[0]);
    }

    var i: i32 = 0;
    while (i < count) : (i +%= 1) {
        const row: i32 = (if (i < 0) i +% 3 else i) >> 2;
        const col: i32 = i -% (row << 2);
        rt.r[0] = base_x +% @as(u32, @bitCast(col << 5));
        rt.r[1] = base_y +% @as(u32, @bitCast(row << 5));
        rt.r[2] = @bitCast(i);
        rt.r[3] = 0;
        if (!scene_bg.call643CF(battle.scene_ui.battleAnimSpawnDamageBurstProcAbi, 0x0806C487)) return;
    }

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxDrawOverlayAndSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806C6D8)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 4;
    const flag = rt.r[0];
    const value = rt.r[1];
    if (value > abi.read32(0x0806C6E8)) {
        while (true) {}
    }

    rt.r[0] = 6;
    rt.r[1] = 0x66;
    rt.r[2] = abi.read32(0x0806C778);
    rt.r[3] = abi.read32(0x0806C77C) +% (if (flag != 0) @as(u32, 0x10) else @as(u32, 0));
    if (!hw.drawDispatchCall(0x0806C6FF)) return;

    rt.r[0] = value;
    rt.r[1] = rt.r[13];
    rt.r[2] = rt.r[13] +% 1;
    rt.r[3] = rt.r[13] +% 2;
    if (!abi.call(linkFxDivModGridCalcAbi, 0x0806C70F)) return;

    const base_tbl = abi.read32(0x0806C780);
    const tile_bias = abi.read32(0x0806C784);
    const digit_slots = [_]struct { stack_off: u32, x: u32, ret_addr: u32, optional: bool }{
        .{ .stack_off = 0, .x = 0x03, .ret_addr = 0x0806C72D, .optional = true },
        .{ .stack_off = 1, .x = 0x0F, .ret_addr = 0x0806C74B, .optional = true },
        .{ .stack_off = 2, .x = 0x1B, .ret_addr = 0x0806C763, .optional = false },
    };
    inline for (digit_slots) |slot| {
        const d = abi.read8(rt.r[13] +% slot.stack_off);
        if (!slot.optional or d != 0xFF) {
            rt.r[0] = slot.x;
            rt.r[1] = 0x7E;
            rt.r[2] = base_tbl;
            rt.r[3] = ((@as(u32, d) << 18) +% tile_bias) >> 16;
            if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, slot.ret_addr)) return;
        }
    }

    rt.r[0] = 0x2A;
    rt.r[1] = 0x7E;
    rt.r[2] = base_tbl;
    rt.r[3] = abi.read32(0x0806C788);
    if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806C76F)) return;

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxDrawBoxAndBgShadowAbi() callconv(.c) void {
    if (!abi.enter(0x0806A6BC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    rt.r[13] -%= 4;
    const ctx = rt.r[0];
    const timer_ptr = ctx +% 0x42;
    const timer = abi.read16(timer_ptr);

    if (rt.sext16(timer) == 0) {
        const tbl = abi.read32(0x0806A788);
        const idx_ptr = ctx +% 0x44;

        const off0 = abi.read16(tbl +% (rt.sext16(abi.read16(idx_ptr)) << 1));
        rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(off0 +% abi.read32(ctx +% 0x24)))))));
        rt.r[1] = rt.sext16(abi.read16(ctx +% 0x28));
        rt.r[2] = abi.read32(ctx +% 0x3C);
        rt.r[3] = abi.read16(ctx +% 0x40);
        if (!hw.drawDispatchCall(0x0806A707)) return;

        const off1 = abi.read16(tbl +% (rt.sext16(abi.read16(idx_ptr)) << 1));
        rt.r[0] = rt.sext16(off1 +% 0x7D);
        rt.r[1] = rt.sext16(abi.read16(ctx +% 0x28));
        rt.r[2] = abi.read32(0x0806A78C);
        rt.r[3] = 0;
        if (!hw.drawDispatchCall(0x0806A723)) return;

        if (rt.sext16(abi.read16(idx_ptr)) == 0) {
            const win_base = abi.read32(0x0806A790);
            const win_cfg = abi.read32(0x0806A794);
            abi.write32(rt.r[13], 0x80 << 7);
            rt.r[0] = win_base;
            rt.r[1] = win_cfg;
            rt.r[2] = 0x11;
            rt.r[3] = (abi.read32(ctx +% 0x28) << 13) >> 16;
            if (!scene_bg.call643CF(proc.fadeWindowRangeConfigAbi, 0x0806A747)) return;

            abi.write32(rt.r[13], 0x80 << 7);
            rt.r[0] = win_base;
            rt.r[1] = win_cfg;
            rt.r[2] = 0xC;
            rt.r[3] = (abi.read32(ctx +% 0x28) << 13) >> 16;
            if (!scene_bg.call643CF(proc.fadeWindowRangeConfigAbi, 0x0806A759)) return;

            if (!scene_bg.call643CF(proc.bg2OffsetShadowSetAbi, 0x0806A75D)) return;
        }

        const idx_s: i16 = @bitCast(abi.read16(idx_ptr));
        if (idx_s > 0) {
            rt.r[0] = rt.sext16(abi.read16(tbl +% (@as(u32, @bitCast(@as(i32, idx_s))) << 1)));
            rt.r[1] = abi.read32(ctx +% 0x28);
            if (!scene_bg.call643CF(linkFxSpriteDrawDispatchAbi, 0x0806A773)) return;
            abi.write16(idx_ptr, abi.read16(idx_ptr) -% 1);
        }
    } else {
        abi.write16(timer_ptr, timer -% 1);
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn cosTransformDivScale(
    comptime trig_fn: fn () callconv(.c) void,
    comptime trig_ret: u32,
    comptime div_ret: u32,
    negate: bool,
    scale_val: u32,
) ?u32 {
    rt.r[0] = 0;
    if (!scene_bg.call643CF(trig_fn, trig_ret)) return null;
    const raw: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) << 2;
    rt.r[0] = @bitCast(if (negate) -%raw else raw);
    rt.r[1] = scale_val;
    if (!scene_bg.call643CF(math.divsi3Abi, div_ret)) return null;
    return rt.sext16(@truncate(rt.r[0]));
}

pub fn linkFxCosTransformDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806A988)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 0x18;

    const arg0 = rt.r[0];
    const arg1 = rt.r[1];
    const arg2 = rt.r[2];
    const arg3 = rt.r[3];
    const arg4 = abi.read32(rt.r[13] +% 0x2C);

    const r5_const: u32 = 0x80 << 2;
    const denom = r5_const -% arg2;
    rt.r[0] = arg0 << 9;
    rt.r[1] = denom;
    if (!math.divSigned32Call(0x0806A9AB)) return;
    const screen_x = rt.r[0] +% 0x78;

    rt.r[0] = arg1 << 9;
    rt.r[1] = denom;
    if (!math.divSigned32Call(0x0806A9B9)) return;
    const screen_y = rt.r[0] +% 0x50;

    const scale_val = (arg2 *% 3) +% (0x80 << 1);
    if (@as(i32, @bitCast(scale_val)) <= @as(i32, @bitCast(r5_const)) and scale_val == (0x80 << 1)) {
        rt.r[0] = rt.sext16(@truncate(screen_x));
        rt.r[1] = rt.sext16(@truncate(screen_y));
        rt.r[2] = abi.read32(0x0806A9FC);
        rt.r[3] = (arg4 << 18) >> 16;
        if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806A9FB)) return;
    } else {
        const gt_limit = @as(i32, @bitCast(scale_val)) > @as(i32, @bitCast(r5_const));
        const tbl_ptr = if (gt_limit) abi.read32(0x0806A9DC) else abi.read32(0x0806AA9C);
        const obj_ptr = abi.read32(tbl_ptr +% (arg3 << 2));
        const tile_attr = if (gt_limit) (arg4 << 20) >> 16 else (arg4 << 18) >> 16;

        const m00 = cosTransformDivScale(math.cosDegQ12Abi, 0x0806AA19, 0x0806AA23, false, scale_val) orelse return;
        const m01 = cosTransformDivScale(math.sinDegQ12Abi, 0x0806AA2F, 0x0806AA3B, true, scale_val) orelse return;
        const m10 = cosTransformDivScale(math.sinDegQ12Abi, 0x0806AA47, 0x0806AA51, false, scale_val) orelse return;
        const m11 = cosTransformDivScale(math.cosDegQ12Abi, 0x0806AA5D, 0x0806AA67, false, scale_val) orelse return;

        abi.write32(rt.r[13], m11);
        rt.r[0] = arg3;
        rt.r[1] = m00;
        rt.r[2] = m01;
        rt.r[3] = m10;
        if (!scene_bg.call643CF(sprite_anim.oamAffineMatrixWriteAbi, 0x0806AA79)) return;

        rt.r[0] = rt.sext16(@truncate(screen_x));
        rt.r[1] = rt.sext16(@truncate(screen_y));
        rt.r[2] = obj_ptr;
        rt.r[3] = tile_attr;
        if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806AA8D)) return;
    }

    rt.r[13] +%= 0x18;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxTrigStepPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0806ACB8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    rt.r[13] -%= 4;

    const step_ptr = rt.r[0] +% 0x44;
    abi.write16(step_ptr, abi.read16(step_ptr) -% 1);
    const step0 = rt.sext16(abi.read16(step_ptr));

    rt.r[0] = step0 *% 0xB;
    if (!math.cosDegCall(0x0806ACD9)) return;
    const step1 = rt.sext16(abi.read16(step_ptr));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = (8 -% step1) << 5;
    if (!math.divSigned32Call(0x0806ACEB)) return;
    const m00 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = step1 *% 0xB;
    if (!math.sinDegCall(0x0806ACF9)) return;
    const neg_sin: i32 = -(@as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) << 2);
    const y_off: u32 = @bitCast((if (neg_sin < 0) neg_sin +% 0xFF else neg_sin) >> 8);

    rt.r[0] = rt.sext16(abi.read16(step_ptr)) *% 0xB;
    if (!scene_bg.call643CF(math.sinDegQ12Abi, 0x0806AD13)) return;
    const step2 = rt.sext16(abi.read16(step_ptr));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = (8 -% step2) << 5;
    if (!scene_bg.call643CF(math.divsi3Abi, 0x0806AD23)) return;
    const m01 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = step2 *% 0xB;
    if (!scene_bg.call643CF(math.cosDegQ12Abi, 0x0806AD2F)) return;
    abi.write32(rt.r[13], divBy64Signed(rt.r[0]));

    rt.r[0] = 0x1F;
    rt.r[1] = m00;
    rt.r[2] = y_off;
    rt.r[3] = m01;
    if (!scene_bg.call643CF(sprite_anim.oamAffineMatrixWriteAbi, 0x0806AD49)) return;

    const tbl_obj = abi.read32(0x0806ADA4);
    var i: u32 = 0;
    while (i <= 4) : (i +%= 1) {
        const cur_step: u32 = abi.read16(step_ptr);
        rt.r[0] = @bitCast(@as(i32, @bitCast((cur_step << 18) +% (@as(u32, 0x94) << 16))) >> 16);
        rt.r[1] = abi.read8(i +% abi.read32(0x0806ADA8));
        const obj_idx: u32 = @bitCast((@as(i32, @bitCast(cur_step << 16)) >> 17) << 2);
        rt.r[2] = abi.read32(tbl_obj +% obj_idx);
        rt.r[3] = ((i << 18) +% abi.read32(0x0806ADAC)) >> 16;
        if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806AD79)) return;

        if (i == 0) {
            const y0 = abi.read8(abi.read32(0x0806ADFC));
            rt.r[0] = 0;
            if (!scene_bg.call643CF(linkFxTransformPrepAbi, 0x0806ADC3)) return;
            rt.r[3] = (rt.r[0] +% (0xB0 << 8)) & 0xFFFF;
            rt.r[0] = 0x84;
            rt.r[1] = y0;
            rt.r[2] = abi.read32(0x0806AE00);
            if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806ADD9)) return;
        } else {
            const yi = abi.read8(i +% abi.read32(0x0806ADB0));
            rt.r[0] = i;
            if (!scene_bg.call643CF(linkFxTransformPrepAbi, 0x0806AD89)) return;
            rt.r[3] = (rt.r[0] +% ((i +% 0xB) << 12)) & 0xFFFF;
            rt.r[0] = 0x94;
            rt.r[1] = yi;
            rt.r[2] = abi.read32(0x0806ADB4);
            if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806ADA1)) return;
        }
    }

    if (rt.sext16(abi.read16(step_ptr)) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x0806AE04));
        if (!scene_bg.call643CF(proc.procSlotFlagsClearBit1Abi, 0x0806ADEF)) return;
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxTrigStepSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0806AEB0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 4;

    const step_ptr = rt.r[0] +% 0x44;
    abi.write16(step_ptr, abi.read16(step_ptr) +% 1);
    const step0 = rt.sext16(abi.read16(step_ptr));
    const base_deg: u32 = 0xB4 << 1;

    rt.r[0] = base_deg -% (0xB *% step0);
    if (!math.cosDegCall(0x0806AEDF)) return;
    const step1 = rt.sext16(abi.read16(step_ptr));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = (8 -% step1) << 5;
    if (!math.divSigned32Call(0x0806AEF1)) return;
    const m00 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = base_deg -% (0xB *% step1);
    if (!math.sinDegCall(0x0806AF01)) return;
    const neg_sin: i32 = -(@as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) << 2);
    const y_off: u32 = @bitCast((if (neg_sin < 0) neg_sin +% 0xFF else neg_sin) >> 8);

    rt.r[0] = base_deg -% (0xB *% rt.sext16(abi.read16(step_ptr)));
    if (!scene_bg.call643CF(math.sinDegQ12Abi, 0x0806AF21)) return;
    const step2 = rt.sext16(abi.read16(step_ptr));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = (8 -% step2) << 5;
    if (!scene_bg.call643CF(math.divsi3Abi, 0x0806AF31)) return;
    const m01 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = base_deg -% (0xB *% step2);
    if (!scene_bg.call643CF(math.cosDegQ12Abi, 0x0806AF3F)) return;
    abi.write32(rt.r[13], divBy64Signed(rt.r[0]));

    rt.r[0] = 0x1F;
    rt.r[1] = m00;
    rt.r[2] = y_off;
    rt.r[3] = m01;
    if (!scene_bg.call643CF(sprite_anim.oamAffineMatrixWriteAbi, 0x0806AF59)) return;

    const tbl_obj = abi.read32(0x0806AFB8);
    var i: u32 = 0;
    while (i <= 4) : (i +%= 1) {
        const cur_step: u32 = abi.read16(step_ptr);
        const x_off = rt.sext16(@truncate(cur_step)) << 2;
        rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(0x94 -% x_off))))));
        rt.r[1] = abi.read8(i +% abi.read32(0x0806AFBC));
        const obj_idx: u32 = @bitCast((@as(i32, @bitCast(cur_step << 16)) >> 17) << 2);
        rt.r[2] = abi.read32(tbl_obj +% obj_idx);
        rt.r[3] = ((i << 18) +% abi.read32(0x0806AFC0)) >> 16;
        if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806AF8D)) return;

        if (i == 0) {
            const y0 = abi.read8(abi.read32(0x0806B010));
            rt.r[0] = 0;
            if (!scene_bg.call643CF(linkFxTransformPrepAbi, 0x0806AFD7)) return;
            rt.r[3] = (rt.r[0] +% (0xB0 << 8)) & 0xFFFF;
            rt.r[0] = 0x84;
            rt.r[1] = y0;
            rt.r[2] = abi.read32(0x0806B014);
            if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806AFED)) return;
        } else {
            const yi = abi.read8(i +% abi.read32(0x0806AFC4));
            rt.r[0] = i;
            if (!scene_bg.call643CF(linkFxTransformPrepAbi, 0x0806AF9D)) return;
            rt.r[3] = (rt.r[0] +% ((i +% 0xB) << 12)) & 0xFFFF;
            rt.r[0] = 0x94;
            rt.r[1] = yi;
            rt.r[2] = abi.read32(0x0806AFC8);
            if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806AFB5)) return;
        }
    }

    if (abi.read16(step_ptr) == 7) {
        rt.r[0] = abi.read8(abi.read32(0x0806B018));
        if (!scene_bg.call643CF(proc.procSlotFlagsClearBit1Abi, 0x0806B001)) return;
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxTrigHandlerStepAbi() callconv(.c) void {
    if (!abi.enter(0x0806B218)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    const ctx = rt.r[0];
    const step_ptr = ctx +% 0x44;
    if (rt.sext16(abi.read16(step_ptr)) != 0) {
        abi.write16(step_ptr, abi.read16(step_ptr) -% 2);
    }

    rt.r[0] = 0;
    if (!math.cosDegCall(0x0806B23B)) return;
    const step0 = rt.sext16(abi.read16(step_ptr));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = (0x10 -% step0) << 4;
    if (!math.divSigned32Call(0x0806B24D)) return;
    const m00 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0806B259)) return;
    const neg_sin: i32 = -(@as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) << 2);
    const m01: u32 = @bitCast((if (neg_sin < 0) neg_sin +% 0xFF else neg_sin) >> 8);

    rt.r[0] = 0;
    if (!scene_bg.call643CF(math.sinDegQ12Abi, 0x0806B26D)) return;
    const step1 = rt.sext16(abi.read16(step_ptr));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = (0x10 -% step1) << 4;
    if (!scene_bg.call643CF(math.divsi3Abi, 0x0806B27D)) return;
    const m10 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!scene_bg.call643CF(math.cosDegQ12Abi, 0x0806B287)) return;
    abi.write32(rt.r[13], divBy64Signed(rt.r[0]));

    rt.r[0] = 0xF;
    rt.r[1] = m00;
    rt.r[2] = m01;
    rt.r[3] = m10;
    if (!scene_bg.call643CF(sprite_anim.oamAffineMatrixWriteAbi, 0x0806B2A1)) return;

    const s_val: i32 = @as(i16, @bitCast(abi.read16(step_ptr)));
    const s_half: i32 = (s_val + @intFromBool(s_val < 0)) >> 1;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(abi.read32(ctx +% 0x24) +% @as(u32, @bitCast(s_half)) +% 0x78))))));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(abi.read32(ctx +% 0x28) +% 0x50))))));
    rt.r[2] = abi.read32(0x0806B2E4);
    rt.r[3] = (@as(u32, abi.read16(ctx +% 0x1C)) << 18) >> 16;
    if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806B2C9)) return;

    if (abi.read16(step_ptr) == 2) {
        const cnt_ptr = abi.read32(0x0806B2E8);
        abi.write16(cnt_ptr +% 4, abi.read16(cnt_ptr +% 4) -% 1);
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxMaskedSpriteDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0806B48C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const ctx = rt.r[0];
    const parent = abi.read32(ctx +% 0x20);
    if (abi.read16(parent +% 0x42) == 1) {
        rt.r[0] = rt.sext16(abi.read16(ctx +% 0x46));
        const idx_p = rt.sext16(abi.read16(parent +% 0x46));
        rt.r[1] = rt.sext8(abi.read8(idx_p +% abi.read32(0x0806B51C) +% 0x20));
        if (!abi.call(linkFxUploadPaletteAndSetAbi, 0x0806B4BB)) return;
    }

    const p = abi.read32(ctx +% 0x20);
    if (rt.sext16(abi.read16(p +% 0x42)) == 0) {
        const tile_idx_ptr = ctx +% 0x46;
        rt.r[0] = rt.sext16(@truncate(abi.read32(p +% 0x24) +% 0x4C));
        rt.r[1] = rt.sext16(@truncate(abi.read32(p +% 0x28) +% 0x8));
        rt.r[2] = abi.read32(0x0806B520);
        rt.r[3] = ((@as(u32, abi.read16(tile_idx_ptr)) << 18) +% abi.read32(0x0806B524)) >> 16;
        if (!hw.drawDispatchCall(0x0806B4ED)) return;

        const p2 = abi.read32(ctx +% 0x20);
        const slot_idx = rt.sext16(abi.read16(tile_idx_ptr));
        const dx = rt.sext8(abi.read8(abi.read32(0x0806B528) +% slot_idx)) << 3;
        abi.write32(ctx +% 0x24, abi.read32(p2 +% 0x24) +% dx -% 4);
        const base_y = abi.read32(p2 +% 0x28);
        const y = if (slot_idx == 0) (base_y -% 0x28) & 0xFF else base_y -% 4;
        abi.write32(ctx +% 0x28, y);

        rt.r[0] = ctx;
        if (!scene_bg.call643CF(hw.drawMaskedSpriteDescAbi, 0x0806B537)) return;

        if (abi.read16(abi.read32(ctx +% 0x20) +% 0x1C) != 0 and slot_idx == 0) {
            rt.r[0] = abi.read8(abi.read32(0x0806B554));
            if (!scene_bg.call643CF(proc.procSlotFlagsClearBit1Abi, 0x0806B54F)) return;
        }
    }

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn maskedCompositeTrigScale(
    comptime trig_fn: anytype,
    comptime trig_ret: u32,
    comptime div1_ret: u32,
    comptime div2_ret: u32,
    negate: bool,
    half_denom: bool,
    step_ptr: u32,
) ?u32 {
    rt.r[0] = 0;
    if (!trig_fn(trig_ret)) return null;
    const raw: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) << 2;
    const num: u32 = @bitCast(if (negate) -%raw else raw);
    const diff = 8 -% rt.sext16(abi.read16(step_ptr));
    rt.r[0] = 0x100;
    rt.r[1] = if (half_denom) @bitCast(@as(i32, @bitCast(diff)) >> 1) else diff;
    if (!math.divSigned32Call(div1_ret)) return null;
    rt.r[1] = rt.r[0];
    rt.r[0] = num;
    if (!math.divSigned32Call(div2_ret)) return null;
    return rt.sext16(@truncate(rt.r[0]));
}

pub fn linkFxTrigMaskedCompositeAbi() callconv(.c) void {
    if (!abi.enter(0x0806B558)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 4;

    const ctx = rt.r[0];
    const step_ptr = ctx +% 0x44;
    abi.write16(step_ptr, abi.read16(step_ptr) -% 1);

    const m00 = maskedCompositeTrigScale(math.cosDegCall, 0x0806B57B, 0x0806B597, 0x0806B59F, false, true, step_ptr) orelse return;
    const m01 = maskedCompositeTrigScale(math.sinDegCall, 0x0806B5AD, 0x0806B5C5, 0x0806B5CD, true, false, step_ptr) orelse return;
    const m10 = maskedCompositeTrigScale(math.sinDegCall, 0x0806B5D9, 0x0806B5F3, 0x0806B5FB, false, true, step_ptr) orelse return;
    const m11 = maskedCompositeTrigScale(math.cosDegCall, 0x0806B607, 0x0806B623, 0x0806B62B, false, false, step_ptr) orelse return;

    abi.write32(rt.r[13], m11);
    rt.r[0] = 0x1F;
    rt.r[1] = m00;
    rt.r[2] = m01;
    rt.r[3] = m10;
    if (!sprite_anim.stepSpriteAnimCall(0x0806B63D)) return;

    const parent = abi.read32(ctx +% 0x20);
    const tile_idx_ptr = ctx +% 0x46;
    rt.r[0] = rt.sext16(@truncate(abi.read32(parent +% 0x24) +% 0x4C));
    rt.r[1] = rt.sext16(@truncate(abi.read32(parent +% 0x28) +% 0x8));
    rt.r[2] = abi.read32(0x0806B694);
    rt.r[3] = ((@as(u32, abi.read16(tile_idx_ptr)) << 18) +% abi.read32(0x0806B698)) >> 16;
    if (!hw.drawDispatchCall(0x0806B663)) return;

    const parent2 = abi.read32(ctx +% 0x20);
    const dx = rt.sext8(abi.read8(abi.read32(0x0806B69C) +% rt.sext16(abi.read16(tile_idx_ptr)))) << 3;
    abi.write32(ctx +% 0x24, abi.read32(parent2 +% 0x24) +% dx -% 4);
    const base_y = abi.read32(parent2 +% 0x28);
    const y = if (rt.sext16(abi.read16(parent2 +% 0x46)) == 0) (base_y -% 0x28) & 0xFF else base_y -% 4;
    abi.write32(ctx +% 0x28, y);

    rt.r[0] = rt.sext16(abi.read16(ctx +% 0x24));
    rt.r[1] = rt.sext16(abi.read16(ctx +% 0x28));
    rt.r[2] = abi.read32(0x0806B700);
    const tile_attr_ptr = ctx +% 0x40;
    rt.r[3] = abi.read16(tile_attr_ptr);
    if (!hw.drawDispatchCall(0x0806B6B9)) return;

    if (rt.sext16(abi.read16(step_ptr)) == 0) {
        abi.write16(tile_idx_ptr, 4);
        rt.r[0] = 4;
        if (!abi.call(linkFxTransformPrepAbi, 0x0806B6D1)) return;
        abi.write16(tile_attr_ptr, @truncate(rt.r[0] +% (@as(u32, 0xF0) << 8)));
        rt.r[0] = 4;
        rt.r[1] = rt.sext8(abi.read8(abi.read32(0x0806B704) +% 0x21));
        if (!abi.call(linkFxUploadPaletteAndSetAbi, 0x0806B6E7)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806B708));
        if (!proc.clearProcSlotCall(0x0806B6EF)) return;
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxTrigHandlerMaskedAbi() callconv(.c) void {
    if (!abi.enter(0x0806B70C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 4;

    const ctx = rt.r[0];
    const step_ptr = ctx +% 0x44;

    rt.r[0] = 0;
    if (!math.cosDegCall(0x0806B721)) return;
    const cos0_num: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    const denom = 8 -% rt.sext16(abi.read16(step_ptr));
    rt.r[0] = 0x100;
    rt.r[1] = denom;
    if (!math.divSigned32Call(0x0806B741)) return;
    rt.r[1] = rt.r[0];
    rt.r[0] = cos0_num;
    if (!math.divSigned32Call(0x0806B749)) return;
    const m00 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0806B755)) return;
    const neg_sin: i32 = -(@as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) << 2);
    const m01: u32 = @bitCast((if (neg_sin < 0) neg_sin +% 0xFF else neg_sin) >> 8);

    rt.r[0] = 0;
    if (!scene_bg.call643CF(math.sinDegQ12Abi, 0x0806B769)) return;
    const sin1_num: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[0] = 0x100;
    rt.r[1] = 8 -% rt.sext16(abi.read16(step_ptr));
    if (!scene_bg.call643CF(math.divsi3Abi, 0x0806B77D)) return;
    rt.r[1] = rt.r[0];
    rt.r[0] = sin1_num;
    if (!scene_bg.call643CF(math.divsi3Abi, 0x0806B785)) return;
    const m10 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!scene_bg.call643CF(math.cosDegQ12Abi, 0x0806B78F)) return;
    abi.write32(rt.r[13], divBy64Signed(rt.r[0]));

    rt.r[0] = 0x1F;
    rt.r[1] = m00;
    rt.r[2] = m01;
    rt.r[3] = m10;
    if (!scene_bg.call643CF(sprite_anim.oamAffineMatrixWriteAbi, 0x0806B7A9)) return;

    const parent = abi.read32(ctx +% 0x20);
    const tile_idx_ptr = ctx +% 0x46;
    rt.r[0] = rt.sext16(@truncate(abi.read32(parent +% 0x24) +% 0x4C));
    rt.r[1] = rt.sext16(@truncate(abi.read32(parent +% 0x28) +% 0x8));
    rt.r[2] = abi.read32(0x0806B828);
    rt.r[3] = ((@as(u32, abi.read16(tile_idx_ptr)) << 18) +% abi.read32(0x0806B82C)) >> 16;
    if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806B7CF)) return;

    const parent2 = abi.read32(ctx +% 0x20);
    const dx = rt.sext8(abi.read8(abi.read32(0x0806B830) +% rt.sext16(abi.read16(tile_idx_ptr)))) << 3;
    const x_pos = abi.read32(parent2 +% 0x24) +% dx -% 4;
    const y_pos = abi.read32(parent2 +% 0x28);
    abi.write32(ctx +% 0x24, x_pos);
    abi.write32(ctx +% 0x28, y_pos);
    rt.r[0] = rt.sext16(@truncate(x_pos));
    rt.r[1] = rt.sext16(@truncate(y_pos));
    rt.r[2] = abi.read32(0x0806B834);
    rt.r[3] = abi.read16(ctx +% 0x40);
    if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806B7FF)) return;

    const next = abi.read16(step_ptr) +% 1;
    abi.write16(step_ptr, next);
    if (next == 8) {
        abi.write32(ctx +% 0x3C, abi.read32(0x0806B838));
        rt.r[0] = abi.read8(abi.read32(0x0806B83C));
        if (!scene_bg.call643CF(proc.procSlotFlagsClearBit1Abi, 0x0806B819)) return;
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

const MaskedSpriteDrawCfg = struct {
    cos0: u32,
    d1a: u32,
    d1b: u32,
    sin0: u32,
    sin1: u32,
    d2a: u32,
    d2b: u32,
    cos1: u32,
    mat: u32,
    tbl_obj: u32,
    tbl_dx: u32,
    draw: u32,
};

fn maskedSpriteDrawCore(ctx: u32, comptime cfg: MaskedSpriteDrawCfg) bool {
    const step_ptr = ctx +% 0x44;

    rt.r[0] = 0;
    if (!math.cosDegCall(cfg.cos0)) return false;
    const cos0_num: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[0] = 0x100;
    rt.r[1] = 8 -% rt.sext16(abi.read16(step_ptr));
    if (!math.divSigned32Call(cfg.d1a)) return false;
    rt.r[1] = rt.r[0];
    rt.r[0] = cos0_num;
    if (!math.divSigned32Call(cfg.d1b)) return false;
    const m00 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.sinDegCall(cfg.sin0)) return false;
    const neg_sin: i32 = -(@as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) << 2);
    const m01: u32 = @bitCast((if (neg_sin < 0) neg_sin +% 0xFF else neg_sin) >> 8);

    rt.r[0] = 0;
    if (!scene_bg.call643CF(math.sinDegQ12Abi, cfg.sin1)) return false;
    const sin1_num: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[0] = 0x100;
    rt.r[1] = 8 -% rt.sext16(abi.read16(step_ptr));
    if (!scene_bg.call643CF(math.divsi3Abi, cfg.d2a)) return false;
    rt.r[1] = rt.r[0];
    rt.r[0] = sin1_num;
    if (!scene_bg.call643CF(math.divsi3Abi, cfg.d2b)) return false;
    const m10 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!scene_bg.call643CF(math.cosDegQ12Abi, cfg.cos1)) return false;
    abi.write32(rt.r[13], divBy64Signed(rt.r[0]));

    const parent = abi.read32(ctx +% 0x20);
    rt.r[0] = rt.sext16(abi.read16(parent +% 0x46)) +% 0x10;
    rt.r[1] = m00;
    rt.r[2] = m01;
    rt.r[3] = m10;
    if (!scene_bg.call643CF(sprite_anim.oamAffineMatrixWriteAbi, cfg.mat)) return false;

    const slot_idx = abi.read32(ctx +% 0x2C);
    abi.write32(ctx +% 0x3C, abi.read32(abi.read32(cfg.tbl_obj) +% (slot_idx << 2)));
    const parent2 = abi.read32(ctx +% 0x20);
    const dx = @as(u32, abi.read8(slot_idx +% abi.read32(cfg.tbl_dx))) << 3;
    abi.write32(ctx +% 0x24, abi.read32(parent2 +% 0x24) +% dx);
    abi.write32(ctx +% 0x28, abi.read32(parent2 +% 0x28));

    rt.r[0] = ctx;
    return scene_bg.call643CF(hw.drawMaskedSpriteDescAbi, cfg.draw);
}

pub fn linkFxMaskedSpriteDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0806B8E0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 4;

    const ctx = rt.r[0];
    const step_ptr = ctx +% 0x44;
    abi.write16(step_ptr, abi.read16(step_ptr) -% 1);

    if (!maskedSpriteDrawCore(ctx, .{
        .cos0 = 0x0806B8FF,
        .d1a = 0x0806B919,
        .d1b = 0x0806B921,
        .sin0 = 0x0806B92D,
        .sin1 = 0x0806B941,
        .d2a = 0x0806B955,
        .d2b = 0x0806B95D,
        .cos1 = 0x0806B967,
        .mat = 0x0806B989,
        .tbl_obj = 0x0806B9D4,
        .tbl_dx = 0x0806B9D8,
        .draw = 0x0806B9AF,
    })) return;

    if (rt.sext16(abi.read16(step_ptr)) == 0) {
        abi.write32(ctx +% 0x2C, abi.read32(ctx +% 0x2C) +% 1);
        rt.r[0] = abi.read8(abi.read32(0x0806B9DC));
        if (!scene_bg.call643CF(proc.procSlotFlagsClearBit1Abi, 0x0806B9C5)) return;
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxMaskedSpriteDrawCAbi() callconv(.c) void {
    if (!abi.enter(0x0806B9E0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 4;

    const ctx = rt.r[0];
    if (!maskedSpriteDrawCore(ctx, .{
        .cos0 = 0x0806B9F5,
        .d1a = 0x0806BA13,
        .d1b = 0x0806BA1B,
        .sin0 = 0x0806BA27,
        .sin1 = 0x0806BA3B,
        .d2a = 0x0806BA4F,
        .d2b = 0x0806BA57,
        .cos1 = 0x0806BA61,
        .mat = 0x0806BA83,
        .tbl_obj = 0x0806BAD0,
        .tbl_dx = 0x0806BAD4,
        .draw = 0x0806BAA9,
    })) return;

    const step_ptr = ctx +% 0x44;
    const next = abi.read16(step_ptr) +% 1;
    abi.write16(step_ptr, next);
    if (next == 8) {
        rt.r[0] = abi.read8(abi.read32(0x0806BAD8));
        if (!scene_bg.call643CF(proc.procSlotFlagsClearBit1Abi, 0x0806BABF)) return;
    }

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxFlushAndMaskedDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806BB60)) return;
    abi.pushRegs(&.{ 4, 14 });
    const ctx = rt.r[0];
    const parent = abi.read32(ctx +% 0x20);
    if (rt.sext16(abi.read16(parent +% 0x42)) == 0) {
        const px = abi.read32(parent +% 0x24);
        const py = abi.read32(parent +% 0x28);
        abi.write32(ctx +% 0x24, px);
        abi.write32(ctx +% 0x28, py);
        rt.r[0] = rt.sext16(@truncate(px +% 0xA0));
        rt.r[1] = rt.sext16(@truncate(py));
        rt.r[2] = abi.read32(0x0806BC10);
        rt.r[3] = 0;
        if (!hw.drawDispatchCall(0x0806BB8D)) return;

        const sprite_tbl = abi.read32(0x0806BC14);
        const slots = [_]struct { off: u32, dx: u32, ret_addr: u32, use_643cf: bool }{
            .{ .off = 0x49, .dx = 0x80, .ret_addr = 0x0806BBB1, .use_643cf = false },
            .{ .off = 0x4A, .dx = 0x8D, .ret_addr = 0x0806BBD5, .use_643cf = true },
            .{ .off = 0x4B, .dx = 0x9A, .ret_addr = 0x0806BBF9, .use_643cf = true },
        };
        inline for (slots) |slot| {
            const v = abi.read8(ctx +% slot.off);
            if (v != 0xFF) {
                rt.r[0] = rt.sext16(@truncate(abi.read32(ctx +% 0x24) +% slot.dx));
                rt.r[1] = rt.sext16(@truncate(abi.read32(ctx +% 0x28) +% 8));
                rt.r[2] = sprite_tbl;
                rt.r[3] = @as(u32, v) << 2;
                if (slot.use_643cf) {
                    if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, slot.ret_addr)) return;
                } else {
                    if (!hw.drawDispatchCall(slot.ret_addr)) return;
                }
            }
        }

        if (abi.read32(ctx +% 0x3C) == abi.read32(0x0806BC18)) {
            if (!scene_bg.call643CF(linkFxFlushShadowPaletteAbi, 0x0806BC05)) return;
        }
        rt.r[0] = ctx;
        if (!scene_bg.call643CF(hw.drawMaskedSpriteDescAbi, 0x0806BC0B)) return;
    }

    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxLoadCoCutsceneAssetsAbi() callconv(.c) void {
    if (!abi.enter(0x0806C4B0)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 4;

    const wram_dst: u32 = @as(u32, 0x80) << 18;
    if (!abi.call(proc.fadeChannelInitAbi, 0x0806C4BD)) return;

    const reg_base = abi.read32(0x0806C670);
    abi.write8(reg_base +% 0, (abi.read8(reg_base +% 0) & 0x20) | 0x42);
    abi.write8(reg_base +% 1, @truncate(((@as(u32, abi.read8(reg_base +% 1)) | 1) & 0xFFFFFFFD) | 0x1C));
    abi.write16(abi.read32(0x0806C674), 0xF);
    abi.write16(abi.read32(0x0806C678), 6);
    const r1_c = abi.read32(0x0806C67C);
    abi.write8(r1_c, abi.read8(r1_c) | 0x20);
    const r1_d = abi.read32(0x0806C680);
    abi.write8(r1_d, abi.read8(r1_d) & @as(u8, @truncate(0 -% @as(u32, 0x21))));

    if (!abi.call(proc.winBoxStyleInitAAbi, 0x0806C523)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x0806C527)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x0806C52B)) return;
    rt.r[0] = 0;
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0806C531)) return;

    const scene_state = abi.read32(0x0806C684);
    abi.write16(scene_state +% 0, 0);
    abi.write8(scene_state +% 2, 0);
    abi.write8(scene_state +% 3, 0);
    const co_ctx = abi.read32(0x0806C688);
    if (abi.read16(co_ctx +% 0xAC) != 0) {
        abi.write8(scene_state +% 3, 1);
    }
    if (abi.read16(co_ctx +% 0xAE) != 0) {
        abi.write8(scene_state +% 3, abi.read8(scene_state +% 3) +% 1);
    }

    if (abi.read8(scene_state +% 3) != 0) {
        rt.r[0] = abi.read32(0x0806C68C);
        rt.r[1] = wram_dst;
        if (!abi.call(bios.lz77UnCompWramAbi, 0x0806C56B)) return;
        abi.write32(rt.r[13], abi.read32(0x0806C694));
        rt.r[0] = abi.read32(0x0806C690);
        rt.r[1] = wram_dst;
        rt.r[2] = 0;
        rt.r[3] = 0xD;
        if (!hw.copyTileRectCall(0x0806C57B)) return;
    }

    rt.r[0] = abi.read32(0x0806C698);
    rt.r[1] = wram_dst;
    if (!abi.call(bios.lz77UnCompWramAbi, 0x0806C583)) return;
    abi.write32(rt.r[13], abi.read32(0x0806C694));
    rt.r[0] = abi.read32(0x0806C690);
    rt.r[1] = wram_dst;
    rt.r[2] = 0xC;
    rt.r[3] = 1;
    if (!hw.copyTileRectCall(0x0806C593)) return;

    rt.r[0] = abi.read32(0x0806C69C);
    rt.r[1] = abi.read32(0x0806C6A0);
    rt.r[2] = @as(u32, 0x80) << 1;
    if (!dma.enqueueOrCopyAbiCall(0x0806C59F)) return;

    rt.r[0] = 8;
    rt.r[1] = 0;
    rt.r[2] = 0;
    if (!abi.call(ui.dialogs.uiDlgDmaPaletteUpload12Abi, 0x0806C5A9)) return;
    if (!hw.markDisplayDirtyCall(0x0806C5AD)) return;
    if (!hw.markBgDirtyCall(0x0806C5B1)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0806C5B5)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0806C5B9)) return;

    const pal_base = abi.read32(0x0806C6A4);
    rt.r[0] = pal_base;
    rt.r[1] = @as(u32, 0x80) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0806C5C7)) return;

    const pal_off = (@as(u32, abi.read8(abi.read32(0x0806C6A8) +% (@as(u32, 0xD3) << 2))) << 5) +% (pal_base -% 0x80);
    rt.r[0] = pal_off;
    rt.r[1] = (@as(u32, 0xD3) << 2) -% 0xCC;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0806C5DF)) return;

    rt.r[0] = abi.read32(0x0806C6AC);
    rt.r[1] = @as(u32, 0xE0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0806C5EB)) return;

    rt.r[0] = abi.read32(0x0806C6B0);
    rt.r[1] = @as(u32, 0xE8) << 2;
    rt.r[2] = 0x60;
    if (!dma.copyPaletteCall(0x0806C5F7)) return;

    abi.write32(rt.r[13], @as(u32, 0x86) << 7);
    rt.r[0] = abi.read32(0x0806C6B4);
    rt.r[1] = abi.read32(0x0806C6B8);
    rt.r[2] = 0;
    rt.r[3] = 1;
    if (!hw.copyTileRectCall(0x0806C609)) return;

    rt.r[0] = abi.read32(0x0806C6BC);
    if (!abi.call(hw.uploadObjTiles580Abi, 0x0806C60F)) return;

    rt.r[0] = abi.read32(0x0806C6C0);
    rt.r[1] = abi.read32(0x0806C6C4);
    if (!hw.syncDisplayRegCall(0x0806C617)) return;

    rt.r[0] = abi.read32(0x0806C6C8);
    rt.r[1] = 0x45;
    if (!battle.damage.resolveCombatStateCall(0x0806C61F)) return;

    if (!abi.call(ui.world_map.uiDlgProcSpawn12Abi, 0x0806C623)) return;

    rt.r[0] = 0x68;
    rt.r[1] = 0x10;
    if (!abi.call(linkFxSpawnDamageBurstDivAbi, 0x0806C62B)) return;

    rt.r[0] = 0xF;
    rt.r[1] = abi.read32(0x0806C6CC);
    rt.r[2] = 7;
    if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0806C635)) return;

    const buf_arg = abi.read32(0x0806C6D0);
    rt.r[0] = buf_arg;
    rt.r[1] = 1;
    rt.r[2] = 0;
    if (!abi.call(ui.dialogs.uiDlgBufferAlloc1Abi, 0x0806C641)) return;

    abi.write32(rt.r[13], 2);
    rt.r[0] = 0x20;
    rt.r[1] = 0x44;
    rt.r[2] = buf_arg;
    rt.r[3] = 1;
    if (!abi.call(ui.dialogs.uiDlgResultMenuStep30Abi, 0x0806C651)) return;

    rt.r[0] = 0x20;
    rt.r[1] = 0x44;
    if (!abi.call(ui.screens.uiDialogStateWrite1A1EAbi, 0x0806C659)) return;

    if (abi.read8(scene_state +% 3) != 0) {
        rt.r[0] = abi.read32(0x0806C6D4);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x0806C667)) return;
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxTransformPrepAbi() callconv(.c) void {
    if (!abi.enter(0x0806A260)) return;
    rt.r[0] = if (rt.r[0] == 0)
        abi.read32(0x0806A278)
    else
        ((rt.r[0] << 19) +% abi.read32(0x0806A270)) >> 16;
    rt.recompReturn(rt.r[14]);
}

pub fn linkFxPanelMaskClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806CBDC)) return;
    abi.fetches(8);
    abi.write32(rt.r[0] +% 0x0, rt.r[1]);
    abi.write32(rt.r[0] +% 0x4, rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write32(rt.r[0] +% 0x8, rt.r[1]);
    abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn linkFxIrqHookStateResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806CCA4)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 8);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn linkFxIrqHookStateSetAbi() callconv(.c) void {
    if (!abi.enter(0x0806CD50)) return;
    abi.fetches(18);
    rt.r[13] -%= 0x4;
    rt.r[2] = rt.r[13];
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
    rt.r[1] = abi.read32(0x0806CD70);
    abi.write32(rt.r[1] +% 0x0, rt.r[2]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 5);
    abi.setRegNz(&rt.r[2], 0xC0);
    abi.setRegNz(&rt.r[2], rt.r[2] << 19);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    abi.write32(rt.r[1] +% 0x4, rt.r[0]);
    rt.r[0] = abi.read32(0x0806CD74);
    abi.write32(rt.r[1] +% 0x8, rt.r[0]);
    rt.r[0] = abi.read32(rt.r[1] +% 0x8);
    rt.r[13] +%= 0x4;
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn linkFxSpriteSlotWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0806CE28)) return;
    abi.fetches(10);
    rt.r[1] = abi.read32(0x0806CE38);
    abi.setRegNz(&rt.r[0], rt.r[0] << 8);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn linkFxWindowFlagGetAbi() callconv(.c) void {
    if (!abi.enter(0x0806CF28)) return;
    abi.fetches(7);
    abi.write32(rt.r[0] +% 0x4, rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write32(rt.r[0] +% 0x8, rt.r[1]);
    abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn linkFxWindowFlagSetAbi() callconv(.c) void {
    if (!abi.enter(0x0806CF34)) return;
    abi.fetches(11);
    rt.r[0] = abi.read32(0x0806CF48);
    abi.setRegNz(&rt.r[2], 0x0);
    rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
    abi.setRegNz(&rt.r[0], rt.r[1] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 5);
    rt.r[1] = abi.read32(0x0806CF4C);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn linkFxBindPaletteSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806A300)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5 = abi.read32(0x0806A320);
    var r4: u32 = 0;
    while (r4 <= 4) : (r4 += 1) {
        rt.r[0] = r4;
        rt.r[1] = rt.sext8(abi.read8(r4 +% r5));
        if (!abi.call(linkFxUploadPaletteAndSetAbi, 0x0806A313)) return;
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxTimerMaskResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A368)) return;
    abi.pushRegs(&.{ 4, 14 });
    var r1 = abi.read32(0x0806A384) +% 0x20;
    var r2 = abi.read32(0x0806A388);
    var r3: i32 = 4;
    while (r3 >= 0) : (r3 -= 1) {
        const val: u8 = if (abi.read16(r2 +% 0x4) == 0) (abi.read8(r1) | 0xFF) else abi.read8(r2);
        abi.write8(r1, val);
        r2 +%= 0x8;
        r1 +%= 0x1;
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxAllocAndClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806A45C)) return;
    abi.pushLr();
    rt.r[0] = abi.read32(0x0806A47C);
    if (!proc.allocProcSlotCall(0x0806A465)) return;
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) == -1) {
        rt.r[0] = abi.read8(abi.read32(0x0806A480));
        if (!proc.clearProcSlotCall(0x0806A479)) return;
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxSpawnAndClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806B01C)) return;
    abi.pushLr();
    if (abi.read16(abi.read32(0x0806B03C)) != 0) {
        rt.r[0] = abi.read8(abi.read32(0x0806B040));
        if (!proc.clearProcSlotCall(0x0806B02F)) return;
        rt.r[0] = abi.read32(0x0806B044);
        rt.r[1] = 0x8;
        if (!proc.spawnProcCall(0x0806B037)) return;
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxFlushShadowPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x0806C02C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const frame = abi.read32(abi.read32(0x0806C060)) >> 2;
    const pal_dst_base = abi.read32(0x0806C064);
    const pal_src = abi.read32(0x0806C068);
    const pal_off = abi.read32(0x0806C06C);
    var dst = pal_dst_base +% pal_off;
    var i: u32 = 1;
    while (i <= 0xF) : (i += 1) {
        const src_idx = ((frame -% i) & 0xF) << 1;
        abi.write16(dst, abi.read16(pal_src +% src_idx));
        dst +%= 2;
    }
    if (!abi.call(hw.flushShadowPalette, 0x0806C059)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxClearAndCheckActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0806C0F4)) return;
    abi.pushRegs(&.{ 4, 14 });
    const p42 = rt.r[0] +% 0x42;
    const v42 = rt.sext16(abi.read16(p42));
    if (v42 == 0) {
        if (!abi.call(linkFxPanelClearFlagsAbi, 0x0806C10D)) return;
        if (!abi.call(linkFxActiveMaskQueryAbi, 0x0806C111)) return;
        if (!abi.call(linkFxSpawnProjectileAndSfxAbi, 0x0806C115)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806C128));
        if (!proc.clearProcSlotCall(0x0806C11D)) return;
        abi.write16(p42, 0x32);
    } else {
        abi.write16(p42, @truncate(v42 -% 1));
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxClearActiveSlotOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x0806C12C)) return;
    abi.pushLr();
    const p42 = rt.r[0] +% 0x42;
    const v42 = rt.sext16(abi.read16(p42));
    if (v42 == 0) {
        const btn = abi.read16(abi.read32(abi.read32(0x0806C15C)) +% 0x4);
        if ((btn & 0x3) != 0) {
            rt.r[0] = abi.read8(abi.read32(0x0806C160));
            if (!proc.clearProcSlotCall(0x0806C159)) return;
        }
    } else {
        abi.write16(p42, @truncate(v42 -% 1));
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxCounterUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x0806C27C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r3 = rt.r[0];
    const target = abi.read32(r3 +% 0x28);
    var tbl = abi.read32(0x0806C2AC);
    var i: u32 = 0;
    while (i <= 4) : (i += 1) {
        if (target == rt.sext16(abi.read16(tbl))) {
            abi.write8(r3 +% 0x48, @truncate(i));
        }
        tbl +%= 2;
    }
    abi.write16(r3 +% 0x44, 0);
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxKillSecondaryProcAbi() callconv(.c) void {
    if (!abi.enter(0x0806C494)) return;
    abi.pushRegs(&.{ 4, 14 });
    var i: i32 = 0xF;
    while (i >= 0) : (i -= 1) {
        rt.r[0] = abi.read32(0x0806C4AC);
        if (!proc.killProcByCallbackCall(0x0806C49F)) return;
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPlaySfxAndDrawPanelsAbi() callconv(.c) void {
    if (!abi.enter(0x0806C8D0)) return;
    abi.pushLr();
    if (abi.read8(abi.read32(0x0806C900) +% 0x3) == 0x2) {
        if (!abi.call(linkFxDrawDualPanelsAndSfxAbi, 0x0806C8DF)) return;
    }
    const btn = abi.read16(abi.read32(abi.read32(0x0806C904)) +% 0x4);
    if ((btn & 0x2) != 0) {
        if (!sound.playSfxCall(0x66, 0x0806C8F3)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806C908));
        if (!proc.clearProcSlotCall(0x0806C8FB)) return;
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPushOamAffineAndDmaAbi() callconv(.c) void {
    if (!abi.enter(0x0806CAF0)) return;
    abi.pushLr();
    const r0_s: i32 = @bitCast(rt.r[0]);
    const r2 = abi.read32(0x0806CB08) & rt.r[1];
    if (r0_s >= 0) {
        rt.r[0] = (rt.r[0] << 7) +% abi.read32(0x0806CB30);
        rt.r[1] = ((r2 << 5) | (0x80 << 9)) +% (0xC0 << 19);
        rt.r[2] = 0x80;
        if (!dma.enqueueOrCopyAbiCall(0x0806CB2B)) return;
    } else {
        rt.r[0] = (r2 << 5) +% abi.read32(0x0806CB0C);
        rt.r[1] = 0x80;
        if (!abi.call(hw.pushOamSpriteAffineAbi, 0x0806CB07)) return;
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPanelClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806CB50)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const target = rt.r[0];
    var ptr = abi.read32(0x0806CB7C) +% (0xEA << 4);
    var i: i32 = 0x27;
    while (i >= 0) : (i -= 1) {
        if (abi.read32(ptr) == target) {
            rt.r[0] = @as(u32, @intCast(i)) & 0xFF;
            if (!proc.clearProcSlotCall(0x0806CB6D)) return;
        }
        ptr -%= 0x60;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPanelStateReadAbi() callconv(.c) void {
    if (!abi.enter(0x0806CB80)) return;
    abi.pushRegs(&.{ 4, 14 });
    const target = rt.r[0];
    var ptr = abi.read32(0x0806CB98) +% (0xEA << 4);
    var res: u32 = 0;
    var i: i32 = 0x27;
    while (i >= 0) : (i -= 1) {
        if (abi.read32(ptr) == target) {
            res = ptr;
            break;
        }
        ptr -%= 0x60;
    }
    rt.r[0] = res;
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn linkFxPanelOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x0806CBAC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const target = rt.r[0];
    var ptr = abi.read32(0x0806CBD8) +% (0xEA << 4);
    var i: i32 = 0x27;
    while (i >= 0) : (i -= 1) {
        if (abi.read32(ptr) == target) {
            rt.r[0] = @as(u32, @intCast(i)) & 0xFF;
            if (!abi.call(proc.procOverlayStepClusterAbi, 0x0806CBC9)) return;
        }
        ptr -%= 0x60;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPanelReleaseSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806CBE8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const target = rt.r[0];
    var ptr = abi.read32(0x0806CC14) +% (0xEA << 4);
    var i: i32 = 0x27;
    while (i >= 0) : (i -= 1) {
        if (abi.read32(ptr) != target) {
            rt.r[0] = @intCast(i);
            if (!abi.call(proc.procSlotReleaseAbi, 0x0806CC05)) return;
        }
        ptr -%= 0x60;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn registerIrqHandlerHelper(
    pool_on_cnt: u32,
    on_cnt_bit: u16,
    pool_on_flag: u32,
    on_flag_bit: u8,
    irq_id: u32,
    comptime ret_addr: u32,
    pool_off_cnt: u32,
    pool_off_mask: u32,
    pool_off_flag: u32,
    off_flag_clear: u8,
) void {
    abi.pushLr();
    const cb = rt.r[0];
    if (cb == 0) {
        const cnt_p = abi.read32(pool_off_cnt);
        abi.write16(cnt_p, @truncate(abi.read16(cnt_p) & abi.read32(pool_off_mask)));
        const flg_p = abi.read32(pool_off_flag);
        abi.write8(flg_p, abi.read8(flg_p) & (~off_flag_clear));
    } else {
        const cnt_p = abi.read32(pool_on_cnt);
        abi.write16(cnt_p, abi.read16(cnt_p) | on_cnt_bit);
        const flg_p = abi.read32(pool_on_flag);
        abi.write8(flg_p, abi.read8(flg_p) | on_flag_bit);
        rt.r[0] = irq_id;
        rt.r[1] = cb;
        if (!abi.call(hw.registerIrqHandler, ret_addr)) return;
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxRegisterIrqHandlerAAbi() callconv(.c) void {
    if (!abi.enter(0x0806CD78)) return;
    registerIrqHandlerHelper(0x0806CDA0, 0x4, 0x0806CDA4, 0x20, 0x2, 0x0806CD9D, 0x0806CDC4, 0x0806CDC8, 0x0806CDCC, 0x20);
}

pub fn linkFxRegisterIrqHandlerBAbi() callconv(.c) void {
    if (!abi.enter(0x0806CDD0)) return;
    registerIrqHandlerHelper(0x0806CDF8, 0x2, 0x0806CDFC, 0x10, 0x1, 0x0806CDF5, 0x0806CE1C, 0x0806CE20, 0x0806CE24, 0x10);
}

pub fn linkFxInvokeViaR6Abi() callconv(.c) void {
    if (!abi.enter(0x0806CEF8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const target = rt.r[0];
    const cb = rt.r[1];
    var ptr = abi.read32(0x0806CF24) +% (0xEA << 4);
    var i: i32 = 0x27;
    while (i >= 0) : (i -= 1) {
        if (abi.read32(ptr) == target) {
            rt.r[0] = ptr;
            rt.r[6] = cb;
            if (!abi.call(math.callViaR6, 0x0806CF15)) return;
        }
        ptr -%= 0x60;
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxSlotStateCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0806A1C8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const r12 = abi.read32(0x0806A204);
    const r6 = abi.read32(0x0806A208);
    var r7 = abi.read32(0x0806A20C);
    const r4 = abi.read32(0x0806A210);
    var r5 = abi.read32(0x0806A214);
    var idx: u32 = 0;
    while (idx <= 4) : (idx += 1) {
        const off = idx << 3;
        const slot = abi.read16(r4 +% 0x2) -% 0x60;
        const p0 = off +% (slot * 5 << 3) +% r6;
        abi.write32(r7, abi.read32(p0 +% 0x0));
        abi.write32(r7 +% 4, abi.read32(p0 +% 0x4));
        r7 +%= 8;
        const p1 = off +% r12;
        abi.write32(r5, abi.read32(p1 +% 0x0));
        abi.write32(r5 +% 4, abi.read32(p1 +% 0x4));
        r5 +%= 8;
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxSpriteDrawDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0806A218)) return;
    abi.pushLr();
    const x = rt.sext16(@truncate(rt.r[0]));
    const y = rt.sext16(@truncate(rt.r[1]));
    const parity = (abi.read32(abi.read32(0x0806A240)) +% rt.r[0]) & 0x1;
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[3] = 0;
    if (parity == 0) {
        rt.r[2] = abi.read32(0x0806A25C);
        if (!hw.drawDispatchCall(0x0806A259)) return;
    } else {
        rt.r[2] = abi.read32(0x0806A244);
        if (!hw.drawDispatchCall(0x0806A23D)) return;
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxUploadPaletteAndSetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A27C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r4 = rt.r[0];
    const r5 = rt.r[1];
    rt.r[0] = r5;
    rt.r[1] = r4 +% 0xB;
    if (!abi.call(co.coObjPaletteBankUploadAbi, 0x0806A28D)) return;
    if (r4 != 0) {
        rt.r[0] = r4;
        if (!abi.call(linkFxTransformPrepAbi, 0x0806A2AD)) return;
        rt.r[1] = rt.r[0] & 0xFFFF;
        rt.r[0] = r5;
        if (!abi.call(linkFxUploadLargeCoPortraitAbi, 0x0806A2B9)) return;
    } else {
        rt.r[0] = 0;
        if (!abi.call(linkFxTransformPrepAbi, 0x0806A297)) return;
        rt.r[2] = rt.r[0] & 0xFFFF;
        rt.r[0] = r5;
        rt.r[1] = 0x1;
        if (!abi.call(linkFxUploadCoSubtableGfxAbi, 0x0806A2A5)) return;
    }
    rt.r[0] = r5;
    rt.r[1] = (r4 << 2) +% abi.read32(0x0806A2CC);
    if (!abi.call(linkFxPushOamAffineAndDmaAbi, 0x0806A2C5)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPanelClearFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x0806A324)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const base_4 = abi.read32(0x0806A34C);
    const tbl_5 = abi.read32(0x0806A350);
    var dst = base_4 +% 0x20;
    var i: u32 = 0;
    while (i <= 4) : (i += 1) {
        const slot = abi.read16(base_4 +% 0x2) -% 0x60;
        const entry = (((slot * 5) +% i) << 3) +% tbl_5;
        const val: u8 = if (abi.read16(entry +% 0x4) == 0) 0xFF else abi.read8(entry);
        abi.write8(dst, val);
        dst +%= 1;
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPanelSpawnAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806A3E8)) return;
    abi.pushRegs(&.{ 4, 14 });
    const btn = abi.read16(abi.read32(abi.read32(0x0806A43C)) +% 0x4);
    if ((btn & 0x2) != 0) {
        if (!sound.playSfxCall(0x66, 0x0806A3FF)) return;
        rt.r[0] = abi.read32(0x0806A440);
        if (!proc.killProcByCallbackCall(0x0806A405)) return;
        const r4 = abi.read32(0x0806A444);
        rt.r[0] = r4;
        if (!abi.call(linkFxPanelClearSlotAbi, 0x0806A40D)) return;
        rt.r[0] = r4;
        if (!abi.call(linkFxPanelOverlayStepAbi, 0x0806A413)) return;
        rt.r[0] = abi.read32(0x0806A448);
        if (!proc.killProcByCallbackCall(0x0806A419)) return;
        rt.r[0] = abi.read32(0x0806A44C);
        if (!proc.killProcByCallbackCall(0x0806A41F)) return;
        rt.r[0] = abi.read32(0x0806A450);
        rt.r[1] = 0x1;
        if (!proc.spawnProcCall(0x0806A427)) return;
        rt.r[0] = abi.read32(0x0806A454);
        rt.r[1] = 0x1;
        if (!proc.spawnProcCall(0x0806A42F)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806A458));
        if (!proc.clearProcSlotCall(0x0806A437)) return;
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxSpawnOverlayProcAbi() callconv(.c) void {
    if (!abi.enter(0x0806A668)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r6 = rt.r[0];
    const r4 = rt.r[1];
    const r5 = rt.r[2];
    rt.r[0] = abi.read32(0x0806A6A8);
    rt.r[1] = 0x3;
    if (!proc.spawnProcCall(0x0806A679)) return;
    const p = rt.r[0];
    abi.write16(p +% 0x42, @truncate(r5));
    abi.write16(p +% 0x46, @truncate(r4));
    abi.write16(p +% 0x44, 0x11);
    abi.write32(p +% 0x28, r6);
    abi.write32(p +% 0x3C, abi.read32(abi.read32(0x0806A6AC) +% (r4 << 2)));
    abi.write16(p +% 0x40, 0);
    const r4_s: i32 = @bitCast(r4);
    abi.write32(p +% 0x24, if (r4_s > 1) 0x8 else @bitCast(@as(i32, -8)));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxPanelAudioResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A8F4)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 0x4;
    const sp = rt.r[13];
    const r3_in = rt.r[0];
    const r2_in = rt.r[1];
    const p_dma = abi.read32(0x0806A974);
    const busy_bit: u32 = 0x80 << 24;

    while ((abi.read32(p_dma +% 0x8) & busy_bit) != 0) {}

    const mask = abi.read32(0x0806A978);
    const base_7c = abi.read32(0x0806A97C);
    var r3 = ((r3_in & mask) << 5) +% base_7c;
    var r2 = ((r2_in & mask) << 5) +% base_7c;
    abi.write16(sp, 0);
    abi.write32(p_dma +% 0x0, sp);
    abi.write32(p_dma +% 0x4, r2);
    abi.write32(p_dma +% 0x8, abi.read32(0x0806A980));

    while ((abi.read32(p_dma +% 0x8) & busy_bit) != 0) {}

    const r5 = abi.read32(0x0806A984);
    var row: i32 = 0xA;
    while (row >= 0) : (row -= 1) {
        r2 +%= 0xA0;
        abi.write32(p_dma +% 0x0, r3);
        abi.write32(p_dma +% 0x4, r2);
        abi.write32(p_dma +% 0x8, r5);
        r3 +%= 0x40;
        r2 +%= 0x80;
        abi.write32(p_dma +% 0x0, r3);
        abi.write32(p_dma +% 0x4, r2);
        abi.write32(p_dma +% 0x8, r5);
        r3 +%= 0x40;
        r2 +%= 0xE0;
    }

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxTrigDrawDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0806AE08)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const tbl6 = abi.read32(0x0806AE4C);
    var r5: u32 = 0;
    while (r5 <= 4) : (r5 += 1) {
        rt.r[0] = 0x94;
        rt.r[1] = abi.read8(r5 +% abi.read32(0x0806AE50));
        rt.r[2] = abi.read32(0x0806AE58);
        rt.r[3] = ((r5 << 18) +% abi.read32(0x0806AE54)) >> 16;
        if (!hw.drawDispatchCall(0x0806AE25)) return;

        if (r5 != 0) {
            const r4 = abi.read8(r5 +% tbl6);
            rt.r[0] = r5;
            if (!abi.call(linkFxTransformPrepAbi, 0x0806AE33)) return;
            rt.r[3] = (rt.r[0] +% ((r5 +% 0xB) << 12)) & 0xFFFF;
            rt.r[0] = 0x94;
            rt.r[1] = r4;
            rt.r[2] = abi.read32(0x0806AE5C);
            if (!hw.drawDispatchCall(0x0806AE4B)) return;
        } else {
            const r4 = abi.read8(tbl6);
            rt.r[0] = 0;
            if (!abi.call(linkFxTransformPrepAbi, 0x0806AE69)) return;
            rt.r[3] = (rt.r[0] +% (0xB0 << 8)) & 0xFFFF;
            rt.r[0] = 0x84;
            rt.r[1] = r4;
            rt.r[2] = abi.read32(0x0806AE8C);
            if (!hw.drawDispatchCall(0x0806AE7F)) return;
        }
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxDivModGridCalcAbi() callconv(.c) void {
    if (!abi.enter(0x0806B048)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    var r4 = rt.r[0];
    const r7 = rt.r[1];
    const r6 = rt.r[2];
    const r5 = rt.r[3];
    if (r4 == 0) {
        abi.write8(r5, 0xA);
        abi.write8(r6, 0xA);
        abi.write8(r7, 0xFF);
    } else {
        rt.r[0] = r4;
        rt.r[1] = 0xA;
        if (!math.modSigned32Call(0x0806B067)) return;
        abi.write8(r5, @truncate(rt.r[0]));

        rt.r[0] = r4;
        rt.r[1] = 0xA;
        if (!math.divSigned32Call(0x0806B071)) return;
        r4 = rt.r[0];

        rt.r[0] = r4;
        rt.r[1] = 0xA;
        if (!math.modSigned32Call(0x0806B079)) return;
        abi.write8(r6, @truncate(rt.r[0]));

        rt.r[0] = r4;
        rt.r[1] = 0xA;
        if (!math.divSigned32Call(0x0806B083)) return;
        r4 = rt.r[0];

        rt.r[0] = r4;
        rt.r[1] = 0xA;
        if (!math.modSigned32Call(0x0806B08B)) return;
        abi.write8(r7, @truncate(rt.r[0]));
        if ((rt.r[0] & 0xFF) == 0) {
            if (abi.read8(r6) == 0) {
                abi.write8(r6, 0xFF);
            }
            if (abi.read8(r7) == 0) {
                abi.write8(r7, 0xFF);
            }
        }
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxActiveMaskQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0806B438)) return;
    abi.pushRegs(&.{ 4, 14 });
    const slot_base = abi.read16(abi.read32(0x0806B46C) +% 0x2) -% 0x60;
    var p0 = (slot_base * 5 << 3) +% abi.read32(0x0806B470);
    var p1 = abi.read32(0x0806B474);
    var res: u32 = @bitCast(@as(i32, -1));
    var idx: u32 = 0;
    while (idx <= 4) : (idx += 1) {
        if (abi.read16(p1 +% 0x4) != abi.read16(p0 +% 0x4) or
            abi.read8(p1 +% 0x0) != abi.read8(p0 +% 0x0) or
            abi.read16(p1 +% 0x2) != abi.read16(p0 +% 0x2))
        {
            res = idx;
            break;
        }
        p0 +%= 0x8;
        p1 +%= 0x8;
    }
    rt.r[0] = res;
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn linkFxParticleSpawnHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806B840)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r4 = rt.r[0];
    const r6 = rt.r[1];
    rt.r[0] = abi.read32(0x0806B868);
    rt.r[1] = 0x4;
    if (!proc.spawnProcCall(0x0806B84F)) return;
    const r5 = rt.r[0];
    abi.write32(r5 +% 0x20, r4);
    abi.write16(r5 +% 0x46, @truncate(r6));
    abi.write16(r5 +% 0x44, 0x8);
    abi.write32(r5 +% 0x3C, if (r6 == 0) abi.read32(0x0806B86C) else abi.read32(0x0806B890));
    rt.r[0] = r6;
    if (!abi.call(linkFxTransformPrepAbi, 0x0806B87B)) return;
    abi.write16(r5 +% 0x40, @truncate(rt.r[0] +% ((r6 +% 0xB) << 12)));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxMaskedSpriteClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806B894)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4 = rt.r[0];
    const r2 = abi.read32(r4 +% 0x20);
    if (rt.sext16(abi.read16(r2 +% 0x42)) == 0) {
        const tbl = abi.read32(0x0806B8D8);
        const off = @as(u32, abi.read8(abi.read32(r4 +% 0x2C) +% tbl)) << 3;
        abi.write32(r4 +% 0x24, abi.read32(r2 +% 0x24) +% off);
        abi.write32(r4 +% 0x28, abi.read32(r2 +% 0x28));
        rt.r[0] = r4;
        if (!abi.call(hw.drawMaskedSpriteDescAbi, 0x0806B8C1)) return;
        if (abi.read16(abi.read32(r4 +% 0x20) +% 0x1C) != 0) {
            rt.r[0] = abi.read8(abi.read32(0x0806B8DC));
            if (!proc.clearProcSlotCall(0x0806B8D1)) return;
        }
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxProjectileSpawnHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806BC1C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r5 = rt.r[0];
    const r6 = rt.r[1];
    const r4 = rt.r[2] & 0xFF;
    rt.r[0] = abi.read32(0x0806BC44);
    rt.r[1] = 0x6;
    if (!proc.spawnProcCall(0x0806BC2F)) return;
    const r3 = rt.r[0];
    abi.write32(r3 +% 0x20, r5);
    abi.write16(r3 +% 0x40, 0);
    abi.write32(r3 +% 0x3C, if (r4 == 0) abi.read32(0x0806BC68) else abi.read32(0x0806BC48));
    rt.r[0] = r6;
    rt.r[1] = r3 +% 0x49;
    rt.r[2] = r3 +% 0x4A;
    rt.r[3] = r3 +% 0x4B;
    if (!abi.call(linkFxDivModGridCalcAbi, 0x0806BC61)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxDivClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806BD38)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5 = rt.r[0];
    const idx = rt.sext16(abi.read16(r5 +% 0x46));
    const r4 = rt.sext16(abi.read16(abi.read32(0x0806BD88) +% (idx << 1))) << 11;
    const diff = r4 -% abi.read32(r5 +% 0x2C);
    rt.r[0] = diff *% 5;
    rt.r[1] = 0x6;
    if (!math.divSigned32Call(0x0806BD5D)) return;
    const next_2c = r4 -% rt.r[0];
    abi.write32(r5 +% 0x2C, next_2c);
    abi.write32(r5 +% 0x28, @bitCast(@as(i32, @bitCast(next_2c)) >> 8));
    const next_44: u16 = @truncate(abi.read16(r5 +% 0x44) -% 1);
    abi.write16(r5 +% 0x44, next_44);
    if (@as(i16, @bitCast(next_44)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x0806BD8C));
        if (!proc.clearProcSlotCall(0x0806BD7D)) return;
    }
    abi.write16(r5 +% 0x1C, 0);
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxSpawnProjectileAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806BFF4)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4 = rt.r[0];
    const r4_s: i32 = @bitCast(r4);
    if (r4_s <= 4) {
        var ptr = abi.read32(0x0806C028) +% (r4 << 2) +% 0xC;
        var i: i32 = r4_s;
        while (i <= 4) : (i += 1) {
            abi.write32(abi.read32(ptr) +% 0x8, 0);
            ptr +%= 4;
        }
    }
    if (!sound.playSfxCall(0x7A, 0x0806C019)) return;
    rt.r[0] = r4;
    rt.r[1] = 0x10;
    if (!abi.call(battle.scene_ui.battleAnimSpawnProjectileProcAbi, 0x0806C021)) return;
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxInvokeCallbackR6ClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806C080)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4 = rt.r[0];
    const p_dc = abi.read32(0x0806C0DC);
    if (abi.read16(p_dc) != 0) {
        if ((abi.read32(abi.read32(0x0806C0E0)) & 0x1) != 0) {
            abi.write16(p_dc, @truncate(abi.read16(p_dc) -% 1));
        }
    }
    if ((abi.read16(abi.read32(abi.read32(0x0806C0E4)) +% 0x4) & 0x3) != 0) {
        rt.r[0] = abi.read32(0x0806C0E8);
        rt.r[1] = abi.read32(0x0806C0EC);
        if (!abi.call(linkFxInvokeViaR6Abi, 0x0806C0B5)) return;
        abi.write16(p_dc, 0);
    }
    if (abi.read16(p_dc) == 0) {
        abi.write16(p_dc, 0);
        abi.write16(r4 +% 0x42, 0x3C);
        rt.r[0] = abi.read8(abi.read32(0x0806C0F0));
        if (!proc.clearProcSlotCall(0x0806C0D5)) return;
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxClearAndResetMaskAbi() callconv(.c) void {
    if (!abi.enter(0x0806C164)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5 = rt.r[0];
    var r4: i32 = 3;
    while (r4 >= 0) : (r4 -= 1) {
        rt.r[0] = abi.read32(0x0806C1A0);
        if (!abi.call(linkFxPanelStateReadAbi, 0x0806C171)) return;
        rt.r[1] = abi.read32(0x0806C1A4);
        if (!abi.call(linkFxPanelMaskClearAbi, 0x0806C177)) return;
    }
    rt.r[0] = abi.read32(0x0806C1A8);
    if (!abi.call(linkFxPanelStateReadAbi, 0x0806C183)) return;
    rt.r[1] = abi.read32(0x0806C1A4);
    if (!abi.call(linkFxPanelMaskClearAbi, 0x0806C189)) return;
    abi.write16(r5 +% 0x42, 0x18);
    rt.r[0] = abi.read8(abi.read32(0x0806C1AC));
    if (!proc.clearProcSlotCall(0x0806C199)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxKillProcAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806C1B0)) return;
    abi.pushRegs(&.{ 4, 14 });
    const p42 = rt.r[0] +% 0x42;
    const v42 = rt.sext16(abi.read16(p42));
    if (v42 == 0) {
        var r4: i32 = 5;
        while (r4 >= 0) : (r4 -= 1) {
            rt.r[0] = abi.read32(0x0806C200);
            if (!proc.killProcByCallbackCall(0x0806C1CF)) return;
            rt.r[0] = abi.read32(0x0806C204);
            if (!proc.killProcByCallbackCall(0x0806C1D5)) return;
            rt.r[0] = abi.read32(0x0806C208);
            if (!proc.killProcByCallbackCall(0x0806C1DB)) return;
            rt.r[0] = abi.read32(0x0806C20C);
            if (!proc.killProcByCallbackCall(0x0806C1E1)) return;
            rt.r[0] = abi.read32(0x0806C210);
            if (!proc.killProcByCallbackCall(0x0806C1E7)) return;
            rt.r[0] = abi.read32(0x0806C214);
            if (!proc.killProcByCallbackCall(0x0806C1ED)) return;
        }
        rt.r[0] = abi.read8(abi.read32(0x0806C218));
        if (!proc.clearProcSlotCall(0x0806C1FB)) return;
    } else {
        abi.write16(p42, @truncate(v42 -% 1));
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxClearSlotFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x0806C2B0)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r3 = rt.r[0];
    const next44 = (abi.read16(r3 +% 0x44) +% 3) & 0xFFFF;
    abi.write16(r3 +% 0x44, @truncate(next44));
    if (next44 > 0x42) {
        abi.write32(r3 +% 0x24, 0x80 << 1);
        rt.r[0] = abi.read8(abi.read32(0x0806C2D8));
        if (!proc.clearProcSlotCall(0x0806C2D5)) return;
    } else {
        const idx = rt.sext16(@truncate(next44));
        if ((abi.read8(r3 +% 0x48) & 0x1) != 0) {
            const val = rt.sext16(abi.read16(abi.read32(0x0806C2FC) +% (idx << 1)));
            abi.write32(r3 +% 0x24, val);
        } else {
            const val = rt.sext16(abi.read16(abi.read32(0x0806C320) +% (idx << 1)));
            abi.write32(r3 +% 0x24, (0x30 -% val) & abi.read32(0x0806C324));
        }
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn drawDispatchHelper(
    pool_prev: u32,
    pool_cur: u32,
    pool_x: u32,
    pool_y: u32,
    pool_tbl: u32,
    pool_oam: u32,
    comptime ret_addr: u32,
    sub_y: bool,
) void {
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    var r4 = rt.r[0];
    var r5 = rt.r[1];
    const p_prev = abi.read32(pool_prev);
    const p_cur = abi.read32(pool_cur);
    const cur = abi.read32(p_cur);
    if (abi.read32(p_prev) == cur -% 1) {
        const px: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(pool_x))) +% r4);
        const py: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(pool_y))) +% r5);
        r4 = @bitCast(@divTrunc(px, 2));
        r5 = @bitCast(@divTrunc(py, 2));
    }
    const off = abi.read8(abi.read32(pool_tbl) +% ((cur >> 3) & 0x3));
    const y_raw = if (sub_y) (r5 -% off) else (off +% r5);
    rt.r[0] = rt.sext16(@truncate(r4));
    rt.r[1] = rt.sext16(@truncate(y_raw));
    rt.r[2] = abi.read32(pool_oam);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(ret_addr)) return;
    abi.write32(p_prev, abi.read32(p_cur));
    abi.write16(abi.read32(pool_x), @truncate(r4));
    abi.write16(abi.read32(pool_y), @truncate(r5));
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxDrawDispatchPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0806C78C)) return;
    drawDispatchHelper(0x0806C7EC, 0x0806C7F0, 0x0806C7F4, 0x0806C7F8, 0x0806C7FC, 0x0806C800, 0x0806C7DB, true);
}

pub fn linkFxDrawDispatchSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0806C804)) return;
    drawDispatchHelper(0x0806C864, 0x0806C868, 0x0806C86C, 0x0806C870, 0x0806C874, 0x0806C878, 0x0806C853, false);
}

pub fn linkFxDrawDualPanelsAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806C87C)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[0] = 0x28;
    rt.r[1] = 0x5F;
    if (!abi.call(linkFxDrawDispatchPrimaryAbi, 0x0806C887)) return;
    rt.r[0] = 0x28;
    rt.r[1] = 0x97;
    if (!abi.call(linkFxDrawDispatchSecondaryAbi, 0x0806C88F)) return;

    const btn = abi.read16(abi.read32(abi.read32(0x0806C8C4)) +% 0x4);
    if ((btn & 0xC0) != 0) {
        const r4 = abi.read32(0x0806C8C8);
        rt.r[0] = r4;
        if (!abi.call(linkFxPanelClearSlotAbi, 0x0806C8A5)) return;
        const p2 = abi.read32(0x0806C8CC) +% 0x2;
        abi.write8(p2, (abi.read8(p2) +% 1) & 0x1);
        rt.r[0] = r4;
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x0806C8B9)) return;
        if (!sound.playSfxCall(0x64, 0x0806C8BF)) return;
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxUploadLargeCoPortraitAbi() callconv(.c) void {
    if (!abi.enter(0x0806C9C0)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r0_s: i32 = @bitCast(rt.r[0]);
    const r4 = abi.read32(0x0806C9DC) & rt.r[1];
    if (r0_s >= 0) {
        rt.r[0] = rt.r[0] & 0xFF;
        if (!abi.call(co.coPortraitLargePtrAbi, 0x0806C9ED)) return;
        rt.r[1] = ((r4 << 5) | (0x80 << 9)) +% (0xC0 << 19);
        rt.r[2] = 0x80 << 1;
        if (!dma.enqueueOrCopyAbiCall(0x0806CA03)) return;
    } else {
        rt.r[0] = (r4 << 5) +% abi.read32(0x0806C9E0);
        rt.r[1] = 0x80 << 1;
        if (!abi.call(hw.pushOamSpriteAffineAbi, 0x0806C9D9)) return;
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxUploadCoSubtableGfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806CA64)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 0x4;
    const sp = rt.r[13];
    const r3_s: i32 = @bitCast(rt.r[0]);
    const r4_in = rt.r[1];
    var r5 = abi.read32(0x0806CAD8) & rt.r[2];

    abi.write16(sp, 0);
    const tbl = abi.read32(0x0806CADC);
    abi.write32(tbl +% 0x0, sp);
    abi.write32(tbl +% 0x4, (r5 << 5) +% abi.read32(0x0806CAE0));
    abi.write32(tbl +% 0x8, abi.read32(0x0806CAE4));

    if (r3_s >= 0) {
        rt.r[0] = rt.r[0] & 0xFF;
        rt.r[1] = r4_in & 0xFF;
        if (!abi.call(co.coSubtableEntryReadAbi, 0x0806CA99)) return;
        const r4_src = abi.read32(0x0806CAE8);
        rt.r[1] = r4_src;
        if (!dma.copyVramCheckedCall(0x0806CAA1)) return;
        r5 = ((r5 +% 0x9) << 5) +% (0x80 << 9);
        var r6 = r4_src;
        var row: i32 = 5;
        while (row >= 0) : (row -= 1) {
            rt.r[0] = r6;
            rt.r[1] = (abi.read32(0x0806CAEC) & r5) +% (0xC0 << 19);
            rt.r[2] = 0xC0;
            if (!dma.enqueueOrCopyAbiCall(0x0806CAC3)) return;
            r5 +%= (0x80 << 1);
            r6 +%= 0xC0;
        }
    }

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkFxIrqHookQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0806CCAC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[8];
    abi.pushRegs(&.{7});

    const base = rt.r[0];
    var src = rt.r[1];
    const x_off = (rt.r[2] << 16) >> 15;
    const y_off = (rt.r[3] << 16) >> 10;
    const h = abi.read32(rt.r[13] +% 0x18) & 0xFFFF;
    const pal_add = abi.read32(rt.r[13] +% 0x1C) & 0xFFFF;
    const w = abi.read8(src);
    const dst_base = base +% x_off +% y_off;
    src +%= 2;

    var row: u32 = 0;
    while (row < h) : (row += 1) {
        var dst = dst_base +% (row << 6);
        var col: u32 = 0;
        while (col < w) : (col += 1) {
            abi.write16(dst, @truncate(abi.read16(src) +% pal_add));
            src +%= 2;
            dst +%= 2;
        }
    }

    abi.popRegsSeq(&.{3});
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}
