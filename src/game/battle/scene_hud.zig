//! Battle scene HUD panels, unit detail tables, badges, CO emblems, and context setup.

const rt = @import("runtime");
const ai = @import("../ai.zig");
const scene_ui = @import("scene_ui.zig");
const clusters = @import("../clusters.zig");
const crt = @import("../crt.zig");
const abi = @import("../abi.zig");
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
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");
const scene_anim = @import("scene_anim.zig");
const scene_bg = @import("scene_bg.zig");

pub fn sceneNoopReturnAbi() callconv(.c) void { abi.popReturnFetches4Legacy(0x0805220E); }

pub fn scenePaletteStepNoopAAbi() callconv(.c) void {
    if (!abi.enter(0x0805EDEC)) return;
    battleSceneFadePaletteStep(31);
}

pub fn scenePaletteStepNoopBAbi() callconv(.c) void {
    if (!abi.enter(0x0805EDF2)) return;
    battleSceneFadePaletteStep(32);
}

pub fn sceneInitContextBuffersAbi() callconv(.c) void {
    if (!abi.enter(0x08052230)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFF;
    var dst_ptr = rt.r[1];
    const mode = rt.r[2] & 7;
    const arg3 = rt.r[3];
    const cnt = abi.read8(abi.read32(0x08052360) +% arg0);

    if (@as(i32, @bitCast(mode)) <= 1) {
        var p = dst_ptr +% 0x3E;
        while (@as(i32, @bitCast(p)) >= @as(i32, @bitCast(dst_ptr))) : (p -%= 2) {
            abi.write16(p, 0);
        }
    }

    const r5 = mode +% cnt;
    if (@as(i32, @bitCast(r5)) > 8) {
        var p = ((r5 & 8) << 3) +% dst_ptr +% 0x3E;
        var k: i32 = 0x1F;
        while (k >= 0) : (k -= 1) {
            abi.write16(p, 0);
            p -%= 2;
        }
    }

    if (cnt == 0) {
        rt.r[0] = cnt;
        rt.recompReturn(lr);
        return;
    }

    var src = abi.read32(abi.read32(0x08052364) +% (arg0 << 2));
    const lsl_amt = mode << 2;
    const lsr_amt = (8 -% mode) << 2;
    const r5_limit: i32 = @intCast((@as(u32, cnt) +% 1) >> 1);
    const arg3_hi = arg3 << 4;

    var row: i32 = 0;
    while (row <= 0xF) : ({
        dst_ptr +%= 4;
        row += 1;
    }) {
        var lo32: u32 = 0;
        var hi32: u32 = 0;
        var j: i32 = 0;
        while (j < r5_limit) : ({
            src +%= 1;
            j += 1;
        }) {
            var b = abi.read8(src);
            if ((b & 0xF0) == 0xA0) b +%= @truncate(arg3_hi);
            if ((b & 0x0F) == 0x0A) b +%= @truncate(arg3);
            const shift: u5 = @intCast(j * 8);
            lo32 |= @as(u32, b) << shift;
            hi32 |= @as(u32, b) << shift;
        }

        lo32 = rt.armLsl(lo32, lsl_amt);
        hi32 = rt.armLsr(hi32, lsr_amt);

        const w0: u16 = @truncate(lo32);
        const w1: u16 = @truncate(lo32 >> 16);
        abi.write16(dst_ptr, w0 | abi.read16(dst_ptr));
        abi.write16(dst_ptr +% 2, w1 | abi.read16(dst_ptr +% 2));

        if (hi32 != 0) {
            const w2: u16 = @truncate(hi32);
            const w3: u16 = @truncate(hi32 >> 16);
            abi.write16(dst_ptr +% 0x40, abi.read16(dst_ptr +% 0x40) | w2);
            abi.write16(dst_ptr +% 0x42, abi.read16(dst_ptr +% 0x42) | w3);
        }
    }

    rt.r[0] = cnt;
    rt.recompReturn(lr);
}

fn uploadCompactBadgeCommon(
    p_mask: u32,
    p_base: u32,
    p_tbl: u32,
    comptime ret_read: u32,
    comptime ret_upload: u32,
) void {
    const lr = rt.r[14];
    const arg0: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0] & 0xFFFF))));
    const arg1_ptr = rt.r[1];

    rt.r[13] -%= 0x8;
    const sp = rt.r[13];
    rt.r[0] = @bitCast(arg0);
    rt.r[1] = sp;
    if (!abi.call(sprite_anim.animReadVecPairAbi, ret_read)) {
        rt.r[13] +%= 0x8;
        return;
    }

    const r2 = @as(u32, abi.read16(sp +% 0x4)) << 22;
    const r3 = abi.read16(arg1_ptr +% 0x4);
    const diff = ((r3 -% (r2 >> 22)) & abi.read32(p_mask)) << 16;
    const idx = diff >> 16;
    const arg2 = diff >> 20;
    const base = abi.read32(p_base);
    const side_off: u32 = @bitCast(arg0 *% 96);
    const anim_id = abi.read16(base +% side_off +% 0x30);
    const sub_idx = abi.read16(base +% side_off +% 0x34);
    abi.write16(arg1_ptr +% 0x4, @truncate((r2 >> 22) +% (r3 & 0xFC00)));

    const slot_ptr = base +% side_off +% 0x28;
    if (abi.read32(slot_ptr) != idx) {
        const desc: i32 = @as(i16, @bitCast(abi.read16(abi.read32(p_tbl) +% (sub_idx *% 36) +% (anim_id *% 0xB4) +% 0x18)));
        if (arg0 == desc) {
            abi.write32(slot_ptr, idx);
            rt.r[0] = anim_id;
            rt.r[1] = sub_idx;
            rt.r[2] = arg2;
            const ok = abi.call(unit.overlay.unitUploadCompactCardTilesetAbi, ret_upload);
            rt.r[13] +%= 0x8;
            if (!ok) return;
            rt.recompReturn(lr);
            return;
        }
    }
    rt.r[13] +%= 0x8;
    rt.recompReturn(lr);
}

pub fn sceneUploadCompactBadgeLeftAbi() callconv(.c) void {
    if (!abi.enter(0x080570C4)) return;
    uploadCompactBadgeCommon(0x08057160, 0x08057164, 0x08057168, 0x080570DF, 0x08057153);
}

pub fn sceneUploadCompactBadgeRightAbi() callconv(.c) void {
    if (!abi.enter(0x080572F4)) return;
    uploadCompactBadgeCommon(0x08057390, 0x08057394, 0x08057398, 0x0805730F, 0x08057383);
}

pub fn sceneSetupFullBattleSceneAbi() callconv(.c) void {
    if (!abi.enter(0x0805A11C)) return;
    const lr = rt.r[14];
    if (!abi.call(sceneInvokeCallbackR2Abi, 0x0805A123)) return;
    if (!abi.call(sceneDrawInitialCombatPanelsAbi, 0x0805A127)) return;

    const words: u32 = 0x80 << 4;
    rt.r[0] = abi.read32(0x0805A170);
    rt.r[1] = abi.read32(0x0805A174);
    rt.r[2] = words;
    if (!dma.enqueueOrCopyAbiCall(0x0805A135)) return;

    rt.r[0] = abi.read32(0x0805A178);
    rt.r[1] = abi.read32(0x0805A17C);
    rt.r[2] = words;
    if (!dma.enqueueOrCopyAbiCall(0x0805A13F)) return;

    const p_cnt = abi.read32(0x0805A180);
    if (abi.read16(p_cnt) == (0x96 << 1)) {
        rt.r[0] = abi.read8(abi.read32(0x0805A184));
        if (!scene_bg.call643CF(proc.procSlotFlagsClearBit1Abi, 0x0805A153)) return;
    }
    if (!scene_bg.call643CF(ui.design_maps.uiDlgDesignCardStep61Abi, 0x0805A157)) return;
    if (!scene_bg.call643CF(sceneUploadUiSpriteBanksAbi, 0x0805A15B)) return;

    const flag_ptr = abi.read32(0x0805A188);
    if ((abi.read8(flag_ptr) & 1) == 0 or abi.read16(flag_ptr +% 2) != abi.read16(p_cnt)) {
        abi.write16(p_cnt, abi.read16(p_cnt) +% 1);
    }
    rt.recompReturn(lr);
}

pub fn sceneDispatchPanelCallbackR12Abi() callconv(.c) void {
    if (!abi.enter(0x0805A61C)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    var rem = rt.r[2] & 0xFFFF;
    abi.write16(abi.read32(0x0805A738) +% (side << 1), 1);

    const tbl_3c = abi.read32(0x0805A73C);
    if (rem != 0) {
        const side_off = side *% 0x6C;
        const p_panel = tbl_3c +% side_off;
        const tbl_40 = abi.read32(0x0805A740);
        const side_x16 = side << 4;
        const p_sp_a = tbl_40 +% 0xA +% side_x16;
        const p_sp_c = tbl_40 +% 0xC +% side_x16;
        const tbl_44 = abi.read32(0x0805A744);
        const tbl_48 = abi.read32(0x0805A748);
        const tbl_4c = abi.read32(0x0805A74C);
        const tbl_50 = abi.read32(0x0805A750);
        const tbl_54 = abi.read32(0x0805A754);
        const tbl_58 = abi.read32(0x0805A758);
        const tbl_5c = abi.read32(0x0805A75C);
        const side_x180 = side *% 0xB4;
        const side_x5 = side *% 5;

        var step: u32 = 0;
        while (rem != 0) : ({
            step = (step +% 1) & 0xFFFF;
            rem = (rem -% 1) & 0xFFFF;
            abi.write16(p_panel +% 0x2E, abi.read16(p_panel +% 0x2E) +% 1);
        }) {
            const cur_2e = abi.read16(p_panel +% 0x2E);
            const cb_idx = abi.read16((cur_2e << 1) +% side_off +% tbl_3c +% 0x30);
            const slot_idx = abi.read16(((abi.read16(p_panel) +% step) << 1) +% side_off +% tbl_48);
            const cell = (slot_idx *% 36) +% side_x180 +% tbl_4c;
            const c0 = abi.read8(cell);
            const c1 = abi.read8(cell +% 1);
            abi.write16(p_sp_a, @truncate(abi.read16(p_sp_a) -% (c0 -% c1)));
            abi.write8(cell, c1);
            abi.write16(tbl_50, slot_idx);
            abi.write16(tbl_50 +% 2, @truncate(step));

            rt.r[0] = side;
            rt.r[1] = slot_idx;
            rt.r[2] = cur_2e;
            rt.r[12] = abi.read32((cb_idx << 2) +% tbl_44);
            if (!abi.call(math.callViaR12, 0x0805A6C5)) return;

            if (slot_idx == abi.read16((side << 1) +% tbl_54)) {
                const tid = abi.read16(side_x16 +% tbl_40 +% 2);
                if (abi.read16((tid *% 20) +% tbl_58 +% 4) == 1 and abi.read16(p_sp_c) == 0) {
                    abi.write16(((side_x5 +% slot_idx) << 1) +% tbl_5c, 1);
                }
            }
        }
    }

    const p_cnt = tbl_3c +% (side *% 0x6C);
    abi.write16(p_cnt, abi.read16(p_cnt) +% 1);
    rt.recompReturn(lr);
}

pub fn sceneInitPrimaryHudSideAbi() callconv(.c) void {
    if (!abi.enter(0x0805B064)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const p_cnt = (side << 1) +% abi.read32(0x0805B0F8);
    const cnt = abi.read16(p_cnt);
    const r3 = cnt << 1;
    const r8 = side *% 5;
    const arg1 = abi.read16(r3 +% (r8 << 3) +% abi.read32(0x0805B0F4) +% 0xC);
    const tid = abi.read16((side << 4) +% abi.read32(0x0805B100) +% 2);
    const kind = abi.read16((tid *% 20) +% abi.read32(0x0805B0FC) +% 4);

    if (arg1 != 0xFF and
        abi.read16(abi.read32(0x0805B104)) == (abi.read16(r3 +% abi.read32(0x0805B108)) +% 0x32) and
        kind != 1)
    {
        rt.r[0] = side;
        rt.r[1] = arg1;
        if (!abi.call(sceneActivateHudPanelAndBgmAbi, 0x0805B0C3)) return;
        abi.write16(p_cnt, abi.read16(p_cnt) +% 1);
        const arg1_x2 = arg1 << 1;
        abi.write16(arg1_x2 +% (r8 << 1) +% abi.read32(0x0805B10C), 0);
        abi.write16(arg1_x2 +% (r8 << 3) +% abi.read32(0x0805B110) +% 0xC, 1);
    }
    rt.recompReturn(lr);
}

pub fn sceneActivateHudPanelAndBgmAbi() callconv(.c) void {
    if (!abi.enter(0x0805B114)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const tbl_90 = abi.read32(0x0805B190);
    const tbl_94 = abi.read32(0x0805B194);
    const side_off = side << 4;
    const unit_kind = abi.read16(side_off +% tbl_94 +% 2);
    var off = (unit_kind *% 24);
    if (abi.read16(side_off +% tbl_94 +% 6) == 2) off +%= 2;

    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(off +% tbl_90 +% 8)))));
    if (!abi.call(sound.playBgmOrSpawnWait, 0x0805B14F)) return;

    const entry = abi.read32(0x0805B198) +% (slot *% 36) +% (side *% 0xB4);
    const proc_slot: i32 = @as(i16, @bitCast(abi.read16(entry +% 0x18)));
    if (proc_slot != -1) {
        rt.r[0] = @bitCast(proc_slot);
        if (!abi.call(proc.procSlotActiveSetAbi, 0x0805B171)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 0x18)))));
            rt.r[1] = abi.read32(abi.read32(0x0805B19C) +% (side << 5) +% 0xC);
            if (!scene_bg.call643CF(sprite_anim.animResetTimerAndScriptAbi, 0x0805B189)) return;
        }
    }
    rt.recompReturn(lr);
}

pub fn sceneStartPrimaryHudEntranceAbi() callconv(.c) void {
    if (!abi.enter(0x0805B214)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const entry = abi.read32(0x0805B2E4) +% (slot *% 36) +% (side *% 0xB4);
    const proc_slot: i32 = @as(i16, @bitCast(abi.read16(entry +% 0x18)));
    if (proc_slot == -1) {
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = @bitCast(proc_slot);
    if (!abi.call(proc.procSlotActiveSetAbi, 0x0805B23F)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.recompReturn(lr);
        return;
    }

    const proc_slot2: i32 = @as(i16, @bitCast(abi.read16(entry +% 0x18)));
    if (proc_slot2 != -1) {
        rt.r[0] = @bitCast(proc_slot2);
        if (!abi.call(proc.procSlotActiveSetAbi, 0x0805B251)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 0x18)))));
            rt.r[1] = abi.read32(abi.read32(0x0805B2E8) +% (side << 5) +% 0x10);
            if (!abi.call(sprite_anim.animResetTimerAndScriptAbi, 0x0805B269)) return;
        }
    }

    rt.r[0] = side;
    rt.r[1] = slot;
    if (!abi.call(scene_anim.sceneSpawnGaugeEffectSlotAbi, 0x0805B271)) return;

    const tbl_ec = abi.read32(0x0805B2EC);
    const side_off = side << 4;
    const uk = abi.read16(side_off +% tbl_ec +% 2);
    const side_x5 = side *% 5;
    const tbl_f4 = abi.read32(0x0805B2F4);
    if (uk == 0xF or uk == 0x12 or uk == 3) {
        const tbl_f0 = abi.read32(0x0805B2F0);
        const unit_entry = tbl_f4 +% (side_x5 << 3);
        const bit0 = abi.read8(unit_entry +% 0x1A) & 1;
        const mode_off = (abi.read16(side_off +% tbl_ec +% 4) -% 1) << 2;
        const bgm_addr = tbl_f0 +% 0xC +% (uk *% 24) +% mode_off +% (bit0 << 1);
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(bgm_addr)))));
        if (!abi.call(sound.playBgmOrSpawnWait, 0x0805B2C9)) return;
        abi.write8(unit_entry +% 0x1A, abi.read8(unit_entry +% 0x1A) +% 1);
    }
    const p18 = tbl_f4 +% (side_x5 << 3) +% 0x18;
    abi.write16(p18, abi.read16(p18) +% 1);
    rt.recompReturn(lr);
}

pub fn sceneRefreshCombatPreviewGaugeAbi() callconv(.c) void {
    if (!abi.enter(0x0805B494)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const tbl_34 = abi.read32(0x0805B534);
    const side_144 = side *% 144;
    const base_34 = side_144 +% tbl_34;
    abi.write16(base_34 +% 0x16, abi.read16(base_34 +% 0x16) +% 1);

    var r5: u32 = 0;
    const p_38 = abi.read32(0x0805B538) +% (side << 1);
    if (arg1 != abi.read16(p_38)) {
        const tbl_3c = abi.read32(0x0805B53C);
        const p_unit = tbl_3c +% (side *% 0xB4) +% (arg1 *% 36);
        const cur: u32 = abi.read8(p_unit);
        const val1: u32 = abi.read8(p_unit +% 1);
        r5 = (cur -% val1) & 0xFFFF;
        abi.write8(p_unit, @truncate(cur -% r5));
    }

    const val_1a = abi.read16(((abi.read16(base_34 +% 0x16) +% 1) << 1) +% side_144 +% tbl_34 +% 0x1A);
    if (val_1a == 0xFF) {
        const tbl_3c = abi.read32(0x0805B53C);
        const side_b4 = side *% 0xB4;
        var k: u32 = 0;
        while (k <= 4) : (k = (k +% 1) & 0xFFFF) {
            const p_unit = tbl_3c +% side_b4 +% (k *% 36);
            if (k == abi.read16(p_38)) {
                const val1: u32 = abi.read8(p_unit +% 1);
                if (val1 == 1) {
                    const cur: u32 = abi.read8(p_unit);
                    const diff = (cur -% val1) & 0xFFFF;
                    abi.write8(p_unit, @truncate(cur -% diff));
                    r5 = (r5 +% diff) & 0xFFFF;
                }
            } else {
                const cur: u32 = abi.read8(p_unit);
                const val1: u32 = abi.read8(p_unit +% 1);
                const diff = (cur -% val1) & 0xFFFF;
                abi.write8(p_unit, @truncate(cur -% diff));
                r5 = (r5 +% diff) & 0xFFFF;
            }
        }
    }

    if (r5 != 0) {
        const p_a4 = abi.read32(0x0805B5A4) +% (side << 4) +% 0xA;
        const cur_a4 = abi.read16(p_a4);
        if (cur_a4 != 0) {
            abi.write16(p_a4, @truncate(cur_a4 -% r5));
        }
    }

    abi.write16(abi.read32(0x0805B5A8) +% (side << 1), 1);
    rt.r[0] = side;
    rt.r[1] = arg1;
    if (!abi.call(unit.overlay.unitUpdateCombatPreviewGaugeAbi, 0x0805B595)) return;
    rt.recompReturn(lr);
}

pub fn sceneDrawCoEmblemTailCommitAbi() callconv(.c) void {
    if (!abi.enter(0x0805E6F6)) return;
    const r4 = rt.r[4];
    if (rt.r[0] == 0) {
        abi.write16(r4 +% 0x2, 4);
        abi.write16(r4 +% 0xA, 3);
    }
    if (abi.read16(rt.r[3] +% 0x1A) == 0) {
        abi.write16(r4 +% 0x2, 3);
        abi.write16(r4 +% 0xA, 4);
    }
    if (abi.read16(r4 +% 0x2) != rt.r[5]) {
        abi.write16(r4 +% 0x0, @truncate(rt.r[7]));
    }
    if (abi.read16(r4 +% 0xA) != rt.r[12]) {
        abi.write16(r4 +% 0x8, @truncate(rt.r[7]));
    }
    rt.r[1] = abi.read16(r4 +% 0x2);
    rt.r[0] = 0;
    if (!scene_bg.call643CF(sceneDrawCoPortraitStripAbi, 0x0805E729)) return;
    rt.r[1] = abi.read16(r4 +% 0xA);
    rt.r[0] = 1;
    if (!scene_bg.call643CF(sceneDrawCoPortraitStripAbi, 0x0805E731)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneDrawUnitInfoBadgeAbi() callconv(.c) void {
    if (!abi.enter(0x0805E7B4)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const p_fc = abi.read32(0x0805E7FC) +% (side << 1);
    if (abi.read16(p_fc) != 1) {
        rt.recompReturn(lr);
        return;
    }

    const tbl_00 = abi.read32(0x0805E800);
    const side16 = side << 4;
    const p_a = tbl_00 +% side16 +% 0xA;
    const p_c = tbl_00 +% side16 +% 0xC;
    const val_a = abi.read16(p_a);
    if (val_a == abi.read16(p_c)) {
        abi.write8(abi.read32(0x0805E804) +% (side << 3) +% 4, 0);
    }

    rt.r[0] = val_a;
    rt.r[1] = side;
    if (!scene_bg.call643CF(unit.overlay.unitDrawInfoPanelBadgeSlotAbi, 0x0805E7F1)) return;
    abi.write16(p_fc, 0);
    rt.recompReturn(lr);
}

pub fn sceneDrawUnitBadgeSlotCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0805E8BC)) return;
    const ptr = rt.r[0];
    var tile = abi.read16(ptr);
    const width: i32 = @as(i16, @bitCast(abi.read16(ptr +% 0x2)));
    const height: i32 = @as(i16, @bitCast(abi.read16(ptr +% 0x4)));
    const x_base = abi.read16(ptr +% 0x6);
    const pal = abi.read16(ptr +% 0x8);

    var y: i32 = 0;
    while (y < height) : (y += 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            rt.r[0] = tile;
            rt.r[1] = (x_base +% @as(u32, @bitCast(x)) +% (@as(u32, @bitCast(y)) << 5)) & 0xFFFF;
            rt.r[2] = pal;
            rt.r[3] = 0;
            if (!scene_bg.call643CF(ui.screens.uiWriteBgTilemapEntry15DCAbi, 0x0805E8E9)) return;
            tile = (tile +% 1) & 0xFFFF;
        }
    }
    abi.retLr();
}

pub fn sceneResetPreviewPanelStateAbi() callconv(.c) void {
    if (!abi.enter(0x0805E95C)) return;
    const arg0 = rt.r[0];
    const arg1 = rt.r[1];
    const side = rt.r[2] & 0xFFFF;
    const tbl_c8 = abi.read32(0x0805E9C8);
    const tbl_cc = abi.read32(0x0805E9CC);
    const tbl_d0 = abi.read32(0x0805E9D0);
    const tbl_d4 = abi.read32(0x0805E9D4);
    const tbl_d8 = abi.read32(0x0805E9D8);
    const tbl_10 = abi.read32(0x0805EA10);
    const tbl_70 = abi.read32(0x0805EA70);
    const tbl_74 = abi.read32(0x0805EA74);

    var p_dst = (side *% 0xB4) +% tbl_c8;
    const p_side16 = tbl_d0 +% (side << 4);
    var r6 = (arg0 *% 10) +% (side *% 5);
    const side_55 = side *% 55;

    var idx: u32 = 0;
    while (@as(i32, @bitCast(idx)) <= 4) : ({
        idx +%= 1;
        r6 +%= 1;
        p_dst +%= 0x24;
    }) {
        const s_id = abi.read16(p_side16);
        const desc = tbl_d4 +% (s_id *% 20);
        if (abi.read16(desc +% 4) == 1) {
            if (side == abi.read16(tbl_d8)) {
                abi.write16(p_dst +% 0x1A, abi.read16(tbl_cc +% (r6 << 1)));
            } else {
                const off = ((arg1 *% 10) +% (side *% 5) +% idx) << 1;
                abi.write16(p_dst +% 0x1A, abi.read16(tbl_cc +% off));
            }
        } else if (abi.read16(desc +% 0x10) == 1) {
            abi.write16(p_dst +% 0x1A, abi.read16(tbl_10 +% (r6 << 1)));
        } else {
            abi.write16(p_dst +% 0x1A, abi.read16(tbl_70 +% (r6 << 1)));
        }

        const b0 = abi.read8(tbl_74 +% (arg0 *% 5) +% idx +% side_55);
        const b1 = abi.read8(tbl_74 +% (arg1 *% 5) +% idx +% side_55);
        abi.write8(p_dst +% 0x0, b0);
        abi.write8(p_dst +% 0x1, b1);
        abi.write8(p_dst +% 0x2, 0);
        abi.write16(p_dst +% 0x4, 0);
        abi.write16(p_dst +% 0x6, 0);
    }
    abi.retLr();
}

pub fn sceneDecompressAndCopyGfxAbi() callconv(.c) void {
    if (!abi.enter(0x08052AE4)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0];
    const dst_vram = rt.r[1];
    const size_bytes = rt.r[2];
    const mode = rt.r[3];

    const tbl_78 = abi.read32(0x08052B78);
    const entry_off = (arg0 *% 3) << 3;
    const tbl_7c = abi.read32(0x08052B7C);
    rt.r[0] = abi.read32(tbl_78 +% entry_off +% 8);
    rt.r[1] = abi.read32(tbl_7c);
    if (!abi.call(bios.lz77UnCompWramAbi, 0x08052B0F)) return;

    const src_base = abi.read32(tbl_7c);
    const out_base = abi.read32(0x08052C34);

    if (mode == 0) {
        const limit: i32 = @bitCast(abi.read32(0x08052C30));
        var out_ptr = out_base;
        var k: i32 = 0;
        while (k <= limit) : ({
            k += 1;
            out_ptr +%= 2;
        }) {
            const v = abi.read16(src_base +% (@as(u32, @bitCast(k)) << 1));
            abi.write16(out_ptr, v +% 0x1000);
        }
    } else {
        const sw = (abi.read8(tbl_78 +% entry_off) -% 1) & 0xFF;
        if (sw > 1) {
            const dst_base = abi.read32(0x08052BE0);
            var r5_idx: i32 = 0;
            var r6_row: i32 = 0;
            var r4_off: u32 = 0;
            while (true) {
                var dst_ptr = dst_base +% (@as(u32, @bitCast(r5_idx)) << 1) +% 0x1A;
                var src_off = r4_off +% 0x20;
                var cnt: i32 = 0x10;
                while (cnt >= 0) : ({
                    cnt -= 1;
                    src_off -%= 2;
                    dst_ptr +%= 2;
                    r5_idx += 1;
                }) {
                    const v = (abi.read16(src_base +% src_off) +% 0x4000) | 0x400;
                    abi.write16(dst_ptr, v);
                }
                r5_idx += 0xF;
                if (r5_idx + 0xF > 0x400) break;
                r4_off +%= 0x40;
                r6_row += 1;
                if (r6_row > 0x2C) break;
            }
        } else {
            const dst_base = abi.read32(0x08052B80);
            var r5_idx: i32 = 0;
            var r6_row: i32 = 0;
            while (true) {
                var dst_ptr = dst_base +% (@as(u32, @bitCast(r5_idx)) << 1);
                var src_off = (@as(u32, @bitCast(r6_row)) << 6) +% 0x3E;
                var cnt: i32 = 0x1F;
                while (cnt >= 0) : ({
                    cnt -= 1;
                    src_off -%= 2;
                    dst_ptr +%= 2;
                    r5_idx += 1;
                }) {
                    const v = (abi.read16(src_base +% src_off) +% 0x4000) | 0x400;
                    abi.write16(dst_ptr, v);
                }
                r6_row += 1;
                if (r6_row > 0x40 or r5_idx == 0x400) break;
            }
        }
    }

    rt.r[0] = out_base;
    rt.r[1] = dst_vram;
    rt.r[2] = (size_bytes >> 2) & abi.read32(0x08052C38);
    if (!abi.call(bios.cpuFastSetAbi, 0x08052C1F)) return;
    rt.recompReturn(lr);
}

fn queueStatDmaCommon(
    comptime divisor: u32,
    comptime mask_addr: u32,
    comptime tbl_c_addr: u32,
    comptime tbl_d_addr: u32,
    comptime desc_field_off: u32,
    comptime src_tbl_addr: u32,
    comptime vram_base_addr: u32,
    comptime dma_size: u32,
    comptime ret_vec: u32,
    comptime ret_div: u32,
    comptime ret_mod: u32,
    comptime ret_dma: u32,
) void {
    const lr = rt.r[14];
    const arg0_sext = rt.sext16(@truncate(rt.r[0]));
    const out_ptr = rt.r[1];

    rt.r[13] -%= 8;
    const sp_buf = rt.r[13];
    rt.r[0] = arg0_sext;
    rt.r[1] = sp_buf;
    if (!abi.call(sprite_anim.animReadVecPairAbi, ret_vec)) return;

    const low10 = abi.read16(sp_buf +% 4) & 0x3FF;
    const r10_val = abi.read16(out_ptr +% 4);
    const r7_val = (r10_val -% low10) & abi.read32(mask_addr);

    rt.r[0] = r7_val;
    rt.r[1] = divisor;
    if (!math.divUnsigned32Call(ret_div)) return;
    const q = rt.r[0] & 0xFFFF;

    rt.r[0] = r7_val;
    rt.r[1] = divisor;
    if (!math.modUnsigned32Call(ret_mod)) return;
    const rem = rt.r[0] & 0xFFFF;

    rt.r[13] +%= 8;

    const tbl_c = abi.read32(tbl_c_addr);
    const slot_off = (arg0_sext *% 3) << 5;
    const r2_val: u32 = abi.read16(tbl_c +% slot_off +% 0x30);
    abi.write16(out_ptr +% 4, @truncate(low10 +% rem +% (r10_val & 0xFC00)));

    const d_entry = abi.read32(tbl_d_addr) +% (r2_val *% 10) +% desc_field_off;
    if (arg0_sext != rt.sext16(abi.read16(d_entry)) or
        r7_val == abi.read32(tbl_c +% slot_off +% 0x28))
    {
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = abi.read32(abi.read32(src_tbl_addr) +% (r2_val << 2)) +% (q *% dma_size);
    rt.r[1] = (r2_val << 13) +% abi.read32(vram_base_addr);
    rt.r[2] = dma_size;
    if (!scene_bg.call643CF(dma.enqueueOrCopyVblank, ret_dma)) return;
    rt.recompReturn(lr);
}

pub fn sceneQueuePrimaryStatDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08053838)) return;
    queueStatDmaCommon(
        0x30,
        0x080538F8,
        0x080538FC,
        0x08053900,
        0x8,
        0x08053904,
        0x08053908,
        0x600,
        0x08053857,
        0x08053875,
        0x08053883,
        0x080538E9,
    );
}

pub fn sceneQueueSecondaryStatDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08053D80)) return;
    queueStatDmaCommon(
        0x38,
        0x08053E40,
        0x08053E44,
        0x08053E48,
        0x8,
        0x08053E4C,
        0x08053E50,
        0x700,
        0x08053D9F,
        0x08053DBD,
        0x08053DCB,
        0x08053E31,
    );
}

pub fn sceneQueueUnitBadgeVramDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08054988)) return;
    queueStatDmaCommon(
        0x38,
        0x08054A48,
        0x08054A4C,
        0x08054A50,
        0x6,
        0x08054A54,
        0x08054A58,
        0x700,
        0x080549A7,
        0x080549C5,
        0x080549D3,
        0x08054A39,
    );
}

pub fn sceneUploadSecondaryBadgeTilesAbi() callconv(.c) void {
    if (!abi.enter(0x0805585C)) return;
    const lr = rt.r[14];
    const arg0_sext = rt.sext16(@truncate(rt.r[0]));
    const out_ptr = rt.r[1];

    rt.r[13] -%= 16;
    const sp_buf = rt.r[13];
    rt.r[0] = arg0_sext;
    rt.r[1] = sp_buf;
    if (!abi.call(sprite_anim.animReadVecPairAbi, 0x0805587D)) return;
    const low10 = abi.read16(sp_buf +% 4) & 0x3FF;
    rt.r[13] +%= 16;

    const r12_val = abi.read16(out_ptr +% 4);
    const r4_val = (r12_val -% low10) & abi.read32(0x08055970);
    const r1_off = r4_val << 1;
    const r5_val = abi.read16(abi.read32(0x08055974) +% r1_off);
    if (r5_val == abi.read32(0x08055978)) {
        rt.recompReturn(lr);
        return;
    }

    const tbl_7c = abi.read32(0x0805597C);
    const slot_off = (arg0_sext *% 3) << 5;
    const r8_val: u32 = abi.read16(tbl_7c +% slot_off +% 0x30);
    const r6_val: u32 = abi.read16(tbl_7c +% slot_off +% 0x34);
    abi.write16(out_ptr +% 4, @truncate(low10 +% r5_val +% (r12_val & 0xFC00)));

    if (r5_val == 0 or r5_val == 0x28) {
        const cache_off: u32 = if (r5_val == 0) 0x28 else 0x2C;
        const p_cache = tbl_7c +% slot_off +% cache_off;
        if (abi.read32(p_cache) != r4_val) {
            const unit_off = (r8_val *% 0xB4) +% (r6_val *% 36) +% abi.read32(0x08055980);
            if (arg0_sext == rt.sext16(abi.read16(unit_off +% 0x18))) {
                abi.write32(p_cache, r4_val);
                rt.r[0] = r8_val;
                rt.r[1] = r6_val;
                rt.r[2] = abi.read16(abi.read32(0x08055984) +% r1_off);
                if (r5_val == 0) {
                    if (!scene_bg.call643CF(unit.overlay.unitUploadFullCardTilesetAbi, 0x08055917)) return;
                } else {
                    if (!scene_bg.call643CF(unit.overlay.unitUploadBadgeCardTilesetAbi, 0x08055961)) return;
                }
            }
        }
    }
    rt.recompReturn(lr);
}

pub fn sceneTeardownAllSubControllersAbi() callconv(.c) void {
    if (!abi.enter(0x08059EB8)) return;
    const lr = rt.r[14];
    if (!abi.call(ui.dialogs.uiDlgCoPortraitSetup11Abi, 0x08059EC7)) return;

    const p_cc = abi.read32(0x08059FCC);
    if ((abi.read16(p_cc) & 4) != 0) {
        if (!abi.call(sceneClearControllerMaskAbi, 0x08059ED7)) return;
    }
    if ((abi.read16(abi.read32(0x08059FD0)) & 0xF0) != 0) {
        if (!abi.call(sceneResetHudStateFlagsAbi, 0x08059EE7)) return;
    }

    const flags2 = abi.read16(p_cc);
    if ((flags2 & 0x200) != 0) {
        const p_d4 = abi.read32(0x08059FD4);
        abi.write16(p_d4, abi.read16(p_d4) ^ 1);
    }
    if ((flags2 & 0x100) != 0) {
        const p_d8 = abi.read32(0x08059FD8);
        abi.write16(p_d8, abi.read16(p_d8) ^ 1);
    }
    if ((flags2 & 1) != 0) {
        const off = (abi.read16(abi.read32(0x08059FE0)) << 1) +% (abi.read16(abi.read32(0x08059FE4)) << 4);
        const p_dc = abi.read32(0x08059FDC) +% off;
        const v_dc = abi.read16(p_dc);
        const v_e8 = abi.read16(abi.read32(0x08059FE8) +% off);
        if (v_dc != v_e8) abi.write16(p_dc, v_dc +% 1);
    }
    if ((abi.read16(p_cc) & 2) != 0) {
        const off = (abi.read16(abi.read32(0x08059FE0)) << 1) +% (abi.read16(abi.read32(0x08059FE4)) << 4);
        const p_dc = abi.read32(0x08059FDC) +% off;
        const v_dc = abi.read16(p_dc);
        if (v_dc != 0) abi.write16(p_dc, v_dc -% 1);
    }
    if ((abi.read16(p_cc) & 8) != 0) {
        const p_dc = abi.read32(0x08059FDC);
        const p_f8 = abi.read32(0x08059FF8);
        var s: u32 = 0;
        while (s <= 1) : (s += 1) {
            var i: u32 = 0;
            while (i < 8) : (i += 1) {
                const off = (s << 4) +% (i << 1);
                abi.write16(p_f8 +% off, abi.read16(p_dc +% off));
            }
        }
        abi.write16(abi.read32(0x08059FEC), abi.read16(abi.read32(0x08059FD4)));
        abi.write16(abi.read32(0x08059FF0), abi.read16(abi.read32(0x08059FD8)));
        rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08059FF4)));
        if (!scene_bg.call643CF(proc.procSlotReleaseAbi, 0x08059FBF)) return;
    }
    rt.recompReturn(lr);
}

fn releaseIfActive(addr: u32, comptime ret_active: u32, comptime ret_release: u32) bool {
    const slot = rt.sext16(abi.read16(addr));
    if (slot == 0xFFFFFFFF) return true;
    rt.r[0] = slot;
    if (!abi.call(proc.procSlotActiveSetAbi, ret_active)) return false;
    if ((rt.r[0] & 0xFF) != 0) {
        rt.r[0] = rt.sext16(abi.read16(addr));
        if (!abi.call(proc.procSlotReleaseAbi, ret_release)) return false;
    }
    return true;
}

pub fn sceneTeardownFullBattleSceneAbi() callconv(.c) void {
    if (!abi.enter(0x0805A198)) return;
    const lr = rt.r[14];
    const base_dc = abi.read32(0x0805A2DC) +% 2;
    const base_e0 = abi.read32(0x0805A2E0);
    const base_e4 = abi.read32(0x0805A2E4) +% 2;
    const base_e8 = abi.read32(0x0805A2E8);
    const base_ec = abi.read32(0x0805A2EC);

    var side: u32 = 0;
    while (side <= 1) : (side += 1) {
        const side_10 = side *% 10;
        var p_dc = base_dc +% (side *% 40);
        var r7: u32 = 0;
        var unit_off: u32 = 0;
        var k: i32 = 4;
        while (k >= 0) : ({
            k -= 1;
            p_dc +%= 2;
            r7 +%= 2;
            unit_off +%= 0x24;
        }) {
            const p_e0 = (side *% 0xB4) +% unit_off +% base_e0;
            const s0 = rt.sext16(abi.read16(p_e0 +% 0x18));
            if (s0 != 0 and s0 != 0xFFFFFFFF) {
                rt.r[0] = s0;
                if (!abi.call(proc.procSlotActiveSetAbi, 0x0805A1E7)) return;
                if ((rt.r[0] & 0xFF) != 0) {
                    rt.r[0] = rt.sext16(abi.read16(p_e0 +% 0x18));
                    if (!abi.call(proc.procSlotReleaseAbi, 0x0805A1F5)) return;
                    abi.write16(p_e0 +% 0x18, 0);
                }
            }
            if (!releaseIfActive(p_dc, 0x0805A205, 0x0805A213)) return;
            if (!releaseIfActive((side *% 144) +% r7 +% base_e4, 0x0805A22D, 0x0805A23B)) return;
            if (!releaseIfActive(r7 +% side_10 +% base_e8, 0x0805A24F, 0x0805A25D)) return;
            if (!releaseIfActive(r7 +% side_10 +% base_ec, 0x0805A271, 0x0805A27F)) return;
        }
    }

    const p_f0 = abi.read32(0x0805A2F0);
    const s_f0 = rt.sext16(abi.read16(p_f0));
    if (s_f0 != 0xFFFFFFFF) {
        rt.r[0] = s_f0;
        if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x0805A2AB)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            rt.r[0] = rt.sext16(abi.read16(p_f0));
            if (!scene_bg.call643CF(proc.procSlotReleaseAbi, 0x0805A2B9)) return;
        }
    }
    if (!scene_bg.call643CF(sprite_anim.oamQueueBindSubAnimAbi, 0x0805A2BD)) return;
    rt.r[0] = rt.sext16(abi.read16(abi.read32(0x0805A2F4)));
    if (!scene_bg.call643CF(proc.procSlotReleaseAbi, 0x0805A2C7)) return;
    if (!scene_bg.call643CF(state.init.stateClearUiScrollHalfwordAbi, 0x0805A2CB)) return;
    rt.recompReturn(lr);
}

pub fn sceneSetupPrimaryHudPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0805AEF4)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const side2 = side << 1;
    const side5 = side *% 5;
    const p_count = abi.read32(0x0805AF90) +% side2;
    const cur_idx: u32 = abi.read16(p_count);
    const val4: u32 = abi.read16(abi.read32(0x0805AF8C) +% (cur_idx << 1) +% (side5 << 3) +% 0xC);
    if (val4 == 0xFF) {
        rt.recompReturn(lr);
        return;
    }
    if (abi.read16(abi.read32(0x0805AF94)) != abi.read16(abi.read32(0x0805AF98) +% (cur_idx << 1))) {
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = side;
    rt.r[1] = val4;
    if (!abi.call(sceneSpawnPrimaryHudEffectAbi, 0x0805AF35)) return;

    abi.write16(p_count, @truncate(cur_idx +% 1));
    abi.write16(abi.read32(0x0805AF9C) +% ((side5 +% val4) << 1), 1);

    const tbl_a0 = abi.read32(0x0805AFA0);
    const side16 = side << 4;
    const v_a0: u32 = abi.read16(tbl_a0 +% side16 +% 2);
    if (v_a0 != 0 and v_a0 != 1 and abi.read16(p_count) == 1) {
        const tbl_a4 = abi.read32(0x0805AFA4);
        const p_a8 = abi.read32(0x0805AFA8);
        const bit_off = (1 & abi.read16(side2 +% p_a8)) << 1;
        const sfx_off = bit_off +% ((v_a0 *% 3) << 3) +% (if (abi.read16(tbl_a0 +% side16 +% 6) == 2) @as(u32, 4) else 0);
        if (abi.read16(tbl_a4 +% sfx_off) != 0) {
            const bit_off2 = (1 & abi.read16(side2 +% p_a8)) << 1;
            const tbl_00 = abi.read32(0x0805B000);
            const v_00: u32 = abi.read16(tbl_00 +% side16 +% 2);
            const sfx_off2 = bit_off2 +% ((v_00 *% 3) << 3) +% (if (abi.read16(tbl_00 +% side16 +% 6) == 2) @as(u32, 4) else 0);
            rt.r[0] = rt.sext16(abi.read16(tbl_a4 +% sfx_off2));
            if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x0805AFED)) return;
            const p_04 = abi.read32(0x0805B004) +% side2;
            abi.write16(p_04, abi.read16(p_04) +% 1);
        }
    }
    rt.recompReturn(lr);
}

pub fn sceneLz77UploadUnitCardGfxAbi() callconv(.c) void {
    if (!abi.enter(0x0805E414)) return;
    const lr = rt.r[14];
    const base_e4 = abi.read32(0x0805E4E4);
    const card0: u32 = abi.read16(base_e4 +% 0x8);
    const card1: u32 = abi.read16(base_e4 +% 0x18);
    const tbl_e8 = abi.read32(0x0805E4E8);

    rt.r[0] = abi.read32(tbl_e8 +% (card0 << 3));
    rt.r[1] = abi.read32(0x0805E4EC);
    if (!abi.call(bios.lz77UnCompVramAbi, 0x0805E439)) return;

    rt.r[0] = abi.read32(tbl_e8 +% (card1 << 3));
    rt.r[1] = abi.read32(0x0805E4F0);
    if (!abi.call(bios.lz77UnCompVramAbi, 0x0805E447)) return;

    rt.r[0] = abi.read32(tbl_e8 +% (card0 << 3) +% 4);
    rt.r[1] = abi.read32(0x0805E4F4);
    rt.r[2] = 8;
    if (!abi.call(bios.cpuFastSetAbi, 0x0805E455)) return;

    rt.r[0] = abi.read32(tbl_e8 +% (card1 << 3) +% 4);
    rt.r[1] = abi.read32(0x0805E4F8);
    rt.r[2] = 8;
    if (!abi.call(bios.cpuFastSetAbi, 0x0805E461)) return;

    const diff: i16 = @bitCast(abi.read16(base_e4 +% 0xA) -% abi.read16(base_e4 +% 0x1A));
    if (diff > 3) {
        const p_fc = abi.read32(0x0805E4FC);
        abi.write16(p_fc +% 2, 1);
        abi.write16(p_fc +% 0xA, 2);
    } else if (diff < -3) {
        const p_fc = abi.read32(0x0805E4FC);
        abi.write16(p_fc +% 2, 2);
        abi.write16(p_fc +% 0xA, 1);
    }

    const p_00 = abi.read32(0x0805E500);
    const side = abi.read16(p_00);
    const opp = side ^ 1;
    const tbl_04 = abi.read32(0x0805E504);
    const use_mode2 = abi.read16(base_e4 +% 0xC +% (@as(u32, opp) << 4)) != 0 and
        abi.read16(tbl_04 +% (@as(u32, side) << 1)) != 2 and
        abi.read16(tbl_04 +% (@as(u32, opp) << 1)) != 2;

    if (use_mode2) {
        rt.r[0] = 0;
        rt.r[1] = card0;
        rt.r[2] = 0;
        if (!scene_bg.call643CF(unit.overlay.unitDrawCoPortraitEmblemStripAbi, 0x0805E537)) return;
        rt.r[0] = 1;
        rt.r[1] = card1;
        rt.r[2] = 0;
        if (!scene_bg.call643CF(unit.overlay.unitDrawCoPortraitEmblemStripAbi, 0x0805E541)) return;
    } else if (side == 0) {
        rt.r[0] = 0;
        rt.r[1] = card0;
        rt.r[2] = 1;
        if (!scene_bg.call643CF(unit.overlay.unitDrawCoPortraitEmblemStripAbi, 0x0805E513)) return;
        rt.r[0] = 1;
        rt.r[1] = card1;
        rt.r[2] = 2;
        if (!scene_bg.call643CF(unit.overlay.unitDrawCoPortraitEmblemStripAbi, 0x0805E51D)) return;
        const p_28 = abi.read32(0x0805E528);
        abi.write16(p_28 +% 2, 1);
        abi.write16(p_28 +% 0xA, 2);
    } else {
        rt.r[0] = 0;
        rt.r[1] = card0;
        rt.r[2] = 2;
        if (!scene_bg.call643CF(unit.overlay.unitDrawCoPortraitEmblemStripAbi, 0x0805E4CD)) return;
        rt.r[0] = 1;
        rt.r[1] = card1;
        rt.r[2] = 1;
        if (!scene_bg.call643CF(unit.overlay.unitDrawCoPortraitEmblemStripAbi, 0x0805E4D7)) return;
        const p_fc = abi.read32(0x0805E4FC);
        abi.write16(p_fc +% 2, 2);
        abi.write16(p_fc +% 0xA, 1);
    }

    const p_54 = abi.read32(0x0805E554);
    abi.write8(p_54 +% 4, 1);
    abi.write8(p_54 +% 0xC, 1);
    rt.recompReturn(lr);
}

pub fn sceneDrawBadgeBarAndCommitAbi() callconv(.c) void {
    if (!abi.enter(0x0805E5F0)) return;
    const lr = rt.r[14];
    const ptr = rt.r[0];
    var tile: u32 = abi.read16(ptr);
    const width: i32 = @as(i16, @bitCast(abi.read16(ptr +% 2)));
    const height: i32 = @as(i16, @bitCast(abi.read16(ptr +% 4)));
    const x_base = abi.read16(ptr +% 6);
    const pal = abi.read16(ptr +% 8);
    const reverse = abi.read16(ptr +% 0xA) != 0;

    var y: i32 = 0;
    while (y < height) : (y += 1) {
        if (reverse) {
            var x: i32 = width;
            while (x > 0) : (x -= 1) {
                rt.r[0] = tile;
                rt.r[1] = (x_base +% @as(u32, @bitCast(x)) +% (@as(u32, @bitCast(y)) << 5)) & 0xFFFF;
                rt.r[2] = pal;
                rt.r[3] = 1;
                if (!scene_bg.call643CF(ui.screens.uiWriteBgTilemapEntry25DCAbi, 0x0805E629)) return;
                tile = (tile +% 1) & 0xFFFF;
            }
        } else {
            var x: i32 = 0;
            while (x < width) : (x += 1) {
                rt.r[0] = tile;
                rt.r[1] = (x_base +% @as(u32, @bitCast(x)) +% (@as(u32, @bitCast(y)) << 5)) & 0xFFFF;
                rt.r[2] = pal;
                rt.r[3] = 0;
                if (!scene_bg.call643CF(ui.screens.uiWriteBgTilemapEntry25DCAbi, 0x0805E661)) return;
                tile = (tile +% 1) & 0xFFFF;
            }
        }
    }
    rt.recompReturn(lr);
}

pub fn sceneDrawCoEmblemAndCommitAbi() callconv(.c) void {
    if (!abi.enter(0x0805E6A8)) return;
    const lr = rt.r[14];
    const base_38 = abi.read32(0x0805E738);
    const sum0 = abi.read8(base_38 +% 4) +% abi.read8(base_38 +% 5);
    const sum1 = if (sum0 != 0) abi.read8(base_38 +% 0xC) +% abi.read8(base_38 +% 0xD) else 0;

    if (sum0 == 0 or sum1 == 0) {
        abi.write8(base_38 +% 4, 1);
        abi.write8(base_38 +% 0xC, 1);
        const prev_2 = abi.read16(base_38 +% 2);
        const prev_a = abi.read16(base_38 +% 0xA);
        const base_3c = abi.read32(0x0805E73C);
        const diff: i16 = @bitCast(abi.read16(base_3c +% 0xA) -% abi.read16(base_3c +% 0x1A));
        if (diff > 3) {
            abi.write16(base_38 +% 2, 1);
            abi.write16(base_38 +% 0xA, 2);
        } else if (diff < -3) {
            abi.write16(base_38 +% 2, 2);
            abi.write16(base_38 +% 0xA, 1);
        }
        if (abi.read16(base_3c +% 0xA) == 0) {
            abi.write16(base_38 +% 2, 4);
            abi.write16(base_38 +% 0xA, 3);
        }
        if (abi.read16(base_3c +% 0x1A) == 0) {
            abi.write16(base_38 +% 2, 3);
            abi.write16(base_38 +% 0xA, 4);
        }
        if (abi.read16(base_38 +% 2) != prev_2) {
            abi.write16(base_38 +% 0, 0);
        }
        if (abi.read16(base_38 +% 0xA) != prev_a) {
            abi.write16(base_38 +% 8, 0);
        }
    }

    rt.r[1] = abi.read16(base_38 +% 2);
    rt.r[0] = 0;
    if (!scene_bg.call643CF(sceneDrawCoPortraitStripAbi, 0x0805E729)) return;
    rt.r[1] = abi.read16(base_38 +% 0xA);
    rt.r[0] = 1;
    if (!scene_bg.call643CF(sceneDrawCoPortraitStripAbi, 0x0805E731)) return;
    rt.recompReturn(lr);
}

pub fn sceneFadeOutAndInitBlendAbi() callconv(.c) void {
    if (!abi.enter(0x0805EA78)) return;
    const lr = rt.r[14];
    abi.write16(abi.read32(0x0805EAC4), @truncate(abi.read32(0x0805EAC8)));
    abi.write16(abi.read32(0x0805EACC), 0x400);
    abi.write16(abi.read32(0x0805EAD0), @truncate(abi.read32(0x0805EAD4)));
    rt.r[0] = abi.read16(abi.read32(0x0805EAD8));
    if (!abi.call(ui.screens.uiConfigBgControlShadowsAbi, 0x0805EA9D)) return;

    const b_dc = abi.read8(abi.read32(0x0805EADC));
    if ((b_dc & 1) != 0) {
        if ((b_dc & 0x80) == 0) {
            const v: u16 = @truncate(abi.read32(0x0805EBB0));
            abi.write16(abi.read32(0x0805EBAC), v);
            abi.write16(abi.read32(0x0805EBA8), v);
        }
        abi.write16(abi.read32(0x0805EBA8), 0);
    } else {
        abi.write16(abi.read32(0x0805EAE0), 0);
        abi.write16(abi.read32(0x0805EAE4), 0);
        abi.write16(abi.read32(0x0805EAE8), 0);
        abi.write16(abi.read32(0x0805EAEC), 0);
        abi.write16(abi.read32(0x0805EAF0), 0);
        abi.write16(abi.read32(0x0805EAF4), 0);
        abi.write16(abi.read32(0x0805EAF8), 0);
    }
    abi.write16(abi.read32(0x0805EBB4), 0);
    if (!scene_bg.call643CF(proc.fadeChannelInitAbi, 0x0805EB1D)) return;

    const p_b8 = abi.read32(0x0805EBB8);
    abi.write8(p_b8 +% 1, abi.read8(p_b8 +% 1) | 0x20 | 0x40);
    abi.write8(abi.read32(0x0805EBBC), 0);
    rt.r[0] = abi.read32(0x0805EBC4);
    if (!scene_bg.call643CF(proc.procFindSlotByScriptDefAbi, 0x0805EB37)) return;

    const slot_val: i8 = @bitCast(@as(u8, @truncate(rt.r[0])));
    abi.write8(abi.read32(0x0805EBC0), if (slot_val == -1) 0x77 else 0x88);
    abi.write8(abi.read32(0x0805EBC8), 0);
    abi.write8(abi.read32(0x0805EBCC), 0xA0);
    abi.write8(abi.read32(0x0805EBD0), 0x79);
    abi.write8(abi.read32(0x0805EBD4), 0xF0);
    abi.write8(abi.read32(0x0805EBD8), 0);
    abi.write8(abi.read32(0x0805EBDC), 0xA0);

    const p_e0 = abi.read32(0x0805EBE0);
    const b0: u8 = abi.read8(p_e0) | 1 | 2;
    const b1: u8 = abi.read8(p_e0 +% 1) | 1 | 2;
    abi.write8(p_e0, b0);
    abi.write8(p_e0 +% 1, b1);

    const b_e4 = abi.read8(abi.read32(0x0805EBE4));
    if ((b_e4 & 1) == 0) {
        if (!scene_bg.call643CF(ui.screens.uiEnableBlendShadowBitsAbi, 0x0805EC01)) return;
    } else if ((b_e4 & 4) == 0) {
        if (!scene_bg.call643CF(ui.screens.uiEnableBlendShadowBitsAbi, 0x0805EBFB)) return;
    } else if ((b_e4 & 8) != 0) {
        abi.write8(p_e0, b0 | 4 | 0x10 | 0x20);
    } else {
        abi.write8(p_e0 +% 1, b1 | 8 | 0x10 | 0x20);
    }

    if (!scene_bg.call643CF(proc.fadeCommitAndStepAbi, 0x0805EC05)) return;
    rt.recompReturn(lr);
}

pub fn sceneTickCombatPreviewCounterAbi() callconv(.c) void {
    if (!abi.enter(0x08057F48)) return;
    const lr = rt.r[14];
    rt.r[13] -%= 8;
    const sp_buf = rt.r[13];
    const p_80 = abi.read32(0x08058080);
    rt.r[0] = rt.sext16(abi.read16(p_80));
    rt.r[1] = sp_buf;
    if (!abi.call(sprite_anim.animReadVecPairAbi, 0x08057F63)) return;

    const tbl_84 = abi.read32(0x08058084);
    const p_88 = abi.read32(0x08058088);
    const side: u32 = abi.read16(p_88);
    const side_144 = side *% 144;
    const slot_val = abi.read16(side_144 +% tbl_84 +% 0x16) -% 1;
    abi.write16((slot_val << 1) +% side_144 +% tbl_84 +% 0x26, 1);

    const tbl_8c = abi.read32(0x0805808C);
    const slot_off = (rt.sext16(abi.read16(p_80)) *% 3) << 5;
    abi.write32(tbl_8c +% slot_off +% 0x28, slot_val);
    abi.write32(tbl_8c +% slot_off +% 0x2C, 0);
    abi.write32(tbl_8c +% slot_off +% 0x30, side);
    abi.write32(tbl_8c +% slot_off +% 0x34, abi.read16(abi.read32(0x08058090)));

    const word_98 = abi.read32(abi.read32(0x08058098));
    const r0_idx = (((word_98 << 31) >> 31) +% ((word_98 << 28) >> 31)) << 1;
    const b5_bits: u8 = @truncate((abi.read16(abi.read32(0x08058094) +% r0_idx) & 3) << 2);
    const b5: u8 = ((abi.read8(sp_buf +% 5) & 0xF3) | b5_bits) & 0xF | 0x80;
    const b3: u8 = (abi.read8(sp_buf +% 3) & 0xEF) | @as(u8, @truncate((side & 1) << 4));
    abi.write8(sp_buf +% 3, b3);
    abi.write8(sp_buf +% 5, b5);

    const pal_bits = abi.read32(0x0805809C) & abi.read16(tbl_84 +% ((side ^ 1) *% 144));
    abi.write16(sp_buf +% 4, @truncate((abi.read32(0x080580A0) & abi.read16(sp_buf +% 4)) | pal_bits));

    const vec0 = abi.read32(sp_buf);
    const vec1 = abi.read32(sp_buf +% 4);
    rt.r[13] +%= 8;
    rt.r[0] = rt.sext16(abi.read16(p_80));
    rt.r[1] = vec0;
    rt.r[2] = vec1;
    if (!abi.call(sprite_anim.animSetVecPairAbi, 0x0805805F)) return;

    const side2: u32 = abi.read16(p_88);
    const val_a8 = abi.read16(abi.read32(0x080580A8) +% (side2 << 4) +% 2);
    const is_nz = abi.read16(abi.read32(0x080580A4) +% (val_a8 *% 20) +% 4) != 0;
    const idx_val = if (is_nz) abi.read16(abi.read32(0x08058114) +% (side2 << 1)) else abi.read16(abi.read32(0x08058090));
    abi.write16(tbl_84 +% 0x26 +% (side2 *% 144) +% (@as(u32, idx_val) << 1), 1);

    const tbl_18 = abi.read32(0x08058118);
    const p_1c = abi.read32(0x0805811C);
    const opp_off = (abi.read16(p_1c) ^ 1) << 4;
    if (abi.read16(tbl_18 +% opp_off +% 4) == 1) {
        const s_cur: u32 = abi.read16(p_1c);
        const flag: u32 = 1 & abi.read8(tbl_84 +% (s_cur *% 144) +% 0x8C);
        if (abi.read16(tbl_18 +% opp_off +% 2) == 0xD) {
            rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08058124) +% 4 +% (flag << 1)));
            if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x08058111)) return;
        } else {
            const v_sub: u32 = abi.read16(tbl_18 +% (s_cur << 4) +% 4) -% 1;
            rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08058224) +% (flag << 1) +% (v_sub << 2)));
            if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x08058157)) return;
        }
        const p_flag = abi.read32(0x08058228) +% (@as(u32, abi.read16(abi.read32(0x0805822C))) *% 144) +% 0x8C;
        abi.write8(p_flag, abi.read8(p_flag) +% 1);
    }

    const s_38: u32 = abi.read16(abi.read32(0x08058238));
    const s_1c: u32 = abi.read16(p_1c);
    const r3_unit = abi.read32(0x08058234) +% (s_1c *% 0xB4) +% (s_38 *% 36);
    const v_unit8 = abi.read16(r3_unit +% 8);
    const v_3c = abi.read16(abi.read32(0x0805823C) +% (s_1c << 1));
    const v_44 = abi.read16(abi.read32(0x08058244) +% (abi.read16(tbl_18 +% (s_1c << 4) +% 2) *% 20) +% 8);
    const v_40 = abi.read16(abi.read32(0x08058240) +% (s_1c << 1) +% (@as(u32, v_44) << 3));
    const r6_val: u16 = @truncate(v_unit8 +% v_3c +% v_40);

    const p_18 = tbl_84 +% (s_1c *% 144) +% 0x18;
    const idx_18 = abi.read16(p_18);
    const r3_val: u16 = @truncate(abi.read16(r3_unit +% 0xA) +% abi.read16(abi.read32(0x08058248) +% (@as(u32, idx_18) << 3) +% 4) -% 8);
    abi.write16(p_18, idx_18 +% 1);
    if (abi.read16(p_18) == 3) abi.write16(p_18, 0);

    rt.r[0] = s_1c;
    rt.r[1] = rt.sext16(abi.read16(abi.read32(0x0805824C)));
    rt.r[2] = rt.sext16(r6_val);
    rt.r[3] = rt.sext16(r3_val);
    if (!scene_bg.call643CF(scene_anim.sceneStepGaugeSpriteAnimAbi, 0x08058213)) return;
    rt.recompReturn(lr);
}

fn setBit16(addr: u32, mask: u32) void {
    abi.write16(addr, @truncate(mask | abi.read16(addr)));
}

pub fn sceneResetAndFastSetUiTilesAbi() callconv(.c) void {
    if (!abi.enter(0x0805B5E0)) return;
    const lr = rt.r[14];
    abi.write16(abi.read32(0x0805B920), 0);
    abi.write16(abi.read32(0x0805B924), 0);
    abi.write16(abi.read32(0x0805B928), 0);
    abi.write16(abi.read32(0x0805B92C), 0);
    abi.write16(abi.read32(0x0805B930), 0);
    abi.write8(abi.read32(0x0805B934), 0);

    const tbl_38 = abi.read32(0x0805B938);
    const tbl_3c = abi.read32(0x0805B93C);
    const tbl_40 = abi.read32(0x0805B940);
    const tbl_44 = abi.read32(0x0805B944);

    var side: u32 = 0;
    while (side <= 1) : (side += 1) {
        const s2 = side << 1;
        const s3 = side << 3;
        const s_40 = side *% 0x28;
        const s_144 = side *% 0x90;
        abi.write16(abi.read32(0x0805B948) +% s2, 0);
        abi.write16(abi.read32(0x0805B94C) +% s2, 0);
        abi.write16(abi.read32(0x0805B950) +% s2, 0);
        abi.write16(tbl_3c +% s_144 +% 0x18, 0);
        abi.write16(tbl_40 +% (side *% 0x58), 0);
        const p_44 = tbl_44 +% (side *% 0x6C);
        abi.write16(p_44, 0);
        abi.write16(p_44 +% 0x2E, 0);
        abi.write16(abi.read32(0x0805B954) +% s2, 0);
        const p_58 = abi.read32(0x0805B958) +% s3;
        abi.write16(p_58, 0);
        abi.write16(p_58 +% 2, 0);
        abi.write8(p_58 +% 4, 0);
        abi.write8(p_58 +% 5, 1);
        const p_5c = abi.read32(0x0805B95C) +% (side << 2);
        abi.write16(p_5c, 0);
        abi.write16(p_5c +% 2, 0);
        abi.write16(tbl_3c +% s_144 +% 0x16, 0);
        const p_38_s = tbl_38 +% s_40;
        abi.write16(p_38_s +% 0x18, 0);
        abi.write8(p_38_s +% 0x1A, 0);
        abi.write8(p_38_s +% 0x1B, 0);
        abi.write8(tbl_3c +% s_144 +% 0x8C, 0);
        abi.write8(tbl_3c +% s_144 +% 0x8D, 0);
        abi.write8(p_38_s +% 0x1C, 0);
        abi.write16(abi.read32(0x0805B960) +% s2, 0);
        abi.write16(abi.read32(0x0805B964) +% s2, 0);
        abi.write16(abi.read32(0x0805B968) +% s2, 0);
        abi.write16(abi.read32(0x0805B96C) +% s2, 0);
    }

    side = 0;
    while (side <= 1) : (side += 1) {
        var k: u32 = 0;
        while (k <= 5) : (k += 1) {
            const k2 = k << 1;
            abi.write16(tbl_3c +% (side *% 0x90) +% 0x1A +% k2, 0xFF);
            abi.write16(tbl_44 +% (side *% 0x6C) +% 2 +% k2, 0xFF);
            abi.write16(abi.read32(0x0805B974) +% (side *% 0x6C) +% k2, 0xFF);
            abi.write16(abi.read32(0x0805B970) +% (side *% 0x28) +% k2, 0xFF);
        }
    }

    const mask_78 = abi.read32(0x0805B978);
    side = 0;
    while (side <= 1) : (side += 1) {
        const s_90 = side *% 0x90;
        const s_10 = side *% 0xA;
        const s_36 = side *% 0x24;
        const s_40 = side *% 0x28;
        const s_108 = side *% 0x6C;
        const s_88 = side *% 0x58;
        const s_180 = side *% 0xB4;
        var j: u32 = 0;
        while (j <= 4) : (j += 1) {
            const j2 = j << 1;
            abi.write16(s_90 +% s_10 +% j2 +% abi.read32(0x0805B980), 0);
            abi.write16(s_10 +% j2 +% abi.read32(0x0805B984), 0);
            abi.write16(s_90 +% tbl_3c +% 0x26 +% j2, 0);
            abi.write16(s_90 +% tbl_3c +% 0x30 +% j2, 0);
            abi.write16(s_90 +% tbl_3c +% 0x3A +% j2, 1);

            const p_unit = s_180 +% (j *% 0x24) +% abi.read32(0x0805B988);
            inline for (.{ 0x8, 0xA, 0xC, 0xE, 0x10, 0x12, 0x16, 0x14, 0x1C, 0x1E, 0x20, 0x22 }) |off| {
                abi.write16(p_unit +% off, 0);
            }
            abi.write16(s_10 +% j2 +% abi.read32(0x0805B98C), 0);
            setBit16(p_unit +% 0x18, mask_78);

            const p_24 = j2 +% s_108 +% tbl_44 +% 0x24;
            setBit16(p_24, mask_78);
            abi.write16(j2 +% s_108 +% tbl_44 +% 0x30, 0);
            abi.write16(j2 +% s_108 +% abi.read32(0x0805B990), 0xFF);
            setBit16(s_90 +% tbl_3c +% 2 +% j2, mask_78);
            setBit16(tbl_38 +% 2 +% s_40 +% j2, mask_78);
            setBit16(abi.read32(0x0805B994) +% 2 +% s_36 +% j2, mask_78);
            setBit16(j2 +% s_88 +% abi.read32(0x0805B998), mask_78);
            abi.write16(abi.read32(0x0805B99C) +% s_36 +% j2, 0);
            setBit16(s_10 +% j2 +% abi.read32(0x0805B9A0), mask_78);
            setBit16(s_10 +% j2 +% abi.read32(0x0805B9A4), mask_78);
            abi.write16(tbl_38 +% 0x1E +% s_40 +% j2, 0xFF);
            abi.write16(s_90 +% abi.read32(0x0805B97C) +% j2, 0xFF);
        }
    }

    const fill = abi.read32(0x0805B9A8);
    const dst_ac = abi.read32(0x0805B9AC);
    var k: u32 = 0;
    while (k < 0x400) : (k += 1) {
        abi.write16(dst_ac +% (k << 1), @truncate(fill));
    }

    rt.r[13] -%= 8;
    const sp_zero = rt.r[13];
    if ((abi.read8(abi.read32(0x0805B9B0)) & 1) == 0) {
        const dst_b4 = abi.read32(0x0805B9B4);
        const dst_b8 = abi.read32(0x0805B9B8);
        k = 0;
        while (k < 0x400) : (k += 1) {
            abi.write16(dst_b8 +% (k << 1), 0xFF);
            abi.write16(dst_b4 +% (k << 1), @truncate(fill));
        }
        abi.write32(sp_zero, 0);
        rt.r[0] = sp_zero;
        rt.r[1] = 0x06000000;
        rt.r[2] = abi.read32(0x0805B9BC);
        if (!scene_bg.call643CF(bios.cpuFastSetAbi, 0x0805B8D7)) {
            rt.r[13] +%= 8;
            return;
        }
    }

    abi.write32(sp_zero, 0);
    rt.r[0] = sp_zero;
    rt.r[1] = abi.read32(0x0805B9C0);
    rt.r[2] = abi.read32(0x0805B9BC);
    if (!scene_bg.call643CF(bios.cpuFastSetAbi, 0x0805B8E7)) {
        rt.r[13] +%= 8;
        return;
    }

    abi.write32(sp_zero +% 4, 0);
    rt.r[0] = sp_zero +% 4;
    rt.r[1] = 0x80 << 18;
    rt.r[2] = abi.read32(0x0805B9BC);
    if (!scene_bg.call643CF(bios.cpuFastSetAbi, 0x0805B8F5)) {
        rt.r[13] +%= 8;
        return;
    }
    rt.r[13] +%= 8;

    if (!scene_bg.call643CF(state.init.stateSetAnimatorFlagWordAbi, 0x0805B8F9)) return;

    rt.r[0] = abi.read32(0x0805B9B8);
    rt.r[1] = abi.read32(0x0805B9C4);
    rt.r[2] = 0x200;
    if (!scene_bg.call643CF(bios.cpuFastSetAbi, 0x0805B907)) return;

    rt.r[0] = abi.read32(0x0805B9B4);
    rt.r[1] = abi.read32(0x0805B9C8);
    rt.r[2] = 0x200;
    if (!scene_bg.call643CF(bios.cpuFastSetAbi, 0x0805B911)) return;
    rt.recompReturn(lr);
}

pub fn sceneClearPreviewVramAndPanelsAbi() callconv(.c) void {
    if (!abi.enter(0x0805D580)) return;
    const lr = rt.r[14];
    const tbl_8c = abi.read32(0x0805D98C);
    const tbl_90 = abi.read32(0x0805D990);
    const tbl_94 = abi.read32(0x0805D994);
    const tbl_98 = abi.read32(0x0805D998);

    var sp_00: [2]u16 = .{ 0, 0 };
    var sp_04: [2]u16 = .{ 0, 0 };
    var sp_08: [2]u16 = .{ 0, 0 };
    var sp_0c: [2]u16 = .{ 0, 0 };
    var sp_10: [2]u16 = .{ 0, 0 };
    var sp_14: [2]u16 = .{ 0, 0 };
    var sp_18: [2]u16 = .{ 0, 0 };
    var sp_1c: [2]u16 = .{ 0, 0 };

    for (0..2) |s| {
        const s16: u32 = @intCast(s << 4);
        const v_c = abi.read16(tbl_94 +% s16 +% 2);
        sp_00[s] = abi.read16(tbl_90 +% (@as(u32, v_c) *% 20));
        sp_04[s] = abi.read16(tbl_94 +% s16 +% 4);
        sp_08[s] = abi.read16(tbl_94 +% s16);
        sp_0c[s] = v_c;
        sp_18[s] = abi.read16(tbl_94 +% s16 +% 6);
        sp_1c[s] = abi.read16(tbl_94 +% s16 +% 8);
        sp_10[s] = abi.read16(tbl_90 +% (@as(u32, v_c) *% 20) +% 2);
        if (sp_0c[s] <= 1) {
            sp_10[s] = abi.read16(tbl_98 +% (@as(u32, sp_08[s]) << 1));
            if (sp_08[s] == 3) sp_1c[s] +%= 0x18;
            if (sp_08[s] == 2) sp_1c[s] +%= 0x1A;
        }
    }

    const idx0 = (@as(u32, sp_10[0]) << 3) +% (@as(u32, sp_10[1]) << 1);
    const idx1 = (@as(u32, sp_10[1]) << 3) +% (@as(u32, sp_10[0]) << 1);
    sp_14[0] = abi.read16(tbl_8c +% idx0);
    sp_14[1] = abi.read16(tbl_8c +% idx1);
    const p_9c = abi.read32(0x0805D99C);
    abi.write8(p_9c +% 0x1C, @truncate(sp_14[0]));
    abi.write8(p_9c +% 0x44, @truncate(sp_14[1]));

    rt.r[0] = sp_0c[0];
    rt.r[1] = sp_14[0];
    rt.r[2] = sp_04[0];
    if (!abi.call(sceneClearPanelStateStructAAbi, 0x0805D697)) return;
    sp_04[0] = @truncate(rt.r[0]);

    rt.r[0] = sp_0c[1];
    rt.r[1] = sp_14[1];
    rt.r[2] = sp_04[1];
    if (!abi.call(sceneClearPanelStateStructAAbi, 0x0805D6A9)) return;
    sp_04[1] = @truncate(rt.r[0]);

    const p_a0 = abi.read32(0x0805D9A0);
    const p_a4 = abi.read32(0x0805D9A4);
    const tbl_a8 = abi.read32(0x0805D9A8);
    const tbl_ac = abi.read32(0x0805D9AC);
    const tbl_b0 = abi.read32(0x0805D9B0);
    const tbl_d0 = abi.read32(0x0805D9D0);
    const tbl_d4 = abi.read32(0x0805D9D4);
    const tbl_d8 = abi.read32(0x0805D9D8);
    const tbl_dc = abi.read32(0x0805D9DC);
    const p_e0 = abi.read32(0x0805D9E0);
    const tbl_e4 = abi.read32(0x0805D9E4);

    for (0..2) |s| {
        const s_32: u32 = @intCast(s << 5);
        const b_ac = abi.read8(tbl_ac +% sp_1c[s]);
        const r3_ptr = abi.read32(tbl_a8 +% ((b_ac +% (@as(u32, sp_0c[s]) *% 5)) << 2));
        const v4: u32 = sp_04[s];
        const v4_32 = v4 << 5;
        abi.write32(p_a0 +% s_32, abi.read32(r3_ptr +% 0x1C +% v4_32));
        abi.write32(p_a0 +% s_32 +% 4, abi.read32(r3_ptr +% 0x20 +% v4_32));
        abi.write32(p_a0 +% s_32 +% 8, abi.read32(r3_ptr +% 0x24 +% v4_32));
        abi.write32(p_a0 +% s_32 +% 12, abi.read32(r3_ptr +% 0x28 +% v4_32));
        abi.write32(p_a0 +% s_32 +% 16, abi.read32(r3_ptr +% 0x2C +% v4_32 +% (@as(u32, sp_14[s]) << 2)));
        abi.write32(p_a0 +% s_32 +% 20, abi.read32(r3_ptr +% 0x38 +% v4_32));

        const p_vram = tbl_b0 +% (@as(u32, @intCast(s)) << 2);
        rt.r[0] = abi.read32(r3_ptr +% (v4 << 3));
        rt.r[1] = abi.read32(p_vram);
        if (!dma.copyVramCheckedCall(0x0805D777)) return;

        const v_b0 = abi.read32(p_vram);
        abi.write32(p_a0 +% s_32 +% 0x18, v_b0);
        abi.write32(p_a0 +% s_32 +% abi.read32(0x0805D9B4), v_b0);

        const s8: u32 = @intCast(s << 3);
        const v14: u32 = sp_14[s];
        const v0c: u32 = sp_0c[s];
        const v00: u32 = sp_00[s];
        const c_off = (v14 << 2) +% (v0c *% 24) +% (v00 *% 72);
        const m_off = ((v00 *% 9) +% (v0c *% 3)) << 3;
        abi.write32(abi.read32(0x0805D9B8) +% s8, abi.read32(p_a4 +% c_off +% 0xC));
        abi.write32(abi.read32(0x0805D9BC) +% s8, abi.read32(abi.read32(0x0805D9C0) +% m_off));
        const tbl_c8 = abi.read32(0x0805D9C8);
        abi.write32(abi.read32(0x0805D9C4) +% s8, abi.read32(tbl_c8 +% c_off +% 0xC));
        abi.write32(abi.read32(0x0805D9CC) +% s8, abi.read32(tbl_c8 +% m_off +% 8));

        const s_88: u32 = @intCast(s *% 0x58);
        const d8_idx: u32 = abi.read16(tbl_d8 +% (v00 << 1));
        const d4_off = (@as(u32, sp_08[s]) *% 20) +% (d8_idx *% 80);
        abi.write32(tbl_d0 +% s_88 +% 4, abi.read32(tbl_d4 +% d4_off +% 0xC));
        abi.write32(tbl_d0 +% s_88 +% 8, abi.read32(tbl_d4 +% d4_off +% 0x8));

        const dc_off = d8_idx *% 36;
        abi.write16(tbl_d0 +% s_88 +% 0x16, abi.read16(tbl_dc +% dc_off));
        abi.write16(tbl_d0 +% s_88 +% 0x18, abi.read16(tbl_dc +% dc_off +% 2));
        abi.write16(tbl_d0 +% s_88 +% 0x1A, abi.read16(tbl_dc +% dc_off +% 6));

        const s_36: u32 = @intCast(s *% 36);
        const e4_off = v00 *% 20;
        abi.write32(p_e0 +% s_36 +% 0x18, abi.read32(tbl_e4 +% e4_off +% 0xC));
        abi.write32(p_e0 +% s_36 +% 0x1C, abi.read32(tbl_e4 +% e4_off +% 0x10));
        abi.write32(p_e0 +% s_36 +% 0x20, abi.read32(tbl_e4 +% e4_off +% 0x8));
    }

    const tbl_e8 = abi.read32(0x0805D9E8);
    const idx0_d8 = abi.read16(tbl_d8 +% (@as(u32, sp_00[0]) << 1));
    const idx1_d8 = abi.read16(tbl_d8 +% (@as(u32, sp_00[1]) << 1));
    const d0 = tbl_dc +% (@as(u32, idx0_d8) *% 36);
    const d1 = tbl_dc +% (@as(u32, idx1_d8) *% 36);

    var k: u32 = 0;
    while (k <= 4) : (k += 1) {
        const k2 = k << 1;
        abi.write16(tbl_d0 +% 0x26 +% k2, abi.read16(d0 +% 0xC));
        abi.write16(tbl_d0 +% 0x30 +% k2, abi.read16(d0 +% 0xE));
        abi.write16(tbl_d0 +% 0x44 +% k2, abi.read16(d0 +% 0x12));
        abi.write16(tbl_d0 +% 0x4E +% k2, abi.read16(d0 +% 0x14));
        abi.write16(tbl_d0 +% 0x7E +% k2, 0 -% abi.read16(d1 +% 0xC));
        abi.write16(tbl_d0 +% 0x88 +% k2, 0 -% abi.read16(d1 +% 0xE));
        abi.write16(tbl_d0 +% 0x9C +% k2, abi.read16(d1 +% 0x12));
        abi.write16(tbl_d0 +% 0xA6 +% k2, abi.read16(d1 +% 0x14));
        abi.write16(tbl_e8 +% 0xE8 +% k2, abi.read16(d0 +% 0x18));
        abi.write16(tbl_e8 +% 0xF2 +% k2, abi.read16(d0 +% 0x1A));
        abi.write16(tbl_e8 +% 0xFC +% k2, abi.read16(d0 +% 0x1E));
        abi.write16(tbl_e8 +% 0x106 +% k2, abi.read16(d0 +% 0x20));
        abi.write16(tbl_e8 +% 0x58 +% k2, 0 -% abi.read16(d1 +% 0x18));
        abi.write16(tbl_e8 +% 0x62 +% k2, 0 -% abi.read16(d1 +% 0x1A));
        abi.write16(tbl_e8 +% 0x6C +% k2, abi.read16(d1 +% 0x1E));
        abi.write16(tbl_e8 +% 0x76 +% k2, abi.read16(d1 +% 0x20));
    }

    rt.r[0] = 0;
    rt.r[1] = sp_0c[0];
    rt.r[2] = sp_04[0];
    if (!abi.call(sceneClearPanelStateStructBAbi, 0x0805DBAF)) return;

    rt.r[0] = 1;
    rt.r[1] = sp_0c[1];
    rt.r[2] = sp_04[1];
    if (!abi.call(sceneClearPanelStateStructBAbi, 0x0805DBBB)) return;
    rt.recompReturn(lr);
}

pub fn sceneClearStateMaskBitAbi() callconv(.c) void {
    if (!abi.enter(0x080529BC)) return;
    const ptr = abi.read32(0x080529D0);
    abi.write16(ptr, abi.read16(ptr));
    rt.recompReturn(rt.r[14]);
}

pub fn sceneLookupUnitGfxDescAbi() callconv(.c) void {
    if (!abi.enter(0x0805277C)) return;
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    rt.r[0] = if (arg1 == 8)
        (abi.read16(abi.read32(0x08052798) +% (arg0 << 1)) +% 0x15) & 0xFFFF
    else
        arg1;
    rt.recompReturn(rt.r[14]);
}

pub fn sceneReleaseControllerProcAbi() callconv(.c) void {
    if (!abi.enter(0x0805A018)) return;
    const lr = rt.r[14];
    if (!abi.call(sceneInvokeCallbackR2Abi, 0x0805A01F)) return;
    if (!abi.call(ui.design_maps.uiDlgDesignCardStep61Abi, 0x0805A023)) return;
    const p_cnt = abi.read32(0x0805A040);
    const next = (abi.read16(p_cnt) +% 1) & 0xFFFF;
    abi.write16(p_cnt, @truncate(next));
    if (next == 0x96 << 1) {
        rt.r[0] = abi.read8(abi.read32(0x0805A044));
        if (!proc.clearProcSlotCall(0x0805A03D)) return;
    }
    rt.recompReturn(lr);
}

pub fn sceneInvokeCallbackR2Abi() callconv(.c) void {
    if (!abi.enter(0x0805AE44)) return;
    const lr = rt.r[14];
    const fn_tbl = abi.read32(0x0805AE78);
    const idx_tbl = abi.read32(0x0805AE7C);
    const cur_idx = abi.read16(abi.read32(0x0805AE80));
    const slot_idx = abi.read16(idx_tbl +% (cur_idx << 1));
    var cb = abi.read32(fn_tbl +% (slot_idx << 2));
    const flags = abi.read8(abi.read32(0x0805AE84));
    if ((flags & 1) != 0 and (flags & 0x40) == 0) {
        cb = abi.read32(fn_tbl +% 0x8);
    }
    rt.r[2] = cb;
    if (!abi.call(math.callViaR2, 0x0805AE75)) return;
    rt.recompReturn(lr);
}

pub fn sceneClearPanelStateStructAAbi() callconv(.c) void {
    if (!abi.enter(0x0805DBCC)) return;
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2] & 0xFFFF;
    rt.r[0] = if (arg0 == 0xD) (if (arg1 == 1) @as(u32, 1) else @as(u32, 2)) else arg2;
    rt.recompReturn(rt.r[14]);
}

pub fn sceneClearBattleWindowTileRowAbi() callconv(.c) void {
    if (!abi.enter(0x0805DD00)) return;
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const entry = abi.read32(0x0805DD4C) +% (arg1 *% 36) +% (arg0 *% 0xB4);
    const cur = abi.read16(entry +% 0x14);
    if (cur != abi.read16(entry +% 0x16)) {
        abi.write16(entry +% 0x14, cur +% 1);
        const vx = abi.read16(entry +% 0xC) +% abi.read16(entry +% 0x10);
        abi.write16(entry +% 0xC, vx);
        const dx: i32 = @as(i8, @truncate(@as(i16, @bitCast(vx)) >> 8));
        abi.write16(entry +% 0x8, @truncate(@as(u32, @bitCast(@as(i32, abi.read16(entry +% 0x8)) + dx))));

        const vy = abi.read16(entry +% 0xE) +% abi.read16(entry +% 0x12);
        abi.write16(entry +% 0xE, vy);
        const dy: i32 = @as(i8, @truncate(@as(i16, @bitCast(vy)) >> 8));
        abi.write16(entry +% 0xA, @truncate(@as(u32, @bitCast(@as(i32, abi.read16(entry +% 0xA)) + dy))));
    }
    rt.recompReturn(rt.r[14]);
}

pub fn sceneReleaseSavedWindowProcAbi() callconv(.c) void {
    if (!abi.enter(0x080520BC)) return;
    const lr = rt.r[14];
    const ptr_ptr = abi.read32(0x0805211C);
    var st = abi.read32(ptr_ptr);
    const val: i16 = @bitCast(abi.read16(st +% 0x20));
    var cur: i16 = val;
    if (val < 0) {
        cur = val +% 6;
        abi.write16(st +% 0x20, @bitCast(cur));
        if (cur >= 0) {
            rt.r[0] = 0x8;
            rt.r[1] = 0x4C;
            if (!abi.call(ui.dialogs.uiDlgAnimSlotSpawn11Abi, 0x080520DF)) return;
            st = abi.read32(ptr_ptr);
            abi.write16(st +% 0x20, 0);
            cur = 0;
        }
    }
    st = abi.read32(ptr_ptr);
    cur = @bitCast(abi.read16(st +% 0x20));
    abi.write16(abi.read32(0x08052120), @bitCast(cur));
    if (cur == 0) {
        const rem = abi.read16(st +% 0x22) -% 1;
        abi.write16(st +% 0x22, rem);
        if (rem == 0 or (abi.read16(abi.read32(abi.read32(0x08052124)) +% 4) & 8) != 0) {
            rt.r[0] = abi.read8(abi.read32(0x08052128));
            if (!proc.clearProcSlotCall(0x08052117)) return;
        }
    }
    rt.recompReturn(lr);
}

pub fn sceneDispatchFlaggedDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0805213C)) return;
    const lr = rt.r[14];
    const ptr_ptr = abi.read32(0x08052168);
    const st = abi.read32(ptr_ptr);
    const v: i16 = @bitCast(abi.read16(st +% 0x1E));
    if (v != 0) {
        const next: i16 = v -% 4;
        abi.write16(st +% 0x1E, if (next > 0) @bitCast(next) else 0);
    }
    var extra: u32 = 0;
    if (abi.read8(abi.read32(0x0805216C) +% 1) != 0) {
        if (!abi.call(ui.dialogs.uiDlgResultMenuStep95Abi, 0x08052175)) return;
        extra = rt.r[0] & 0xFF;
    }
    rt.r[0] = extra;
    if (!abi.call(campaign.save_flags.campaignMissionEntryField08Abi, 0x0805217D)) return;
    const base_x: i32 = @as(i16, @bitCast(abi.read16(abi.read32(ptr_ptr) +% 0x1E)));
    const arg0: i16 = @truncate(base_x + @as(i32, @bitCast(rt.r[0] +% 0x80)));
    rt.r[0] = @bitCast(@as(i32, arg0));
    rt.r[1] = 0x8;
    rt.r[2] = abi.read32(0x0805219C);
    rt.r[3] = abi.read32(0x080521A0);
    if (!hw.drawDispatchCall(0x08052195)) return;
    rt.recompReturn(lr);
}

pub fn sceneGetSideFlagPtrAbi() callconv(.c) void {
    if (!abi.enter(0x0805266C)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const entry = abi.read32(0x08052694) +% (side << 2);
    if (abi.read16(entry) == 1) {
        var idx = abi.read16(entry +% 2);
        var val: u16 = 0;
        if (idx > 4) {
            abi.write16(entry +% 2, 0);
            abi.write16(entry, 0);
        } else {
            idx +%= 1;
            abi.write16(entry +% 2, idx);
            val = abi.read16(abi.read32(0x08052698) +% (idx << 1));
        }
        abi.write16(abi.read32(abi.read32(0x080526B0) +% (side << 2)), val);
    }
    rt.recompReturn(lr);
}

pub fn sceneReadHudBadgeVecPairAbi() callconv(.c) void {
    if (!abi.enter(0x08055290)) return;
    const lr = rt.r[14];
    const arg0: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0] & 0xFFFF))));
    const arg1_ptr = rt.r[1];

    rt.r[13] -%= 0x8;
    const sp = rt.r[13];
    rt.r[0] = @bitCast(arg0);
    rt.r[1] = sp;
    if (!abi.call(sprite_anim.animReadVecPairAbi, 0x080552A9)) {
        rt.r[13] +%= 0x8;
        return;
    }

    const r2 = @as(u32, abi.read16(sp +% 0x4)) << 22;
    const r4 = abi.read16(arg1_ptr +% 0x4);
    const idx = (r4 -% (r2 >> 22)) & abi.read32(0x08055304);
    const base = abi.read32(0x08055308);
    const side_off: u32 = @bitCast(arg0 *% 96);
    const anim_id = abi.read16(base +% side_off +% 0x30);
    abi.write16(arg1_ptr +% 0x4, @truncate((r2 >> 22) +% (r4 & 0xFC00)));

    const slot_ptr = base +% side_off +% 0x28;
    if (abi.read32(slot_ptr) != idx) {
        const desc: i32 = @as(i16, @bitCast(abi.read16(abi.read32(0x0805530C) +% (anim_id *% 10) +% 6)));
        if (arg0 == desc) {
            abi.write32(slot_ptr, idx);
        }
    }
    rt.r[13] +%= 0x8;
    rt.recompReturn(lr);
}

pub fn sceneClearControllerMaskAbi() callconv(.c) void {
    if (!abi.enter(0x08059E6C)) return;
    const lr = rt.r[14];
    const p_dst = abi.read32(0x08059EB0);
    const p_src = abi.read32(0x08059EB4);
    var side: u32 = 0;
    while (side <= 1) : (side += 1) {
        const off = side << 4;
        var i: u32 = 0;
        while (i <= 7) : (i += 1) {
            abi.write16(off +% p_dst +% (i << 1), abi.read16(off +% p_src +% (i << 1)));
        }
    }
    abi.write16(abi.read32(0x08059EA8), 0);
    abi.write16(abi.read32(0x08059EAC), 0);
    rt.recompReturn(lr);
}

pub fn sceneDrawInitialCombatPanelsAbi() callconv(.c) void {
    if (!abi.enter(0x0805A4A8)) return;
    const lr = rt.r[14];
    const flags = abi.read8(abi.read32(0x0805A4CC));
    if ((flags & 1) == 0) {
        if (!abi.call(sceneDrawBothUnitDetailTablesAbi, 0x0805A4D5)) return;
        if (!abi.call(sceneDrawCoEmblemAndCommitAbi, 0x0805A4D9)) return;
        if (!abi.call(ui.design_maps.uiDlgDesignCardStep70Abi, 0x0805A4DD)) return;
    } else if ((flags & 2) != 0) {
        if (!abi.call(sceneDrawBothUnitDetailTablesAbi, 0x0805A4C3)) return;
        if (!abi.call(sceneDrawCoEmblemAndCommitAbi, 0x0805A4C7)) return;
        if (!abi.call(ui.design_maps.uiDlgDesignCardStep70Abi, 0x0805A4CB)) return;
    }
    rt.r[0] = 0;
    if (!abi.call(scene_anim.sceneResetCombatantTimersAbi, 0x0805A4E3)) return;
    rt.r[0] = 1;
    if (!abi.call(scene_anim.sceneResetCombatantTimersAbi, 0x0805A4E9)) return;
    rt.recompReturn(lr);
}

pub fn sceneDrawBothUnitDetailTablesAbi() callconv(.c) void {
    if (!abi.enter(0x0805A4EC)) return;
    const lr = rt.r[14];
    const r4_a = abi.read16(abi.read32(0x0805A50C) +% 0xA);
    const cur_a = abi.read16(abi.read32(0x0805A510));
    var draw_a = (r4_a != 0);
    if (cur_a != 0) {
        rt.r[0] = cur_a -% 1;
        rt.r[1] = 0xA;
        if (!bios.divSwiCall(0x0805A505)) return;
        draw_a = (rt.r[0] +% 1 != r4_a);
    }
    if (draw_a) {
        const p_44 = abi.read32(0x0805A544);
        const v = abi.read16(p_44) -% 1;
        abi.write16(p_44, v);
        rt.r[0] = v;
        if (!abi.call(unit.overlay.unitDrawPrimaryDetailRowsAbi, 0x0805A527)) return;
    }

    const r4_b = abi.read16(abi.read32(0x0805A548) +% 0x1A);
    const cur_b = abi.read16(abi.read32(0x0805A544) +% 0x2);
    var draw_b = (r4_b != 0);
    if (cur_b != 0) {
        rt.r[0] = cur_b -% 1;
        rt.r[1] = 0xA;
        if (!bios.divSwiCall(0x0805A53D)) return;
        draw_b = (rt.r[0] +% 1 != r4_b);
    }
    if (draw_b) {
        const p_64 = abi.read32(0x0805A564);
        const v = abi.read16(p_64 +% 2) -% 1;
        abi.write16(p_64 +% 2, v);
        rt.r[0] = v;
        if (!abi.call(unit.overlay.unitDrawSecondaryDetailRowsAbi, 0x0805A55F)) return;
    }
    rt.recompReturn(lr);
}

pub fn sceneSetPanelSlotActiveAndVecAbi() callconv(.c) void {
    if (!abi.enter(0x0805A568)) return;
    const lr = rt.r[14];
    const slot_s32: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0] & 0xFFFF))));
    const arg1 = rt.r[1] & 0xFFFF;
    if (slot_s32 == -1) {
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = @bitCast(slot_s32);
    if (!abi.call(proc.procSlotActiveSetAbi, 0x0805A583)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.recompReturn(lr);
        return;
    }

    rt.r[13] -%= 0x8;
    const sp = rt.r[13];
    rt.r[0] = sp;
    rt.r[1] = @bitCast(slot_s32);
    if (!abi.call(sprite_anim.animCopyVecPairToPtrAbi, 0x0805A591)) {
        rt.r[13] +%= 0x8;
        return;
    }

    const v1 = abi.read32(sp);
    const v2 = (abi.read32(sp +% 4) & abi.read32(0x0805A5B0)) | ((arg1 & 3) << 10);
    rt.r[0] = @bitCast(slot_s32);
    rt.r[1] = v1;
    rt.r[2] = v2;
    const ok = abi.call(sprite_anim.animSetVecPairAbi, 0x0805A5A9);
    rt.r[13] +%= 0x8;
    if (!ok) return;
    rt.recompReturn(lr);
}

pub fn sceneInvokePanelCallbackR12Abi() callconv(.c) void {
    if (!abi.enter(0x0805A5C4)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const tbl = abi.read32(0x0805A614);
    const row_off = side *% 0x6C;
    const entry_off = (abi.read16(row_off +% tbl) << 1) +% row_off;
    if (abi.read16(abi.read32(0x0805A610)) != abi.read16(entry_off +% tbl +% 0x1A)) {
        rt.recompReturn(lr);
        return;
    }
    const v1 = abi.read16(entry_off +% tbl +% 2);
    const v2 = abi.read16(entry_off +% tbl +% 0xE);
    const out = abi.read32(0x0805A618);
    abi.write16(out, v1);
    abi.write16(out +% 2, v2);
    if (@as(i32, @bitCast(@as(u32, v1) +% @as(u32, v2))) <= 0xFE) {
        rt.r[0] = side;
        if (!abi.call(sceneDispatchPanelCallbackR12Abi, 0x0805A60B)) return;
    }
    rt.recompReturn(lr);
}

pub fn sceneUploadUiSpriteBanksAbi() callconv(.c) void {
    if (!abi.enter(0x0805A760)) return;
    const lr = rt.r[14];
    const ptr = abi.read32(0x0805A79C);
    if ((abi.read8(ptr) & 3) == 1) {
        if (!abi.call(scene_ui.battleSceneUploadUiBankPrimaryAbi, 0x0805A773)) return;
        abi.write8(ptr, abi.read8(ptr) | 2);
    }
    const val = abi.read8(ptr) | 0x10;
    abi.write8(ptr, val);
    if ((val & 0xD0) == 0x50) {
        if (!abi.call(scene_ui.battleSceneUploadUiBankInvertedAbi, 0x0805A78F)) return;
        abi.write8(ptr, abi.read8(ptr) | 0x80);
    }
    rt.recompReturn(lr);
}

pub fn sceneSpawnPrimaryHudEffectAbi() callconv(.c) void {
    if (!abi.enter(0x0805B008)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const entry = abi.read32(0x0805B05C) +% (slot *% 36) +% (side *% 0xB4);
    const proc_slot: i32 = @as(i16, @bitCast(abi.read16(entry +% 0x18)));
    if (proc_slot != -1) {
        rt.r[0] = @bitCast(proc_slot);
        if (!abi.call(proc.procSlotActiveSetAbi, 0x0805B035)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 0x18)))));
            rt.r[1] = abi.read32(abi.read32(0x0805B060) +% (side << 5) +% 8);
            if (!abi.call(sprite_anim.animResetTimerAndScriptAbi, 0x0805B04D)) return;
        }
    }
    rt.r[0] = side;
    rt.r[1] = slot;
    if (!abi.call(scene_anim.sceneSpawnBattleEffectSlotAbi, 0x0805B055)) return;
    rt.recompReturn(lr);
}

pub fn sceneInvokeHudInitR2AAbi() callconv(.c) void {
    if (!abi.enter(0x0805B1A0)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const tbl = abi.read32(0x0805B200);
    const r0_off = side *% 40;
    const r2_off = (abi.read16(r0_off +% tbl +% 0x18) << 1) +% r0_off;
    const arg1 = abi.read16(r2_off +% tbl +% 0xC);
    if (arg1 != 0xFF and abi.read16(abi.read32(0x0805B204)) == abi.read16(r2_off +% tbl +% 0x1E)) {
        const tid = abi.read16(abi.read32(0x0805B210) +% (side << 4) +% 2);
        const kind = abi.read16(abi.read32(0x0805B20C) +% (tid *% 20) +% 4);
        rt.r[0] = side;
        rt.r[1] = arg1;
        rt.r[2] = abi.read32(abi.read32(0x0805B208) +% (kind << 2));
        if (!abi.call(math.callViaR2, 0x0805B1F9)) return;
    }
    rt.recompReturn(lr);
}

pub fn sceneStartSecondaryHudEntranceAbi() callconv(.c) void {
    if (!abi.enter(0x0805B2F8)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const tbl_7c = abi.read32(0x0805B37C);
    const tbl_80 = abi.read32(0x0805B380);
    const entry = (slot *% 36) +% (side *% 0xB4) +% tbl_80;
    const proc_slot: i32 = @as(i16, @bitCast(abi.read16(entry +% 0x18)));
    const flag_ptr = (proc_slot *% 96);
    _ = flag_ptr;
    const check_ptr = @as(u32, @bitCast(proc_slot *% 96)) +% tbl_7c +% 0x2C;
    if (abi.read32(check_ptr) == 1) {
        rt.recompReturn(lr);
        return;
    }
    if (proc_slot != -1) {
        rt.r[0] = @bitCast(proc_slot);
        if (!abi.call(proc.procSlotActiveSetAbi, 0x0805B339)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 0x18)))));
            rt.r[1] = abi.read32(abi.read32(0x0805B384) +% (side << 5) +% 0x10);
            if (!abi.call(sprite_anim.animResetTimerAndScriptAbi, 0x0805B351)) return;
        }
    }
    const p2: i32 = @as(i16, @bitCast(abi.read16(entry +% 0x18)));
    abi.write32(@as(u32, @bitCast(p2 *% 96)) +% tbl_7c +% 0x2C, 1);
    rt.recompReturn(lr);
}

pub fn sceneInvokeHudInitR2BAbi() callconv(.c) void {
    if (!abi.enter(0x0805B388)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const tbl = abi.read32(0x0805B3E8);
    const r0_off = side *% 144;
    const r2_off = (abi.read16(r0_off +% tbl +% 0x16) << 1) +% r0_off;
    const arg1 = abi.read16(r2_off +% tbl +% 0x1A);
    if (arg1 != 0xFF and abi.read16(abi.read32(0x0805B3EC)) == abi.read16(r2_off +% tbl +% 0xC)) {
        const tid = abi.read16(abi.read32(0x0805B3F8) +% (side << 4) +% 2);
        const kind = abi.read16(abi.read32(0x0805B3F4) +% (tid *% 20) +% 4);
        rt.r[0] = side;
        rt.r[1] = arg1;
        rt.r[2] = abi.read32(abi.read32(0x0805B3F0) +% (kind << 2));
        if (!abi.call(math.callViaR2, 0x0805B3E1)) return;
    }
    rt.recompReturn(lr);
}

pub fn sceneUpdateHudCombatGaugeAbi() callconv(.c) void {
    if (!abi.enter(0x0805B3FC)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const entry = abi.read32(0x0805B480) +% (slot *% 36) +% (side *% 0xB4);
    const proc_slot: i32 = @as(i16, @bitCast(abi.read16(entry +% 0x18)));
    if (proc_slot == -1) {
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = @bitCast(proc_slot);
    if (!abi.call(proc.procSlotActiveSetAbi, 0x0805B42D)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.recompReturn(lr);
        return;
    }

    const p16 = abi.read32(0x0805B484) +% (side *% 144) +% 0x16;
    abi.write16(p16, abi.read16(p16) +% 1);
    const val = abi.read16(abi.read32(0x0805B488) +% (((abi.read8(entry) << 1) +% abi.read8(entry +% 1)) << 1));
    if (val == 1) {
        const p_a = abi.read32(0x0805B48C) +% (side << 4) +% 0xA;
        abi.write16(p_a, abi.read16(p_a) -% 1);
        abi.write16(abi.read32(0x0805B490) +% (side << 1), val);
        abi.write8(entry, abi.read8(entry +% 1));
    }

    rt.r[0] = side;
    rt.r[1] = slot;
    if (!abi.call(unit.overlay.unitUpdateCombatPreviewGaugeAbi, 0x0805B479)) return;
    rt.recompReturn(lr);
}

pub fn sceneClearOamHudTableAbi() callconv(.c) void {
    if (!abi.enter(0x0805B9CC)) return;
    const lr = rt.r[14];
    const base = abi.read32(0x0805BA08);
    var side: u32 = 0;
    while (side <= 1) : (side += 1) {
        var ptr = (side << 4) +% base +% 0xE;
        var i: i32 = 7;
        while (i >= 0) : (i -= 1) {
            abi.write16(ptr, 0);
            ptr -%= 2;
        }
    }
    abi.write16(abi.read32(0x0805BA00), 0);
    abi.write16(abi.read32(0x0805BA04), 0);
    rt.recompReturn(lr);
}

pub fn sceneResetHudStateFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x0805BA60)) return;
    const p_flags = abi.read32(0x0805BA78);
    if ((abi.read16(p_flags) & 0x40) != 0) {
        const p7c = abi.read32(0x0805BA7C);
        const v = abi.read16(p7c);
        abi.write16(p7c, if (v == 0) 8 else v -% 1);
    }
    if ((abi.read16(p_flags) & 0x80) != 0) {
        const p9c = abi.read32(0x0805BA9C);
        const v = abi.read16(p9c);
        abi.write16(p9c, if (v == 8) 0 else v +% 1);
    }
    if ((abi.read16(p_flags) & 0x30) != 0) {
        const pbc = abi.read32(0x0805BABC);
        abi.write16(pbc, abi.read16(pbc) ^ 1);
    }
    rt.recompReturn(rt.r[14]);
}

pub fn sceneClearPanelStateStructBAbi() callconv(.c) void {
    if (!abi.enter(0x0805DBE8)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2] & 0xFFFF;
    if (arg1 != 0x15 or arg2 != 1) {
        rt.recompReturn(lr);
        return;
    }
    if (side == abi.read16(abi.read32(0x0805DC2C))) {
        const dst = (side << 5) +% abi.read32(0x0805DC30) +% 0x10;
        const idx = abi.read8(abi.read16((side << 4) +% abi.read32(0x0805DC3C) +% 0xA) +% abi.read32(0x0805DC38));
        abi.write32(dst, abi.read32((idx << 2) +% abi.read32(0x0805DC34)));
    } else {
        const dst = (side << 5) +% abi.read32(0x0805DC74) +% 0x10;
        const tbl_80 = abi.read32(0x0805DC80);
        const side_off = side << 4;
        const b = abi.read8(abi.read16(side_off +% tbl_80 +% 0xC) +% abi.read32(0x0805DC7C));
        const a = abi.read16(side_off +% tbl_80);
        abi.write32(dst, abi.read32((((a *% 5) +% b) << 2) +% abi.read32(0x0805DC78)));
    }
    rt.recompReturn(lr);
}

pub fn sceneDrawCoPortraitStripAbi() callconv(.c) void {
    if (!abi.enter(0x0805E740)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const cnt_ptr = (side << 3) +% abi.read32(0x0805E794);
    abi.write16(cnt_ptr, abi.read16(cnt_ptr) +% 1);
    const val3 = abi.read16((side << 4) +% abi.read32(0x0805E798) +% 8);
    const tbl = abi.read32((((val3 *% 5) +% arg1) << 2) +% abi.read32(0x0805E79C));
    var tile = abi.read16((abi.read16(cnt_ptr) << 1) +% tbl);
    if (tile == 0xFF) {
        abi.write16(cnt_ptr, 0);
        tile = abi.read16(tbl);
    }
    rt.r[0] = side;
    rt.r[1] = val3;
    rt.r[2] = tile;
    if (!abi.call(unit.overlay.unitDrawCoPortraitEmblemStripAbi, 0x0805E78D)) return;
    rt.recompReturn(lr);
}

pub fn sceneInitFadeAndHwStatusAbi() callconv(.c) void {
    if (!abi.enter(0x08059DD4)) return;
    abi.fetches(5);
    abi.pushLr();
    const init_seq = .{
        .{ &math.ensureInitOnceAbi, @as(u32, 0x08059DDB) },
        .{ &hw.initFadeBlendRegsAbi, @as(u32, 0x08059DDF) },
        .{ &proc.fadeTargetMaskSetAbi, @as(u32, 0x08059DE3) },
        .{ &hw.dmaTransferWithConfigAbi, @as(u32, 0x08059DE7) },
        .{ &proc.procCallbackStepPrimaryAbi, @as(u32, 0x08059DEB) },
    };
    inline for (init_seq) |s| {
        if (!abi.call(s[0].*, s[1])) return;
        abi.fetches(if (s[1] == 0x08059DEB) @as(u32, 6) else 4);
    }
    rt.r[0] = abi.read32(0x08059E10);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnRootAbi, 0x08059DF3)) return;
    abi.fetches(4);

    while (true) {
        const frame_seq = .{
            .{ &sprite_anim.oamPoolClearAllAbi, @as(u32, 0x08059DF7) },
            .{ &proc.procTreeTickPrimaryAbi, @as(u32, 0x08059DFB) },
            .{ &state.init.stateStepAnimAndTransformAbi, @as(u32, 0x08059DFF) },
            .{ &math.readHwStatusFlagAbi, @as(u32, 0x08059E03) },
            .{ &proc.fadePaletteTransferPrimaryAbi, @as(u32, 0x08059E07) },
            .{ &proc.fadeTargetMaskSetAbi, @as(u32, 0x08059E0B) },
            .{ &state.init.stateUpdatePrimaryOamTransformAbi, @as(u32, 0x08059E0F) },
        };
        inline for (frame_seq) |s| {
            if (!abi.call(s[0].*, s[1])) return;
            abi.fetches(if (s[1] == 0x08059E0F) @as(u32, 3) else 4);
        }
    }
}


fn battleSceneFadePaletteStep(start_block: u32) void {
    if (start_block == 31) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[1], 0x20);
        if (!abi.call(hw.fadePaletteToTargetAbi, 0x0805EDF3)) return;
    }
    const items = [_]struct { off: u32, y: u32, lr: u32 }{
        .{ .off = 0x16, .y = 0x28, .lr = 0x0805EDFD },
        .{ .off = 0x18, .y = 0x30, .lr = 0x0805EE07 },
        .{ .off = 0x1A, .y = 0x38, .lr = 0x0805EE11 },
        .{ .off = 0x1C, .y = 0x40, .lr = 0x0805EE1B },
        .{ .off = 0x0E, .y = 0x48, .lr = 0x0805EE25 },
    };
    inline for (items) |it| {
        abi.fetches(7);
        rt.r[2] = abi.read16(rt.r[4] +% it.off);
        abi.setRegNz(&rt.r[0], 0xC0);
        abi.setRegNz(&rt.r[1], it.y);
        if (!abi.call(hw.fadePaletteToTargetAbi, it.lr)) return;
    }
    abi.fetches(7);
    rt.r[2] = abi.read32(0x0805EE94);
    abi.setRegNz(&rt.r[0], 0x10);
    abi.setRegNz(&rt.r[1], 0x7C);
    if (!dma.copyOamOrTilesCall(0x0805EE2F)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x0805EE98);
    rt.r[2] = abi.read16(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[0], 0x50);
    abi.setRegNz(&rt.r[1], 0x7C);
    if (!abi.call(hw.fadePaletteToTargetAbi, 0x0805EE3B)) return;
    abi.fetches(9);
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

