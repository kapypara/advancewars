//! Battle scene animations, unit entrance/attack, gauges, and audio cues.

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
const scene_bg = @import("scene_bg.zig");
const scene_hud = @import("scene_hud.zig");

pub fn sceneAudioStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x08052368)) return;
    clusters.clusterBattleSceneAudioStep(0);
}

pub fn sceneResetCombatantTimersAbi() callconv(.c) void {
    if (!abi.enter(0x080525C4)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const base = abi.read32(0x080525EC);
    const entry = (side << 4) +% base;
    const cnt = abi.read16(entry +% 0xE) +% 1;
    abi.write16(entry +% 0xE, cnt);

    var r6: u32 = cnt;
    if ((abi.read8(abi.read32(0x080525F0)) & 1) == 0) {
        if (r6 == 0x28) abi.write16(entry +% 8, 1);
        if (abi.read16(entry +% 8) == 1) r6 = 0;
    } else {
        abi.write16(entry +% 8, 1);
        r6 = 0;
    }

    var r7: u32 = 0;
    if (abi.read16(entry) == 2) {
        r7 = abi.read16(entry +% 0xE) & 1;
        if (side != 0) r7 = (0 -% r7) & 0xFFFF;
    }

    const tbl_off = abi.read32(entry +% 4) +% (r6 << 1);
    const p2 = abi.read32(abi.read32(0x08052650) +% (side << 2));
    const p3 = abi.read32(abi.read32(0x08052654) +% (side << 2));
    abi.write16(p2, abi.read16(tbl_off) +% abi.read16(p2) +% @as(u16, @truncate(r7)));
    abi.write16(p3, abi.read16(p3) +% abi.read16(tbl_off +% 0x50));
    rt.recompReturn(lr);
}

pub fn sceneLoadSideGraphicsAndPalAbi() callconv(.c) void {
    if (!abi.enter(0x080526B4)) return;
    const lr = rt.r[14];
    var s0 = rt.r[0] & 0xFFFF;
    var s1 = rt.r[1] & 0xFFFF;
    const tbl_4c = abi.read32(0x0805274C);
    const p_50 = abi.read32(0x08052750);
    const e0 = (abi.read16(p_50 +% 2) *% 20) +% tbl_4c;
    const e1 = (abi.read16(p_50 +% 0x12) *% 20) +% tbl_4c;
    if (abi.read16(e0 +% 8) == 3) s0 = 0x14;
    if (abi.read16(e1 +% 8) == 3) s1 = 0x14;
    if (abi.read16(e0 +% 2) == 2) s0 = 7;
    if (abi.read16(e1 +% 2) == 2) s1 = 7;

    rt.r[0] = 0;
    rt.r[1] = s0;
    if (!abi.call(scene_hud.sceneLookupUnitGfxDescAbi, 0x08052701)) return;
    s0 = rt.r[0];

    rt.r[0] = 1;
    rt.r[1] = s1;
    if (!abi.call(scene_hud.sceneLookupUnitGfxDescAbi, 0x0805270B)) return;
    s1 = rt.r[0];

    rt.r[0] = s0;
    rt.r[1] = s1;
    if (!abi.call(sceneDispatchSideGraphicsCopyAbi, 0x08052715)) return;

    rt.r[13] -%= 12;
    const sp = rt.r[13];
    abi.write32(sp +% 0, abi.read32(0x0805275C));
    abi.write32(sp +% 4, abi.read32(0x08052760));
    abi.write32(sp +% 8, abi.read32(0x08052764));
    rt.r[0] = 0;
    rt.r[1] = s0;
    rt.r[2] = abi.read32(0x08052754);
    rt.r[3] = abi.read32(0x08052758);
    if (!abi.call(sceneUploadCompressedSideGfxAbi, 0x0805272D)) return;

    abi.write32(sp +% 0, abi.read32(0x08052770));
    abi.write32(sp +% 4, abi.read32(0x08052774));
    abi.write32(sp +% 8, abi.read32(0x08052778));
    rt.r[0] = 1;
    rt.r[1] = s1;
    rt.r[2] = abi.read32(0x08052768);
    rt.r[3] = abi.read32(0x0805276C);
    if (!abi.call(sceneUploadCompressedSideGfxAbi, 0x08052745)) return;
    rt.r[13] +%= 12;
    rt.recompReturn(lr);
}

pub fn sceneUploadCompressedSideGfxAbi() callconv(.c) void {
    if (!abi.enter(0x0805279C)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const gfx_id = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2];
    const arg3 = rt.r[3];
    const stack0 = abi.read32(rt.r[13] +% 0);
    const stack1 = abi.read32(rt.r[13] +% 4);
    const stack2 = abi.read32(rt.r[13] +% 8);

    const fill_val = abi.read32(0x08052818);
    const fill_dst = abi.read32(0x0805281C);
    for (0..0x400) |i| {
        abi.write16(fill_dst +% (@as(u32, @intCast(i)) << 1), @truncate(fill_val));
    }

    rt.r[0] = gfx_id;
    rt.r[1] = arg2;
    rt.r[2] = 0x4000;
    if (!abi.call(hw.decompressTableEntryLz77Abi, 0x080527C9)) return;

    rt.r[0] = gfx_id;
    rt.r[1] = arg3;
    rt.r[2] = 0x800;
    rt.r[3] = side;
    if (!abi.call(scene_hud.sceneDecompressAndCopyGfxAbi, 0x080527D7)) return;

    rt.r[0] = gfx_id;
    rt.r[1] = stack0;
    rt.r[2] = 0x60;
    if (!abi.call(hw.uploadTableEntryFastSetAbi, 0x080527E1)) return;

    const tbl_20 = abi.read32(0x08052820);
    const off = gfx_id *% 20;
    if (abi.read16(tbl_20 +% off) != abi.read32(0x08052824)) {
        rt.r[0] = abi.read32(tbl_20 +% off +% 4);
        rt.r[1] = stack1;
        rt.r[2] = 0x80;
        if (!scene_bg.call643CF(bios.cpuFastSetAbi, 0x08052801)) return;

        rt.r[0] = abi.read32(tbl_20 +% off +% 8);
        rt.r[1] = stack2;
        rt.r[2] = 8;
        if (!scene_bg.call643CF(bios.cpuFastSetAbi, 0x08052811)) return;
    }
    rt.recompReturn(lr);
}

pub fn sceneUploadSidePaletteFastSetAbi() callconv(.c) void {
    if (!abi.enter(0x08052A34)) return;
    const lr = rt.r[14];
    const dst = rt.r[1];
    const size_bytes = rt.r[2];
    const mode = rt.r[3];
    const cnt_words = (size_bytes >> 2) & abi.read32(0x08052A94);

    if (mode == 0) {
        rt.r[0] = abi.read32(0x08052A90);
        rt.r[1] = dst;
        rt.r[2] = cnt_words;
        if (!abi.call(bios.cpuFastSetAbi, 0x08052A89)) return;
    } else {
        rt.r[0] = abi.read32(0x08052A48);
        rt.r[1] = dst;
        rt.r[2] = cnt_words;
        if (!scene_bg.call643CF(bios.cpuFastSetAbi, 0x08052A89)) return;
    }
    rt.recompReturn(lr);
}

fn syncSideOamPositionCommon(
    comptime tbl20_addr: u32,
    comptime tbl24_addr: u32,
    comptime tbl28_addr: u32,
    comptime ret_read: u32,
    comptime ret_set: u32,
) void {
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2_sext = rt.sext16(@truncate(rt.r[2]));

    rt.r[13] -%= 8;
    const sp_buf = rt.r[13];
    rt.r[0] = arg2_sext;
    rt.r[1] = sp_buf;
    if (!abi.call(sprite_anim.animReadVecPairAbi, ret_read)) return;

    const tbl_20 = abi.read32(tbl20_addr);
    const off = (arg1 << 1) +% (side *% 144);
    const p_30 = off +% tbl_20 +% 0x30;
    const p_26 = off +% tbl_20 +% 0x26;
    const sum = (abi.read16(p_30) +% abi.read16(p_26)) & 0xFFFF;
    abi.write16(p_30, @truncate(sum));
    if (sum == 4) {
        const p_3a = off +% tbl_20 +% 0x3A;
        const dec: i16 = @bitCast(abi.read16(p_3a) -% 1);
        abi.write16(p_3a, @bitCast(dec));
        if (dec <= 0 or abi.read16(abi.read32(tbl24_addr) +% ((side ^ 1) << 1)) == 0) {
            abi.write16(p_26, 0);
        }
        abi.write16(p_30, 0);
    }

    const val4 = (abi.read16(p_26) +% abi.read16(p_30)) & 0xFFFF;
    const pal_id = abi.read16(abi.read32(tbl28_addr) +% (val4 << 1) +% (side *% 12));
    const b5 = (abi.read8(sp_buf +% 5) & 0xF) | @as(u8, @truncate(pal_id << 4));
    abi.write8(sp_buf +% 5, b5);
    const v0 = abi.read32(sp_buf);
    const v1 = abi.read32(sp_buf +% 4);
    rt.r[13] +%= 8;

    rt.r[0] = arg2_sext;
    rt.r[1] = v0;
    rt.r[2] = v1;
    if (!abi.call(sprite_anim.animSetVecPairAbi, ret_set)) return;
    rt.r[0] = val4;
    rt.recompReturn(lr);
}

pub fn sceneSyncSideOamPositionAbi() callconv(.c) void {
    if (!abi.enter(0x08052D48)) return;
    syncSideOamPositionCommon(0x08052E20, 0x08052E24, 0x08052E28, 0x08052D6D, 0x08052E0F);
}

pub fn sceneApplyScrollDeltaOamAbi() callconv(.c) void {
    if (!abi.enter(0x08052E2C)) return;
    syncSideOamPositionCommon(0x08052F04, 0x08052F08, 0x08052F0C, 0x08052E51, 0x08052EF3);
}

pub fn sceneTickPrimaryPortraitFlowAbi() callconv(.c) void {
    if (!abi.enter(0x0805351C)) return;
    const lr = rt.r[14];
    const tbl_20 = abi.read32(0x08053620);
    const p_24 = abi.read32(0x08053624);
    const slot_off = (rt.sext16(abi.read16(p_24)) *% 3) << 5;
    const side: u32 = abi.read16(tbl_20 +% slot_off +% 0x30);
    const unit_idx: u32 = abi.read16(tbl_20 +% slot_off +% 0x34);
    if (!abi.call(sprite_anim.animConsumeProcSlotStateAbi, 0x08053547)) return;

    const tbl_38 = abi.read32(0x08053638);
    const s_40 = side *% 0x28;
    const p_38 = tbl_38 +% s_40;
    const idx_18 = abi.read16(p_38 +% 0x18);
    const b_28 = abi.read8(abi.read32(0x08053628) +% side +% (abi.read16(abi.read32(0x0805362C)) << 1));
    const v_34 = abi.read16(abi.read32(0x08053634) +% (idx_18 << 1));
    if (abi.read16(abi.read32(0x08053630)) == v_34 +% b_28) {
        if (abi.read16(tbl_38 +% s_40 +% (idx_18 << 1) +% 0xC) != 0xFF) {
            rt.r[0] = side;
            rt.r[1] = idx_18;
            if (!abi.call(sceneSpawnGaugeEffectSlotAbi, 0x0805358F)) return;

            const p_unit = abi.read32(0x0805363C) +% (side *% 0xB4) +% (unit_idx *% 36);
            abi.write16(p_unit +% 0x1E, abi.read16(p_unit +% 0x1E) +% 1);

            const tbl_44 = abi.read32(0x08053644);
            const s16 = side << 4;
            const a = (1 & abi.read8(p_38 +% 0x1A)) << 1;
            const b = (abi.read16(tbl_44 +% s16 +% 4) -% 1) << 2;
            const c = (abi.read16(tbl_44 +% s16 +% 2) *% 3) << 3;
            rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08053640) +% 0xC +% a +% b +% c));
            if (!abi.call(sound.playBgmOrSpawnWait, 0x080535DB)) return;
            abi.write8(p_38 +% 0x1A, abi.read8(p_38 +% 0x1A) +% 1);
        }
        abi.write16(p_38 +% 0x18, abi.read16(p_38 +% 0x18) +% 1);
    }

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_24));
    if (!abi.call(sceneTickCombatantCardStepAbi, 0x080535F5)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_24));
    if (!abi.call(sceneApplyScrollDeltaOamAbi, 0x08053601)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_24));
    if (!abi.call(ui.design_maps.uiDlgDesignCardStep64Abi, 0x0805360D)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!abi.call(scene_hud.sceneClearBattleWindowTileRowAbi, 0x08053615)) return;
    rt.recompReturn(lr);
}

pub fn sceneTickPrimaryUnitEntranceAbi() callconv(.c) void {
    if (!abi.enter(0x08054044)) return;
    const lr = rt.r[14];
    const tbl_d4 = abi.read32(0x080540D4);
    const p_d8 = abi.read32(0x080540D8);
    const slot_off = (rt.sext16(abi.read16(p_d8)) *% 3) << 5;
    const side: u32 = abi.read16(tbl_d4 +% slot_off +% 0x30);
    const unit_idx: u32 = abi.read16(tbl_d4 +% slot_off +% 0x34);
    if (!abi.call(sprite_anim.animConsumeProcSlotStateAbi, 0x08054067)) return;

    if ((rt.r[0] & 0xFFFF) == 2) {
        const p_dc = abi.read32(0x080540DC) +% (side *% 0x28);
        const idx_18 = abi.read16(p_dc +% 0x18);
        if (abi.read16(p_dc +% 0xC +% (idx_18 << 1)) != 0xFF) {
            const p_unit = abi.read32(0x080540E0) +% (side *% 0xB4) +% (unit_idx *% 36);
            rt.r[0] = side;
            rt.r[1] = abi.read16(p_unit +% 0x1E);
            if (!abi.call(sceneSpawnGaugeEffectSlotAbi, 0x080540A1)) return;
            abi.write16(p_unit +% 0x1E, abi.read16(p_unit +% 0x1E) +% 1);
        }
        abi.write16(p_dc +% 0x18, abi.read16(p_dc +% 0x18) +% 1);
    }

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_d8));
    if (!abi.call(sceneTickCombatantCardStepAbi, 0x080540BB)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_d8));
    if (!abi.call(ui.design_maps.uiDlgDesignCardStep64Abi, 0x080540C7)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!abi.call(scene_hud.sceneClearBattleWindowTileRowAbi, 0x080540CF)) return;
    rt.recompReturn(lr);
}

pub fn sceneDmaUnitSlice200Abi() callconv(.c) void {
    if (!abi.enter(0x080540E4)) return;
    const lr = rt.r[14];
    const arg0_sext = rt.sext16(@truncate(rt.r[0]));
    const out_ptr = rt.r[1];

    rt.r[13] -%= 8;
    const sp_buf = rt.r[13];
    rt.r[0] = arg0_sext;
    rt.r[1] = sp_buf;
    if (!abi.call(sprite_anim.animReadVecPairAbi, 0x08054101)) return;

    const low10 = abi.read16(sp_buf +% 4) & 0x3FF;
    const out_w4 = abi.read16(out_ptr +% 4);
    const diff = (out_w4 -% low10) & abi.read32(0x08054188);
    abi.write16(out_ptr +% 4, @truncate(low10 +% (out_w4 & 0xFC00)));
    rt.r[13] +%= 8;

    const tbl_8c = abi.read32(0x0805418C);
    const slot_off = (arg0_sext *% 3) << 5;
    const side: u32 = abi.read16(tbl_8c +% slot_off +% 0x30);
    const unit_idx: u32 = abi.read16(tbl_8c +% slot_off +% 0x34);
    const p_28 = tbl_8c +% slot_off +% 0x28;
    if (diff != abi.read32(p_28)) {
        const unit_entry = abi.read32(0x08054190) +% (side *% 0xB4) +% (unit_idx *% 36);
        if (arg0_sext == rt.sext16(abi.read16(unit_entry +% 0x18))) {
            abi.write32(p_28, diff);
            rt.r[0] = side;
            rt.r[1] = unit_idx;
            rt.r[2] = (diff & 0xFFFF) >> 4;
            if (!abi.call(hw.dmaTileSlice200Abi, 0x08054177)) return;
        }
    }
    rt.recompReturn(lr);
}

pub fn sceneTickPrimaryUnitAttackAbi() callconv(.c) void {
    if (!abi.enter(0x0805443C)) return;
    const lr = rt.r[14];
    const tbl_08 = abi.read32(0x08054508);
    const p_0c = abi.read32(0x0805450C);
    const slot_off = (rt.sext16(abi.read16(p_0c)) *% 3) << 5;
    const side: u32 = abi.read16(tbl_08 +% slot_off +% 0x30);
    const unit_idx: u32 = abi.read16(tbl_08 +% slot_off +% 0x34);
    if (!abi.call(sprite_anim.animConsumeProcSlotStateAbi, 0x0805445F)) return;

    if ((rt.r[0] & 0xFFFF) == 2) {
        const p_10 = abi.read32(0x08054510) +% (side *% 0x28);
        const idx_18 = abi.read16(p_10 +% 0x18);
        if (abi.read16(p_10 +% 0xC +% (idx_18 << 1)) != 0xFF) {
            const p_unit = abi.read32(0x08054514) +% (side *% 0xB4) +% (unit_idx *% 36);
            rt.r[0] = side;
            rt.r[1] = abi.read16(p_unit +% 0x1E);
            if (!abi.call(sceneSpawnGaugeEffectSlotAbi, 0x08054499)) return;
            abi.write16(p_unit +% 0x1E, abi.read16(p_unit +% 0x1E) +% 1);

            const tbl_1c = abi.read32(0x0805451C);
            const s16 = side << 4;
            const a = (1 & abi.read8(p_10 +% 0x1A)) << 1;
            const b = (abi.read16(tbl_1c +% s16 +% 4) -% 1) << 2;
            const c = (abi.read16(tbl_1c +% s16 +% 2) *% 3) << 3;
            rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08054518) +% 0xC +% a +% b +% c));
            if (!abi.call(sound.playBgmOrSpawnWait, 0x080544D3)) return;
            abi.write8(p_10 +% 0x1A, abi.read8(p_10 +% 0x1A) +% 1);
        }
        abi.write16(p_10 +% 0x18, abi.read16(p_10 +% 0x18) +% 1);
    }

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_0c));
    if (!abi.call(sceneTickCombatantCardStepAbi, 0x080544ED)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_0c));
    if (!abi.call(ui.design_maps.uiDlgDesignCardStep64Abi, 0x080544F9)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!abi.call(scene_hud.sceneClearBattleWindowTileRowAbi, 0x08054501)) return;
    rt.recompReturn(lr);
}

pub fn sceneTickSecondaryUnitEntranceAbi() callconv(.c) void {
    if (!abi.enter(0x08054E68)) return;
    const lr = rt.r[14];
    const tbl_0c = abi.read32(0x08054F0C);
    const p_10 = abi.read32(0x08054F10);
    const slot_off = (rt.sext16(abi.read16(p_10)) *% 3) << 5;
    const side: u32 = abi.read16(tbl_0c +% slot_off +% 0x30);
    const unit_idx: u32 = abi.read16(tbl_0c +% slot_off +% 0x34);
    if (!abi.call(sprite_anim.animConsumeProcSlotStateAbi, 0x08054E8F)) return;

    if ((rt.r[0] & 0xFFFF) == 2) {
        const p_14 = abi.read32(0x08054F14) +% (side *% 0x28);
        const idx_18 = abi.read16(p_14 +% 0x18);
        if (abi.read16(p_14 +% 0xC +% (idx_18 << 1)) != 0xFF) {
            const p_unit = abi.read32(0x08054F18) +% (side *% 0xB4) +% (unit_idx *% 36);
            rt.r[0] = side;
            rt.r[1] = abi.read16(p_unit +% 0x1E);
            if (!abi.call(sceneSpawnGaugeEffectSlotAbi, 0x08054ECB)) return;
            abi.write16(p_unit +% 0x1E, abi.read16(p_unit +% 0x1E) +% 1);

            const tbl_20 = abi.read32(0x08054F20);
            const s16 = side << 4;
            const a = (1 & abi.read8(p_14 +% 0x1A)) << 1;
            const b = (abi.read16(tbl_20 +% s16 +% 4) -% 1) << 2;
            const c = (abi.read16(tbl_20 +% s16 +% 2) *% 3) << 3;
            rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08054F1C) +% 0xC +% a +% b +% c));
            if (!abi.call(sound.playBgmOrSpawnWait, 0x08054F05)) return;
            abi.write8(p_14 +% 0x1A, abi.read8(p_14 +% 0x1A) +% 1);
        }

        const p_9c = abi.read32(0x08054F9C) +% (side *% 0xB4) +% (unit_idx *% 36);
        const slot_val = rt.sext16(abi.read16(p_9c +% 0x18));
        if (slot_val != 0xFFFFFFFF) {
            rt.r[0] = slot_val;
            if (!abi.call(proc.procSlotActiveSetAbi, 0x08054F47)) return;
            if ((rt.r[0] & 0xFF) != 0) {
                rt.r[0] = rt.sext16(abi.read16(p_9c +% 0x18));
                rt.r[1] = abi.read32(abi.read32(0x08054FA0) +% (side << 5) +% 4);
                if (!abi.call(sprite_anim.animResetTimerAndScriptAbi, 0x08054F5F)) return;
            }
        }
        const p_a4 = abi.read32(0x08054FA4) +% (side *% 0x28) +% 0x18;
        abi.write16(p_a4, abi.read16(p_a4) +% 1);
    }

    const p_a8 = abi.read32(0x08054FA8);
    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_a8));
    if (!abi.call(sceneTickCombatantCardStepAbi, 0x08054F7D)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_a8));
    if (!abi.call(ui.design_maps.uiDlgDesignCardStep64Abi, 0x08054F89)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!abi.call(scene_hud.sceneClearBattleWindowTileRowAbi, 0x08054F91)) return;
    rt.recompReturn(lr);
}

pub fn sceneDmaUnitSlice800Abi() callconv(.c) void {
    if (!abi.enter(0x08054FAC)) return;
    const sp_arg = rt.r[13] -% 8;
    rt.r[13] = sp_arg;
    defer rt.r[13] +%= 8;

    const unit_slot = rt.sext16(@truncate(rt.r[0]));
    const out_ptr = rt.r[1];
    rt.r[0] = unit_slot;
    rt.r[1] = sp_arg;
    if (!scene_bg.call643CF(sprite_anim.animReadVecPairAbi, 0x08054FC9)) return;

    const vec_low = abi.read16(sp_arg +% 4) & 0x3FF;
    const out_w4 = abi.read16(out_ptr +% 4);
    const diff = ((out_w4 -% vec_low) & abi.read32(0x08055050)) & 0xFFFF;

    const tbl_54 = abi.read32(0x08055054);
    const slot_off = (unit_slot *% 3) << 5;
    const side = abi.read16(tbl_54 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_54 +% slot_off +% 0x34);

    abi.write16(out_ptr +% 4, @truncate(vec_low +% (out_w4 & 0xFC00)));
    const prev_ptr = tbl_54 +% slot_off +% 0x28;
    if (diff == abi.read32(prev_ptr)) return;

    const unit_entry = abi.read32(0x08055058) +% (side *% 0xB4) +% (unit_idx *% 36);
    if (unit_slot != rt.sext16(abi.read16(unit_entry +% 0x18))) return;

    abi.write32(prev_ptr, diff);
    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = diff >> 6;
    _ = scene_bg.call643CF(hw.dmaTileSlice800Abi, 0x0805503F);
}

pub fn sceneEnqueueUnitOverlayCopyAbi() callconv(.c) void {
    if (!abi.enter(0x08055428)) return;
    const sp_arg = rt.r[13] -% 8;
    rt.r[13] = sp_arg;
    defer rt.r[13] +%= 8;

    const arg0_sext = rt.sext16(@truncate(rt.r[0]));
    const out_ptr = rt.r[1];
    rt.r[0] = arg0_sext;
    rt.r[1] = sp_arg;
    if (!scene_bg.call643CF(sprite_anim.animReadVecPairAbi, 0x08055445)) return;

    const low10 = abi.read16(sp_arg +% 4) & 0x3FF;
    const out_w4 = abi.read16(out_ptr +% 4);
    const diff = ((out_w4 -% low10) & abi.read32(0x080554CC)) & 0xFFFF;
    const rem = diff & 0x3F;
    abi.write16(out_ptr +% 4, @truncate(low10 +% rem +% (out_w4 & 0xFC00)));

    const tbl_d0 = abi.read32(0x080554D0);
    const slot_off = (arg0_sext *% 3) << 5;
    const side = abi.read16(tbl_d0 +% slot_off +% 0x30);
    const d_entry = abi.read32(0x080554D4) +% (side *% 10) +% 8;
    if (arg0_sext != rt.sext16(abi.read16(d_entry))) return;
    if (diff == abi.read32(tbl_d0 +% slot_off +% 0x28)) return;

    rt.r[0] = abi.read32(abi.read32(0x080554D8) +% (side << 2)) +% ((diff >> 6) << 11);
    rt.r[1] = (side << 13) +% abi.read32(0x080554DC);
    rt.r[2] = 0x800;
    _ = dma.enqueueOrCopyAbiCall(0x080554BF);
}

pub fn sceneTickSecondaryUnitAttackAbi() callconv(.c) void {
    if (!abi.enter(0x08055714)) return;
    const tbl_30 = abi.read32(0x08055830);
    const p_34 = abi.read32(0x08055834);
    const slot_id = rt.sext16(abi.read16(p_34));
    const slot_off = (slot_id *% 3) << 5;
    const side = abi.read16(tbl_30 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_30 +% slot_off +% 0x34);

    if (!scene_bg.call643CF(sprite_anim.animConsumeProcSlotStateAbi, 0x08055747)) return;
    const anim_state = rt.r[0] & 0xFFFF;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!scene_bg.call643CF(scene_hud.sceneClearBattleWindowTileRowAbi, 0x08055755)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_34));
    if (!scene_bg.call643CF(sceneSyncSideOamPositionAbi, 0x08055763)) return;
    const r9_val = rt.r[0] & 0xFFFF;

    const sp0 = abi.read32(abi.read32(0x08055838) +% (side << 2));
    const sp4 = abi.read32(abi.read32(0x0805583C) +% (side << 2));

    if (anim_state == 0x1C) {
        const p_40 = abi.read32(0x08055840) +% (side *% 0x28);
        const tbl_44 = abi.read32(0x08055844);
        const s16 = side << 4;
        const a = (1 & abi.read8(p_40 +% 0x1A)) << 1;
        const b = (abi.read16(tbl_44 +% s16 +% 4) -% 1) << 2;
        const c = (abi.read16(tbl_44 +% s16 +% 2) *% 3) << 3;
        rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08055848) +% a +% b +% c));
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x080557B9)) return;
        abi.write8(p_40 +% 0x1A, abi.read8(p_40 +% 0x1A) +% 1);
    }

    const r3_unit = abi.read32(0x0805584C) +% (side *% 0xB4) +% (unit_idx *% 36);
    const v_8 = (abi.read16(r3_unit +% 8) +% abi.read16(abi.read32(0x08055850) +% (r9_val << 1) +% (side *% 12))) & 0xFFFF;
    abi.write16(r3_unit +% 8, @truncate(v_8));

    const v_58 = abi.read16(abi.read32(0x08055858) +% (side << 2) +% 2);
    const v_a = (abi.read16(r3_unit +% 0xA) -% abi.read16(abi.read32(0x08055854) +% (v_58 << 1))) & 0xFFFF;
    abi.write16(r3_unit +% 0xA, @truncate(v_a));

    const x: i16 = @bitCast(@as(u16, @truncate(v_8)) -% abi.read16(sp0));
    const y: i16 = @bitCast(@as(u16, @truncate(v_a)) -% abi.read16(sp4));
    rt.r[0] = rt.sext16(abi.read16(p_34));
    rt.r[1] = @bitCast(@as(i32, x));
    rt.r[2] = @bitCast(@as(i32, y));
    _ = sprite_anim.updateSpriteAnimCall(0x0805581F);
}

pub fn sceneTriggerUnitHitSfxAbi() callconv(.c) void {
    if (!abi.enter(0x08055D60)) return;
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.sext16(@truncate(rt.r[2]));

    const tbl_cc = abi.read32(0x08055DCC);
    const idx2 = ((arg0 *% 5) +% arg1) << 1;
    const ptr_cc = tbl_cc +% idx2;
    if (abi.read16(ptr_cc) != 0) {
        rt.r[0] = 0x23;
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x08055DE3)) return;

        abi.write16(ptr_cc, 0);
        abi.write16(abi.read32(0x08055E3C) +% idx2, 1);
        const unit_p = abi.read32(0x08055E40) +% (arg0 *% 0xB4) +% (arg1 *% 36);
        abi.write16(unit_p +% 0x14, 0);

        const sp = rt.r[13] -% 0x10;
        rt.r[13] = sp;
        defer rt.r[13] +%= 0x10;
        const tbl_44 = abi.read32(0x08055E44);
        abi.write16(sp +% 0, @truncate(arg0));
        abi.write16(sp +% 2, @truncate(arg1));
        abi.write16(sp +% 4, abi.read16(tbl_44 +% (arg0 << 2)));
        abi.write16(sp +% 6, abi.read16(tbl_44 +% (arg0 << 2) +% 2));
        abi.write16(sp +% 8, 0x10);
        abi.write16(sp +% 0xA, 8);
        abi.write16(sp +% 0xC, 0x64);
        rt.r[0] = sp;
        _ = scene_bg.call643CF(ui.screens.uiPopulateMenuGridHalfwordsAbi, 0x08055E31);
        return;
    }

    const slot_ptr = abi.read32(0x08055DD0) +% 0x28 +% ((arg2 *% 3) << 5);
    var val = abi.read32(slot_ptr) +% 1;
    if (val == 0xC0) val = 0;
    abi.write32(slot_ptr, val);

    const delta = rt.sext16(abi.read16(abi.read32(0x08055DD4) +% (val << 1)));
    const unit_p = abi.read32(0x08055DD8) +% (arg0 *% 0xB4) +% (arg1 *% 36);
    abi.write16(unit_p +% 0xA, @truncate(abi.read16(unit_p +% 0xA) +% delta));
}

pub fn sceneSpawnGaugeEffectSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0805753C)) return;
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(0x08057614), @truncate(side));
    abi.write16(abi.read32(0x08057618), @truncate(slot));

    const entry_61c = abi.read32(0x0805761C) +% ((side *% 5 +% slot) << 1);
    const val_2 = abi.read16(entry_61c);
    const tbl_620 = abi.read32(0x08057620);
    const r4_off = (side *% 5) << 3;

    if (abi.read16(tbl_620 +% r4_off) != 0) {
        const r5_a = ((val_2 *% 7) +% 2) & 0xFF;
        const tbl_628 = abi.read32(0x08057628);
        const sp_arg = rt.r[13] -% 4;
        rt.r[13] = sp_arg;
        abi.write32(sp_arg, r5_a);
        rt.r[0] = abi.read32(0x08057624);
        rt.r[1] = 1;
        rt.r[2] = abi.read32(tbl_628 +% (side << 3));
        rt.r[3] = abi.read32(tbl_628 +% (side << 3) +% 4);
        const ok = scene_bg.call643CF(proc.procAnimSlotSpawnAbi, 0x0805759D);
        rt.r[13] +%= 4;
        if (!ok) return;
        abi.write16(tbl_620 +% r4_off +% (slot << 1) +% 2, @truncate(@as(u32, @bitCast(rt.sext8(@truncate(rt.r[0]))))));
    }

    const tbl_62c = abi.read32(0x0805762C);
    const tbl_630 = abi.read32(0x08057630);
    const s16 = side << 4;
    const idx_62c = abi.read16(tbl_630 +% s16 +% 2) << 1;
    if (abi.read16(tbl_62c +% idx_62c) == 0) return;
    if (abi.read16(tbl_630 +% s16 +% 4) != 1) return;

    const r4_b = ((abi.read16(entry_61c) *% 7) +% 5) & 0xFF;
    const tbl_638 = abi.read32(0x08057638);
    const s_58 = side *% 0x58;
    const sp_arg = rt.r[13] -% 4;
    rt.r[13] = sp_arg;
    abi.write32(sp_arg, r4_b);
    rt.r[0] = abi.read32(0x08057634);
    rt.r[1] = 1;
    rt.r[2] = abi.read32(tbl_638 +% s_58 +% 4);
    rt.r[3] = abi.read32(tbl_638 +% s_58 +% 8);
    const ok = scene_bg.call643CF(proc.procAnimSlotSpawnAbi, 0x080575F9);
    rt.r[13] +%= 4;
    if (!ok) return;
    abi.write16(tbl_620 +% s_58 +% (slot << 1) +% 0xC, @truncate(@as(u32, @bitCast(rt.sext8(@truncate(rt.r[0]))))));
}

pub fn sceneConsumeGaugeAnimStateAbi() callconv(.c) void {
    if (!abi.enter(0x08057C00)) return;
    const tbl_84 = abi.read32(0x08057C84);
    const slot_id = rt.sext16(abi.read16(abi.read32(0x08057C88)));
    const slot_off = (slot_id *% 3) << 5;
    const side = abi.read16(tbl_84 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_84 +% slot_off +% 0x34);

    if (!scene_bg.call643CF(sprite_anim.animConsumeProcSlotStateAbi, 0x08057C25)) return;
    const state_val = rt.r[0] & 0xFFFF;
    if (state_val == 2) {
        abi.write16(abi.read32(0x08057C8C) +% (side << 2), 1);
    } else if (state_val == 3) {
        const p = abi.read32(0x08057C90) +% (side *% 0x28) +% 0x1B;
        abi.write8(p, abi.read8(p) +% 1);
    }

    if (abi.read16(abi.read32(0x08057C94) +% (side *% 0x58)) != 0) return;
    if (state_val != 1) return;

    const unit_p = abi.read32(0x08057C98) +% (side *% 0xB4) +% (unit_idx *% 36);
    if (abi.read16(unit_p +% 0x1A) != 0) return;

    const eq = side == abi.read16(abi.read32(0x08057C9C));
    const ptr = abi.read32(if (eq) 0x08057CA0 else 0x08057CB4);
    const bit: u8 = if (eq) 1 else 8;
    abi.write8(ptr, abi.read8(ptr) | bit);
}

pub fn sceneUpdateGaugeValueAAbi() callconv(.c) void {
    if (!abi.enter(0x08057CB8)) return;
    const side = rt.r[0] & 0xFFFF;
    const unit_idx = rt.r[1] & 0xFFFF;
    const p_58 = abi.read32(0x08057D58) +% (side *% 0x28);
    const base = abi.read32(abi.read32(0x08057D54) +% (abi.read8(p_58 +% 0x1C) << 2));
    const tbl_5c = abi.read32(0x08057D5C);
    const s16 = side << 4;
    const r3_a = abi.read16(tbl_5c +% s16 +% 2);
    const idx_60 = abi.read16(tbl_5c +% (abi.read16(abi.read32(0x08057D64)) << 4) +% 8);
    const val_60 = abi.read8(abi.read32(0x08057D60) +% idx_60);
    const r5_c = abi.read16(tbl_5c +% s16 +% 4);
    const entry = base +% (r3_a *% 0x30) +% (val_60 << 2) +% (r5_c << 4);

    const dx_u16: u16 = abi.read16(entry);
    const dy_u16: u16 = abi.read16(entry +% 2);
    const dx_s: i16 = if (side == 0) @bitCast(dx_u16) else -%@as(i16, @bitCast(dx_u16));
    const dy_s: i16 = @bitCast(dy_u16);

    const unit_p = abi.read32(0x08057D6C) +% (side *% 0xB4) +% (unit_idx *% 36);
    const x_s: i16 = @as(i16, @bitCast(abi.read16(unit_p +% 8))) +% dx_s;
    const y_s: i16 = @as(i16, @bitCast(abi.read16(unit_p +% 0xA))) +% dy_s;

    rt.r[0] = side;
    rt.r[1] = rt.sext16(abi.read16(abi.read32(0x08057D68)));
    rt.r[2] = @bitCast(@as(i32, x_s));
    rt.r[3] = @bitCast(@as(i32, y_s));
    _ = scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x08057D4F);
}

pub fn sceneUpdateGaugeValueBAbi() callconv(.c) void {
    if (!abi.enter(0x08057D70)) return;
    const side = rt.r[0] & 0xFFFF;
    const p_04 = abi.read32(0x08057E04) +% (side *% 0x28);
    const base = abi.read32(abi.read32(0x08057E00) +% (abi.read8(p_04 +% 0x1C) << 2));
    const unit_idx = abi.read16(p_04 +% 0x18);
    const tbl_0c = abi.read32(0x08057E0C);
    const s16 = side << 4;
    const r3_a = abi.read16(tbl_0c +% s16 +% 2);
    const tbl_08 = abi.read32(0x08057E08) +% (unit_idx << 3) +% (r3_a *% 40);
    const r9_dx = abi.read16(tbl_08 +% (side << 1));
    const r6_dy = abi.read16(tbl_08 +% 4);
    const idx_10 = abi.read16(tbl_0c +% (abi.read16(abi.read32(0x08057E14)) << 4) +% 8);
    const val_10 = abi.read8(abi.read32(0x08057E10) +% idx_10);
    const r3_c = abi.read16(tbl_0c +% s16 +% 4);
    const entry = base +% (r3_a *% 0x30) +% (val_10 << 2) +% (r3_c << 4);

    var dx_i: i16 = @bitCast(abi.read16(entry));
    var dy_i: i16 = @bitCast(abi.read16(entry +% 2));
    if (r3_c != 2) {
        dx_i +%= @bitCast(r9_dx);
        dy_i +%= @bitCast(r6_dy);
    } else {
        dx_i = @bitCast(abi.read16(abi.read32(0x08057E18) +% (side << 1)) +% @as(u16, @bitCast(dx_i)));
    }

    const unit_p = abi.read32(0x08057E78) +% (side *% 0xB4);
    const x_s: i16 = @as(i16, @bitCast(abi.read16(unit_p +% 8))) +% dx_i;
    const y_s: i16 = @as(i16, @bitCast(abi.read16(unit_p +% 0xA))) +% dy_i;

    rt.r[0] = side;
    rt.r[1] = rt.sext16(abi.read16(abi.read32(0x08057E74)));
    rt.r[2] = @bitCast(@as(i32, x_s));
    rt.r[3] = @bitCast(@as(i32, y_s));
    _ = scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x08057E67);
}

pub fn sceneReleaseGaugeAndConsumeAbi() callconv(.c) void {
    if (!abi.enter(0x08058250)) return;
    const tbl_0c = abi.read32(0x0805830C);
    const p_10 = abi.read32(0x08058310);
    const slot_id = rt.sext16(abi.read16(p_10));
    const slot_off = (slot_id *% 3) << 5;
    const side = abi.read16(tbl_0c +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_0c +% slot_off +% 0x34);
    const cnt_ptr = tbl_0c +% slot_off +% 0x2C;
    abi.write32(cnt_ptr, abi.read32(cnt_ptr) +% 1);

    const tbl_14 = abi.read32(0x08058314);
    const opp_val = abi.read16(tbl_14 +% ((side ^ 1) << 4) +% 4);
    var do_release_check = (opp_val != 2);
    if (!do_release_check) {
        const slot_id2 = rt.sext16(abi.read16(p_10));
        const cnt_ptr2 = tbl_0c +% ((slot_id2 *% 3) << 5) +% 0x2C;
        const c2: i32 = @bitCast(abi.read32(cnt_ptr2));
        if (c2 > 3) {
            abi.write32(cnt_ptr2, 0);
            const p_18 = abi.read32(0x08058318) +% (abi.read16(abi.read32(0x0805831C)) *% 0x90) +% 0x8D;
            abi.write8(p_18, abi.read8(p_18) +% 1);
        }
        do_release_check = true;
    }

    if (do_release_check) {
        const val_320 = abi.read8(abi.read32(0x08058320) +% (side *% 0xB4) +% (unit_idx *% 36));
        if (val_320 == 0) {
            const r3 = abi.read16(tbl_14 +% (side << 4) +% 2);
            if (abi.read16(abi.read32(0x08058324) +% (r3 *% 20) +% 2) == 1) {
                rt.r[0] = rt.sext16(abi.read16(p_10));
                if (!scene_bg.call643CF(proc.procSlotReleaseAbi, 0x080582F7)) return;
            }
        }
    }

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_10));
    _ = scene_bg.call643CF(sceneConsumeGaugeStatePairAbi, 0x08058305);
}

pub fn sceneUpdateGaugeBarStepAbi() callconv(.c) void {
    if (!abi.enter(0x0805870C)) return;
    const tbl_6c = abi.read32(0x0805876C);
    const p_70 = abi.read32(0x08058770);
    const slot_id = rt.sext16(abi.read16(p_70));
    const slot_off = (slot_id *% 3) << 5;
    const side = abi.read16(tbl_6c +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_6c +% slot_off +% 0x34);
    const tbl_74 = abi.read32(0x08058774);
    const r3_s = side *% 0x90;
    const r5_su = r3_s +% (unit_idx << 1);

    if (abi.read16(tbl_74 +% r5_su +% 0x80) == abi.read16(tbl_74 +% r3_s +% 0x8A)) {
        const r2_c = abi.read16(abi.read32(0x0805877C) +% (side << 4) +% 2);
        const val_78 = abi.read16(abi.read32(0x08058778) +% (r2_c *% 20) +% 4);
        const flag_ptr = tbl_74 +% (if (val_78 == 0) r5_su else r3_s +% (abi.read16(abi.read32(0x0805883C) +% (side << 1)) << 1)) +% 0x26;
        abi.write16(flag_ptr, 1);
        rt.r[0] = side;
        rt.r[1] = unit_idx;
        rt.r[2] = rt.sext16(abi.read16(abi.read32(0x08058840)));
        if (!scene_bg.call643CF(sceneReleaseSecondaryGaugeSlotAbi, 0x080587A5)) return;
    }

    const tbl_44 = abi.read32(0x08058844);
    const idx_su = (side *% 0x90) +% (unit_idx << 1);
    const p_80 = tbl_44 +% idx_su +% 0x80;
    abi.write16(p_80, abi.read16(p_80) +% 1);

    const p_58 = tbl_44 +% idx_su +% 0x58;
    const v58 = abi.read16(p_58) +% abi.read16(tbl_44 +% idx_su +% 0x62);
    abi.write16(p_58, @truncate(v58));

    const p_44 = tbl_44 +% idx_su +% 0x44;
    const d44: i32 = @as(i16, @bitCast(@as(u16, @truncate(v58)))) >> 8;
    abi.write16(p_44, @truncate(@as(u32, @bitCast(@as(i32, abi.read16(p_44)) +% d44))));

    const p_6c = tbl_44 +% idx_su +% 0x6C;
    const v6c = abi.read16(p_6c) +% abi.read16(tbl_44 +% idx_su +% 0x76);
    abi.write16(p_6c, @truncate(v6c));

    const p_4e = tbl_44 +% idx_su +% 0x4E;
    const d4e: i32 = @as(i16, @bitCast(@as(u16, @truncate(v6c)))) >> 8;
    abi.write16(p_4e, @truncate(@as(u32, @bitCast(@as(i32, abi.read16(p_4e)) +% d4e))));

    const p_40 = abi.read32(0x08058840);
    const slot_2 = rt.sext16(abi.read16(p_40));
    const r2_val = abi.read32(abi.read32(0x08058848) +% 0x28 +% ((slot_2 *% 3) << 5));
    const x_step = rt.sext16(@truncate(abi.read16(p_44) +% r2_val));
    const y_step = rt.sext16(abi.read16(p_4e));

    rt.r[0] = side;
    rt.r[1] = slot_2;
    rt.r[2] = x_step;
    rt.r[3] = y_step;
    if (!scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x0805882B)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_40));
    _ = scene_bg.call643CF(sceneConsumeGaugeStatePairAbi, 0x08058837);
}

pub fn sceneSpawnBattleEffectSlotAbi() callconv(.c) void {
    if (!abi.enter(0x080588B8)) return;
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(0x08058950), @truncate(side));
    abi.write16(abi.read32(0x08058954), @truncate(slot));

    const r0_5c = abi.read16(abi.read32(0x0805895C) +% (side << 4) +% 2);
    const r3_58 = abi.read16(abi.read32(0x08058958) +% (r0_5c *% 20));
    if (abi.read16(abi.read32(0x08058960) +% (r3_58 *% 20)) == 0) return;

    const r1_64 = abi.read16(abi.read32(0x08058964) +% (side *% 10) +% (slot << 1));
    const r4_val = ((r1_64 *% 7) +% 3) & 0xFF;
    const tbl_6c = abi.read32(0x0805896C);
    const s36 = side *% 36;
    const sp_arg = rt.r[13] -% 4;
    rt.r[13] = sp_arg;
    abi.write32(sp_arg, r4_val);
    rt.r[0] = abi.read32(0x08058968);
    rt.r[1] = 1;
    rt.r[2] = abi.read32(tbl_6c +% s36 +% 0x18);
    rt.r[3] = abi.read32(tbl_6c +% s36 +% 0x20);
    const ok = scene_bg.call643CF(proc.procAnimSlotSpawnAbi, 0x08058935);
    rt.r[13] +%= 4;
    if (!ok) return;
    abi.write16(tbl_6c +% s36 +% (slot << 1) +% 2, @truncate(@as(u32, @bitCast(rt.sext8(@truncate(rt.r[0]))))));
}

pub fn sceneSetGaugeCoordsAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x0805918C)) return;
    const tbl_64 = abi.read32(0x08059264);
    const p_68 = abi.read32(0x08059268);
    const slot0 = rt.sext16(abi.read16(p_68));
    const cnt_ptr = tbl_64 +% ((slot0 *% 3) << 5) +% 0x28;
    abi.write32(cnt_ptr, abi.read32(cnt_ptr) +% 1);

    const slot_id = rt.sext16(abi.read16(p_68));
    const slot_off = (slot_id *% 3) << 5;
    const side = abi.read16(tbl_64 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_64 +% slot_off +% 0x34);
    const r3_shift = (abi.read32(tbl_64 +% slot_off +% 0x28) << 18) >> 16;
    const x_off: i16 = if (side == 0) @bitCast(@as(u16, @truncate(r3_shift))) else -%@as(i16, @bitCast(@as(u16, @truncate(r3_shift))));

    const unit_p = abi.read32(0x0805926C) +% (side *% 0xB4) +% (unit_idx *% 36);
    const v_70 = abi.read16(abi.read32(0x08059270) +% (side << 1) +% 0x56);
    const x_s = rt.sext16(@truncate(@as(u32, @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(abi.read16(unit_p +% 8) +% v_70))))) +% x_off))));
    const y_s = rt.sext16(abi.read16(unit_p +% 0xA));

    rt.r[0] = side;
    rt.r[1] = slot_id;
    rt.r[2] = x_s;
    rt.r[3] = y_s;
    if (!scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x08059217)) return;

    const slot_id2 = rt.sext16(abi.read16(p_68));
    if (abi.read32(tbl_64 +% ((slot_id2 *% 3) << 5) +% 0x28) != 8) return;

    const p_oam = abi.read32(0x08059278) +% (side *% 0x6C) +% (unit_idx << 1) +% 0x24;
    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = rt.sext16(abi.read16(abi.read32(0x08059274) +% (side << 1)));
    if (!scene_bg.call643CF(sprite_anim.animSetCoordXAbi, 0x08059249)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = 0x180;
    _ = scene_bg.call643CF(sprite_anim.animSetCoordYAbi, 0x08059255);
}

pub fn sceneSetEffectCoordsAndResetAbi() callconv(.c) void {
    if (!abi.enter(0x08059584)) return;
    const tbl_30 = abi.read32(0x08059630);
    const p_34 = abi.read32(0x08059634);
    const slot0 = rt.sext16(abi.read16(p_34));
    const cnt_ptr = tbl_30 +% ((slot0 *% 3) << 5) +% 0x28;
    abi.write32(cnt_ptr, abi.read32(cnt_ptr) +% 1);

    const slot_id = rt.sext16(abi.read16(p_34));
    const slot_off = (slot_id *% 3) << 5;
    if (abi.read32(tbl_30 +% slot_off +% 0x28) != 8) return;

    const side = abi.read16(tbl_30 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_30 +% slot_off +% 0x34);
    const x_coord = rt.sext16(abi.read16(abi.read32(0x08059638) +% (side << 1)));
    const unit_p = abi.read32(0x0805963C) +% (side *% 0xB4) +% (unit_idx *% 36);
    if (abi.read16(unit_p +% 0x1C) == 1) {
        rt.r[0] = side;
        rt.r[1] = unit_idx;
        rt.r[2] = 0;
        if (!scene_bg.call643CF(sceneResetEffectTimerHelperAbi, 0x080595F1)) return;
    }

    abi.write16(abi.read32(0x08059640) +% (side << 2), 1);
    abi.write16(abi.read32(abi.read32(0x08059644) +% (side << 2)), 0);

    const p_oam = abi.read32(0x08059648) +% (side *% 0x6C) +% (unit_idx << 1) +% 0x24;
    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = x_coord;
    if (!scene_bg.call643CF(sprite_anim.animSetCoordXAbi, 0x0805961F)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = 0x180;
    _ = scene_bg.call643CF(sprite_anim.animSetCoordYAbi, 0x0805962B);
}

pub fn sceneSpawnHiddenProjectileFxAbi() callconv(.c) void {
    if (!abi.enter(0x0805964C)) return;
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(0x080596CC), @truncate(side));
    abi.write16(abi.read32(0x080596D0), @truncate(slot));

    const tbl_d8 = abi.read32(0x080596D8);
    const s_6c = side *% 0x6C;
    const r1_2e = abi.read16(tbl_d8 +% s_6c +% 0x2E);
    const r3_off = (r1_2e << 2) +% s_6c;

    const sp_arg = rt.r[13] -% 4;
    rt.r[13] = sp_arg;
    abi.write32(sp_arg, 0);
    rt.r[0] = abi.read32(0x080596D4);
    rt.r[1] = 1;
    rt.r[2] = abi.read32(tbl_d8 +% r3_off +% 0x44);
    rt.r[3] = abi.read32(tbl_d8 +% r3_off +% 0x58);
    const ok = scene_bg.call643CF(proc.procAnimSlotSpawnAbi, 0x08059699);
    rt.r[13] +%= 4;
    if (!ok) return;

    const p_oam = tbl_d8 +% s_6c +% (slot << 1) +% 0x24;
    abi.write16(p_oam, @truncate(@as(u32, @bitCast(rt.sext8(@truncate(rt.r[0]))))));

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = 1;
    if (!scene_bg.call643CF(sprite_anim.animSetVFlipBitAbi, 0x080596AF)) return;

    const opp_val = abi.read16(abi.read32(0x080596DC) +% ((side ^ 1) << 4) +% 2);
    if (opp_val == 0x14) {
        rt.r[0] = side;
        rt.r[1] = 0x23;
        if (!scene_bg.call643CF(scenePlayCueAndFadeAudioAbi, 0x080596CB)) return;
    } else {
        rt.r[0] = side;
        rt.r[1] = 0x10;
        if (!scene_bg.call643CF(scenePlayCueAndFadeAudioAbi, 0x080596E9)) return;
    }

    const r5_x = rt.sext16(abi.read16(abi.read32(0x08059740) +% (side << 1)));
    const p_oam2 = abi.read32(0x08059744) +% (side *% 0x6C) +% (slot << 1) +% 0x24;
    rt.r[0] = rt.sext16(abi.read16(p_oam2));
    if (!scene_bg.call643CF(proc.procOamPalettePriorityBindAbi, 0x08059709)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam2));
    if (!scene_bg.call643CF(sprite_anim.animHideOamAbi, 0x08059711)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam2));
    rt.r[1] = r5_x;
    if (!scene_bg.call643CF(sprite_anim.animSetCoordXAbi, 0x0805971F)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam2));
    rt.r[1] = 0x100;
    if (!scene_bg.call643CF(sprite_anim.animSetCoordYAbi, 0x0805972B)) return;

    rt.r[0] = side;
    rt.r[1] = slot;
    _ = scene_bg.call643CF(sceneActivateEffectSlotAbi, 0x08059733);
}

pub fn sceneSetSecondaryEffectCoordsAbi() callconv(.c) void {
    if (!abi.enter(0x08059A24)) return;
    const tbl_d0 = abi.read32(0x08059AD0);
    const p_d4 = abi.read32(0x08059AD4);
    const slot0 = rt.sext16(abi.read16(p_d4));
    const cnt_ptr = tbl_d0 +% ((slot0 *% 3) << 5) +% 0x28;
    abi.write32(cnt_ptr, abi.read32(cnt_ptr) +% 1);

    const slot_id = rt.sext16(abi.read16(p_d4));
    const slot_off = (slot_id *% 3) << 5;
    if (abi.read32(tbl_d0 +% slot_off +% 0x28) != 8) return;

    const side = abi.read16(tbl_d0 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_d0 +% slot_off +% 0x34);
    const x_coord = rt.sext16(abi.read16(abi.read32(0x08059AD8) +% (side << 1)));
    const unit_p = abi.read32(0x08059ADC) +% (side *% 0xB4) +% (unit_idx *% 36);
    if (abi.read16(unit_p +% 0x1C) == 1) {
        rt.r[0] = side;
        rt.r[1] = unit_idx;
        rt.r[2] = 0;
        if (!scene_bg.call643CF(sceneResetEffectTimerHelperAbi, 0x08059A91)) return;
    }

    abi.write16(abi.read32(0x08059AE0) +% (side << 2), 1);
    abi.write16(abi.read32(abi.read32(0x08059AE4) +% (side << 2)), 0);

    const p_oam = abi.read32(0x08059AE8) +% (side *% 0x6C) +% (unit_idx << 1) +% 0x24;
    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = x_coord;
    if (!scene_bg.call643CF(sprite_anim.animSetCoordXAbi, 0x08059ABF)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = 0x180;
    _ = scene_bg.call643CF(sprite_anim.animSetCoordYAbi, 0x08059ACB);
}

pub fn sceneSpawnBattleTransitionRootAbi() callconv(.c) void {
    if (!abi.enter(0x0805A080)) return;
    if (!scene_bg.call643CF(state.init.stateResetSecondaryMenuBuffersAbi, 0x0805A087)) return;
    if (!scene_bg.call643CF(scene_hud.sceneResetAndFastSetUiTilesAbi, 0x0805A08B)) return;

    const p_f8 = abi.read32(0x0805A0F8);
    if ((1 & abi.read8(p_f8)) == 0) {
        abi.write16(abi.read32(0x0805A0FC), 0);
    }
    if (!scene_bg.call643CF(proc.fadeTargetMaskSetAbi, 0x0805A0A1)) return;
    if (!scene_bg.call643CF(scene_bg.sceneBuildTerrainHorizonBgAbi, 0x0805A0A5)) return;
    if (!scene_bg.call643CF(scene_bg.sceneLoadBackdropTilemapsAbi, 0x0805A0A9)) return;

    rt.r[0] = abi.read32(0x0805A100);
    rt.r[1] = 0;
    if (!scene_bg.call643CF(proc.procSpawnRootAbi, 0x0805A0B1)) return;

    abi.write16(abi.read32(0x0805A104), 0);
    abi.write16(abi.read32(0x0805A108), 0);
    if (!scene_bg.call643CF(scene_hud.sceneFadeOutAndInitBlendAbi, 0x0805A0BF)) return;
    if (!scene_bg.call643CF(scene_hud.sceneClearStateMaskBitAbi, 0x0805A0C3)) return;

    const mask = abi.read8(p_f8);
    if ((1 & mask) != 0 and (0x40 & mask) == 0) {
        const v1 = abi.read16(abi.read32(0x0805A114) +% (abi.read16(abi.read32(0x0805A118)) << 1));
        abi.write16(abi.read32(0x0805A10C), abi.read16(abi.read32(0x0805A110) +% (v1 << 1)));
    }
    _ = scene_bg.call643CF(proc.fadeTargetMaskSetAbi, 0x0805A0F1);
}

pub fn scenePlayBattleBgmOrWaitAbi() callconv(.c) void {
    if (!abi.enter(0x0805A3E8)) return;
    const side = rt.r[0] & 0xFFFF;
    const p_8c = abi.read32(0x0805A48C) +% (side *% 0x28);
    const lim1: i32 = @intCast(abi.read16(abi.read32(0x0805A490) +% (side << 1)) +% 1);
    if (@as(i32, abi.read8(p_8c +% 0x1B)) >= lim1) {
        const tbl_98 = abi.read32(0x0805A498);
        const s16 = side << 4;
        const a = (1 & abi.read8(p_8c +% 0x1A)) << 1;
        const b = (abi.read16(tbl_98 +% s16 +% 4) -% 1) << 2;
        const c = (abi.read16(tbl_98 +% s16 +% 2) *% 3) << 3;
        rt.r[0] = rt.sext16(abi.read16(abi.read32(0x0805A494) +% 0xC +% a +% b +% c));
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x0805A43F)) return;
        abi.write8(p_8c +% 0x1A, abi.read8(p_8c +% 0x1A) +% 1);
        abi.write8(p_8c +% 0x1B, 0);
    }

    const p_9c = abi.read32(0x0805A49C) +% (side *% 0x90);
    const lim2: i32 = @intCast(abi.read16(abi.read32(0x0805A4A0) +% (side << 1)) +% 1);
    if (@as(i32, abi.read8(p_9c +% 0x8D)) < lim2) return;

    const a2 = (1 & abi.read8(p_9c +% 0x8C)) << 1;
    rt.r[0] = rt.sext16(abi.read16(abi.read32(0x0805A4A4) +% 4 +% a2));
    if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x0805A47D)) return;
    abi.write8(p_9c +% 0x8C, abi.read8(p_9c +% 0x8C) +% 1);
    abi.write8(p_9c +% 0x8D, 0);
}

pub fn sceneInitSidePortraitAndBarsAbi() callconv(.c) void {
    if (!abi.enter(0x08053068)) return;
    const side = rt.r[0] & 0xFFFF;
    const p_ac = abi.read32(0x080531AC) +% (side << 4) +% 2;
    const tbl_b0 = abi.read32(0x080531B0);
    rt.r[0] = abi.read8(abi.read32(0x080531A8) +% side);
    rt.r[1] = abi.read16(p_ac);
    rt.r[2] = abi.read32(tbl_b0 +% (side << 3));
    rt.r[3] = abi.read32(tbl_b0 +% (side << 3) +% 4);
    if (!scene_bg.call643CF(ui.design_maps.uiDlgDesignCardStep62Abi, 0x08053091)) return;

    rt.r[0] = side;
    if (!scene_bg.call643CF(scene_bg.sceneSpawnTerrainFxAndFastSetAbi, 0x08053097)) return;

    const tbl_b4 = abi.read32(0x080531B4);
    const idx0 = abi.read16(p_ac);
    if (abi.read16(tbl_b4 +% (idx0 *% 20) +% 4) == 0) {
        const base_b8 = abi.read32(0x080531B8) +% (side *% 0xB4);
        var i: u32 = 0;
        while (i <= 4) : (i += 1) {
            if (abi.read8(base_b8 +% (i *% 36)) != 0) {
                rt.r[0] = side;
                rt.r[1] = i;
                if (!scene_bg.call643CF(scene_ui.battleScenePortraitFxSpawnAbi, 0x080530CB)) return;
            }
        }
        rt.r[0] = side;
        if (!scene_bg.call643CF(sceneDmaAutoCopyUnitTilesAbi, 0x080530DB)) return;
    }

    const idx1 = abi.read16(p_ac);
    if (abi.read16(tbl_b4 +% (idx1 *% 20) +% 4) != 1) return;

    const dispatch_table = .{
        .{ 0x06, ui.screens.uiDispatchU16Mask53368AAbi, 0x08053101 },
        .{ 0x13, scene_bg.sceneSpawnSideCoBackdropAbi, 0x08053117 },
        .{ 0x10, ui.screens.uiDispatchU16Mask53368BAbi, 0x0805312D },
        .{ 0x14, scene_ui.battleSceneLoadBackdropAndFxAbi, 0x08053143 },
        .{ 0x15, scene_bg.sceneSetupSideBackdropAndVramAbi, 0x08053159 },
        .{ 0x16, ui.dialogs.uiDlgCoPortraitSetup10Abi, 0x0805316F },
        .{ 0x17, scene_ui.battleSceneCoBarSubSpriteSetupAbi, 0x08053185 },
        .{ 0x11, ui.screens.uiSelectItemCopyAndDispatchAbi, 0x0805319B },
    };
    inline for (dispatch_table) |entry| {
        const cur_idx = abi.read16(p_ac);
        if (abi.read16(tbl_b4 +% (cur_idx *% 20)) == entry[0]) {
            rt.r[0] = side;
            if (!scene_bg.call643CF(entry[1], entry[2])) return;
        }
    }

    rt.r[0] = side;
    _ = scene_bg.call643CF(sceneDmaAutoCopyUnitTilesAbi, 0x080531A1);
}

pub fn sceneTickCombatantCardStepAbi() callconv(.c) void {
    if (!abi.enter(0x08053A08)) return;
    const side = rt.r[0] & 0xFFFF;
    const unit_idx = rt.r[1] & 0xFFFF;
    const slot_arg = rt.r[2] & 0xFFFF;

    const tbl_78 = abi.read32(0x08053B78);
    const unit_p = tbl_78 +% (side *% 0xB4) +% (unit_idx *% 36);
    if (abi.read8(unit_p) != 0) return;

    const tbl_7c = abi.read32(0x08053B7C);
    const p_7c = tbl_7c +% (side *% 10) +% (unit_idx << 1);
    const v20 = abi.read16(p_7c) +% abi.read16(unit_p +% 0x20);
    abi.write16(unit_p +% 0x20, @truncate(v20));
    if ((v20 & 0xF) == 1) {
        const v22 = (abi.read16(unit_p +% 0x22) +% 1) & 0xFFFF;
        abi.write16(unit_p +% 0x22, @truncate(v22));
        if (v22 == 3) {
            abi.write16(p_7c, 0);
            abi.write16(unit_p +% 0x20, 0xFF);
        }
        const v22_cur = abi.read16(unit_p +% 0x22);
        const dst_p = tbl_78 +% (side *% 0xB4) +% (v22_cur *% 36);
        const src_idx = abi.read16(abi.read32(0x08053B80) +% (side << 1));
        const src_p = tbl_78 +% (side *% 0xB4) +% (src_idx *% 36);
        const tbl_84 = abi.read32(0x08053B84);
        const off_84 = ((v22_cur << 1) +% (side *% 10)) << 1;
        abi.write16(dst_p +% 8, @truncate(abi.read16(src_p +% 8) +% abi.read16(tbl_84 +% off_84)));
        abi.write16(dst_p +% 0xA, @truncate(abi.read16(src_p +% 0xA) +% abi.read16(tbl_84 +% off_84 +% 2)));
    }

    const p_88 = abi.read32(0x08053B88) +% (side *% 10) +% (unit_idx << 1);
    if (abi.read16(p_88) != 0) {
        abi.write16(p_88, 0);
        abi.write16(p_7c, 1);
        abi.write16(unit_p +% 0x14, 0);

        const sp = rt.r[13] -% 0x10;
        rt.r[13] = sp;
        const tbl_8c = abi.read32(0x08053B8C);
        abi.write16(sp +% 0, @truncate(side));
        abi.write16(sp +% 2, @truncate(unit_idx));
        abi.write16(sp +% 4, abi.read16(tbl_8c +% (side << 2)));
        abi.write16(sp +% 6, abi.read16(tbl_8c +% (side << 2) +% 2));
        abi.write16(sp +% 8, 0);
        abi.write16(sp +% 0xA, 0);
        abi.write16(sp +% 0xC, 0x78);
        rt.r[0] = sp;
        const ok = scene_bg.call643CF(ui.screens.uiPopulateMenuGridHalfwordsAbi, 0x08053B33);
        rt.r[13] +%= 0x10;
        if (!ok) return;
    }

    if (abi.read16(unit_p +% 0x14) != abi.read16(unit_p +% 0x16)) return;
    const slot_s = rt.sext16(@truncate(slot_arg));
    if (@as(i32, @bitCast(slot_s)) == -1) return;

    rt.r[0] = slot_s;
    if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x08053B5D)) return;
    if ((rt.r[0] & 0xFF) != 0) {
        rt.r[0] = slot_s;
        _ = scene_bg.call643CF(proc.procSlotReleaseAbi, 0x08053B69);
    }
}

pub fn sceneDmaUnitSlice400AndAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08054520)) return;
    const sp_arg = rt.r[13] -% 8;
    rt.r[13] = sp_arg;
    defer rt.r[13] +%= 8;

    const slot_sext = rt.sext16(@truncate(rt.r[0]));
    const out_ptr = rt.r[1];
    rt.r[0] = slot_sext;
    rt.r[1] = sp_arg;
    if (!scene_bg.call643CF(sprite_anim.animReadVecPairAbi, 0x08054543)) return;

    const vec_low = abi.read16(sp_arg +% 4) & 0x3FF;
    const out_w4 = abi.read16(out_ptr +% 4);
    const diff = ((out_w4 -% vec_low) & abi.read32(0x0805458C)) & 0xFFFF;
    const slice_idx = diff >> 5;

    const tbl_90 = abi.read32(0x08054590);
    const slot_off = (slot_sext *% 3) << 5;
    const side = abi.read16(tbl_90 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_90 +% slot_off +% 0x34);

    const extra: u32 = if (slice_idx <= 0xA) 0 else 0x20;
    abi.write16(out_ptr +% 4, @truncate(vec_low +% extra +% (out_w4 & 0xFC00)));

    const prev_ptr = abi.read32(0x080545EC) +% 0x28 +% slot_off;
    if (diff == abi.read32(prev_ptr)) return;

    const unit_p = abi.read32(0x080545F0) +% (side *% 0xB4) +% (unit_idx *% 36);
    if (slot_sext != rt.sext16(abi.read16(unit_p +% 0x18))) return;

    abi.write32(prev_ptr, diff);
    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = slice_idx;
    if (slice_idx <= 0xA) {
        _ = scene_bg.call643CF(hw.dmaTileSlice400Abi, 0x080545FF);
    } else {
        _ = scene_bg.call643CF(ui.dialogs.uiDlgDmaPaletteUpload30Abi, 0x080545E9);
    }
}

pub fn sceneUpdateSideUnitFlipAndAnimAbi() callconv(.c) void {
    if (!abi.enter(0x080554E0)) return;
    const tbl_d8 = abi.read32(0x080556D8);
    const p_dc = abi.read32(0x080556DC);
    const p_e0 = abi.read32(0x080556E0);
    const p_e4 = abi.read32(0x080556E4);
    const slot_off = (rt.sext16(abi.read16(p_dc)) *% 3) << 5;
    abi.write32(tbl_d8 +% slot_off +% 0x30, abi.read16(p_e0));
    abi.write32(tbl_d8 +% slot_off +% 0x34, abi.read16(p_e4));

    rt.r[0] = abi.read16(p_e0);
    rt.r[1] = abi.read16(p_e4);
    rt.r[2] = rt.sext16(abi.read16(p_dc));
    if (!scene_bg.call643CF(scene_ui.battleScenePortraitOamUpdateAbi, 0x08055525)) return;

    const side = abi.read16(p_e0);
    const tbl_ec = abi.read32(0x080556EC);
    const s16 = side << 4;
    const r5_a = abi.read16(tbl_ec +% s16 +% 6);
    const r6_b = abi.read16(tbl_ec +% s16 +% 2);
    const r0_f0 = abi.read16(abi.read32(0x080556F0) +% (r6_b *% 20));
    const r12_ptr = abi.read32(abi.read32(0x080556E8) +% (((r5_a *% 0x18) +% r0_f0) << 2));

    var r6_dx: u32 = abi.read16(abi.read32(0x080556F4) +% (side << 2) +% (abi.read16(abi.read32(0x080556F8)) << 1));
    const mask_fc = abi.read8(abi.read32(0x080556FC));
    if ((1 & mask_fc) != 0 and (0x40 & mask_fc) == 0) r6_dx = 0;

    const tbl_700 = abi.read32(0x08055700);
    const u_idx = abi.read16(p_e4);
    const side2 = abi.read16(p_e0);
    const unit_p = tbl_700 +% (side2 *% 0xB4) +% (u_idx *% 36);
    const r5_ec = abi.read16(tbl_ec +% (side2 << 4) +% 0xA);
    const idx_12 = ((u_idx << 1) +% (side2 *% 10) +% (r5_ec *% 20)) << 1;

    abi.write16(unit_p +% 4, abi.read16(r12_ptr +% idx_12));
    const dx_i16: i16 = @bitCast(@as(u16, @truncate(r6_dx)));
    abi.write16(unit_p +% 8, @truncate(@as(u32, @bitCast(@as(i32, abi.read16(unit_p +% 4)) +% dx_i16))));
    abi.write16(unit_p +% 6, abi.read16(r12_ptr +% idx_12 +% 2));
    abi.write16(unit_p +% 0xA, abi.read16(unit_p +% 6));

    rt.r[0] = abi.read16(p_e0);
    rt.r[1] = abi.read16(p_e4);
    rt.r[2] = rt.sext16(abi.read16(abi.read32(0x08055704) +% (rt.r[0] << 1)));
    rt.r[3] = 0x32;
    if (!scene_bg.call643CF(sceneBindUnitAnimAndFlipAbi, 0x0805564D)) return;

    const s3 = abi.read16(p_e0);
    const p_08 = abi.read32(abi.read32(0x08055708) +% (s3 << 2));
    const p_0c = abi.read32(abi.read32(0x0805570C) +% (s3 << 2));
    const u_idx2 = abi.read16(p_e4);
    const unit_p2 = tbl_700 +% (s3 *% 0xB4) +% (u_idx2 *% 36);
    const x = rt.sext16(@truncate(abi.read16(unit_p2 +% 8) -% abi.read16(p_08)));
    const y = rt.sext16(@truncate(abi.read16(unit_p2 +% 0xA) -% abi.read16(p_0c)));
    rt.r[0] = rt.sext16(abi.read16(p_dc));
    rt.r[1] = x;
    rt.r[2] = y;
    if (!sprite_anim.updateSpriteAnimCall(0x08055695)) return;

    const s4 = abi.read16(p_e0);
    const s4_16 = s4 << 4;
    const r5_4 = abi.read16(tbl_ec +% s4_16 +% 4);
    const r6_2 = abi.read16(tbl_ec +% s4_16 +% 2);
    rt.r[0] = rt.sext16(abi.read16(p_dc));
    rt.r[1] = abi.read32(abi.read32(0x08055710) +% 8 +% (((r6_2 *% 9) +% (r5_4 *% 3)) << 2));
    _ = scene_bg.call643CF(sprite_anim.animSetField44Abi, 0x080556C9);
}

pub fn sceneTickUnitScrollAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x08055AE8)) return;
    const tbl_48 = abi.read32(0x08055C48);
    const p_4c = abi.read32(0x08055C4C);
    const slot_off = (rt.sext16(abi.read16(p_4c)) *% 3) << 5;
    const side = abi.read16(tbl_48 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_48 +% slot_off +% 0x34);
    const tbl_50 = abi.read32(0x08055C50);
    const unit_p = tbl_50 +% (side *% 0xB4) +% (unit_idx *% 36);
    const p_54 = abi.read32(0x08055C54) +% (side *% 10) +% (unit_idx << 1);

    abi.write16(unit_p +% 0x20, @truncate(abi.read16(unit_p +% 0x20) +% abi.read16(p_54)));
    if ((abi.read16(unit_p +% 0x20) & 0xF) == 1) {
        const v22 = (abi.read16(unit_p +% 0x22) +% 1) & 0xFFFF;
        abi.write16(unit_p +% 0x22, @truncate(v22));
        if (v22 == 3) {
            abi.write16(p_54, 0);
            abi.write16(unit_p +% 0x20, 0xFF);
        }
        const v22_cur = abi.read16(unit_p +% 0x22);
        const dst_p = tbl_50 +% (side *% 0xB4) +% (v22_cur *% 36);
        const src_idx = abi.read16(abi.read32(0x08055C58) +% (side << 1));
        const src_p = tbl_50 +% (side *% 0xB4) +% (src_idx *% 36);
        const tbl_5c = abi.read32(0x08055C5C);
        const off_5c = ((side *% 10) +% (v22_cur << 1)) << 1;
        abi.write16(dst_p +% 8, @truncate(abi.read16(src_p +% 8) +% abi.read16(tbl_5c +% off_5c)));
        abi.write16(dst_p +% 0xA, @truncate(abi.read16(src_p +% 0xA) +% abi.read16(tbl_5c +% off_5c +% 2)));
        rt.r[0] = side;
        if (!scene_bg.call643CF(sceneSpawnCueAndEffectSlotAbi, 0x08055BB9)) return;
    }

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!scene_bg.call643CF(scene_hud.sceneClearBattleWindowTileRowAbi, 0x08055BC1)) return;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_4c));
    if (!scene_bg.call643CF(sceneApplyScrollDeltaOamAbi, 0x08055BCF)) return;
    const scroll_ret = rt.r[0];

    const sp10 = abi.read32(abi.read32(0x08055C60) +% (side << 2));
    const r5_unit = tbl_50 +% (side *% 0xB4) +% (unit_idx *% 36);
    const r0_shift: i32 = @as(i32, @as(i16, @bitCast(@as(u16, @truncate(scroll_ret))))) << 1;
    const idx_64 = @as(u32, @bitCast(r0_shift +% @as(i32, @intCast(side *% 12))));
    abi.write16(r5_unit +% 8, @truncate(abi.read16(r5_unit +% 8) +% abi.read16(abi.read32(0x08055C64) +% idx_64)));

    const idx_68 = abi.read16(abi.read32(0x08055C6C) +% (side << 2) +% 2) << 1;
    abi.write16(r5_unit +% 0xA, @truncate(abi.read16(r5_unit +% 0xA) -% abi.read16(abi.read32(0x08055C68) +% idx_68)));

    const idx_su = ((side *% 5) +% unit_idx) << 1;
    const p_70 = abi.read32(0x08055C70) +% idx_su;
    if (abi.read16(p_70) != 0) {
        rt.r[0] = 0x23;
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x08055C7B)) return;
        abi.write16(p_70, 0);
        abi.write16(abi.read32(0x08055CF4) +% idx_su, 1);
        abi.write16(r5_unit +% 0x14, 0);

        const sp = rt.r[13] -% 0x10;
        rt.r[13] = sp;
        const tbl_f8 = abi.read32(0x08055CF8);
        abi.write16(sp +% 0, @truncate(side));
        abi.write16(sp +% 2, @truncate(unit_idx));
        abi.write16(sp +% 4, abi.read16(tbl_f8 +% (side << 2)));
        abi.write16(sp +% 6, abi.read16(tbl_f8 +% (side << 2) +% 2));
        abi.write16(sp +% 8, 0x20);
        abi.write16(sp +% 0xA, 0x10);
        abi.write16(sp +% 0xC, 0x64);
        rt.r[0] = sp;
        const ok = scene_bg.call643CF(ui.screens.uiPopulateMenuGridHalfwordsAbi, 0x08055CBB);
        rt.r[13] +%= 0x10;
        if (!ok) return;
    } else if (abi.read16(r5_unit +% 0x20) == 0) {
        rt.r[0] = side;
        rt.r[1] = unit_idx;
        rt.r[2] = rt.sext16(abi.read16(p_4c));
        if (!scene_bg.call643CF(sceneSetAnimationDoneFlagAbi, 0x08055C45)) return;
    }

    const r2_unit = abi.read32(0x08055D00) +% (side *% 0xB4) +% (unit_idx *% 36);
    rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08055CFC)));
    rt.r[1] = rt.sext16(abi.read16(r2_unit +% 8));
    rt.r[2] = rt.sext16(@truncate(abi.read16(r2_unit +% 0xA) -% abi.read16(sp10)));
    _ = scene_bg.call643CF(sprite_anim.animSetProcSlotPosAbi, 0x08055CE5);
}

pub fn sceneUpdatePrimaryUnitPosAbi() callconv(.c) void {
    if (!abi.enter(0x080560FC)) return;
    const sp = rt.r[13] -% 8;
    rt.r[13] = sp;
    defer rt.r[13] +%= 8;

    const p_e8 = abi.read32(0x080562E8);
    rt.r[0] = rt.sext16(abi.read16(p_e8));
    rt.r[1] = sp;
    if (!scene_bg.call643CF(sprite_anim.animReadVecPairAbi, 0x08056115)) return;

    const tbl_ec = abi.read32(0x080562EC);
    const p_f0 = abi.read32(0x080562F0);
    const p_f4 = abi.read32(0x080562F4);
    const v_f0 = abi.read16(p_f0);
    const v_f4 = abi.read16(p_f4);
    const slot_off = (rt.sext16(abi.read16(p_e8)) *% 3) << 5;
    abi.write32(tbl_ec +% slot_off +% 0x28, v_f0 << 3);
    abi.write32(tbl_ec +% slot_off +% 0x2C, 0);
    abi.write32(tbl_ec +% slot_off +% 0x30, v_f4);
    abi.write32(tbl_ec +% slot_off +% 0x34, v_f0);

    const flip_bit: u8 = @truncate(((v_f4 ^ 1) & 1) << 4);
    abi.write8(sp +% 3, (abi.read8(sp +% 3) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0x11)))))) | flip_bit);
    const pal = abi.read16(abi.read32(0x080562F8) +% ((v_f4 *% 3) << 1));
    abi.write8(sp +% 5, (abi.read8(sp +% 5) & 0xF) | @as(u8, @truncate(pal << 4)));
    const w4_masked = abi.read16(sp +% 4) & @as(u16, @truncate(abi.read32(0x08056300)));
    abi.write16(sp +% 4, @truncate(w4_masked | ((v_f4 << 8) & abi.read32(0x080562FC))));
    const b5_new: u8 = (abi.read8(sp +% 5) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0xD)))))) | 8;
    abi.write8(sp +% 5, b5_new);
    abi.write16(abi.read32(0x08056304), @truncate((@as(u32, b5_new) << 28) >> 30));

    rt.r[0] = rt.sext16(abi.read16(p_e8));
    rt.r[1] = abi.read32(sp);
    rt.r[2] = abi.read32(sp +% 4);
    if (!scene_bg.call643CF(sprite_anim.animSetVecPairAbi, 0x080561D3)) return;

    const tbl_08 = abi.read32(0x08056308);
    const tbl_0c = abi.read32(0x0805630C);
    const tbl_10 = abi.read32(0x08056310);
    const side = abi.read16(p_f4);
    const s16 = side << 4;
    const r5_a = abi.read16(tbl_0c +% s16 +% 6);
    const r3_b = abi.read16(tbl_0c +% s16 +% 2);
    const r0_10 = abi.read16(tbl_10 +% (r3_b *% 20));
    const r7_ptr = abi.read32(tbl_08 +% (((r5_a *% 0x18) +% r0_10) << 2));

    var r4_dx: u32 = abi.read16(abi.read32(0x08056314) +% (side << 2) +% (abi.read16(abi.read32(0x08056318)) << 1));
    const mask_1c = abi.read8(abi.read32(0x0805631C));
    if ((1 & mask_1c) != 0 and (0x40 & mask_1c) == 0) r4_dx = 0;

    const tbl_20 = abi.read32(0x08056320);
    const u_idx = abi.read16(p_f0);
    const s_val = abi.read16(p_f4);
    const unit_p = tbl_20 +% (s_val *% 0xB4) +% (u_idx *% 36);
    const idx_4 = ((s_val *% 5) +% u_idx) << 2;
    abi.write16(unit_p +% 4, abi.read16(r7_ptr +% idx_4));
    const dx_i16: i16 = @bitCast(@as(u16, @truncate(r4_dx)));
    abi.write16(unit_p +% 8, @truncate(@as(u32, @bitCast(@as(i32, abi.read16(unit_p +% 4)) +% dx_i16))));
    abi.write16(unit_p +% 6, abi.read16(r7_ptr +% idx_4 +% 2));
    abi.write16(unit_p +% 0xA, abi.read16(unit_p +% 6));

    rt.r[0] = s_val;
    rt.r[1] = u_idx;
    rt.r[2] = 0;
    rt.r[3] = 0x32;
    if (!scene_bg.call643CF(sceneBindUnitAnimAndFlipAbi, 0x080562B1)) return;

    const u_idx2 = abi.read16(p_f0);
    const s_val2 = abi.read16(p_f4);
    const unit_p2 = tbl_20 +% (s_val2 *% 0xB4) +% (u_idx2 *% 36);
    const x = rt.sext16(@truncate(@as(u32, @bitCast(@as(i32, abi.read16(unit_p2 +% 8)) +% dx_i16))));
    const y = rt.sext16(abi.read16(unit_p2 +% 0xA));
    rt.r[0] = rt.sext16(abi.read16(p_e8));
    rt.r[1] = x;
    rt.r[2] = y;
    _ = sprite_anim.updateSpriteAnimCall(0x080562DB);
}

pub fn sceneTickPrimaryUnitRecoilAbi() callconv(.c) void {
    if (!abi.enter(0x08056324)) return;
    const tbl_8c = abi.read32(0x0805648C);
    const p_90 = abi.read32(0x08056490);
    const slot_off = (rt.sext16(abi.read16(p_90)) *% 3) << 5;
    const side = abi.read16(tbl_8c +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_8c +% slot_off +% 0x34);
    const tbl_94 = abi.read32(0x08056494);
    const unit_p = tbl_94 +% (side *% 0xB4) +% (unit_idx *% 36);
    const p_98 = abi.read32(0x08056498) +% (side *% 10) +% (unit_idx << 1);

    abi.write16(unit_p +% 0x20, @truncate(abi.read16(unit_p +% 0x20) +% abi.read16(p_98)));
    if ((abi.read16(unit_p +% 0x20) & 0xF) == 1) {
        const v22 = (abi.read16(unit_p +% 0x22) +% 1) & 0xFFFF;
        abi.write16(unit_p +% 0x22, @truncate(if (v22 == 5) 0 else v22));
        const v22_cur = abi.read16(unit_p +% 0x22);
        const dst_p = tbl_94 +% (side *% 0xB4) +% (v22_cur *% 36);
        const src_idx = abi.read16(abi.read32(0x0805649C) +% (side << 1));
        const src_p = tbl_94 +% (side *% 0xB4) +% (src_idx *% 36);
        const tbl_a0 = abi.read32(0x080564A0);
        const off_a0 = ((side *% 10) +% (v22_cur << 1)) << 1;
        abi.write16(dst_p +% 8, @truncate(abi.read16(src_p +% 8) +% abi.read16(tbl_a0 +% off_a0)));
        abi.write16(dst_p +% 0xA, @truncate(abi.read16(src_p +% 0xA) +% abi.read16(tbl_a0 +% off_a0 +% 2)));
        rt.r[0] = side;
        rt.r[1] = v22_cur;
        if (!scene_bg.call643CF(sceneSpawnCueAndEffectSlotAbi, 0x080563ED)) return;
    }

    const tbl_a4 = abi.read32(0x080564A4);
    const p_a4_s = tbl_a4 +% (side *% 40);
    const r3_18 = abi.read16(p_a4_s +% 0x18);
    const r6_val = (abi.read16(tbl_a4 +% (side *% 40) +% (r3_18 << 1) +% 0x1E) +% (r3_18 *% 5)) & 0xFFFF;

    if (abi.read16(abi.read32(0x080564A8)) == r6_val) {
        if (abi.read16(tbl_a4 +% (side *% 40) +% (r3_18 << 1) +% 0xC) != 0xFF) {
            rt.r[0] = side;
            rt.r[1] = r3_18;
            if (!scene_bg.call643CF(sceneSpawnGaugeEffectSlotAbi, 0x08056435)) return;

            const u_e = tbl_94 +% (side *% 0xB4) +% (unit_idx *% 36);
            abi.write16(u_e +% 0x1E, abi.read16(u_e +% 0x1E) +% 1);
            const tbl_b0 = abi.read32(0x080564B0);
            const s16 = side << 4;
            const a = (1 & abi.read8(p_a4_s +% 0x1A)) << 1;
            const b = (abi.read16(tbl_b0 +% s16 +% 4) -% 1) << 2;
            const c = (abi.read16(tbl_b0 +% s16 +% 2) *% 3) << 3;
            rt.r[0] = rt.sext16(abi.read16(abi.read32(0x080564AC) +% 0xC +% a +% b +% c));
            if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x08056481)) return;
            abi.write8(p_a4_s +% 0x1A, abi.read8(p_a4_s +% 0x1A) +% 1);
            return;
        }

        const u_88 = abi.read32(0x08056588) +% (side *% 0xB4);
        const r1_18 = rt.sext16(abi.read16(u_88 +% 0x18));
        if (@as(i32, @bitCast(r1_18)) == -1) {
            const p_90_s = abi.read32(0x08056590) +% (side *% 40);
            abi.write16(p_90_s +% 0x18, abi.read16(p_90_s +% 0x18) +% 1);
        } else {
            rt.r[0] = r1_18;
            if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x080564CF)) return;
            if ((rt.r[0] & 0xFF) == 0) return;

            rt.r[0] = rt.sext16(abi.read16(u_88 +% 0x18));
            rt.r[1] = abi.read32(abi.read32(0x0805658C) +% (side << 5) +% 4);
            _ = scene_bg.call643CF(sprite_anim.animResetTimerAndScriptAbi, 0x080564E7);
            return;
        }
    }

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!scene_bg.call643CF(scene_hud.sceneClearBattleWindowTileRowAbi, 0x080564FF)) return;

    const p_94 = abi.read32(0x08056594);
    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_94));
    if (!scene_bg.call643CF(sceneApplyScrollDeltaOamAbi, 0x0805650F)) return;
    const scroll_ret = rt.r[0];

    const r6_98 = abi.read32(abi.read32(0x08056598) +% (side << 2));
    const r4_unit = abi.read32(0x08056588) +% (side *% 0xB4) +% (unit_idx *% 36);
    const r0_shift: i32 = @as(i32, @as(i16, @bitCast(@as(u16, @truncate(scroll_ret))))) << 1;
    const idx_9c = @as(u32, @bitCast(r0_shift +% @as(i32, @intCast(side *% 12))));
    abi.write16(r4_unit +% 8, @truncate(abi.read16(r4_unit +% 8) +% abi.read16(abi.read32(0x0805659C) +% idx_9c)));

    const idx_a0 = abi.read16(abi.read32(0x080565A4) +% (side << 2) +% 2) << 1;
    abi.write16(r4_unit +% 0xA, @truncate(abi.read16(r4_unit +% 0xA) -% abi.read16(abi.read32(0x080565A0) +% idx_a0)));

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_94));
    if (!scene_bg.call643CF(sceneTriggerUnitHitSfxAbi, 0x0805655F)) return;

    rt.r[0] = rt.sext16(abi.read16(p_94));
    rt.r[1] = rt.sext16(abi.read16(r4_unit +% 8));
    rt.r[2] = rt.sext16(@truncate(abi.read16(r4_unit +% 0xA) -% abi.read16(r6_98)));
    _ = sprite_anim.updateSpriteAnimCall(0x08056577);
}

pub fn sceneUpdateSecondaryUnitPosAbi() callconv(.c) void {
    if (!abi.enter(0x080565A8)) return;
    const sp = rt.r[13] -% 8;
    rt.r[13] = sp;
    defer rt.r[13] +%= 8;

    const p_e8 = abi.read32(0x080567E8);
    rt.r[0] = rt.sext16(abi.read16(p_e8));
    rt.r[1] = sp;
    if (!scene_bg.call643CF(sprite_anim.animReadVecPairAbi, 0x080565C3)) return;

    const tbl_ec = abi.read32(0x080567EC);
    const p_f0 = abi.read32(0x080567F0);
    const p_f4 = abi.read32(0x080567F4);
    const v_f0 = abi.read16(p_f0);
    const v_f4 = abi.read16(p_f4);
    const slot_off = (rt.sext16(abi.read16(p_e8)) *% 3) << 5;
    abi.write32(tbl_ec +% slot_off +% 0x28, v_f0 << 3);
    abi.write32(tbl_ec +% slot_off +% 0x30, v_f4);
    abi.write32(tbl_ec +% slot_off +% 0x34, v_f0);

    const flip_bit: u8 = @truncate(((v_f4 ^ 1) & 1) << 4);
    abi.write8(sp +% 3, (abi.read8(sp +% 3) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0x11)))))) | flip_bit);
    const pal = abi.read16(abi.read32(0x080567F8) +% ((v_f4 *% 3) << 1));
    abi.write8(sp +% 5, (abi.read8(sp +% 5) & 0xF) | @as(u8, @truncate(pal << 4)));
    const w4_masked = abi.read16(sp +% 4) & @as(u16, @truncate(abi.read32(0x08056800)));
    abi.write16(sp +% 4, @truncate(w4_masked | ((v_f4 << 8) & abi.read32(0x080567FC))));
    const p_08 = abi.read32(0x08056808);
    const v_08 = abi.read16(p_08);
    const idx_04 = (((v_08 ^ v_f4) & 0xFFFF) << 1);
    const b5_bits: u8 = @truncate((abi.read16(abi.read32(0x08056804) +% idx_04) & 3) << 2);
    abi.write8(sp +% 5, (abi.read8(sp +% 5) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0xD)))))) | b5_bits);

    rt.r[0] = rt.sext16(abi.read16(p_e8));
    rt.r[1] = abi.read32(sp);
    rt.r[2] = abi.read32(sp +% 4);
    if (!scene_bg.call643CF(sprite_anim.animSetVecPairAbi, 0x08056683)) return;

    const tbl_0c = abi.read32(0x0805680C);
    const tbl_10 = abi.read32(0x08056810);
    const tbl_14 = abi.read32(0x08056814);
    const side = abi.read16(p_f4);
    const s16 = side << 4;
    const r5_a = abi.read16(tbl_10 +% s16 +% 6);
    const r6_b = abi.read16(tbl_10 +% s16 +% 2);
    const r0_14 = abi.read16(tbl_14 +% (r6_b *% 20));
    const r12_ptr = abi.read32(tbl_0c +% (((r5_a *% 0x18) +% r0_14) << 2));

    var r6_dx: u32 = abi.read16(abi.read32(0x08056818) +% (side << 2) +% (abi.read16(p_08) << 1));
    const mask_1c = abi.read8(abi.read32(0x0805681C));
    if ((1 & mask_1c) != 0 and (0x40 & mask_1c) == 0) r6_dx = 0;

    const tbl_20 = abi.read32(0x08056820);
    const u_idx = abi.read16(p_f0);
    const s_val = abi.read16(p_f4);
    const unit_p = tbl_20 +% (s_val *% 0xB4) +% (u_idx *% 36);
    const v_ec = abi.read16(tbl_10 +% (s_val << 4) +% 0xA);
    const idx_12 = ((u_idx << 1) +% (s_val *% 10) +% (v_ec *% 20)) << 1;
    abi.write16(unit_p +% 4, abi.read16(r12_ptr +% idx_12));
    const dx_i16: i16 = @bitCast(@as(u16, @truncate(r6_dx)));
    abi.write16(unit_p +% 8, @truncate(@as(u32, @bitCast(@as(i32, abi.read16(unit_p +% 4)) +% dx_i16))));
    abi.write16(unit_p +% 6, abi.read16(r12_ptr +% idx_12 +% 2));
    abi.write16(unit_p +% 0xA, abi.read16(unit_p +% 6));

    rt.r[0] = s_val;
    rt.r[1] = u_idx;
    rt.r[2] = rt.sext16(abi.read16(abi.read32(0x08056824) +% (s_val << 1)));
    rt.r[3] = 0x32;
    if (!scene_bg.call643CF(sceneBindUnitAnimAndFlipAbi, 0x080567AF)) return;

    const u_idx2 = abi.read16(p_f0);
    const s_val2 = abi.read16(p_f4);
    const unit_p2 = tbl_20 +% (s_val2 *% 0xB4) +% (u_idx2 *% 36);
    rt.r[0] = rt.sext16(abi.read16(p_e8));
    rt.r[1] = rt.sext16(abi.read16(unit_p2 +% 8));
    rt.r[2] = rt.sext16(abi.read16(unit_p2 +% 0xA));
    _ = sprite_anim.updateSpriteAnimCall(0x080567D7);
}

pub fn sceneTickSecondaryUnitRecoilAbi() callconv(.c) void {
    if (!abi.enter(0x08056828)) return;
    const tbl_70 = abi.read32(0x08056970);
    const p_74 = abi.read32(0x08056974);
    const slot_off = (rt.sext16(abi.read16(p_74)) *% 3) << 5;
    const side = abi.read16(tbl_70 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_70 +% slot_off +% 0x34);

    if (!scene_bg.call643CF(sprite_anim.animQueryProcSlotStateAbi, 0x08056859)) return;
    const q_state = rt.r[0] & 0xFFFF;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!scene_bg.call643CF(scene_hud.sceneClearBattleWindowTileRowAbi, 0x08056867)) return;

    if (q_state == 2) {
        const p_78 = abi.read32(0x08056978) +% (side << 5) +% 0x14;
        const v_26 = abi.read16(tbl_70 +% slot_off +% 0x26);
        const p_7c = abi.read32(0x0805697C) +% (v_26 *% 0x4C) +% 4;
        if (abi.read32(p_78) != abi.read32(p_7c)) {
            const u_80 = abi.read32(0x08056980) +% (side *% 0xB4) +% (unit_idx *% 36);
            const r1_18 = rt.sext16(abi.read16(u_80 +% 0x18));
            if (@as(i32, @bitCast(r1_18)) != -1) {
                rt.r[0] = r1_18;
                if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x080568BD)) return;
                if ((rt.r[0] & 0xFF) != 0) {
                    rt.r[0] = rt.sext16(abi.read16(u_80 +% 0x18));
                    rt.r[1] = abi.read32(abi.read32(0x08056978) +% (side << 5) +% 4);
                    if (!scene_bg.call643CF(sprite_anim.animResetTimerAndScriptAbi, 0x080568D3)) return;
                }
            }
        }
    }

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_74));
    if (!scene_bg.call643CF(sceneSyncSideOamPositionAbi, 0x080568E3)) return;
    const sync_ret = rt.r[0] & 0xFFFF;

    const r9_84 = abi.read32(abi.read32(0x08056984) +% (side << 2));
    rt.r[0] = rt.sext16(abi.read16(p_74));
    if (!scene_bg.call643CF(sprite_anim.animConsumeProcSlotStateAbi, 0x080568FD)) return;

    const tbl_80 = abi.read32(0x08056980);
    const r4_unit = tbl_80 +% (side *% 0xB4) +% (unit_idx *% 36);
    const dx_idx = (sync_ret << 1) +% (side *% 12);
    abi.write16(r4_unit +% 8, @truncate(abi.read16(r4_unit +% 8) +% abi.read16(abi.read32(0x08056988) +% dx_idx)));
    const dy_idx = abi.read16(abi.read32(0x08056990) +% (side << 2) +% 2) << 1;
    abi.write16(r4_unit +% 0xA, @truncate(abi.read16(r4_unit +% 0xA) -% abi.read16(abi.read32(0x0805698C) +% dy_idx)));

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    rt.r[2] = rt.sext16(abi.read16(p_74));
    if (!scene_bg.call643CF(sceneSetAnimationDoneFlagAbi, 0x08056947)) return;

    rt.r[0] = rt.sext16(abi.read16(p_74));
    rt.r[1] = rt.sext16(abi.read16(r4_unit +% 8));
    rt.r[2] = rt.sext16(@truncate(abi.read16(r4_unit +% 0xA) -% abi.read16(r9_84)));
    _ = sprite_anim.updateSpriteAnimCall(0x08056961);
}

pub fn sceneTickWeaponFlashStepAbi() callconv(.c) void {
    if (!abi.enter(0x0805716C)) return;
    const tbl_bc = abi.read32(0x080572BC);
    const p_c0 = abi.read32(0x080572C0);
    const slot_off = (rt.sext16(abi.read16(p_c0)) *% 3) << 5;
    const side = abi.read16(tbl_bc +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_bc +% slot_off +% 0x34);

    if (!scene_bg.call643CF(sprite_anim.animConsumeProcSlotStateAbi, 0x0805719D)) return;
    const state_val = rt.r[0] & 0xFFFF;

    rt.r[0] = side;
    rt.r[1] = unit_idx;
    if (!scene_bg.call643CF(scene_hud.sceneClearBattleWindowTileRowAbi, 0x080571AB)) return;

    const idx_su = ((side *% 5) +% unit_idx) << 1;
    const p_c4 = abi.read32(0x080572C4) +% idx_su;
    const p_c8 = abi.read32(0x080572C8) +% idx_su;
    const sum = (abi.read16(p_c4) +% abi.read16(p_c8)) & 0xFFFF;
    abi.write16(p_c4, @truncate(sum));
    if (sum == 6) {
        abi.write16(p_c4, 0);
        abi.write16(p_c8, 0);
    }

    const sp4 = abi.read32(abi.read32(0x080572CC) +% (side << 2));
    const sp8 = abi.read32(abi.read32(0x080572D0) +% (side << 2));

    if (state_val == 0x1C) {
        const p_d8 = abi.read32(0x080572D8) +% ((side *% 5) << 3);
        const tbl_dc = abi.read32(0x080572DC);
        const s16 = side << 4;
        const a = (1 & abi.read8(p_d8 +% 0x1A)) << 1;
        const b = (abi.read16(tbl_dc +% s16 +% 4) -% 1) << 2;
        const c = (abi.read16(tbl_dc +% s16 +% 2) *% 3) << 3;
        rt.r[0] = rt.sext16(abi.read16(abi.read32(0x080572D4) +% 0xC +% a +% b +% c));
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x08057223)) return;
        abi.write8(p_d8 +% 0x1A, abi.read8(p_d8 +% 0x1A) +% 1);
    } else if (state_val == 3) {
        const p_e0 = abi.read32(0x080572E0);
        abi.write16(p_e0, abi.read16(p_e0) +% 1);
    }

    const tbl_e4 = abi.read32(0x080572E4);
    const val_c4 = abi.read16(p_c4);
    const s24 = (side *% 3) << 3;
    const p_dx = tbl_e4 +% (val_c4 << 2) +% s24;
    const p_y1 = tbl_e4 +% (((val_c4 << 1) +% 1) << 1) +% s24;
    const idx_ec = abi.read16(abi.read32(0x080572EC) +% (side << 2) +% 2) << 1;
    const dy = (abi.read16(p_y1) -% abi.read16(abi.read32(0x080572E8) +% idx_ec)) & 0xFFFF;

    const unit_p = abi.read32(0x080572F0) +% (side *% 0xB4) +% (unit_idx *% 36);
    const new_x = abi.read16(unit_p +% 8) +% abi.read16(p_dx);
    const new_y = abi.read16(unit_p +% 0xA) +% dy;
    abi.write16(unit_p +% 8, @truncate(new_x));
    abi.write16(unit_p +% 0xA, @truncate(new_y));

    rt.r[0] = rt.sext16(abi.read16(p_c0));
    rt.r[1] = rt.sext16(@truncate(new_x -% abi.read16(sp4)));
    rt.r[2] = rt.sext16(@truncate(new_y -% abi.read16(sp8)));
    _ = scene_bg.call643CF(sprite_anim.animSetProcSlotPosAbi, 0x080572AB);
}

pub fn sceneStepHpGaugeScrollAAbi() callconv(.c) void {
    if (!abi.enter(0x0805763C)) return;
    const sp = rt.r[13] -% 0xC;
    rt.r[13] = sp;
    defer rt.r[13] +%= 0xC;

    const p_84 = abi.read32(0x08057884);
    rt.r[0] = rt.sext16(abi.read16(p_84));
    rt.r[1] = sp;
    if (!scene_bg.call643CF(sprite_anim.animReadVecPairAbi, 0x08057657)) return;

    const tbl_88 = abi.read32(0x08057888);
    const p_8c = abi.read32(0x0805788C);
    const p_90 = abi.read32(0x08057890);
    const v_8c = abi.read16(p_8c);
    const v_90 = abi.read16(p_90);
    const slot_off = (rt.sext16(abi.read16(p_84)) *% 3) << 5;
    abi.write32(tbl_88 +% slot_off +% 0x2C, 0);
    abi.write32(tbl_88 +% slot_off +% 0x30, v_8c);
    abi.write32(tbl_88 +% slot_off +% 0x34, v_90);

    abi.write8(sp +% 3, (abi.read8(sp +% 3) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0x11)))))) | @as(u8, @truncate(((v_8c ^ 1) & 1) << 4)));
    abi.write8(sp +% 5, (abi.read8(sp +% 5) & 0xF) | 0x80);
    const mask_98 = abi.read16(abi.read32(0x08057894) +% (v_8c *% 0x58)) & abi.read32(0x08057898);
    abi.write16(sp +% 4, @truncate((abi.read16(sp +% 4) & abi.read32(0x0805789C)) | mask_98));
    abi.write8(sp +% 1, abi.read8(sp +% 1) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0xD))))));

    const tbl_a0 = abi.read32(0x080578A0);
    const tbl_a4 = abi.read32(0x080578A4);
    const r1_idx = abi.read16(tbl_a4 +% (v_8c << 4) +% 2);
    const r0_val = abi.read16(tbl_a0 +% (r1_idx *% 20) +% 2);
    if (r0_val == 2 and (r1_idx == 0x17 or r1_idx == 0x11)) {
        if (!scene_bg.call643CF(hw.clearWindowShadows, 0x0805770F)) return;
        const p_a8 = abi.read32(0x080578A8);
        abi.write8(p_a8, (abi.read8(p_a8) & 0x3F) | 0x40);
        abi.write8(p_a8 +% 1, abi.read8(p_a8 +% 1) | 0x1C);
        abi.write16(abi.read32(0x080578AC), 0xF);
        abi.write16(abi.read32(0x080578B0), 0xA);
        abi.write8(sp +% 1, abi.read8(sp +% 1) | 4);
    }

    abi.write8(sp +% 5, abi.read8(sp +% 5) | 0xC);
    rt.r[0] = rt.sext16(abi.read16(p_84));
    rt.r[1] = abi.read32(sp);
    rt.r[2] = abi.read32(sp +% 4);
    if (!scene_bg.call643CF(sprite_anim.animSetVecPairAbi, 0x08057759)) return;

    const v_8c_2 = abi.read16(p_8c);
    const r0_18 = abi.read16(abi.read32(0x080578B8) +% (v_8c_2 *% 40) +% 0x18);
    const r3_sh = r0_18 << 3;
    const tbl_bc = abi.read32(0x080578BC);
    const r6_bc = abi.read16(tbl_bc +% (v_8c_2 << 4));
    const r2_off = (v_8c_2 << 1) +% r3_sh +% (r6_bc *% 40);
    const tbl_b4 = abi.read32(0x080578B4);
    const r7_dx_u16 = abi.read16(tbl_b4 +% r2_off);
    const dx_s: i16 = if (v_8c_2 == 0) @bitCast(r7_dx_u16) else -%@as(i16, @bitCast(r7_dx_u16));
    const r5_dy_s: i16 = @bitCast(abi.read16(tbl_b4 +% r3_sh +% (r6_bc *% 40) +% 4));

    const v_90_2 = abi.read16(p_90);
    const r3_c0 = (v_90_2 << 1) +% (v_8c_2 *% 0x58);
    const tbl_c0 = abi.read32(0x080578C0);
    const unit_p = abi.read32(0x080578C4) +% (v_8c_2 *% 0xB4) +% (v_90_2 *% 36);
    const idx_a0 = abi.read16(tbl_a0 +% (r6_bc << 2));
    const tbl_c8 = abi.read32(0x080578C8);
    const r6_1 = abi.read16(tbl_c8 +% (idx_a0 << 1));
    const tbl_cc = abi.read32(0x080578CC);
    const x_val = @as(i16, @bitCast(@as(u16, @truncate(abi.read16(unit_p +% 8) +% abi.read16(tbl_cc +% (r6_1 *% 36) +% 8))))) +% dx_s;
    abi.write16(tbl_c0 +% r3_c0, @bitCast(x_val));

    const r4_y_ptr = (v_90_2 << 1) +% (v_8c_2 *% 0x58) +% abi.read32(0x08057894) +% 0x3A;
    const r3_c8_2 = abi.read16(tbl_c8 +% (abi.read16(tbl_a0 +% (abi.read16(tbl_bc +% (v_8c_2 << 4)) << 2)) << 1));
    const y_val = @as(i16, @bitCast(@as(u16, @truncate(abi.read16(unit_p +% 0xA) +% abi.read16(tbl_cc +% (r3_c8_2 *% 36) +% 0x10))))) +% r5_dy_s;
    abi.write16(r4_y_ptr, @bitCast(y_val));

    rt.r[0] = v_8c_2;
    rt.r[1] = rt.sext16(abi.read16(p_84));
    rt.r[2] = rt.sext16(@bitCast(x_val));
    rt.r[3] = rt.sext16(@bitCast(y_val));
    _ = scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x08057873);
}

pub fn sceneStepHpGaugeScrollBAbi() callconv(.c) void {
    if (!abi.enter(0x080578D0)) return;
    const sp = rt.r[13] -% 0x18;
    rt.r[13] = sp;
    defer rt.r[13] +%= 0x18;

    const tbl_18 = abi.read32(0x08057A18);
    const p_1c = abi.read32(0x08057A1C);
    const slot_off = (rt.sext16(abi.read16(p_1c)) *% 3) << 5;
    const side = abi.read16(tbl_18 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_18 +% slot_off +% 0x34);
    const p_20 = abi.read32(0x08057A20);
    abi.write16(p_20 +% 0, @truncate(side));
    abi.write16(p_20 +% 2, @truncate(unit_idx));

    const cnt_ptr = tbl_18 +% slot_off +% 0x2C;
    const cnt: i32 = @bitCast(abi.read32(cnt_ptr) +% 1);
    abi.write32(cnt_ptr, @bitCast(cnt));

    const tbl_24 = abi.read32(0x08057A24);
    const r9_24 = tbl_24 +% (side *% 0x58);
    const limit: i32 = @intCast(abi.read16(r9_24 +% 0x16));
    if (cnt <= limit) return;

    rt.r[0] = rt.sext16(abi.read16(p_1c));
    rt.r[1] = sp;
    if (!scene_bg.call643CF(sprite_anim.animReadVecPairAbi, 0x0805796D)) return;

    abi.write8(sp +% 5, abi.read8(sp +% 5) | 0xC);
    rt.r[0] = rt.sext16(abi.read16(p_1c));
    rt.r[1] = abi.read32(sp);
    rt.r[2] = abi.read32(sp +% 4);
    if (!scene_bg.call643CF(sprite_anim.animSetVecPairAbi, 0x08057983)) return;

    const r2_su = (unit_idx << 1) +% (side *% 0x58);
    const p_26 = tbl_24 +% r2_su +% 0x26;
    const v26 = abi.read16(p_26) +% abi.read16(tbl_24 +% r2_su +% 0x30);
    abi.write16(p_26, @truncate(v26));

    const r6_ptr = tbl_24 +% r2_su +% abi.read32(0x08057A28);
    const d6: i32 = @as(i16, @bitCast(@as(u16, @truncate(v26)))) >> 8;
    const x_val: i16 = @truncate(@as(i32, abi.read16(r6_ptr)) +% d6);
    abi.write16(r6_ptr, @bitCast(x_val));

    const p_44 = tbl_24 +% r2_su +% 0x44;
    const v44 = abi.read16(p_44) +% abi.read16(tbl_24 +% r2_su +% 0x4E);
    abi.write16(p_44, @truncate(v44));

    const r4_ptr = tbl_24 +% r2_su +% 0x3A;
    const d4: i32 = @as(i16, @bitCast(@as(u16, @truncate(v44)))) >> 8;
    const y_val: i16 = @truncate(@as(i32, abi.read16(r4_ptr)) +% d4);
    abi.write16(r4_ptr, @bitCast(y_val));

    rt.r[0] = side;
    rt.r[1] = rt.sext16(abi.read16(p_1c));
    rt.r[2] = rt.sext16(@bitCast(x_val));
    rt.r[3] = rt.sext16(@bitCast(y_val));
    if (!scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x080579E7)) return;

    const cur_x: i32 = @bitCast(rt.sext16(@bitCast(x_val)));
    const cur_y: i32 = @bitCast(rt.sext16(@bitCast(y_val)));
    if (side == 0) {
        if (cur_x >= @as(i32, @intCast(abi.read16(tbl_24 +% 0x18))) or cur_y >= @as(i32, @intCast(abi.read16(tbl_24 +% 0x1A)))) {
            rt.r[0] = 0;
            rt.r[1] = unit_idx;
            rt.r[2] = rt.sext16(abi.read16(p_1c));
            _ = scene_bg.call643CF(sceneReleaseActiveGaugeSlotAbi, 0x08057A17);
        }
    } else {
        if (cur_x <= @as(i32, @intCast(abi.read16(r9_24 +% 0x18))) or cur_y >= @as(i32, @intCast(abi.read16(r9_24 +% 0x1A)))) {
            rt.r[0] = side;
            rt.r[1] = unit_idx;
            rt.r[2] = rt.sext16(abi.read16(p_1c));
            _ = scene_bg.call643CF(sceneReleaseActiveGaugeSlotAbi, 0x08057A53);
        }
    }
}

pub fn sceneResetGaugeTimerAndAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08058A60)) return;
    const tbl_00 = abi.read32(0x08058B00);
    const p_04 = abi.read32(0x08058B04);
    const slot_off = (rt.sext16(abi.read16(p_04)) *% 3) << 5;
    const side = abi.read16(tbl_00 +% slot_off +% 0x30);
    const unit_idx = abi.read16(tbl_00 +% slot_off +% 0x34);

    const unit_p = abi.read32(0x08058B08) +% (side *% 0xB4) +% (unit_idx *% 36);
    rt.r[0] = side;
    rt.r[2] = rt.sext16(abi.read16(unit_p +% 8));
    rt.r[3] = rt.sext16(abi.read16(unit_p +% 0xA));
    if (!scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x08058AA1)) return;

    const tbl_0c = abi.read32(0x08058B0C);
    const p_flag = tbl_0c +% (side *% 36) +% (unit_idx << 1) +% 0xC;
    if (abi.read16(p_flag) != 1) return;

    const slot_sext = rt.sext16(abi.read16(p_04));
    if (@as(i32, @bitCast(slot_sext)) != -1) {
        rt.r[0] = slot_sext;
        if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x08058ACD)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            rt.r[0] = rt.sext16(abi.read16(p_04));
            rt.r[1] = abi.read32(tbl_0c +% (side *% 36) +% 0x1C);
            if (!scene_bg.call643CF(sprite_anim.animResetTimerAndScriptAbi, 0x08058AE3)) return;
        }
    }
    abi.write16(p_flag, 0);
}

pub fn sceneSpawnProjectileSpriteAAbi() callconv(.c) void {
    if (!abi.enter(0x08058B10)) return;
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(0x08058C50) +% (side << 2), 1);
    abi.write16(abi.read32(abi.read32(0x08058C54) +% (side << 2)), 0);
    abi.write16(abi.read32(0x08058C58), @truncate(side));
    abi.write16(abi.read32(0x08058C5C), @truncate(slot));

    const r0_60 = abi.read16(abi.read32(0x08058C60) +% (side *% 10) +% (slot << 1));
    const r4_val = ((r0_60 *% 7) +% 6) & 0xFF;
    const tbl_68 = abi.read32(0x08058C68);
    const s_6c = side *% 0x6C;
    const r1_2e = abi.read16(tbl_68 +% s_6c +% 0x2E);
    const r3_off = (r1_2e << 2) +% s_6c;

    const sp_arg = rt.r[13] -% 4;
    rt.r[13] = sp_arg;
    abi.write32(sp_arg, r4_val);
    rt.r[0] = abi.read32(0x08058C64);
    rt.r[1] = 1;
    rt.r[2] = abi.read32(tbl_68 +% r3_off +% 0x44);
    rt.r[3] = abi.read32(tbl_68 +% r3_off +% 0x58);
    const ok = scene_bg.call643CF(proc.procAnimSlotSpawnAbi, 0x08058B8F);
    rt.r[13] +%= 4;
    if (!ok) return;

    const p_oam = tbl_68 +% s_6c +% (slot << 1) +% 0x24;
    abi.write16(p_oam, @truncate(@as(u32, @bitCast(rt.sext8(@truncate(rt.r[0]))))));

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = 1;
    if (!scene_bg.call643CF(sprite_anim.animSetVFlipBitAbi, 0x08058BA5)) return;

    rt.r[0] = side;
    rt.r[1] = 0x10;
    if (!scene_bg.call643CF(scenePlayCueAndFadeAudioAbi, 0x08058BAD)) return;

    const r4_x = rt.sext16(abi.read16(abi.read32(0x08058C6C) +% (side << 1)));
    rt.r[0] = rt.sext16(abi.read16(p_oam));
    if (!scene_bg.call643CF(proc.procOamPalettePriorityBindAbi, 0x08058BBD)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    if (!scene_bg.call643CF(sprite_anim.animHideOamAbi, 0x08058BC5)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = r4_x;
    if (!scene_bg.call643CF(sprite_anim.animSetCoordXAbi, 0x08058BD3)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = 0x180;
    if (!scene_bg.call643CF(sprite_anim.animSetCoordYAbi, 0x08058BDF)) return;

    const r6_unit = abi.read32(0x08058C70) +% (side *% 0xB4) +% (slot *% 36);
    if (abi.read8(r6_unit +% 1) == 1) {
        abi.write8(r6_unit +% 0, 1);
        const tbl_78 = abi.read32(0x08058C78);
        const s16 = side << 4;
        const r5_4 = abi.read16(tbl_78 +% s16 +% 4);
        const r2_2 = abi.read16(tbl_78 +% s16 +% 2);
        const r5_7c = abi.read16(abi.read32(0x08058C7C) +% (r2_2 *% 20));
        rt.r[0] = side;
        rt.r[1] = slot;
        rt.r[2] = 0;
        rt.r[3] = abi.read32(abi.read32(0x08058C74) +% 4 +% (((r5_7c *% 9) +% (r5_4 *% 3)) << 2));
        if (!scene_bg.call643CF(math.callViaR3, 0x08058C33)) return;
    }

    if (abi.read8(r6_unit +% 1) == 0) {
        rt.r[0] = side;
        rt.r[1] = slot;
        _ = scene_bg.call643CF(sceneActivateSpriteAndResetTimerAbi, 0x08058C41);
    }
}

pub fn sceneSpawnProjectileSpriteBAbi() callconv(.c) void {
    if (!abi.enter(0x08058E64)) return;
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(0x08058F64) +% (side << 2), 1);
    abi.write16(abi.read32(abi.read32(0x08058F68) +% (side << 2)), 0);
    abi.write16(abi.read32(0x08058F6C), @truncate(side));
    abi.write16(abi.read32(0x08058F70), @truncate(slot));

    const r0_74 = abi.read16(abi.read32(0x08058F74) +% (side *% 10) +% (slot << 1));
    const r4_val = ((r0_74 *% 7) +% 6) & 0xFF;
    const tbl_7c = abi.read32(0x08058F7C);
    const s_6c = side *% 0x6C;
    const r1_2e = abi.read16(tbl_7c +% s_6c +% 0x2E);
    const r3_off = (r1_2e << 2) +% s_6c;

    const sp_arg = rt.r[13] -% 4;
    rt.r[13] = sp_arg;
    abi.write32(sp_arg, r4_val);
    rt.r[0] = abi.read32(0x08058F78);
    rt.r[1] = 1;
    rt.r[2] = abi.read32(tbl_7c +% r3_off +% 0x44);
    rt.r[3] = abi.read32(tbl_7c +% r3_off +% 0x58);
    const ok = scene_bg.call643CF(proc.procAnimSlotSpawnAbi, 0x08058EE3);
    rt.r[13] +%= 4;
    if (!ok) return;

    const p_oam = tbl_7c +% s_6c +% (slot << 1) +% 0x24;
    abi.write16(p_oam, @truncate(@as(u32, @bitCast(rt.sext8(@truncate(rt.r[0]))))));

    rt.r[0] = side;
    rt.r[1] = 0x10;
    if (!scene_bg.call643CF(scenePlayCueAndFadeAudioAbi, 0x08058EF7)) return;

    const r4_x = rt.sext16(abi.read16(abi.read32(0x08058F80) +% (side << 1)));
    rt.r[0] = rt.sext16(abi.read16(p_oam));
    if (!scene_bg.call643CF(proc.procOamPalettePriorityBindAbi, 0x08058F07)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    if (!scene_bg.call643CF(sprite_anim.animHideOamAbi, 0x08058F0F)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = r4_x;
    if (!scene_bg.call643CF(sprite_anim.animSetCoordXAbi, 0x08058F1D)) return;

    rt.r[0] = rt.sext16(abi.read16(p_oam));
    rt.r[1] = 0x100;
    if (!scene_bg.call643CF(sprite_anim.animSetCoordYAbi, 0x08058F29)) return;

    const tbl_84 = abi.read32(0x08058F84);
    const tbl_88 = abi.read32(0x08058F88);
    const s16 = side << 4;
    const r6_2 = abi.read16(tbl_88 +% s16 +% 2);
    if (abi.read16(tbl_84 +% (r6_2 *% 20) +% 4) == 1) {
        if (slot == abi.read16(abi.read32(0x08058F8C) +% (side << 1)) and abi.read16(tbl_88 +% s16 +% 0xC) == 0) {
            rt.r[0] = side;
            rt.r[1] = slot;
            _ = scene_bg.call643CF(sceneActivateSpriteAndResetTimerAbi, 0x08058F61);
        }
        return;
    }

    const r1_unit = abi.read32(0x08058FB0) +% (side *% 0xB4) +% (slot *% 36);
    const b1 = abi.read8(r1_unit +% 1);
    if (b1 == 1) {
        abi.write8(r1_unit +% 0, 1);
    } else if (b1 == 0) {
        rt.r[0] = side;
        rt.r[1] = slot;
        _ = scene_bg.call643CF(sceneActivateSpriteAndResetTimerAbi, 0x08058FC1);
    }
}

pub fn sceneActivateEffectSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08059748)) return;
    const side = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const tbl_a0 = abi.read32(0x080597A0);
    const tbl_a4 = abi.read32(0x080597A4);
    const r7_idx = abi.read16(tbl_a4 +% (side << 4) +% 2);
    const r3_p = tbl_a0 +% (r7_idx *% 20);

    if (abi.read16(r3_p +% 4) == 0) {
        const r4_unit = abi.read32(0x080597A8) +% (side *% 0xB4) +% (slot *% 36);
        if (abi.read8(r4_unit +% 1) != 0) return;

        if (abi.read16(r3_p) > 1) {
            const p_e8 = abi.read32(0x080597E8);
            abi.write16(p_e8 +% 0, @truncate(side));
            abi.write16(p_e8 +% 2, @truncate(slot));
            abi.write8(r4_unit +% 0, 0);
            const r1_18 = rt.sext16(abi.read16(r4_unit +% 0x18));
            if (@as(i32, @bitCast(r1_18)) == -1) return;
            rt.r[0] = r1_18;
            if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x080597C9)) return;
            if ((rt.r[0] & 0xFF) == 0) return;

            rt.r[0] = rt.sext16(abi.read16(r4_unit +% 0x18));
            rt.r[1] = abi.read32(abi.read32(0x080597EC) +% (side << 5) +% 0x14);
            if (!scene_bg.call643CF(sprite_anim.animResetTimerAndScriptAbi, 0x080597E1)) return;
            abi.write16(r4_unit +% 0x18, @truncate(abi.read32(0x080597F0)));
        } else {
            abi.write16(r4_unit +% 0x1C, 1);
            abi.write8(r4_unit +% 0, 0);
        }
        return;
    }

    const tbl_98 = abi.read32(0x08059898);
    const s_6c = side *% 0x6C;
    const r0_98 = abi.read16(tbl_98 +% s_6c);
    const tbl_9c = abi.read32(0x0805989C);
    if (abi.read16(tbl_98 +% s_6c +% ((r0_98 +% 1) << 1) +% 2) == 0xFF) {
        var k: u32 = 0;
        while (k <= 4) : (k += 1) {
            const p = tbl_9c +% (side *% 0xB4) +% (k *% 36);
            abi.write8(p +% 0, abi.read8(p +% 1));
        }
        abi.write16(tbl_a4 +% (side << 4) +% 0xA, abi.read16(tbl_a4 +% (side << 4) +% 0xC));
    }

    const r4_unit = tbl_9c +% (side *% 0xB4) +% (slot *% 36);
    if (abi.read8(r4_unit +% 1) != 0) return;
    abi.write8(r4_unit +% 0, 0);
    const r1_18 = rt.sext16(abi.read16(r4_unit +% 0x18));
    if (@as(i32, @bitCast(r1_18)) == -1) return;
    rt.r[0] = r1_18;
    if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x08059875)) return;
    if ((rt.r[0] & 0xFF) == 0) return;

    rt.r[0] = rt.sext16(abi.read16(r4_unit +% 0x18));
    rt.r[1] = abi.read32(abi.read32(0x080598A0) +% (side << 5) +% 0x14);
    _ = scene_bg.call643CF(sprite_anim.animResetTimerAndScriptAbi, 0x0805988D);
}

pub fn sceneDispatchSideGraphicsCopyAbi() callconv(.c) void {
    if (!abi.enter(0x08052828)) return;
    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const tbl_c4 = abi.read32(0x080528C4);
    const r6_val = abi.read8(tbl_c4 +% (a0 *% 24));
    const r5_val = abi.read8(tbl_c4 +% (a1 *% 24));
    const tbl_c8 = abi.read32(0x080528C8);

    var idx_i: u32 = 0;
    while (idx_i <= 1) : (idx_i += 1) {
        const p = tbl_c8 +% (idx_i << 4);
        abi.write16(p +% 0xA, 0);
        abi.write16(p +% 0xC, 0);
        abi.write16(p +% 0x0, 1);
        abi.write16(p +% 0x8, 0);
        abi.write16(p +% 0xE, 0);
    }

    const mode_cc = abi.read16(abi.read32(0x080528CC));
    var r12_val: u32 = 0;
    if (mode_cc == 0) {
        r12_val = ((r6_val *% 3) +% r5_val) << 1;
    } else if (mode_cc == 1) {
        r12_val = ((((@as(u32, r5_val) *% 3) +% r6_val) << 17) +% (0x90 << 13)) >> 16;
    }

    const mask_d0 = abi.read8(abi.read32(0x080528D0));
    if ((1 & mask_d0) == 0) {
        const tbl_a8 = abi.read32(0x080529A8);
        abi.write32(tbl_c8 +% 4, abi.read32(tbl_a8 +% (r12_val << 2)));
        abi.write32(tbl_c8 +% 0x14, abi.read32(tbl_a8 +% ((r12_val +% 1) << 2)));
    } else {
        const v4 = if ((0x10 & mask_d0) != 0)
            abi.read32(abi.read32(0x080528D4) +% (r12_val << 2))
        else
            abi.read32(0x080528F8);
        abi.write32(tbl_c8 +% 4, v4);
        const v14 = if ((0x20 & mask_d0) != 0)
            abi.read32(abi.read32(0x080528FC) +% ((r12_val +% 1) << 2))
        else
            abi.read32(0x08052904);
        abi.write32(tbl_c8 +% 0x14, v14);
    }

    rt.r[0] = 0;
    rt.r[1] = r6_val;
    if (!scene_bg.call643CF(scene_bg.sceneCopySideTileBufferAbi, 0x08052929)) return;
    rt.r[0] = 1;
    rt.r[1] = r5_val;
    if (!scene_bg.call643CF(scene_bg.sceneCopySideTileBufferAbi, 0x08052931)) return;

    const tbl_ac = abi.read32(0x080529AC);
    const tbl_b0 = abi.read32(0x080529B0);
    const tbl_b4 = abi.read32(0x080529B4);
    const v_b8 = abi.read32(0x080529B8);
    const va = abi.read16(tbl_ac +% (abi.read16(tbl_b0 +% 2) *% 20));
    const vb = abi.read16(tbl_ac +% (abi.read16(tbl_b0 +% 0x12) *% 20));
    if (va == 9 or va == 0xA or va == 0xE) abi.write32(tbl_b4 +% 4, v_b8);
    if (vb == 9 or vb == 0xA or vb == 0xE) abi.write32(tbl_b4 +% 0x14, v_b8);
}

pub fn sceneTickGaugeDrainAndBlendAbi() callconv(.c) void {
    if (!abi.enter(0x08058380)) return;
    const sp = rt.r[13] -% 8;
    rt.r[13] = sp;
    defer rt.r[13] +%= 8;

    const p_f4 = abi.read32(0x080585F4);
    rt.r[0] = rt.sext16(abi.read16(p_f4));
    rt.r[1] = sp;
    if (!scene_bg.call643CF(sprite_anim.animReadVecPairAbi, 0x0805839B)) return;

    const tbl_f8 = abi.read32(0x080585F8);
    const p_fc = abi.read32(0x080585FC);
    const v_fc = abi.read16(p_fc);
    const s_90 = v_fc *% 0x90;
    const v16 = abi.read16(tbl_f8 +% s_90 +% 0x16);
    abi.write16(tbl_f8 +% s_90 +% ((v16 -% 1) << 1) +% 0x80, 0);

    rt.r[0] = abi.read16(abi.read32(0x08058600) +% 2);
    rt.r[1] = abi.read16(abi.read32(0x08058604) +% 2);
    if (!math.divUnsigned32Call(0x080583D3)) return;
    abi.write16(tbl_f8 +% s_90 +% 0x8A, @truncate(rt.r[0]));

    const tbl_08 = abi.read32(0x08058608);
    const slot_off = (rt.sext16(abi.read16(p_f4)) *% 3) << 5;
    const v_fc_2 = abi.read16(p_fc);
    abi.write32(tbl_08 +% slot_off +% 0x28, 0);
    abi.write32(tbl_08 +% slot_off +% 0x30, v_fc_2);
    abi.write32(tbl_08 +% slot_off +% 0x34, abi.read16(tbl_f8 +% (v_fc_2 *% 0x90) +% 0x16) -% 1);

    const v_10 = abi.read16(abi.read32(0x08058610));
    const v_14 = abi.read16(abi.read32(0x08058614));
    const v_fc_3 = abi.read16(p_fc);
    const r2_bits = (abi.read16(abi.read32(0x0805860C) +% ((((v_fc_3 +% (v_10 << 1)) ^ v_14) & 0xFFFF) << 1)) & 3) << 2;
    const b5 = (abi.read8(sp +% 5) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0xD)))))) | @as(u8, @truncate(r2_bits)) | 0xC;
    abi.write8(sp +% 3, (abi.read8(sp +% 3) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0x11)))))) | @as(u8, @truncate((1 & v_fc_3) << 4)));
    abi.write8(sp +% 5, (b5 & 0xF) | 0x80);

    const opp = v_fc_3 ^ 1;
    const mask_1c = abi.read16(abi.read32(0x08058618) +% (opp *% 0x58)) & abi.read32(0x0805861C);
    abi.write16(sp +% 4, @truncate((abi.read16(sp +% 4) & abi.read32(0x08058620)) | mask_1c));

    const tbl_24 = abi.read32(0x08058624);
    const r6_24 = abi.read16(tbl_24 +% (opp << 4) +% 2);
    if (((r6_24 -% 0xE) & 0xFFFF) > 1) {
        const idx_28 = 1 & abi.read8(tbl_f8 +% (v_fc_3 *% 0x90) +% 0x8C);
        rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08058628) +% (idx_28 << 1)));
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x080584C9)) return;
    }

    const tbl_2c = abi.read32(0x0805862C);
    if (abi.read16(tbl_2c +% (r6_24 *% 20) +% 2) == 2 and (r6_24 == 0x17 or r6_24 == 0x11)) {
        if (!scene_bg.call643CF(hw.clearWindowShadows, 0x080584F1)) return;
        const p_30 = abi.read32(0x08058630);
        abi.write8(p_30, (abi.read8(p_30) & 0x3F) | 0x40);
        abi.write8(p_30 +% 1, abi.read8(p_30 +% 1) | 0x1C);
        abi.write16(abi.read32(0x08058634), 0xF);
        abi.write16(abi.read32(0x08058638), 0xA);
        abi.write8(sp +% 1, (abi.read8(sp +% 1) & @as(u8, @truncate(@as(u32, @bitCast(@as(i32, -0xD)))))) | 4);
    }

    rt.r[0] = rt.sext16(abi.read16(p_f4));
    rt.r[1] = abi.read32(sp);
    rt.r[2] = abi.read32(sp +% 4);
    if (!scene_bg.call643CF(sprite_anim.animSetVecPairAbi, 0x08058533)) return;

    const v_fc_4 = abi.read16(p_fc);
    const opp2 = 1 ^ v_fc_4;
    const r6_24_2 = abi.read16(tbl_24 +% (opp2 << 4) +% 2);
    const r0_2c = abi.read16(tbl_2c +% (r6_24_2 *% 20));
    const r3_40 = abi.read16(abi.read32(0x08058640) +% (r0_2c << 1));
    const p_3c = abi.read32(0x0805863C) +% (r3_40 *% 36);
    const dx_raw = abi.read16(p_3c +% 0x16);
    const dx_s: i16 = if (v_fc_4 == 0) -%@as(i16, @bitCast(dx_raw)) else @bitCast(dx_raw);
    const dy_s: i16 = @bitCast(abi.read16(p_3c +% 0x1C));
    const r12_v = abi.read16(tbl_2c +% (r6_24_2 *% 20) +% 4);
    const r4_unit_idx = abi.read16(abi.read32(0x080586F8));
    const r6_side = abi.read16(p_fc);

    var out_x: i16 = undefined;
    var out_y: i16 = undefined;
    if (r12_v == 0) {
        const u_644 = abi.read32(0x08058644) +% (r6_side *% 0xB4) +% (r4_unit_idx *% 36);
        out_x = @as(i16, @bitCast(abi.read16(u_644 +% 8))) +% dx_s;
        const p_f8_s = tbl_f8 +% (r6_side *% 0x90);
        const r3_18 = abi.read16(p_f8_s +% 0x18);
        const d_64c: i16 = @bitCast(abi.read16(abi.read32(0x0805864C) +% (r3_18 << 3) +% 4));
        out_y = @as(i16, @bitCast(abi.read16(u_644 +% 0xA))) +% d_64c +% dy_s;
        abi.write16(p_f8_s +% 0x18, if (r3_18 +% 1 == 3) 0 else @truncate(r3_18 +% 1));
    } else {
        const u_6f4 = abi.read32(0x080586F4) +% (r6_side *% 0xB4) +% (r4_unit_idx *% 36);
        out_x = @as(i16, @bitCast(abi.read16(u_6f4 +% 8))) +% dx_s;
        const p_700 = abi.read32(0x08058700) +% (r6_side *% 0x90);
        const v_16_b = abi.read16(p_700 +% 0x16);
        const d_6fc: i16 = @bitCast(abi.read16(abi.read32(0x080586FC) +% ((v_16_b -% 1) << 1)));
        out_y = @as(i16, @bitCast(abi.read16(u_6f4 +% 0xA))) +% dy_s +% d_6fc;
        abi.write16(p_700 +% 0x18, abi.read16(p_700 +% 0x18) +% 1);
    }

    const p_704 = abi.read32(0x08058704);
    const s_cur = abi.read16(p_704);
    const s_90_cur = s_cur *% 0x90;
    const slot_2 = (abi.read16(tbl_f8 +% s_90_cur +% 0x16) -% 1) << 1;
    abi.write16(tbl_f8 +% s_90_cur +% slot_2 +% 0x44, @bitCast(out_x));
    abi.write16(tbl_f8 +% s_90_cur +% slot_2 +% 0x4E, @bitCast(out_y));

    rt.r[0] = s_cur;
    rt.r[1] = rt.sext16(abi.read16(abi.read32(0x08058708)));
    rt.r[2] = rt.sext16(@bitCast(out_x));
    rt.r[3] = rt.sext16(@bitCast(out_y));
    _ = scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x080586E5);
}

pub fn sceneSpawnGaugeSubEffectSlotAbi() callconv(.c) void {
    if (!abi.enter(0x080575DE)) return;
    const r4 = rt.r[4];
    const r5 = rt.r[5];
    const r6 = rt.r[6];
    const r7 = rt.r[7];
    rt.r[2] = abi.read32(r5 +% r6 +% 0x4);
    rt.r[3] = abi.read32(r5 +% r6 +% 0x8);
    abi.write32(rt.r[13], r4 & 0xFF);
    rt.r[1] = 0x1;
    if (!scene_bg.call643CF(proc.procAnimSlotSpawnAbi, 0x080575F9)) return;
    const ret_sext: u32 = @bitCast(@as(i32, @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))))));
    abi.write16(r7 +% r5 +% r6 +% 0xC, @truncate(ret_sext));
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneBindUnitAnimAndFlipAbi() callconv(.c) void {
    if (!abi.enter(0x08052C3C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 0x10;
    const r4 = rt.r[0] & 0xFFFF;
    const r5 = rt.r[1] & 0xFFFF;
    var r2 = rt.r[2] & 0xFFFF;
    var r3 = rt.r[3] & 0xFFFF;
    if (r4 == abi.read16(abi.read32(0x08052C90))) {
        const flags = abi.read8(abi.read32(0x08052C94));
        if ((flags & 0x1) != 0 and (flags & 0x40) == 0) {
            r2 = 0;
            r3 = 0;
        }
        const sp = rt.r[13];
        abi.write16(sp +% 0x0, @truncate(r4));
        abi.write16(sp +% 0x2, @truncate(r5));
        abi.write16(sp +% 0x4, @truncate(r2));
        abi.write16(sp +% 0x6, 0);
        abi.write16(sp +% 0x8, 0);
        abi.write16(sp +% 0xA, 0);
        abi.write16(sp +% 0xC, @truncate(r3));
        if (!scene_bg.call643CF(ui.screens.uiPopulateMenuGridHalfwordsAbi, 0x08052C87)) return;
    }
    rt.r[13] +%= 0x10;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneDmaAutoCopyUnitTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08053004)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r3 = rt.r[0] & 0xFFFF;
    const r2 = abi.read32(0x08053044);
    const r0_tbl = abi.read32(0x08053048);
    const r4 = abi.read16((r3 << 4) +% (r0_tbl +% 0x2));
    if (abi.read16((r4 *% 20) +% r2 +% 0x12) == 0) {
        rt.r[1] = ((r3 << 29) >> 16) +% abi.read32(0x08053050);
        rt.r[0] = abi.read32((r3 << 5) +% (abi.read32(0x0805304C) +% 0x18));
        rt.r[2] = 0x80 << 6;
        if (!dma.copyAutoAbiCall(0x0805303F)) return;
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneSetAnimationDoneFlagAbi() callconv(.c) void {
    if (!abi.enter(0x08055D04)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5 = rt.r[0] & 0xFFFF;
    const r4 = rt.r[1] & 0xFFFF;
    const r2_sext: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[2]))))));
    const base = abi.read32(0x08055D54) +% 0x28;
    const counter_addr = ((r2_sext *% 3) << 5) +% base;
    const next_val = abi.read32(counter_addr) +% 1;
    abi.write32(counter_addr, if (next_val == 0x90) 0 else next_val);
    const idx = abi.read32(counter_addr) << 1;
    const delta = rt.sext16(abi.read16(abi.read32(0x08055D58) +% idx));
    const dst_addr = ((r4 *% 36) +% (r5 *% 0xB4)) +% abi.read32(0x08055D5C);
    abi.write16(dst_addr +% 0xA, @truncate(abi.read16(dst_addr +% 0xA) +% delta));
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn scenePlayCueAndFadeAudioAbi() callconv(.c) void {
    if (!abi.enter(0x0805743C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[8];
    abi.pushRegs(&.{7});
    const r0 = rt.r[0] & 0xFFFF;
    const r6 = rt.r[1] & 0xFFFF;
    const tbl_r8 = abi.read32(0x08057488);
    rt.r[8] = tbl_r8;
    const tbl_r2 = abi.read32(0x0805748C);
    const r4 = r0 *% 0x6C;
    const r5 = r4 +% tbl_r2;
    const r7 = tbl_r2 +% 0x30;
    const slot_idx = abi.read16(r5 +% 0x2E);
    const cue = abi.read16(tbl_r8 +% (abi.read16((slot_idx << 1) +% r4 +% r7) << 1));
    if (cue != 0xFF) {
        rt.r[0] = 0x3B;
        if (!scene_bg.call643CF(sound.m4aMPlayFadeOutTemporarilyAbi, 0x08057497)) return;
        rt.r[0] = 0x3C;
        if (!scene_bg.call643CF(sound.m4aMPlayFadeOutTemporarilyAbi, 0x0805749D)) return;
        const slot_idx2 = abi.read16(r5 +% 0x2E);
        rt.r[0] = rt.sext16(abi.read16(tbl_r8 +% (abi.read16((slot_idx2 << 1) +% r4 +% r7) << 1)));
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x080574B3)) return;
    } else {
        rt.r[0] = 0x3B;
        if (!scene_bg.call643CF(sound.m4aMPlayFadeOutTemporarilyAbi, 0x08057477)) return;
        rt.r[0] = 0x3C;
        if (!scene_bg.call643CF(sound.m4aMPlayFadeOutTemporarilyAbi, 0x0805747D)) return;
        rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(r6))))));
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x08057485)) return;
    }
    abi.popRegsSeq(&.{3});
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneStepGaugeSpriteAnimAbi() callconv(.c) void {
    if (!abi.enter(0x080574BC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const r0 = rt.r[0] & 0xFFFF;
    const r6 = rt.r[1] & 0xFFFF;
    const r5 = rt.r[2] & 0xFFFF;
    const r3_in = rt.r[3] & 0xFFFF;
    const r3_ptr = abi.read32(abi.read32(0x0805752C) +% (r0 << 2));
    const r4_ptr = abi.read32(abi.read32(0x08057530) +% (r0 << 2));
    var r3_val = abi.read16(r3_ptr);
    const r7 = abi.read16((r0 << 4) +% (abi.read32(0x08057538) +% 0x2));
    const r1_ptr = ((r7 *% 5) << 2) +% abi.read32(0x08057534);
    if (abi.read16(r1_ptr +% 0x8) == 3 or abi.read16(r1_ptr +% 0x2) == 2) {
        r3_val = 0;
    }
    rt.r[0] = rt.sext16(@truncate(r6));
    rt.r[1] = rt.sext16(@truncate(rt.sext16(@truncate(r5)) -% rt.sext16(@truncate(r3_val))));
    rt.r[2] = rt.sext16(@truncate(r3_in -% abi.read16(r4_ptr)));
    rt.r[3] = r3_in;
    if (!sprite_anim.updateSpriteAnimCall(0x08057527)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneReleaseActiveGaugeSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08057A64)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r3 = rt.r[0] & 0xFFFF;
    const r1 = rt.r[1] & 0xFFFF;
    const r4 = rt.r[2] & 0xFFFF;
    const val1A = abi.read16(((r1 *% 36) +% (r3 *% 0xB4)) +% abi.read32(0x08057A98) +% 0x1A);
    if (val1A == 0) {
        const is_match = (r3 == abi.read16(abi.read32(0x08057A9C)));
        const flag_addr = if (is_match) abi.read32(0x08057AA0) else abi.read32(0x08057AD4);
        const mask: u8 = if (is_match) 0x1 else 0x8;
        abi.write8(flag_addr, abi.read8(flag_addr) | mask);
    }
    const slot = rt.sext16(@truncate(r4));
    if (slot != @as(u32, @bitCast(@as(i32, -1)))) {
        rt.r[0] = slot;
        if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x08057AC1)) return;
        if ((rt.r[0] << 24) != 0) {
            rt.r[0] = slot;
            if (!scene_bg.call643CF(proc.procSlotReleaseAbi, 0x08057ACD)) return;
        }
    }
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneConsumeGaugeStatePairAbi() callconv(.c) void {
    if (!abi.enter(0x08058328)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5 = rt.r[0] & 0xFFFF;
    const r4 = rt.r[1] & 0xFFFF;
    rt.r[0] = rt.sext16(@truncate(rt.r[2]));
    if (!scene_bg.call643CF(sprite_anim.animConsumeProcSlotStateAbi, 0x0805833D)) return;
    if ((rt.r[0] & 0xFFFF) == 1) {
        const val1A = abi.read16(((r4 *% 36) +% (r5 *% 0xB4)) +% abi.read32(0x08058374) +% 0x1A);
        if (val1A == 0 and r5 == abi.read16(abi.read32(0x08058378))) {
            const p = abi.read32(0x0805837C);
            abi.write8(p, abi.read8(p) | 0x40);
        }
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneReleaseSecondaryGaugeSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0805884C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r4 = rt.r[0] & 0xFFFF;
    const r1 = rt.r[1] & 0xFFFF;
    const r5 = rt.r[2] & 0xFFFF;
    const val1A = abi.read16(((r1 *% 36) +% ((r4 ^ 1) *% 0xB4)) +% abi.read32(0x080588AC) +% 0x1A);
    if (val1A == 0 and r4 != abi.read16(abi.read32(0x080588B0))) {
        const p = abi.read32(0x080588B4);
        abi.write8(p, abi.read8(p) | 0x40);
    }
    const slot = rt.sext16(@truncate(r5));
    if (slot != @as(u32, @bitCast(@as(i32, -1)))) {
        rt.r[0] = slot;
        if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x0805889B)) return;
        if ((rt.r[0] << 24) != 0) {
            rt.r[0] = slot;
            if (!scene_bg.call643CF(proc.procSlotReleaseAbi, 0x080588A7)) return;
        }
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneActivateSpriteAndResetTimerAbi() callconv(.c) void {
    if (!abi.enter(0x08058C80)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5 = rt.r[0] & 0xFFFF;
    const r1 = rt.r[1] & 0xFFFF;
    const r4 = ((r1 *% 36) +% (r5 *% 0xB4)) +% abi.read32(0x08058CE0);
    abi.write8(r4, 0);
    abi.write16(abi.read32(0x08058CE4) +% (((r5 *% 5) +% r1) << 1), 0x1);
    const slot = rt.sext16(abi.read16(r4 +% 0x18));
    if (slot != @as(u32, @bitCast(@as(i32, -1)))) {
        rt.r[0] = slot;
        if (!scene_bg.call643CF(proc.procSlotActiveSetAbi, 0x08058CC1)) return;
        if ((rt.r[0] << 24) != 0) {
            rt.r[0] = rt.sext16(abi.read16(r4 +% 0x18));
            rt.r[1] = abi.read32((r5 << 5) +% (abi.read32(0x08058CE8) +% 0x14));
            if (!scene_bg.call643CF(sprite_anim.animResetTimerAndScriptAbi, 0x08058CD9)) return;
        }
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneSpawnCueAndEffectSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08058FD0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0x4;
    const r5 = rt.r[0] & 0xFFFF;
    const r1 = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(0x08059058), @truncate(r5));
    abi.write16(abi.read32(0x0805905C), @truncate(r1));
    const r1_s = r1 << 1;
    const r3 = abi.read16(r1_s +% (r5 *% 10) +% abi.read32(0x08059060));
    const r7 = ((r3 *% 7) +% 6) & 0xFFFF;
    const r4 = abi.read32(0x08059064);
    const r2 = r5 *% 0x6C;
    const r6 = r1_s +% r2 +% (r4 +% 0x24);
    if (rt.sext16(abi.read16(r6)) == @as(u32, @bitCast(@as(i32, -1)))) {
        const r1_sub = abi.read16(r2 +% r4 +% 0x2E);
        const r3_base = (r1_sub << 2) +% r2;
        rt.r[0] = abi.read32(0x08059068);
        rt.r[1] = 0x1;
        rt.r[2] = abi.read32(r3_base +% (r4 +% 0x44));
        rt.r[3] = abi.read32(r3_base +% (r4 +% 0x58));
        abi.write32(rt.r[13], r7 & 0xFF);
        if (!scene_bg.call643CF(proc.procAnimSlotSpawnAbi, 0x08059041)) return;
        const slot_sext: u32 = @bitCast(@as(i32, @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))))));
        abi.write16(r6, @truncate(slot_sext));
        rt.r[0] = r5;
        rt.r[1] = 0x10;
        if (!scene_bg.call643CF(scenePlayCueAndFadeAudioAbi, 0x0805904F)) return;
    }
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneStepGaugeCoordUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x0805927C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r4_base = abi.read32(0x080592FC);
    const r2_ptr = abi.read32(0x08059300);
    const idx0 = rt.sext16(abi.read16(r2_ptr));
    const cnt_addr = ((idx0 *% 3) << 5) +% (r4_base +% 0x28);
    abi.write32(cnt_addr, abi.read32(cnt_addr) +% 1);
    const r6 = rt.sext16(abi.read16(r2_ptr));
    const r1_base = (r6 *% 3) << 5;
    const r5 = abi.read16(r1_base +% (r4_base +% 0x30));
    const r2 = abi.read16(r1_base +% (r4_base +% 0x34));
    var r4 = (abi.read32(r1_base +% (r4_base +% 0x28)) << 18) >> 16;
    if (r5 == 0) {
        r4 = (0 -% r4) & 0xFFFF;
    }
    const r3_ptr = ((r2 *% 36) +% (r5 *% 0xB4)) +% abi.read32(0x08059304);
    const r0_val = abi.read16(r3_ptr +% 0x8);
    const r1_val = abi.read16((r5 << 1) +% (abi.read32(0x08059308) +% 0x56));
    rt.r[0] = r5;
    rt.r[1] = r6;
    rt.r[2] = rt.sext16(@truncate(r4 +% r0_val +% r1_val));
    rt.r[3] = rt.sext16(abi.read16(r3_ptr +% 0xA));
    if (!scene_bg.call643CF(sceneStepGaugeSpriteAnimAbi, 0x080592F7)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneResetEffectTimerHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08059D30)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r5 = rt.r[0] & 0xFFFF;
    const r4 = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(0x08059D98), @truncate(r5));
    abi.write16(abi.read32(0x08059D9C), @truncate(r4));
    const r6 = ((r4 *% 36) +% (r5 *% 0xB4)) +% abi.read32(0x08059DA0);
    if (abi.read8(r6 +% 0x1) == 0) {
        const slot = rt.sext16(abi.read16(r6 +% 0x18));
        if (slot != @as(u32, @bitCast(@as(i32, -1)))) {
            rt.r[0] = r5;
            rt.r[1] = r4;
            if (!scene_bg.call643CF(sceneActivateSpriteAndResetTimerAbi, 0x08059D6D)) return;
            abi.write16(abi.read32(0x08059DA4) +% (((r5 *% 5) +% r4) << 1), 0x1);
            rt.r[0] = rt.sext16(abi.read16(r6 +% 0x18));
            rt.r[1] = abi.read32((r5 << 5) +% (abi.read32(0x08059DA8) +% 0x14));
            if (!scene_bg.call643CF(sprite_anim.animResetTimerAndScriptAbi, 0x08059D8F)) return;
            abi.write16(r6 +% 0x18, @truncate(abi.read32(0x08059DAC)));
        }
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneStartBattleBgmHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0805A368)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r5 = abi.read16(abi.read32(0x0805A3CC));
    const r6 = abi.read32(0x0805A3D0);
    const r1 = abi.read16(r6);
    const r0 = abi.read16((r5 << 1) +% abi.read32(0x0805A3D4));
    if (r1 >= r0) {
        const r3 = abi.read32(0x0805A3D8);
        const r4 = abi.read32(0x0805A3DC);
        const r2 = ((abi.read16(r4) & 0x1) << 1) +% (abi.read16(abi.read32(0x0805A3E0)) << 2);
        const r5_b = abi.read16((r5 << 4) +% (abi.read32(0x0805A3E4) +% 0x6));
        const r2_addr = r2 +% ((r5_b *% 3) << 2) +% r3;
        rt.r[0] = rt.sext16(abi.read16(r2_addr));
        if (!scene_bg.call643CF(sound.playBgmOrSpawnWait, 0x0805A3AF)) return;
        abi.write16(r4, abi.read16(r4) +% 1);
        abi.write16(r6, 0);
    }
    rt.r[0] = 0x0;
    if (!scene_bg.call643CF(scenePlayBattleBgmOrWaitAbi, 0x0805A3BF)) return;
    rt.r[0] = 0x1;
    if (!scene_bg.call643CF(scenePlayBattleBgmOrWaitAbi, 0x0805A3C5)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}
