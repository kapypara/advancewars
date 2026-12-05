//! 3D Rotation, Camera Preview & HUD/OAM FX (relocated from `link.zig`).

const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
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

const battle_fx = @import("../battle/fx.zig");
const scene_bg = @import("../battle/scene_bg.zig");

pub fn linkRot3dTransformProjAbi() callconv(.c) void {
    if (!abi.enter(0x0806CF9C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 0x30;
    const m0 = rt.r[0];
    const m1 = rt.r[1];
    const out_arg = rt.r[2];
    const dst = if (m0 == out_arg or m1 == out_arg) rt.r[13] else out_arg;

    const mulRowCol = struct {
        fn f(a: u32, b: u32, a_off: u32, b_off: u32) u32 {
            const p0 = @as(i32, @bitCast(abi.read32(b +% b_off +% 0x0))) *% @as(i32, @bitCast(abi.read32(a +% a_off +% 0x0)));
            const p1 = @as(i32, @bitCast(abi.read32(b +% b_off +% 0xC))) *% @as(i32, @bitCast(abi.read32(a +% a_off +% 0x4)));
            const p2 = @as(i32, @bitCast(abi.read32(b +% b_off +% 0x18))) *% @as(i32, @bitCast(abi.read32(a +% a_off +% 0x8)));
            return @bitCast((p0 +% p1 +% p2) >> 12);
        }
    }.f;

    // 3x3 rotation part
    var row: u32 = 0;
    while (row < 3) : (row += 1) {
        var col: u32 = 0;
        while (col < 3) : (col += 1) {
            abi.write32(dst +% (row * 12) +% (col * 4), mulRowCol(m0, m1, row * 12, col * 4));
        }
    }

    // translation part (row 3 of m1 transformed by m0 + m0[3])
    const t0: i32 = @bitCast(abi.read32(m1 +% 0x24));
    const t1: i32 = @bitCast(abi.read32(m1 +% 0x28));
    const t2: i32 = @bitCast(abi.read32(m1 +% 0x2C));
    var c: u32 = 0;
    while (c < 3) : (c += 1) {
        const s = (t0 *% @as(i32, @bitCast(abi.read32(m0 +% (c * 4) +% 0x0)))) +%
            (t1 *% @as(i32, @bitCast(abi.read32(m0 +% (c * 4) +% 0xC)))) +%
            (t2 *% @as(i32, @bitCast(abi.read32(m0 +% (c * 4) +% 0x18))));
        abi.write32(dst +% 0x24 +% (c * 4), @bitCast((s >> 12) +% @as(i32, @bitCast(abi.read32(m0 +% 0x24 +% (c * 4))))));
    }

    if (dst == rt.r[13]) {
        rt.r[0] = rt.r[13];
        rt.r[1] = out_arg;
        if (!abi.call(linkRot3dProjectVertexAbi, 0x0806D105)) return;
    }

    rt.r[13] +%= 0x30;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkRot3dMatrixMulAbi() callconv(.c) void {
    if (!abi.enter(0x0806D2A0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0x14;
    const sp = rt.r[13];

    const a4 = abi.read32(sp +% 0x34) & 0xFFFF;
    const a5 = abi.read32(sp +% 0x38) & 0xFFFF;
    const a6 = (abi.read32(sp +% 0x3C) << 16) >> 4;
    const a7 = (abi.read32(sp +% 0x40) << 16) >> 4;

    abi.write32(sp +% 0x0, rt.r[0] & 0xFFFF);
    abi.write32(sp +% 0x4, rt.r[1] & 0xFFFF);
    abi.write32(sp +% 0x8, rt.r[2] & 0xFFFF);
    abi.write32(sp +% 0xC, rt.r[3] & 0xFFFF);
    abi.write32(sp +% 0x10, a4);

    var r4 = abi.read32(0x0806D37C);
    const r7_tbl = abi.read32(0x0806D380);
    const r12 = abi.read32(0x0806D384);
    const base_88 = abi.read32(0x0806D388);

    var r5: u32 = 0;
    var r1: i32 = 0;
    while (r1 <= 7) : (r1 += 1) {
        var r3 = r5 +% base_88;
        var r2: i32 = 2;
        while (r2 >= 0) : (r2 -= 1) {
            const v = rt.sext16(abi.read16(r4));
            abi.write32(r3, v << 12);
            r3 +%= 4;
            r4 +%= 2;
        }
        r5 +%= 0x18;
    }

    var idx: u32 = 0;
    var r7_cur = r7_tbl;
    const dst_base = r12 +% 2;
    while (idx <= 5) : (idx += 1) {
        var dst = (idx << 3) +% dst_base;
        var c: i32 = 3;
        while (c >= 0) : (c -= 1) {
            abi.write8(dst, abi.read8(r7_cur));
            r7_cur +%= 1;
            dst +%= 1;
        }
    }

    abi.write16(r12 +% 0x0, @truncate(abi.read16(sp +% 0x0)));
    abi.write16(r12 +% 0x8, @truncate(abi.read16(sp +% 0x4)));
    abi.write16(r12 +% 0x10, @truncate(abi.read16(sp +% 0x8)));
    abi.write16(r12 +% 0x18, @truncate(abi.read16(sp +% 0xC)));
    abi.write16(r12 +% 0x20, @truncate(abi.read16(sp +% 0x10)));
    abi.write16(r12 +% 0x28, @truncate(a5));
    abi.write32(abi.read32(0x0806D38C), a6);
    abi.write32(abi.read32(0x0806D390), a7);

    rt.r[13] +%= 0x14;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkRot3dBuildXyzAndProjAbi() callconv(.c) void {
    if (!abi.enter(0x0806D394)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0x90;
    const sp = rt.r[13];
    const ax = rt.sext16(@truncate(rt.r[0]));
    const ay = rt.sext16(@truncate(rt.r[1]));
    const az = rt.sext16(@truncate(rt.r[2]));

    rt.r[0] = sp;
    rt.r[1] = ax;
    if (!abi.call(math.buildRotXMat3Q12Abi, 0x0806D3AB)) return;

    const r6_y = sp +% 0x30;
    rt.r[0] = r6_y;
    rt.r[1] = ay;
    if (!abi.call(math.buildRotYMat3Q12Abi, 0x0806D3B9)) return;

    const r4_z = sp +% 0x60;
    rt.r[0] = r4_z;
    rt.r[1] = az;
    if (!abi.call(math.buildRotZMat3Q12Abi, 0x0806D3C7)) return;

    rt.r[0] = sp;
    rt.r[1] = r6_y;
    rt.r[2] = r6_y;
    if (!abi.call(linkRot3dTransformProjAbi, 0x0806D3D1)) return;

    rt.r[0] = r6_y;
    rt.r[1] = r4_z;
    rt.r[2] = r4_z;
    if (!abi.call(linkRot3dTransformProjAbi, 0x0806D3DB)) return;

    const base = abi.read32(0x0806D404);
    var i: u32 = 0;
    while (i < 8) : (i += 1) {
        const off = i * 0x18;
        rt.r[0] = base +% off;
        rt.r[1] = r4_z;
        rt.r[2] = base +% 0xC +% off;
        if (!abi.call(math.mulMat3Vec3Q12Abi, 0x0806D3F1)) return;
    }

    rt.r[13] +%= 0x90;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkRot3dBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0806D5C0)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const p_src = abi.read32(0x0806D61C);
    const dst_base = abi.read32(0x0806D620);

    const copy5 = struct {
        fn f(src: u32, dst: u32) void {
            var w: u32 = 0;
            while (w < 5) : (w += 1) {
                abi.write32(dst +% (w * 4), abi.read32(src +% (w * 4)));
            }
        }
    }.f;

    const s0 = abi.read32(p_src);
    if ((abi.read16(s0) & (0x80 << 2)) != 0) {
        copy5(s0, dst_base +% 0x14);
    }
    const s1 = abi.read32(p_src);
    if ((abi.read16(s1) & (0x80 << 1)) != 0) {
        copy5(s1, dst_base +% 0x28);
    }
    const s2 = abi.read32(p_src);
    if ((abi.read16(s2) & (0xC0 << 2)) == 0) {
        copy5(s2, dst_base);
    }

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkCameraStepAndPreviewAbi() callconv(.c) void {
    if (!abi.enter(0x08069938)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x08069943)) return;
    if (!abi.call(map.cursor_fog.stepPlayerDpadCursor, 0x08069947)) return;
    if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x0806994B)) return;
    rt.r[0] = 0;
    if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x08069951)) return;

    const r3 = abi.read32(abi.read32(0x08069994));
    if ((abi.read16(r3 +% 0x10) & 0xF) == 0) {
        const r1 = abi.read32(abi.read32(0x08069998));
        if (abi.read16(r1 +% 0x4) == 1) {
            abi.write16(abi.read32(0x0806999C), abi.read16(abi.read32(0x080699A0)));
            if (!scene_bg.call643CF(ui.dialogs.uiDlgBgTileSetup6Abi, 0x08069977)) return;
            if (!scene_bg.call643CF(proc.winBoxStyleInitAAbi, 0x0806997B)) return;
            if (!scene_bg.call643CF(proc.bg0OffsetShadowSetAbi, 0x0806997F)) return;
            const p = abi.read32(0x080699A4);
            abi.write32(p +% 0x0, abi.read32(0x080699A8));
            abi.write32(p +% 0x4, 0xC0 << 19);
            abi.write32(p +% 0x8, abi.read32(0x080699AC));
            rt.r[0] = abi.read32(p +% 0x8);
            abi.popRegsSeq(&.{ 4, 5, 6 });
            abi.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        }
        if ((abi.read16(r1) & 0x4) != 0) {
            const r2_ptr = abi.read32(0x08069AF0);
            const col_off = abi.read16(r3 +% abi.read32(0x08069AF4) +% (abi.read16(r2_ptr +% 0x2) << 1));
            const r0_val = abi.read8(r3 +% 0x12 +% abi.read16(r2_ptr) +% col_off);
            if (r0_val != 0) {
                const p98 = abi.read32(0x08069AF8);
                abi.write8(p98, r0_val);
                const p_arr = abi.read32(0x08069AFC);
                const r2_base = abi.read32(abi.read32(0x08069B00));
                const idx = ((@as(u32, r0_val) << 1) +% abi.read8(p98)) << 2;
                const r1_tile = r2_base +% idx;
                abi.write32(p_arr, r1_tile);
                const r5_u = if (abi.read8(r1_tile +% 0x7) != 0) r2_base +% (@as(u32, abi.read8(r1_tile +% 0x7)) * 12) else 0;
                const r6_u = if (abi.read8(r1_tile +% 0x8) != 0) r2_base +% (@as(u32, abi.read8(r1_tile +% 0x8)) * 12) else 0;

                const callFade = struct {
                    fn f(a0: u32, a1: u32, a2: u32, a3: u32, comptime ret_addr: u32) bool {
                        rt.r[0] = a0;
                        rt.r[1] = a1;
                        rt.r[2] = a2;
                        rt.r[3] = a3;
                        return scene_bg.call643CF(proc.fadeStubNoopAbi, ret_addr);
                    }
                }.f;

                if (!callFade(0x2, 0x4, abi.read32(0x08069B04), rt.r[3], 0x08069A1D)) return;
                const tile0 = abi.read32(p_arr);
                if (!callFade(0x2, 0x5, abi.read32(0x08069B08), abi.read8(tile0 +% 0x9) & 0x7, 0x08069A2F)) return;
                const tile1 = abi.read32(p_arr);
                if (!callFade(0x2, 0x6, abi.read32(0x08069B0C), (abi.read8(tile1 +% 0x9) >> 3) & 0x7, 0x08069A41)) return;
                const tile2 = abi.read32(p_arr);
                if (!callFade(0x2, 0x7, abi.read32(0x08069B10), abi.read8(tile2 +% 0x9) >> 6, 0x08069A51)) return;
                const tile3 = abi.read32(p_arr);
                if (!callFade(0x2, 0x8, abi.read32(0x08069B14), abi.read8(tile3 +% 0xB), 0x08069A5F)) return;

                if (r5_u != 0) {
                    const tbl = abi.read32(0x08069B18);
                    const b9 = abi.read8(r5_u +% 0x9);
                    if (!callFade(0x9, 0x5, tbl, b9 & 0x7, 0x08069A75)) return;
                    if (!callFade(0x9, 0x6, tbl, (b9 >> 3) & 0x7, 0x08069A85)) return;
                    if (!callFade(0x9, 0x7, tbl, b9 >> 6, 0x08069A93)) return;
                    if (!callFade(0x9, 0x8, tbl, abi.read8(r5_u +% 0xB), 0x08069A9F)) return;
                }
                if (r6_u != 0) {
                    const tbl = abi.read32(0x08069B18);
                    const b9 = abi.read8(r6_u +% 0x9);
                    if (!callFade(0xE, 0x5, tbl, b9 & 0x7, 0x08069AB5)) return;
                    if (!callFade(0xE, 0x6, tbl, (b9 >> 3) & 0x7, 0x08069AC5)) return;
                    if (!callFade(0xE, 0x7, tbl, b9 >> 6, 0x08069AD3)) return;
                    if (!callFade(0xE, 0x8, tbl, abi.read8(r6_u +% 0xB), 0x08069ADF)) return;
                }
            }
        }
    }

    if (!scene_bg.call643CF(ui.menus.enableBattleInfoOverlay, 0x08069AE3)) return;
    rt.r[0] = 0;
    if (!scene_bg.call643CF(battle.damage.attachBattlePreviewModeProc, 0x08069AE9)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkRot3dStepAnimAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806D408)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0x28;
    const sp = rt.r[13];
    const arg_x = rt.r[0];
    const arg_y = rt.r[1];
    const base_face = abi.read32(0x0806D5B0);
    const base_vtx = abi.read32(0x0806D5B4);

    const asr = struct {
        fn f(v: u32, sh: u5) u32 {
            return @bitCast(@as(i32, @bitCast(v)) >> sh);
        }
    }.f;

    var face_idx: i32 = 0;
    while (true) {
        const f_ptr = base_face +% (@as(u32, @intCast(face_idx)) << 3);
        const v0 = (@as(u32, abi.read8(f_ptr +% 0x2)) * 3 << 3) +% base_vtx;
        const v1 = (@as(u32, abi.read8(f_ptr +% 0x3)) * 3 << 3) +% base_vtx;
        const v2 = (@as(u32, abi.read8(f_ptr +% 0x4)) * 3 << 3) +% base_vtx;
        const v3 = (@as(u32, abi.read8(f_ptr +% 0x5)) * 3 << 3) +% base_vtx;

        const sum_x = abi.read32(v0 +% 0xC) +% abi.read32(v1 +% 0xC) +% abi.read32(v2 +% 0xC) +% abi.read32(v3 +% 0xC);
        const sum_y = abi.read32(v0 +% 0x10) +% abi.read32(v1 +% 0x10) +% abi.read32(v2 +% 0x10) +% abi.read32(v3 +% 0x10);
        const cx = asr(sum_x, 9);
        const cy = asr(sum_y, 9);

        rt.r[0] = rt.sext16(@truncate(arg_x +% cx));
        rt.r[1] = rt.sext16(@truncate(arg_y +% cy));
        rt.r[2] = abi.read32(0x0806D5B8);
        rt.r[3] = 0;
        if (!hw.drawDispatchCall(0x0806D4AD)) return;

        const v0_x = abi.read32(v0 +% 0xC);
        const v0_y = abi.read32(v0 +% 0x10);
        const q13: u32 = 0x80 << 9;

        rt.r[0] = q13;
        rt.r[1] = asr(abi.read32(v1 +% 0xC) -% v0_x, 5);
        if (!math.divSigned32Call(0x0806D4C3)) return;
        const d1x = rt.sext16(@truncate(rt.r[0]));

        rt.r[0] = q13;
        rt.r[1] = asr(abi.read32(v1 +% 0x10) -% v0_y, 5);
        if (!math.divSigned32Call(0x0806D4D9)) return;
        const d1y = rt.sext16(@truncate(rt.r[0]));

        rt.r[0] = q13;
        rt.r[1] = asr(abi.read32(v2 +% 0xC) -% v0_x, 5);
        if (!math.divSigned32Call(0x0806D4EF)) return;
        const d2x = rt.sext16(@truncate(rt.r[0]));

        rt.r[0] = q13;
        rt.r[1] = asr(abi.read32(v2 +% 0x10) -% v0_y, 5);
        if (!math.divSigned32Call(0x0806D503)) return;
        const d2y = rt.sext16(@truncate(rt.r[0]));

        abi.write32(sp +% 0x0, d2y);
        rt.r[0] = @as(u32, @intCast(face_idx)) +% 0x10;
        rt.r[1] = d1x;
        rt.r[2] = d2x;
        rt.r[3] = d1y;
        if (!sprite_anim.stepSpriteAnimCall(0x0806D529)) return;

        rt.r[0] = rt.sext16(@truncate(arg_x +% (cx -% 0x20)));
        rt.r[1] = rt.sext16(@truncate(arg_y +% (cy -% 0x20)));
        rt.r[2] = abi.read32(abi.read32(0x0806D5BC) +% (@as(u32, @intCast(face_idx)) << 2));
        rt.r[3] = abi.read16(f_ptr);
        if (!hw.drawDispatchCall(0x0806D553)) return;

        face_idx += 1;
        if (face_idx > 0) break;
    }

    var off: u32 = 0;
    var rem: i32 = 7;
    while (rem >= 0) : (rem -= 1) {
        const vx = asr(abi.read32(base_vtx +% 0xC +% off), 7);
        const vy = asr(abi.read32(base_vtx +% 0x10 +% off), 7);
        rt.r[0] = rt.sext16(@truncate(arg_x +% vx));
        rt.r[1] = rt.sext16(@truncate(arg_y +% vy));
        rt.r[2] = abi.read32(0x0806D5B8);
        rt.r[3] = 0;
        if (!hw.drawDispatchCall(0x0806D591)) return;
        off +%= 0x18;
    }

    rt.r[13] +%= 0x28;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkHudGridPanelDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806DA4C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0x4;
    const sp = rt.r[13];
    const r6 = rt.r[0];
    var r7: u32 = @bitCast(@as(i32, -1));
    const v48 = abi.read8(r6 +% 0x48) +% 0x2;
    const r4_val = v48 * 5;
    rt.r[0] = r4_val;
    rt.r[1] = sp;
    rt.r[2] = sp +% 0x1;
    rt.r[3] = sp +% 0x2;
    if (!abi.call(battle_fx.linkFxDivModGridCalcAbi, 0x0806DA71)) return;
    if (r4_val == 0x64) {
        r7 = 1;
    }

    const base_oam = abi.read32(0x0806DB30);
    const base_tile = abi.read32(0x0806DB34);
    const y = rt.sext16(@truncate(abi.read16(r6 +% 0x2A) +% 0xC));
    const d0 = abi.read8(sp +% 0x0);
    if (d0 != 0xFF) {
        rt.r[0] = rt.sext16(@truncate(abi.read16(r6 +% 0x28) +% r7 -% 1));
        rt.r[1] = y;
        rt.r[2] = base_oam;
        rt.r[3] = d0 +% base_tile;
        if (!hw.drawDispatchCall(0x0806DA9F)) return;
    }

    const d1 = abi.read8(sp +% 0x1);
    if (d1 != 0xFF) {
        rt.r[0] = rt.sext16(@truncate(abi.read16(r6 +% 0x28) +% r7 +% 4));
        rt.r[1] = y;
        rt.r[2] = base_oam;
        rt.r[3] = d1 +% base_tile;
        if (!hw.drawDispatchCall(0x0806DAC7)) return;
    }

    const d2 = abi.read8(sp +% 0x2);
    if (d2 != 0xFF) {
        rt.r[0] = rt.sext16(@truncate(abi.read16(r6 +% 0x28) +% r7 +% 0xA));
        rt.r[1] = y;
        rt.r[2] = base_oam;
        rt.r[3] = d2 +% base_tile;
        if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806DAEF)) return;
    }

    rt.r[0] = rt.sext16(@truncate(abi.read16(r6 +% 0x28) +% r7 +% 0x10));
    rt.r[1] = y;
    rt.r[2] = base_oam;
    rt.r[3] = base_tile;
    if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806DB0D)) return;

    rt.r[0] = rt.sext16(@truncate(abi.read16(r6 +% 0x28) +% r7 +% 0x16));
    rt.r[1] = y;
    rt.r[2] = base_oam;
    rt.r[3] = base_tile;
    if (!scene_bg.call643CF(hw.callIwramHandler6725Abi, 0x0806DB27)) return;

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkRot3dProjectVertexAbi() callconv(.c) void {
    if (!abi.enter(0x0806D12C)) return;
    abi.fetches(27);
    rt.r[2] = abi.read32(rt.r[0] +% 0x0);
    abi.write32(rt.r[1] +% 0x0, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x4);
    abi.write32(rt.r[1] +% 0x4, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x8);
    abi.write32(rt.r[1] +% 0x8, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0xC);
    abi.write32(rt.r[1] +% 0xC, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x10);
    abi.write32(rt.r[1] +% 0x10, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x14);
    abi.write32(rt.r[1] +% 0x14, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x18);
    abi.write32(rt.r[1] +% 0x18, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x1C);
    abi.write32(rt.r[1] +% 0x1C, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x20);
    abi.write32(rt.r[1] +% 0x20, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x24);
    abi.write32(rt.r[1] +% 0x24, rt.r[2]);
    rt.r[2] = abi.read32(rt.r[0] +% 0x28);
    abi.write32(rt.r[1] +% 0x28, rt.r[2]);
    rt.r[0] = abi.read32(rt.r[0] +% 0x2C);
    abi.write32(rt.r[1] +% 0x2C, rt.r[0]);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn linkWrappedObjAttrDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806D80C)) return;
    abi.pushLr();
    const r0_s: i32 = @bitCast(rt.r[0]);
    const idx: u32 = @bitCast(@divTrunc(r0_s, 2));
    const base = abi.read32(abi.read32(0x0806D838));
    const ptr = abi.read32(base +% 0x38 +% (idx << 2));
    const x = rt.sext16(abi.read16(ptr +% 0x28));
    const y = rt.sext16(abi.read16(ptr +% 0x2A));
    if ((rt.r[0] & 1) == 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(hw.drawWrappedObjD000Abi, 0x0806D849)) return;
    } else {
        rt.r[0] = x +% 0x1A;
        rt.r[1] = y;
        if (!abi.call(hw.drawWrappedObjAttrAbi, 0x0806D837)) return;
    }
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkHudPanelDrawDirectAbi() callconv(.c) void {
    if (!abi.enter(0x0806D9C0)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const obj = rt.r[0];
    const mask_x = abi.read32(0x0806D9FC);
    const x = (abi.read16(obj +% 0x28) +% (0x80 << 2)) & mask_x;
    const y = (abi.read16(obj +% 0x2A) +% (mask_x -% 0xF3)) & 0xFF;
    const tile_ptr = abi.read32(0x0806DA00);
    var attr: u32 = 0xC1 << 7;
    if (abi.read8(obj +% 0x48) != 0) {
        attr +%= 0x4;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = tile_ptr;
    rt.r[3] = attr;
    if (!hw.drawDispatchCall(0x0806D9F7)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn drawObjAttrDispatchHelper(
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

pub fn linkObjAttrDrawDispatchAAbi() callconv(.c) void {
    if (!abi.enter(0x0806D624)) return;
    drawObjAttrDispatchHelper(0x0806D684, 0x0806D688, 0x0806D68C, 0x0806D690, 0x0806D694, 0x0806D698, 0x0806D673, true);
}

pub fn linkObjAttrDrawDispatchBAbi() callconv(.c) void {
    if (!abi.enter(0x0806D69C)) return;
    drawObjAttrDispatchHelper(0x0806D6FC, 0x0806D700, 0x0806D704, 0x0806D708, 0x0806D70C, 0x0806D710, 0x0806D6EB, false);
}

pub fn linkHudPanelDrawViaR1Abi() callconv(.c) void {
    if (!abi.enter(0x0806D84C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const r4 = rt.r[0];
    rt.r[1] = abi.read32(r4 +% 0x4C);
    if (!abi.call(math.callViaR1, 0x0806D857)) return;
    const x_base: u32 = 0x80 << 2;
    const mask_x = abi.read32(0x0806D8A0);
    rt.r[0] = (x_base +% abi.read16(r4 +% 0x28)) & mask_x;
    rt.r[1] = (abi.read16(r4 +% 0x2A) +% 0xF8) & 0xFF;
    rt.r[2] = abi.read32(0x0806D8A4);
    rt.r[3] = abi.read16(r4 +% 0x3E);
    if (!hw.drawDispatchCall(0x0806D877)) return;

    rt.r[0] = (x_base +% abi.read16(r4 +% 0x28)) & mask_x;
    rt.r[1] = (abi.read16(r4 +% 0x2A) +% (0x80 << 1)) & 0xFF;
    if (abi.read8(r4 +% 0x46) != 0) {
        rt.r[2] = abi.read32(0x0806D8D0);
        rt.r[3] = abi.read16(r4 +% 0x40);
        if (!hw.drawDispatchCall(0x0806D8C9)) return;
    } else {
        rt.r[2] = abi.read32(0x0806D8A8);
        rt.r[3] = abi.read16(r4 +% 0x40);
        if (!hw.drawDispatchCall(0x0806D89D)) return;
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkHudPanelResetAndDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0806D8E8)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4 = rt.r[0];
    const v24 = rt.sext16(abi.read16(r4 +% 0x24));
    if (v24 != 0) {
        abi.write16(r4 +% 0x24, @truncate(v24 -% 1));
    } else {
        const sum = abi.read16(r4 +% 0x3A) +% abi.read16(r4 +% 0x3C);
        abi.write16(r4 +% 0x3A, @truncate(sum));
        abi.write16(r4 +% 0x2A, @truncate(abi.read16(r4 +% 0x2A) +% sum));
    }
    rt.r[0] = r4;
    if (!abi.call(linkHudPanelDrawViaR1Abi, 0x0806D911)) return;
    if (((abi.read16(r4 +% 0x2A) +% 0x20) & 0xFFFF) > 0xC0) {
        const p = abi.read32(abi.read32(0x0806D93C)) +% 0x2D;
        abi.write8(p, abi.read8(p) -% 1);
        if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806D92D)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806D940));
        if (!proc.clearProcSlotCall(0x0806D935)) return;
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkHudPanelResetAndDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0806D95C)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4 = rt.r[0];
    const v24 = rt.sext16(abi.read16(r4 +% 0x24));
    if (v24 == 0) {
        const idx = rt.sext16(abi.read16(r4 +% 0x26));
        const val = abi.read16((idx << 1) +% abi.read32(0x0806D9B4));
        abi.write16(r4 +% 0x2A, @truncate(abi.read16(r4 +% 0x38) +% val));
        rt.r[0] = r4;
        if (!abi.call(linkHudPanelDrawViaR1Abi, 0x0806D989)) return;
        const next26: u16 = @truncate(abi.read16(r4 +% 0x26) -% 1);
        abi.write16(r4 +% 0x26, next26);
        if (@as(i16, @bitCast(next26)) < 0) {
            const p = abi.read32(abi.read32(0x0806D9B8)) +% 0x2D;
            abi.write8(p, abi.read8(p) -% 1);
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806D9A5)) return;
            rt.r[0] = abi.read8(abi.read32(0x0806D9BC));
            if (!proc.clearProcSlotCall(0x0806D9AD)) return;
        }
    } else {
        abi.write16(r4 +% 0x24, @truncate(v24 -% 1));
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn hudGridDivDrawHelper(
    is_b: bool,
    pool_oam_zero: u32,
    pool_attr_zero: u32,
    comptime ret_zero: u32,
    comptime ret_div: u32,
    pool_oam_digit: u32,
    pool_tile_base: u32,
    comptime ret_tens: u32,
    comptime ret_ones: u32,
) void {
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 0x4;
    const r4 = rt.r[0];
    const v48 = abi.read8(r4 +% 0x48);
    if (v48 == 0) {
        rt.r[0] = rt.sext16(abi.read16(r4 +% 0x28));
        rt.r[1] = rt.sext16(@truncate(abi.read16(r4 +% 0x2A) +% 0xC));
        rt.r[2] = abi.read32(pool_oam_zero);
        rt.r[3] = abi.read32(pool_attr_zero);
        if (!hw.drawDispatchCall(ret_zero)) return;
    } else {
        const sp = rt.r[13];
        rt.r[0] = if (is_b)
            (abi.read8(abi.read32(abi.read32(0x0806DC68)) +% 0x15) +% v48 -% 1)
        else
            (v48 +% 0x4);
        rt.r[1] = sp;
        rt.r[2] = sp +% 0x1;
        rt.r[3] = sp +% 0x2;
        if (!abi.call(battle_fx.linkFxDivModGridCalcAbi, ret_div)) return;
        const tens = abi.read8(sp +% 0x1);
        const oam = abi.read32(pool_oam_digit);
        const tile_base = abi.read32(pool_tile_base);
        const y = rt.sext16(@truncate(abi.read16(r4 +% 0x2A) +% 0xC));
        if (tens != 0xFF) {
            rt.r[0] = rt.sext16(@truncate(abi.read16(r4 +% 0x28) +% 0x8));
            rt.r[1] = y;
            rt.r[2] = oam;
            rt.r[3] = tens +% tile_base;
            if (!hw.drawDispatchCall(ret_tens)) return;
        }
        rt.r[0] = rt.sext16(@truncate(abi.read16(r4 +% 0x28) +% 0x10));
        rt.r[1] = y;
        rt.r[2] = oam;
        rt.r[3] = abi.read8(sp +% 0x2) +% tile_base;
        if (!hw.drawDispatchCall(ret_ones)) return;
    }
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn linkHudGridDivDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0806DB38)) return;
    hudGridDivDrawHelper(false, 0x0806DB60, 0x0806DB64, 0x0806DB5D, 0x0806DB7B, 0x0806DBC8, 0x0806DBCC, 0x0806DBA1, 0x0806DBBF);
}

pub fn linkHudGridDivDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0806DBD0)) return;
    hudGridDivDrawHelper(true, 0x0806DBF8, 0x0806DBFC, 0x0806DBF5, 0x0806DC1B, 0x0806DC6C, 0x0806DC70, 0x0806DC41, 0x0806DC5F);
}

pub fn linkDialogAllocAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806DDC4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const r5 = rt.r[0];
    const r4 = abi.read32(0x0806DE18);
    rt.r[0] = r4;
    if (!proc.allocProcSlotCall(0x0806DDD1)) return;
    const slot_s: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
    if (slot_s != -1) {
        const p_arr = abi.read32(0x0806DE1C);
        var i: u32 = 0;
        while (i <= 6) : (i += 1) {
            const obj = abi.read32(p_arr);
            const p = abi.read32(obj +% 0x58 +% (i << 2));
            abi.write8(obj +% 0x88 +% i, abi.read8(p +% 0x48));
            abi.write16(p +% 0x24, @truncate(6 -% i));
            abi.write16(p +% 0x3C, @truncate(r5));
            abi.write16(p +% 0x3A, 0);
        }
        rt.r[0] = r4;
        if (!abi.call(battle_fx.linkFxPanelClearSlotAbi, 0x0806DE13)) return;
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}
