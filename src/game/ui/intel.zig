//! Lifted Advance Wars Intel / dossier screens & rank/portrait overlays.

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const link = @import("../link.zig");
const proc = @import("../proc.zig");
const dialogs = @import("dialogs.zig");
const hud = @import("hud.zig");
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



pub fn uiIntelStubNoopAbi() callconv(.c) void {
    if (!abi.enter(0x08044374)) return;
    abi.fetches(19);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
    rt.r[0] = abi.read32(0x0804439C);
    abi.setRegNz(&rt.r[2], 0xF);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
    rt.r[1] = abi.read32(0x080443A0);
    abi.setRegNz(&rt.r[0], 0x6);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[0] = abi.read32(0x080443A4);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.r[1] = abi.read32(0x080443A8);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
    abi.popReturnTo(0);
}


fn runIntelMissionEntrySfxTail() void {
    const holder = abi.read32(0x0804059C);
    const st = abi.read32(holder);
    const v5c = abi.read8(st +% 0x5C);
    if (v5c != 0) abi.write8(st +% 0x5C, v5c -% 1);
    const v5d = abi.read8(st +% 0x5D);
    if (v5d != 0) abi.write8(st +% 0x5D, v5d -% 1);
    const mask = abi.read32(0x080405A0);
    const ctx5 = abi.read32(0x080405A4);
    rt.r[0] = (6 -% abi.read8(st +% 0x5C)) & mask;
    rt.r[1] = 8;
    rt.r[2] = ctx5;
    rt.r[3] = abi.read32(0x080405A8);
    if (!hw.drawDispatchCall(0x0804054F)) return;
    rt.r[0] = (abi.read8(abi.read32(holder) +% 0x5D) +% 0x72) & mask;
    rt.r[1] = 8;
    rt.r[2] = ctx5;
    rt.r[3] = abi.read32(0x080405AC);
    if (!hw.drawDispatchCall(0x08040563)) return;
    const st2 = abi.read32(holder);
    if (abi.read8(st2 +% 0x61) != 0) {
        const v60_s: i32 = @bitCast(rt.sext8(abi.read8(st2 +% 0x60)));
        if (v60_s < 0) {
            const co_idx: u32 = abi.read8(st2 +% 0x5F);
            rt.r[0] = abi.read8(abi.read32(abi.read32(0x080405D4)) +% (0x68 *% co_idx) +% 0x1D);
            if (!abi.call(dialogs.uiDlgDmaPaletteUpload3Abi, 0x080405C5)) return;
            if (!sound.playSfxCall(0x72, 0x080405CB)) return;
            abi.write8(abi.read32(holder) +% 0x61, 0);
        } else {
            abi.write8(st2 +% 0x60, @truncate(abi.read8(st2 +% 0x60) +% 0x40));
        }
    } else {
        const v60 = abi.read8(st2 +% 0x60);
        if (v60 != 0) abi.write8(st2 +% 0x60, @truncate(v60 >> 1));
    }
    const holder2 = abi.read32(0x0804061C);
    const co_idx2: u32 = abi.read8(abi.read32(holder2) +% 0x5F);
    rt.r[0] = abi.read8(abi.read32(abi.read32(0x08040620)) +% (0x68 *% co_idx2) +% 0x1D);
    if (!abi.call(campaign.save_flags.campaignMissionEntryField08Abi, 0x080405FF)) return;
    const sum = abi.read8(abi.read32(holder2) +% 0x60) +% rt.r[0] +% 0x83;
    rt.r[0] = rt.asrConst(sum << 16, 16);
    rt.r[1] = 1;
    rt.r[2] = abi.read32(0x08040624);
    rt.r[3] = abi.read32(0x08040628);
    if (!hw.drawDispatchCall(0x08040617)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiIntelDrawMissionEntrySfxAbi() callconv(.c) void {
    if (!abi.enter(0x08040506)) return;
    abi.write8(rt.r[1], @truncate(rt.r[0]));
    abi.write8(abi.read32(rt.r[2]) +% 0x5B, 0);
    runIntelMissionEntrySfxTail();
}

pub fn uiIntelSpawnUnitOverlayAbi() callconv(.c) void {
    if (!abi.enter(0x0804062C)) return;
    rt.r[13] -%= 8;
    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x08040637)) return;
    const r7 = abi.read32(0x0804067C);
    const r2 = abi.read32(0x08040680);
    const r4 = abi.read32(0x08040684);
    const u_idx: u32 = abi.read8(abi.read32(r4) +% 0x62);
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 3;
    rt.r[1] = 5;
    rt.r[2] = r7;
    rt.r[3] = abi.read32(r2 +% (u_idx *% 0x124));
    if (!sprite_anim.spawnSpriteAnimCall(0x08040665)) return;
    const st = abi.read32(r4);
    const mode = abi.read8(st +% 0x56);
    if (mode == 1) {
        rt.r[0] = 4;
        rt.r[1] = 7;
        rt.r[2] = r7;
        rt.r[3] = abi.read32(abi.read32(0x080406E4) +% (abi.read8(st +% 0x62) << 2));
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0);
        if (!sprite_anim.spawnSpriteAnimCall(0x080406BF)) return;
        const u_idx2 = abi.read8(abi.read32(r4) +% 0x62);
        rt.r[3] = abi.read32(abi.read32(0x080406E8) +% 0x18 +% (u_idx2 *% 36));
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0x80);
        rt.r[0] = 1;
        rt.r[1] = 9;
        rt.r[2] = r7;
        if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x080406E3)) return;
    } else if (mode == 0) {
        const u_idx2 = abi.read8(st +% 0x62);
        rt.r[3] = abi.read32(abi.read32(0x080406A0) +% 0x14 +% (u_idx2 *% 36));
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0x80);
        rt.r[0] = 1;
        rt.r[1] = 9;
        rt.r[2] = r7;
        if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x080406E3)) return;
    } else if (mode == 2) {
        const u_idx2 = abi.read8(st +% 0x62);
        rt.r[3] = abi.read32(abi.read32(0x08040718) +% 0x1C +% (u_idx2 *% 36));
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0x80);
        rt.r[0] = 1;
        rt.r[1] = 7;
        rt.r[2] = r7;
        if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x08040711)) return;
    }
    rt.r[13] +%= 8;
    abi.retLr();
}

pub fn uiIntelDrawMapMetaPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08040B28)) return;
    var i: u32 = 1;
    while (true) {
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040B65)) return;
        if (i > (rt.r[0] & 0xFF)) break;
        const meta = abi.read32(0x08040BB4);
        const w = abi.read8(meta +% 2);
        const h = abi.read8(meta +% 3);
        const tile_base = abi.read32(0x08040BB8);
        rt.r[0] = 8;
        rt.r[1] = rt.asrConst((i << 20) +% (@as(u32, 0xC0) << 14), 16);
        rt.r[2] = abi.read32(0x08040BBC);
        rt.r[3] = (((i -% 1) *% (h *% w)) +% tile_base) & 0xFFFF;
        if (!hw.drawDispatchCall(0x08040B5B)) return;
        i = (i +% 1) & 0xFFFF;
    }
    rt.r[0] = 8;
    rt.r[1] = 0x20;
    rt.r[2] = abi.read32(0x08040BC0);
    rt.r[3] = abi.read32(0x08040BC4);
    if (!hw.drawDispatchCall(0x08040B79)) return;
    const ctx4 = abi.read32(0x08040BC8);
    rt.r[0] = 0xB0;
    rt.r[1] = 0x18;
    rt.r[2] = ctx4;
    rt.r[3] = abi.read32(0x08040BCC);
    if (!hw.drawDispatchCall(0x08040B87)) return;
    rt.r[0] = 0x64;
    rt.r[1] = 0x2A;
    rt.r[2] = ctx4;
    rt.r[3] = abi.read32(0x08040BD0);
    if (!hw.drawDispatchCall(0x08040B93)) return;
    const ctx4b = abi.read32(0x08040BD4);
    rt.r[0] = 0x8C;
    rt.r[1] = 0x2A;
    rt.r[2] = ctx4b;
    rt.r[3] = @as(u32, 0xC3) << 7;
    if (!hw.drawDispatchCall(0x08040BA3)) return;
    rt.r[0] = 0xBE;
    rt.r[1] = 0x2A;
    rt.r[2] = ctx4b;
    rt.r[3] = abi.read32(0x08040BD8);
    if (!hw.drawDispatchCall(0x08040BAF)) return;
    abi.retLr();
}

pub fn uiIntelMissionFlagSpawnAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08042F08)) return;
    rt.r[13] -%= 8;
    const r6 = rt.r[0] & 0xFFFF;
    const r7 = rt.r[1] & 0xFFFF;
    const r4 = rt.r[2] & 0xFF;
    const r1 = abi.read32(0x08042F60);
    const r8 = abi.read32(0x08042F64);
    const val = abi.read8(r1 +% 4 +% rt.sext16(abi.read16(abi.read32(r8) +% 0x1E)));
    var use_tile_param = (val > 0xA3);
    var flag: u32 = 0;
    if (!use_tile_param) {
        rt.r[0] = abi.read8(r6 +% r1) +% r4;
        if (!abi.call(campaign.world_map.campaignMissionFlagSetSlotAbi, 0x08042F3D)) return;
        flag = rt.r[0] & 0xFF;
        use_tile_param = (flag != 0);
    }
    if (use_tile_param) {
        rt.r[0] = abi.read8(r6 +% r4 +% abi.read32(0x08042FA0) +% 4);
        if (!abi.call(map.cursor_fog.getTileInfoParamWord, 0x08042F7B)) return;
        rt.r[3] = rt.r[0];
        rt.r[1] = r4 << 1;
        rt.r[2] = abi.read32(abi.read32(0x08042FA4)) +% 0x4A;
        abi.write32(rt.r[13], (r7 << 28) >> 16);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[0] = 0;
        if (!sprite_anim.spawnSpriteAnimCall(0x08042F93)) return;
    } else {
        rt.r[1] = r4 << 1;
        rt.r[2] = abi.read32(abi.read32(r8)) +% 0x4A;
        rt.r[3] = abi.read32(0x08042F68);
        abi.write32(rt.r[13], (r7 << 28) >> 16);
        abi.write32(rt.r[13] +% 4, flag);
        rt.r[0] = 0;
        if (!sprite_anim.spawnSpriteAnimCall(0x08042F5D)) return;
    }
    rt.r[13] +%= 8;
    abi.retLr();
}


pub fn uiIntelUploadSmallCoPortraitAbi() callconv(.c) void {
    if (!abi.enter(0x08043478)) return;
    rt.r[13] -%= 8;
    const slot_idx: u32 = rt.r[0] & 0xFFFF;
    if (abi.read8(abi.read32(0x0804357C) +% 1) == 2) {
        const bg_dst = abi.read32(0x08043580);
        abi.write32(rt.r[13], 6);
        abi.write32(rt.r[13] +% 4, @as(u32, 0xBA) << 1);
        rt.r[0] = bg_dst;
        rt.r[1] = 1;
        rt.r[2] = 0xE;
        rt.r[3] = 0xA;
        if (!hw.fillTileRectCall(0x080434AD)) return;
        const tbl = abi.read32(0x08043584);
        const slot_ptr = slot_idx +% abi.read32(0x08043588) +% 4;
        const entry_off: u32 = (abi.read8(slot_ptr) -% 0x60) *% 40;
        if (abi.read16(tbl +% entry_off +% 2) != 0) {
            const co_holder = abi.read32(0x0804358C);
            abi.write8(co_holder, abi.read8(tbl +% entry_off));
            const rank_holder = abi.read32(0x08043590);
            rt.r[0] = rt.sext16(abi.read16(tbl +% entry_off +% 4));
            if (!abi.call(turn.cycle.scoreToRankGrade, 0x080434E3)) return;
            abi.write8(rank_holder, @truncate(rt.r[0]));
            const pal_sel: u32 = if ((rt.r[0] & 0xFF) > 4) 1 else 0;
            rt.r[0] = (pal_sel << 5) +% abi.read32(0x08043594);
            rt.r[1] = @as(u32, 0xE0) << 2;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x08043503)) return;
            rt.r[0] = abi.read8(co_holder);
            if (!abi.call(co.coPortraitSmallPtrAbi, 0x08043509)) return;
            rt.r[1] = abi.read32(0x08043598);
            rt.r[2] = 0x80;
            if (!dma.enqueueOrCopyAbiCall(0x08043511)) return;
            const cur_co: u32 = abi.read8(co_holder);
            const pal_idx: u32 = abi.read8(abi.read32(0x0804359C) +% (cur_co *% 36) +% 0xA);
            rt.r[0] = (pal_idx << 5) +% abi.read32(0x080435A0);
            rt.r[1] = abi.read32(0x080435A4);
            rt.r[2] = 0x80;
            if (!dma.enqueueOrCopyAbiCall(0x0804352D)) return;
            const entry_off2: u32 = (abi.read8(slot_ptr) -% 0x60) *% 40;
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, 0);
            rt.r[0] = 6;
            rt.r[1] = 0x10;
            rt.r[2] = bg_dst;
            rt.r[3] = abi.read16(tbl +% entry_off2 +% 2);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804354F)) return;
            const entry_off3: u32 = (abi.read8(slot_ptr) -% 0x60) *% 40;
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, 0);
            rt.r[0] = 6;
            rt.r[1] = 0x12;
            rt.r[2] = bg_dst;
            rt.r[3] = abi.read16(tbl +% entry_off3 +% 4);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804356B)) return;
        }
        if (!hw.markDisplayDirtyCall(0x0804356F)) return;
    }
    rt.r[13] +%= 8;
    abi.retLr();
}

pub fn uiIntelUploadCoTagsAndPalAbi() callconv(.c) void {
    if (!abi.enter(0x080435A8)) return;
    if (abi.read8(abi.read32(0x0804362C) +% 1) != 2) {
        abi.retLr();
        return;
    }
    const tbl = abi.read32(0x08043630);
    const page_base = abi.read32(0x08043634) +% 4;
    const state_holder = abi.read32(0x08043638);
    var slot: u32 = 0;
    while (true) {
        const m_id: u32 = abi.read8(rt.sext16(abi.read16(abi.read32(state_holder) +% 0x1E)) +% page_base);
        const limit_s: i32 = @as(i32, abi.read8(tbl +% (m_id *% 60) +% 0x1C)) - 2;
        if (@as(i32, @bitCast(slot)) > limit_s) break;
        const co_id = abi.read8(tbl +% (m_id *% 60) +% 1 +% slot +% 0x30);
        rt.r[0] = co_id;
        rt.r[1] = ((slot << 20) +% (@as(u32, 0x88) << 16)) >> 16;
        if (!abi.call(co.coTagTilesUploadAbi, 0x0804360D)) return;
        rt.r[0] = abi.read8(rt.sext16(abi.read16(abi.read32(state_holder) +% 0x1E)) +% page_base);
        if (!abi.call(campaign.world_map.campaignMissionFlagSetSlotAbi, 0x0804361B)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            rt.r[0] = co_id;
            rt.r[1] = slot +% 9;
            if (!abi.call(co.coUnitPaletteUploadSlotAbi, 0x0804362B)) return;
        } else {
            rt.r[0] = abi.read32(0x08043678);
            rt.r[1] = (slot +% 0x19) << 5;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x0804364B)) return;
        }
        slot = (slot +% 1) & 0xFF;
    }
    abi.retLr();
}

pub fn uiIntelDrawFlaggedLabelAbi() callconv(.c) void {
    if (!abi.enter(0x08043680)) return;
    const holder = abi.read32(0x080436AC);
    const st = abi.read32(holder);
    var v24: u32 = (abi.read16(st +% 0x24) +% 4) & 0xFFFF;
    if (@as(i32, @bitCast(rt.asrConst(v24 << 16, 16))) > 0x4D) v24 = 0x4D;
    abi.write16(st +% 0x24, @truncate(v24));
    const cur24: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(holder) +% 0x24)));
    const x_off: u32 = if (cur24 > 0x2C) @as(u32, @bitCast(cur24 -% 0x2D)) & 0xFFFF else 0;
    const tbl = abi.read32(0x08043768);
    const page_base = abi.read32(0x0804376C) +% 4;
    const m_id: u32 = abi.read8(rt.sext16(abi.read16(abi.read32(holder) +% 0x1E)) +% page_base);
    const count: u32 = abi.read8(tbl +% (m_id *% 60) +% 0x1C);
    const limit_s: i32 = @bitCast(count -% 1);
    var i: u32 = 0;
    while (@as(i32, @bitCast(i)) <= limit_s) {
        rt.r[0] = abi.read8(rt.sext16(abi.read16(abi.read32(abi.read32(0x08043770)) +% 0x1E)) +% page_base);
        if (!abi.call(campaign.world_map.campaignMissionFlagSetSlotAbi, 0x080436ED)) return;
        const nxt = i +% 1;
        if ((rt.r[0] & 0xFF) == 0) {
            rt.r[0] = rt.asrConst((@as(u32, 0xF7) -% (nxt *% x_off)) << 16, 16);
            rt.r[1] = 0x80;
            rt.r[2] = abi.read32(0x08043774);
            rt.r[3] = 8;
            if (!hw.drawDispatchCall(0x0804370B)) return;
        }
        rt.r[0] = rt.asrConst(((@as(u32, 0xF0) -% (nxt *% x_off)) | (@as(u32, 0x80) << 5)) << 16, 16);
        rt.r[1] = 0x80;
        rt.r[2] = abi.read32(0x08043778);
        rt.r[3] = (((i << 4) +% 0x88) | ((i +% 9) << 12)) & 0xFFFF;
        if (!hw.drawDispatchCall(0x08043737)) return;
        i = nxt & 0xFFFF;
    }
    rt.r[0] = rt.asrConst((@as(u32, 0xC9) -% ((count -% 1) *% x_off)) << 16, 16);
    rt.r[1] = @as(u32, 0x91) << 3;
    rt.r[2] = abi.read32(0x0804377C);
    rt.r[3] = 0x8000;
    if (!hw.drawDispatchCall(0x0804375D)) return;
    abi.retLr();
}

pub fn uiIntelCopyPalAndScoreDivAbi() callconv(.c) void {
    if (!abi.enter(0x08043918)) return;
    const holder = abi.read32(0x080439DC);
    const field_off = abi.read32(0x080439E0);
    abi.write8(abi.read32(holder) +% field_off, @truncate(rt.r[0]));
    const slot_ptr = rt.sext16(abi.read16(abi.read32(holder) +% 0x1E)) +% abi.read32(0x080439E4) +% 4;
    const m_id = abi.read8(slot_ptr);
    if (m_id <= 0xA3) {
        rt.r[0] = m_id;
        if (!abi.call(campaign.world_map.campaignMissionFlagSetSlotAbi, 0x08043A0F)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            if (!abi.call(uiIntelKillProcAndRelease4228Abi, 0x08043A19)) return;
            rt.r[0] = abi.read32(0x08043A24);
            rt.r[1] = 0;
            if (!proc.spawnProcCall(0x08043A21)) return;
        } else {
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x08043A2D)) return;
            if (!hw.markBgDirtyCall(0x08043A31)) return;
        }
        abi.retLr();
        return;
    }
    rt.r[0] = m_id;
    if (!abi.call(campaign.world_map.campaignSaveSlotDivCalcAbi, 0x08043941)) return;
    rt.r[1] = (((rt.r[0] & 0xFF) << 16) +% (@as(u32, 0xD0) << 15)) >> 16;
    rt.r[0] = 0x88;
    if (!battle.damage.resolveCombatStateCall(0x08043955)) return;
    const pal_idx: u32 = abi.read8(abi.read32(0x080439E8) +% (@as(u32, 0xD3) << 2));
    rt.r[0] = (pal_idx << 5) +% abi.read32(0x080439EC);
    rt.r[1] = @as(u32, 0xC8) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804396F)) return;
    rt.r[0] = abi.read32(0x080439F0);
    rt.r[1] = abi.read32(0x080439F4);
    if (!dma.copyVramCheckedCall(0x08043977)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x0804397B)) return;
    const dst_base = abi.read32(0x080439F8);
    const tile_off = abi.read32(0x080439FC);
    var tile: u32 = 0;
    for (0..8) |row| {
        for (0..10) |col| {
            const cell = ((@as(u32, @intCast(row)) << 5) +% @as(u32, @intCast(col))) << 1;
            abi.write16(dst_base +% cell, @truncate((tile +% tile_off) | 0x1000));
            tile = (tile +% 1) & 0xFFFF;
        }
    }
    if (!hw.markBgDirtyCall(0x080439BB)) return;
    const cur_st = abi.read32(holder);
    if (abi.read8(cur_st +% field_off) == 0) {
        abi.write16(abi.read32(0x08043A00), @truncate(abi.read16(cur_st +% 0x2A) +% 0x28));
        abi.write16(abi.read32(0x08043A04), @truncate(abi.read16(cur_st +% 0x2C) +% 0x20));
    }
    abi.retLr();
}


pub fn uiIntelDrawRankBadgeAbi() callconv(.c) void {
    if (!abi.enter(0x08043D2C)) return;
    const x_pos: u32 = rt.r[0] & 0xFFFF;
    var y_cur: u32 = rt.r[1] & 0xFFFF;
    const slot_base: u32 = rt.r[2] & 0xFFFF;
    const count: u32 = rt.r[3] & 0xFFFF;
    const base_tile: u32 = abi.read32(rt.r[13]) & 0xFFFF;
    const pal_shift: u32 = abi.read32(rt.r[13] +% 4) & 0xFFFF;
    var r6: u32 = rt.r[6];
    var i: u32 = 0;
    while (i < count) : (i = (i +% 1) & 0xFFFF) {
        const mode: i32 = @as(i32, abi.read8(abi.read32(0x08043D74) +% 1));
        var skip_draw = false;
        if (mode == 1) {
            r6 = slot_base & 0xFF;
        } else if (mode == 0) {
            const grade = abi.read8(slot_base +% i +% abi.read32(0x08043DE4));
            if (grade > 5) {
                skip_draw = true;
            } else {
                r6 = (5 -% grade) & 0xFF;
                y_cur = ((i << 20) +% (@as(u32, 0xA4) << 14)) >> 16;
            }
        } else if (mode == 3) {
            const tbl = abi.read32(0x08043DBC);
            const slot_ptr = slot_base +% i +% abi.read32(0x08043DB8) +% 4;
            const off: u32 = (abi.read8(slot_ptr) -% 0x60) *% 40;
            if (abi.read16(tbl +% off +% 2) == 0) {
                skip_draw = true;
            } else {
                rt.r[0] = rt.sext16(abi.read16(tbl +% off +% 4));
                if (!abi.call(turn.cycle.scoreToRankGrade, 0x08043DA3)) return;
                r6 = (5 -% rt.r[0]) & 0xFF;
                y_cur = ((i << 20) +% (@as(u32, 0xA4) << 14)) >> 16;
            }
        }
        if (!skip_draw) {
            rt.r[0] = rt.asrConst(x_pos << 16, 16);
            rt.r[1] = rt.asrConst(y_cur << 16, 16);
            rt.r[2] = abi.read32(0x08043E24);
            rt.r[3] = (((r6 << 2) +% base_tile) | (pal_shift << 12)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x08043E0B)) return;
        }
    }
    abi.retLr();
}

pub fn uiIntelKillProcPlaySfxScoreAbi() callconv(.c) void {
    if (!abi.enter(0x08044660)) return;
    const holder = abi.read32(0x080446B0);
    const st = abi.read32(holder);
    if (@as(i32, @bitCast(rt.sext8(abi.read8(st +% 0x3E)))) != 0) {
        abi.retLr();
        return;
    }
    const keys = abi.read16(abi.read32(abi.read32(0x080446B4)) +% 4);
    if ((keys & 0xB) == 0) {
        abi.retLr();
        return;
    }
    if ((keys & 0x2) != 0) {
        if (!abi.call(uiIntelKillProcAndRelease4228Abi, 0x0804468F)) return;
        rt.r[0] = abi.read32(0x080446B8);
        if (!proc.killProcByCallbackCall(0x08044695)) return;
        rt.r[0] = abi.read32(0x080446BC);
        if (!proc.killProcByCallbackCall(0x0804469B)) return;
        if (!sound.playSfxCall(0x66, 0x080446A1)) return;
        abi.write16(abi.read32(0x080446C0), 1);
        rt.r[0] = abi.read8(abi.read32(0x080446C4));
        if (!proc.clearProcSlotCall(0x080446AF)) return;
    } else {
        const page_base = abi.read32(0x08044724) +% 4;
        const m_id = abi.read8(rt.sext16(abi.read16(st +% 0x1E)) +% page_base);
        if (m_id <= 0xA3) {
            rt.r[0] = m_id;
            if (!abi.call(campaign.world_map.campaignMissionFlagSetSlotAbi, 0x080446DF)) return;
            if ((rt.r[0] & 0xFF) == 0) {
                abi.retLr();
                return;
            }
        }
        const st2 = abi.read32(holder);
        if (abi.read8(st2 +% abi.read32(0x08044728)) != 0xF) {
            abi.retLr();
            return;
        }
        if (!abi.call(uiIntelKillProcAndRelease4228Abi, 0x080446F5)) return;
        rt.r[0] = abi.read32(0x0804472C);
        if (!proc.killProcByCallbackCall(0x080446FB)) return;
        rt.r[0] = abi.read32(0x08044730);
        if (!proc.killProcByCallbackCall(0x08044701)) return;
        const m_id2 = abi.read8(rt.sext16(abi.read16(abi.read32(holder) +% 0x1E)) +% page_base);
        abi.write8(abi.read32(0x08044734) +% 2, m_id2);
        if (!sound.playSfxCall(0x71, 0x08044715)) return;
        rt.r[0] = abi.read8(abi.read32(0x08044738));
        if (!proc.clearProcSlotCall(0x0804471D)) return;
    }
    abi.retLr();
}

pub fn uiIntelClearProcSlotOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x08044C3C)) return;
    const holder = abi.read32(0x08044C78);
    const off = abi.read32(0x08044C7C);
    const st = abi.read32(holder);
    const cur = abi.read8(st +% off);
    if (cur <= 0xE) abi.write8(st +% off, cur +% 1);
    const st2 = abi.read32(holder);
    const v44_s: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x44)));
    const r4: u32 = @bitCast(@divTrunc(v44_s, 2));
    abi.write16(st2 +% 0x44, @truncate(r4));
    const mode = abi.read8(st2 +% 0x40);
    if (mode == 2) {
        abi.write16(abi.read32(0x08044CA4), @truncate(abi.read16(st2 +% 0x46) -% r4));
    } else if (mode == 1) {
        abi.write16(abi.read32(0x08044C98), @truncate(abi.read16(st2 +% 0x46) +% r4));
    } else if (mode == 3) {
        abi.write16(abi.read32(0x08044CB4), @truncate(abi.read16(st2 +% 0x48) +% r4));
    } else if (mode == 4) {
        abi.write16(abi.read32(0x08044CE4), @truncate(abi.read16(st2 +% 0x48) -% r4));
    }
    const st3 = abi.read32(holder);
    if (abi.read8(st3 +% abi.read32(0x08044CE8)) == 0xF) {
        abi.write8(st3 +% 0x40, 0);
        rt.r[0] = abi.read8(abi.read32(0x08044CEC));
        if (!proc.clearProcSlotCall(0x08044CDF)) return;
    }
    abi.retLr();
}

pub fn uiIntelClearProcAndBg1DirtyAbi() callconv(.c) void {
    if (!abi.enter(0x08044CF0)) return;
    const holder = abi.read32(0x08044D1C);
    const off = abi.read32(0x08044D20);
    const st = abi.read32(holder);
    const cur = abi.read8(st +% off);
    if (cur != 0) abi.write8(st +% off, cur -% 1);
    const st2 = abi.read32(holder);
    const v44_s: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x44)));
    const next44: u32 = if (v44_s > 0) abi.read16(st2 +% 0x44) -% 0x28 else 0;
    abi.write16(st2 +% 0x44, @truncate(next44));
    const st3 = abi.read32(holder);
    const mode = abi.read8(st3 +% 0x40);
    if (mode == 2) {
        abi.write16(abi.read32(0x08044D98), @truncate(abi.read16(st3 +% 0x46) -% (abi.read16(st3 +% 0x44) -% 0xFF)));
        const p = abi.read32(0x08044D9C);
        abi.write8(p +% 1, (abi.read8(p +% 1) & 0x3F) | 0x80);
    } else if (mode == 1) {
        abi.write16(abi.read32(0x08044D6C), @truncate(abi.read16(st3 +% 0x46) +% (abi.read16(st3 +% 0x44) +% abi.read32(0x08044D70))));
        const p = abi.read32(0x08044D74);
        abi.write8(p +% 1, (abi.read8(p +% 1) & 0x3F) | 0x80);
    } else if (mode == 3) {
        abi.write16(abi.read32(0x08044DC0), @truncate(abi.read16(st3 +% 0x48) +% (abi.read16(st3 +% 0x44) +% abi.read32(0x08044DC4))));
        const p = abi.read32(0x08044DC8);
        abi.write8(p +% 1, (abi.read8(p +% 1) & 0x3F) | 0x40);
    } else if (mode == 4) {
        abi.write16(abi.read32(0x08044E20), @truncate(abi.read16(st3 +% 0x48) -% (abi.read16(st3 +% 0x44) -% 0xFF)));
        const p = abi.read32(0x08044E24);
        abi.write8(p +% 1, (abi.read8(p +% 1) & 0x3F) | 0x40);
    }
    if (abi.read8(abi.read32(holder) +% abi.read32(0x08044E28)) == 0) {
        abi.write16(abi.read32(0x08044E20), 0x100);
        abi.write16(abi.read32(0x08044E2C), 0x100);
        if (!abi.call(proc.winBoxStyleInitBAbi, 0x08044E0D)) return;
        if (!hw.markBgDirtyCall(0x08044E11)) return;
        rt.r[0] = abi.read8(abi.read32(0x08044E30));
        if (!proc.clearProcSlotCall(0x08044E19)) return;
    }
    abi.retLr();
}


fn runIntelPaletteRowFrom0804040C(r4_ptr: u32) void {
    if (abi.read8(abi.read32(r4_ptr) +% 0x56) != 0) {
        rt.r[0] = 0x7D;
        rt.r[1] = 0x2F;
        rt.r[2] = 4;
        if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x0804041F)) return;
    }
    if (abi.read8(abi.read32(r4_ptr) +% 0x56) <= 1) {
        rt.r[0] = 0x7D;
        rt.r[1] = 0x91;
        rt.r[2] = 5;
        if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08040433)) return;
    }
    const st = abi.read32(r4_ptr);
    const mode = abi.read8(st +% 0x56);
    if (mode == 1) {
        rt.r[0] = 3;
        rt.r[1] = 0x38;
        rt.r[2] = abi.read32(0x0804047C);
        rt.r[3] = abi.read32(0x08040480);
        if (!hw.drawDispatchCall(0x08040479)) return;
    } else if (mode == 0) {
        rt.r[0] = 3;
        rt.r[1] = 0x38;
        rt.r[2] = abi.read32(0x08040468);
        rt.r[3] = @as(u32, 0xA3) << 7;
        if (!hw.drawDispatchCall(0x08040479)) return;
    } else if (mode == 2) {
        const u_idx: u32 = abi.read8(st +% 0x62);
        const r5: u32 = abi.read8(abi.read32(0x08040584) +% (u_idx *% 36) +% 0x20);
        const ctx = abi.read32(0x08040588);
        rt.r[0] = 8;
        rt.r[1] = (r5 +% 0xB) << 3;
        rt.r[2] = ctx;
        rt.r[3] = abi.read32(0x0804058C);
        if (!hw.drawDispatchCall(0x080404AB)) return;
        rt.r[0] = 8;
        rt.r[1] = (r5 +% 0xD) << 3;
        rt.r[2] = ctx;
        rt.r[3] = abi.read32(0x08040590);
        if (!hw.drawDispatchCall(0x080404BB)) return;
    }
    rt.r[0] = abi.read32(abi.read32(0x08040594));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x080404C5)) return;
    rt.r[0] >>= 2;
    rt.r[1] = 0xF;
    if (!math.modUnsigned32Call(0x080404CD)) return;
    rt.r[0] = ((rt.r[0] & 0xFFFF) << 1) +% abi.read32(0x08040598);
    rt.r[1] = @as(u32, 0xB4) << 2;
    rt.r[2] = 2;
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080404DF)) return;
    const holder = abi.read32(0x0804059C);
    const st_b = abi.read32(holder);
    const v5b = abi.read8(st_b +% 0x5B);
    if (v5b != 0) {
        if (v5b == 1) {
            abi.write8(st_b +% 0x5C, 8);
        }
        const st_c = abi.read32(holder);
        if (abi.read8(st_c +% 0x5B) == 2) {
            abi.write8(st_c +% 0x5D, 8);
        }
        abi.write8(abi.read32(holder) +% 0x5B, 0);
    }
    runIntelMissionEntrySfxTail();
}

pub fn uiIntelDrawPaletteRowAAbi() callconv(.c) void {
    if (!abi.enter(0x080403FE)) return;
    const r4_ptr = rt.r[4];
    rt.r[0] = 8;
    rt.r[1] = 0x20;
    rt.r[2] = abi.read32(0x08040450);
    rt.r[3] = abi.read32(0x08040454);
    if (!hw.drawDispatchCall(0x0804040B)) return;
    runIntelPaletteRowFrom0804040C(r4_ptr);
}

pub fn uiIntelDrawPaletteRowBAbi() callconv(.c) void {
    if (!abi.enter(0x0804040A)) return;
    runIntelPaletteRowFrom0804040C(rt.r[4]);
}


pub fn uiIntelCopyPalAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x080407C4)) return;
    rt.r[13] -%= 4;
    const st = abi.read32(abi.read32(0x08040868));
    abi.write8(st +% 0x56, 0);
    abi.write8(st +% 0x5B, 0);
    abi.write8(st +% 0x5C, 0);
    abi.write8(st +% 0x5D, 0);
    abi.write8(st +% 0x5E, 0);
    abi.write8(st +% 0x60, 0);
    abi.write8(st +% 0x61, 0);
    abi.write8(st +% 0x5F, @truncate(abi.read16(abi.read32(0x0804086C))));
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x08040805)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x08040809)) return;
    var r4: u32 = abi.read32(0x08040870);
    rt.r[0] = r4;
    rt.r[1] = 0x3E;
    if (!battle.damage.resolveCombatStateCall(0x08040813)) return;
    r4 = r4 +% 0x1F;
    rt.r[0] = r4;
    rt.r[1] = 0x5E;
    if (!battle.damage.resolveCombatStateCall(0x0804081D)) return;
    r4 = (rt.r[0] +% r4) & 0xFFFF;
    rt.r[0] = r4;
    rt.r[1] = 0x5F;
    if (!battle.damage.resolveCombatStateCall(0x0804082B)) return;
    r4 = (r4 +% rt.r[0]) & 0xFFFF;
    rt.r[0] = r4;
    rt.r[1] = 0x60;
    if (!battle.damage.resolveCombatStateCall(0x08040839)) return;
    r4 = (r4 +% rt.r[0]) & 0xFFFF;
    rt.r[0] = r4;
    rt.r[1] = 0x61;
    if (!battle.damage.resolveCombatStateCall(0x08040847)) return;
    r4 = @as(u32, 0xCA) << 1;
    rt.r[0] = r4;
    rt.r[1] = 0x4C;
    if (!battle.damage.resolveCombatStateCall(0x08040853)) return;
    r4 = (rt.r[0] +% r4) & 0xFFFF;
    rt.r[0] = r4;
    rt.r[1] = 0x4D;
    if (!battle.damage.resolveCombatStateCall(0x08040861)) return;
    var r4_tile: u32 = @as(u32, 0xB0) << 1;
    var i: u32 = 1;
    while (true) {
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x0804089D)) return;
        if (i > (rt.r[0] & 0xFF)) break;
        const entry_base = abi.read32(abi.read32(0x08040930));
        rt.r[0] = r4_tile;
        rt.r[1] = (@as(u32, abi.read8(entry_base +% (0x68 *% i) +% 0x1A)) -% 1) & 0xFFFF;
        if (!battle.damage.resolveCombatStateCall(0x0804088D)) return;
        r4_tile = (r4_tile +% rt.r[0]) & 0xFFFF;
        i = (i +% 1) & 0xFFFF;
    }
    const pal_tbl = abi.read32(0x08040934);
    const pal_src = abi.read32(0x08040938);
    const off1: u32 = @as(u32, 0xE2) << 1;
    rt.r[0] = (@as(u32, abi.read8(pal_tbl +% off1)) << 5) +% pal_src;
    rt.r[1] = off1 +% 0x9C;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080408BD)) return;
    rt.r[0] = (@as(u32, abi.read8(pal_tbl +% 4)) << 5) +% pal_src;
    rt.r[1] = @as(u32, 0xA0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080408CD)) return;
    const off3: u32 = @as(u32, 0xC1) << 2;
    rt.r[0] = (@as(u32, abi.read8(pal_tbl +% off3)) << 5) +% pal_src;
    rt.r[1] = off3 -% 0x64;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080408E1)) return;
    const off4: u32 = @as(u32, 0x99) << 2;
    rt.r[0] = (@as(u32, abi.read8(pal_tbl +% off4)) << 5) +% pal_src;
    rt.r[1] = off4 +% 0x5C;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080408F5)) return;
    const r5_dst = abi.read32(0x0804093C);
    const r4_arg = abi.read32(0x08040944);
    abi.write32(rt.r[13], r4_arg);
    rt.r[0] = r5_dst;
    rt.r[1] = abi.read32(0x08040940);
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!hw.copyTileRectCall(0x08040907)) return;
    abi.write32(rt.r[13], r4_arg);
    rt.r[0] = r5_dst;
    rt.r[1] = abi.read32(0x08040948);
    rt.r[2] = 0;
    rt.r[3] = 4;
    if (!hw.copyTileRectCall(0x08040915)) return;
    const idx5f: u32 = abi.read8(abi.read32(abi.read32(0x0804094C)) +% 0x5F);
    rt.r[0] = abi.read8(abi.read32(abi.read32(0x08040930)) +% (0x68 *% idx5f) +% 0x1D);
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload3Abi, 0x0804092D)) return;
    var j: u32 = 0;
    while (true) {
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040971)) return;
        if (j >= (rt.r[0] & 0xFF)) break;
        rt.r[0] = ((0x16 *% j) +% 0x24) & 0xFFFF;
        rt.r[1] = 0x10;
        rt.r[2] = (j << 18) >> 16;
        rt.r[3] = 4;
        if (!abi.call(dialogs.uiDlgAnimSlotSpawn1Abi, 0x08040967)) return;
        j = (j +% 1) & 0xFFFF;
    }
    if (!hw.markDisplayDirtyCall(0x0804097D)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08040981)) return;
    rt.r[13] +%= 4;
    abi.retLr();
}

pub fn uiIntelDrawMaskedParticleAbi() callconv(.c) void {
    if (!abi.enter(0x08043A7C)) return;
    const x_arg = rt.r[0] & 0xFFFF;
    const y_arg = rt.r[1] & 0xFFFF;
    rt.r[0] = abi.read32(abi.read32(0x08043BD8));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x08043A91)) return;
    const r5 = (rt.r[0] << 14) >> 16;
    var i: u32 = 0;
    while (i <= 7) : (i = (i +% 1) & 0xFFFF) {
        rt.r[0] = r5 +% i;
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x08043A9F)) return;
        rt.r[0] = (rt.r[0] << 1) +% abi.read32(0x08043BDC);
        rt.r[1] = ((i << 17) +% (@as(u32, 0x9C) << 18)) >> 16;
        rt.r[2] = 2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08043AB5)) return;
    }
    rt.r[0] = rt.asrConst(x_arg << 16, 16);
    rt.r[1] = rt.asrConst(y_arg << 16, 16);
    rt.r[2] = abi.read32(0x08043BE0);
    rt.r[3] = abi.read32(0x08043BE4);
    if (!hw.drawDispatchCall(0x08043ACF)) return;
    const mode = abi.read8(abi.read32(0x08043BE8) +% 1);
    if (mode == 3) {
        rt.r[0] = r5;
        rt.r[1] = 0xF;
        if (!math.modUnsigned32Call(0x08043AE3)) return;
        rt.r[0] = ((rt.r[0] << 16) >> 15) +% abi.read32(0x08043BEC);
        rt.r[1] = @as(u32, 0xFC) << 2;
        rt.r[2] = 2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08043AF5)) return;
        const r2_ptr = abi.read32(0x08043BF0);
        const st_b = abi.read32(r2_ptr);
        const v3d = abi.read8(st_b +% 0x3D);
        if (v3d != 0) {
            if (v3d == 1) abi.write16(st_b +% 0x38, 8);
            const st_c = abi.read32(r2_ptr);
            if (abi.read8(st_c +% 0x3D) == 2) abi.write16(st_c +% 0x3A, 8);
            abi.write8(abi.read32(r2_ptr) +% 0x3D, 0);
        }
        const st_d = abi.read32(r2_ptr);
        const v38 = abi.read16(st_d +% 0x38);
        if (v38 != 0) abi.write16(st_d +% 0x38, v38 -% 1);
        const st_e = abi.read32(r2_ptr);
        const v3a = abi.read16(st_e +% 0x3A);
        if (v3a != 0) abi.write16(st_e +% 0x3A, v3a -% 1);
    }
    if (abi.read8(abi.read32(0x08043BE8) +% 1) == 4) {
        const r6_ptr = abi.read32(0x08043BF0);
        const st = abi.read32(r6_ptr);
        if (rt.sext16(abi.read16(st +% 0x20)) != 0) {
            const r4_tbl = abi.read32(0x08043BF4);
            rt.r[0] = abi.read32(abi.read32(0x08043BD8));
            rt.r[1] = 7;
            if (!math.divUnsigned32Call(0x08043B5D)) return;
            const neg_off = (0 -% @as(u32, abi.read8(r4_tbl +% (rt.r[0] & 3)))) & 0xFFFF;
            rt.r[0] = rt.asrConst(((abi.read16(st +% 0x32) -% 1) | (@as(u32, 0x80) << 6)) << 16, 16);
            rt.r[1] = rt.asrConst((neg_off +% abi.read16(st +% 0x34) +% abi.read32(0x08043BF8)) << 16, 16);
            rt.r[2] = abi.read32(0x08043BFC);
            rt.r[3] = abi.read32(0x08043C00);
            if (!hw.drawDispatchCall(0x08043B8F)) return;
        }
        const st2 = abi.read32(r6_ptr);
        const v20_s: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x20)));
        const limit_s: i32 = @bitCast(@as(u32, abi.read8(abi.read32(0x08043C04) +% 0x37)) -% (abi.read16(st2 +% 0x26) -% 1));
        if (v20_s < limit_s) {
            const r4_tbl = abi.read32(0x08043BF4);
            rt.r[0] = abi.read32(abi.read32(0x08043BD8));
            rt.r[1] = 7;
            if (!math.divUnsigned32Call(0x08043BB1)) return;
            const off = @as(u32, abi.read8(r4_tbl +% (rt.r[0] & 3))) +% 4;
            rt.r[0] = rt.asrConst((@as(u32, abi.read16(st2 +% 0x32)) -% 1) << 16, 16);
            rt.r[1] = rt.asrConst((@as(u32, abi.read16(st2 +% 0x34)) +% abi.read16(st2 +% 0x36) +% off) << 16, 16);
            rt.r[2] = abi.read32(0x08043BFC);
            rt.r[3] = abi.read32(0x08043C00);
            if (!hw.drawDispatchCall(0x08043BD7)) return;
        }
    } else {
        const r4_ptr = abi.read32(0x08043C5C);
        const st = abi.read32(r4_ptr);
        if (rt.sext16(abi.read16(st +% 0x20)) != 0) {
            rt.r[0] = rt.asrConst((@as(u32, abi.read16(st +% 0x32)) +% 3) << 16, 16);
            rt.r[1] = rt.sext16(abi.read16(st +% 0x34));
            rt.r[2] = 0;
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08043C27)) return;
        }
        const st2 = abi.read32(r4_ptr);
        const v20_s: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x20)));
        const limit_s: i32 = @bitCast(@as(u32, abi.read8(abi.read32(0x08043C60) +% 0x37)) -% (abi.read16(st2 +% 0x26) -% 1));
        if (v20_s < limit_s) {
            rt.r[0] = rt.asrConst((@as(u32, abi.read16(st2 +% 0x32)) +% 3) << 16, 16);
            rt.r[1] = rt.asrConst((@as(u32, abi.read16(st2 +% 0x34)) +% abi.read16(st2 +% 0x36) +% 4) << 16, 16);
            rt.r[2] = 1;
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08043C57)) return;
        }
    }
    abi.retLr();
}


pub fn uiIntelSetupPortraitScreenAbi() callconv(.c) void {
    if (!abi.enter(0x080443D8)) return;
    var r6_dirty: u32 = 0;
    const r5_ptr = abi.read32(0x0804443C);
    const st = abi.read32(r5_ptr);
    const v3e: i32 = @bitCast(rt.sext8(abi.read8(st +% 0x3E)));
    if (v3e <= 9) {
        const key_ptr = abi.read32(abi.read32(0x08044440));
        const k2 = abi.read16(key_ptr +% 2);
        if ((k2 & 0xC0) != 0) {
            if ((k2 & 0x40) != 0) {
                const cur1e: i32 = @bitCast(rt.sext16(abi.read16(st +% 0x1E)));
                if (cur1e == abi.read8(abi.read32(0x08044444) +% 0x36)) {
                    abi.retLr();
                    return;
                }
                rt.r[0] = 1;
                if (!abi.call(uiIntelInitBg1StyleDirtyAbi, 0x0804441D)) return;
                const st1 = abi.read32(r5_ptr);
                const new1e = abi.read16(st1 +% 0x1E) -% 1;
                abi.write16(st1 +% 0x1E, new1e);
                r6_dirty = 1;
                if (new1e == abi.read16(st1 +% 0x20) and @as(i32, @bitCast(rt.sext16(abi.read16(st1 +% 0x20)))) > 0) {
                    abi.write16(st1 +% 0x20, abi.read16(st1 +% 0x20) -% 1);
                    abi.write8(st1 +% 0x3E, 2);
                } else {
                    const st2 = abi.read32(abi.read32(0x08044460));
                    if (rt.sext16(abi.read16(st2 +% 0x1E)) == rt.sext16(abi.read16(st2 +% 0x20)) -% 1) {
                        abi.write16(st2 +% 0x20, abi.read16(st2 +% 0x20) -% 1);
                        abi.write8(st2 +% 0x3E, 2);
                    }
                }
                if (!abi.call(uiIntelStateHelperBAbi, 0x080444E5)) return;
                if (!abi.call(uiIntelStateHelperCAbi, 0x080444E9)) return;
            } else {
                const cur1e: i32 = @bitCast(rt.sext16(abi.read16(st +% 0x1E)));
                const r4_ptr = abi.read32(0x08044494) +% 0x37;
                if (cur1e == abi.read8(r4_ptr)) {
                    abi.retLr();
                    return;
                }
                rt.r[0] = 2;
                if (!abi.call(uiIntelInitBg1StyleDirtyAbi, 0x0804447D)) return;
                const st1 = abi.read32(r5_ptr);
                abi.write16(st1 +% 0x1E, abi.read16(st1 +% 0x1E) +% 1);
                r6_dirty = 1;
                const lim1: i32 = @as(i32, abi.read8(r4_ptr)) + 1;
                const c26_1: i32 = @as(i32, abi.read16(st1 +% 0x26));
                const r4_diff: i32 = if (lim1 >= c26_1)
                    @bitCast(rt.asrConst((@as(u32, abi.read8(r4_ptr)) -% (@as(u32, abi.read16(st1 +% 0x26)) -% 1)) << 16, 16))
                else
                    0;
                const st2 = abi.read32(abi.read32(0x080444EC));
                const c1e: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x1E)));
                const c20: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x20)));
                const c26: i32 = @as(i32, abi.read16(st2 +% 0x26)) - 1;
                const scroll_down = (c1e -% c20 == c26 and c20 < r4_diff) or (c1e -% (c20 +% 1) >= c26);
                if (scroll_down) {
                    abi.write16(st2 +% 0x20, abi.read16(st2 +% 0x20) +% 1);
                    abi.write8(st2 +% 0x3E, 2);
                }
                if (!abi.call(uiIntelStateHelperBAbi, 0x080444E5)) return;
                if (!abi.call(uiIntelStateHelperCAbi, 0x080444E9)) return;
            }
        } else if (abi.read8(abi.read32(0x08044540) +% 1) == 3 and (abi.read16(key_ptr +% 4) & (@as(u32, 0xCC) << 2)) != 0) {
            const page_tbl = abi.read32(0x08044544);
            var slot_iter: u32 = 0;
            while (slot_iter <= 8) : (slot_iter = (slot_iter +% 1) & 0xFFFF) {
                if (!abi.call(uiIntelStateHelperCAbi, 0x0804450D)) return;
                const k4 = abi.read16(abi.read32(abi.read32(0x08044548)) +% 4);
                if ((k4 & (@as(u32, 0x88) << 1)) != 0) {
                    abi.write8(page_tbl, abi.read8(page_tbl) +% 1);
                    rt.r[0] = 4;
                    if (!abi.call(uiIntelInitBg1StyleDirtyAbi, 0x0804452D)) return;
                    if (abi.read8(page_tbl) > 8) abi.write8(page_tbl, 2);
                    abi.write8(abi.read32(abi.read32(0x0804454C)) +% 0x3D, 2);
                } else {
                    const p2 = abi.read32(0x08044628);
                    abi.write8(p2, abi.read8(p2) -% 1);
                    rt.r[0] = 3;
                    if (!abi.call(uiIntelInitBg1StyleDirtyAbi, 0x0804455F)) return;
                    if (abi.read8(p2) <= 1) abi.write8(p2, 8);
                    abi.write8(abi.read32(abi.read32(0x0804462C)) +% 0x3D, 1);
                }
                const st_x = abi.read32(abi.read32(0x0804462C));
                const base1e = abi.read16(st_x +% 0x1E) -% abi.read16(st_x +% 0x20);
                const new20 = abi.read8(abi.read8(page_tbl) +% abi.read32(0x08044630));
                abi.write16(st_x +% 0x20, new20);
                abi.write16(st_x +% 0x1E, base1e +% new20);
                rt.r[0] = abi.read8(page_tbl);
                if (!abi.call(campaign.minimap.populateAvailableMapsForMode, 0x08044593)) return;
                if ((rt.r[0] & 0xFF) == 1) break;
            }
            const st_f = abi.read32(abi.read32(0x0804462C));
            const cur1e_f: i32 = @bitCast(rt.sext16(abi.read16(st_f +% 0x1E)));
            const lim_f = abi.read8(abi.read32(0x08044634) +% 0x37);
            if (cur1e_f > lim_f) abi.write16(st_f +% 0x1E, lim_f);
            if (!abi.call(uiIntelStateHelperBAbi, 0x080445BB)) return;
            abi.write8(abi.read32(abi.read32(0x0804462C)) +% 0x3E, 0xA);
            r6_dirty = 1;
        }
    }
    if (r6_dirty == 1) {
        if (!sound.playSfxCall(0x67, 0x080445CF)) return;
        const r5_b = abi.read32(0x0804462C);
        abi.write16(abi.read32(r5_b) +% 0x24, 0);
        rt.r[0] = abi.read32(0x08044638);
        if (!proc.killProcByCallbackCall(0x080445DF)) return;
        rt.r[0] = abi.read32(0x0804463C);
        if (!proc.killProcByCallbackCall(0x080445E5)) return;
        rt.r[0] = abi.read32(0x08044638);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x080445ED)) return;
        if (abi.read8(abi.read32(0x08044640) +% 1) == 4) {
            rt.r[0] = abi.read8(rt.sext16(abi.read16(abi.read32(r5_b) +% 0x1E)) +% abi.read32(0x08044634) +% 4);
            if (!abi.call(battle.fx.linkFxKillAndAllocSlotAbi, 0x08044607)) return;
        }
        rt.r[0] = abi.read16(abi.read32(r5_b) +% 0x1E);
        if (!abi.call(uiIntelUploadSmallCoPortraitAbi, 0x0804460F)) return;
        if (!abi.call(uiIntelUploadCoTagsAndPalAbi, 0x08044613)) return;
    }
    const st_end = abi.read32(abi.read32(0x0804462C));
    rt.r[0] = abi.read16(st_end +% 0x26);
    rt.r[1] = abi.read16(st_end +% 0x20);
    rt.r[2] = 3;
    if (!abi.call(uiIntelFillRectAndDmaAbi, 0x08044621)) return;
    abi.retLr();
}


pub fn uiIntelDrawDivPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0804473C)) return;
    const r5_st = abi.read32(abi.read32(0x08044850));
    const x_base: u32 = abi.read16(r5_st +% 0x32);
    var y_cur: u32 = (@as(u32, abi.read16(r5_st +% 0x34)) +% 2) & 0xFFFF;
    const r8_raw: u32 = abi.read16(r5_st +% 0x26);
    const r7_cnt: u32 = @as(u32, abi.read8(abi.read32(0x08044854) +% 0x37)) +% 1;
    const r8_clamped: u32 = if (@as(i32, @bitCast(r8_raw)) <= @as(i32, @bitCast(r7_cnt))) r8_raw else r7_cnt;
    const r4_h: u32 = abi.read16(r5_st +% 0x36);
    rt.r[0] = ((((r4_h << 5) -% r4_h) << 2) +% r4_h) << 2;
    rt.r[1] = r7_cnt;
    if (!math.divSigned32Call(0x08044779)) return;
    rt.r[0] = rt.r[0] *% rt.sext16(abi.read16(r5_st +% 0x20));
    rt.r[1] = @as(u32, 0xFA) << 1;
    if (!math.divSigned32Call(0x08044787)) return;
    y_cur = (y_cur +% rt.r[0]) & 0xFFFF;
    const num: u32 = r4_h *% 0x64;
    rt.r[0] = r7_cnt *% 0x64;
    rt.r[1] = r8_clamped;
    if (!math.divSigned32Call(0x08044799)) return;
    rt.r[1] = rt.r[0];
    rt.r[0] = num;
    if (!math.divSigned32Call(0x080447A1)) return;
    const r1_full = rt.r[0] << 16;
    const r1_s: i32 = @bitCast(rt.asrConst(r1_full, 16));
    const r0_adj: i32 = if (r1_s < 0) r1_s + 0xF else r1_s;
    var whole_tiles: u32 = (@as(u32, @bitCast(r0_adj)) << 12) >> 16;
    while (whole_tiles != 0) : (whole_tiles = (whole_tiles -% 1) & 0xFFFF) {
        rt.r[0] = rt.asrConst(x_base << 16, 16);
        rt.r[1] = rt.asrConst(y_cur << 16, 16);
        rt.r[2] = abi.read32(0x08044858);
        rt.r[3] = abi.read32(0x0804485C);
        if (!hw.drawDispatchCall(0x080447C7)) return;
        y_cur = (y_cur +% 0x10) & 0xFFFF;
    }
    const rem_s: u32 = @as(u32, @bitCast(r1_s -% ((r0_adj >> 4) << 4))) & 0xFFFF;
    if (rem_s != 0) {
        rt.r[0] = rt.asrConst(x_base << 16, 16);
        rt.r[1] = rt.asrConst(y_cur << 16, 16);
        rt.r[2] = abi.read32(abi.read32(0x08044860) +% ((rem_s -% 1) << 2));
        rt.r[3] = abi.read32(0x0804485C);
        if (!hw.drawDispatchCall(0x0804480B)) return;
    }
    if (abi.read8(abi.read32(0x08044864) +% 1) == 3) {
        const st2 = abi.read32(abi.read32(0x08044850));
        const sum20_26 = rt.sext16(abi.read16(st2 +% 0x20)) +% abi.read16(st2 +% 0x26);
        const lim = @as(u32, abi.read8(abi.read32(0x08044854) +% 0x37)) +% 1;
        if (sum20_26 == lim) {
            rt.r[0] = rt.sext16(abi.read16(st2 +% 0x32));
            rt.r[1] = rt.asrConst((@as(u32, abi.read16(st2 +% 0x34)) +% abi.read16(st2 +% 0x36) +% 1) << 16, 16);
            rt.r[2] = abi.read32(0x08044868);
            rt.r[3] = abi.read32(0x0804485C);
            if (!hw.drawDispatchCall(0x08044843)) return;
        }
    }
    abi.retLr();
}


pub fn uiIntelDrawFullStatsTableAbi() callconv(.c) void {
    if (!abi.enter(0x080448B0)) return;
    rt.r[13] -%= 8;
    const r5_ptr = abi.read32(0x080449C4);
    const m_id: u32 = abi.read8(rt.sext16(abi.read16(abi.read32(r5_ptr) +% 0x1E)) +% abi.read32(0x080449C0) +% 4);
    const mode = abi.read8(abi.read32(0x080449C8) +% 1);
    if (mode == 2) {
        const tbl = abi.read32(0x080449CC);
        const off: u32 = (m_id -% 0x60) *% 40;
        if (abi.read16(tbl +% off +% 2) != 0) {
            rt.r[0] = 8;
            rt.r[1] = 0x70;
            rt.r[2] = abi.read32(0x080449D0);
            rt.r[3] = abi.read32(0x080449D4);
            if (!hw.drawDispatchCall(0x080448ED)) return;
            rt.r[0] = 0x1A;
            rt.r[1] = 0x74;
            rt.r[2] = abi.read32(0x080449D8);
            rt.r[3] = abi.read32(0x080449DC);
            if (!hw.drawDispatchCall(0x080448F9)) return;
            if (!abi.call(screens.uiScreenDrawDivModPanelAbi, 0x080448FD)) return;
        }
        const ctx4 = abi.read32(0x080449E0);
        rt.r[0] = 2;
        rt.r[1] = 0x80;
        rt.r[2] = ctx4;
        rt.r[3] = abi.read32(0x080449E4);
        if (!hw.drawDispatchCall(0x0804490B)) return;
        rt.r[0] = 2;
        rt.r[1] = 0x90;
        rt.r[2] = ctx4;
        rt.r[3] = abi.read32(0x080449E8);
        if (!hw.drawDispatchCall(0x08044917)) return;
        rt.r[0] = 0;
        rt.r[1] = 0x68;
        rt.r[2] = abi.read32(0x080449EC);
        rt.r[3] = abi.read32(0x080449F0);
        if (!hw.drawDispatchCall(0x08044923)) return;
        const st = abi.read32(r5_ptr);
        abi.write32(rt.r[13], 0x10);
        abi.write32(rt.r[13] +% 4, 4);
        rt.r[0] = 0x47;
        rt.r[1] = 0;
        rt.r[2] = abi.read16(st +% 0x20);
        rt.r[3] = abi.read16(st +% 0x26);
        if (!abi.call(uiIntelDrawRankBadgeAbi, 0x08044939)) return;
        if (!abi.call(uiIntelDrawFlaggedLabelAbi, 0x0804493D)) return;
    } else if (mode == 3) {
        const r4_ptr = abi.read32(0x080449C4);
        const st = abi.read32(r4_ptr);
        const ctx5 = abi.read32(0x080449D0);
        rt.r[0] = (2 -% abi.read16(st +% 0x38)) & abi.read32(0x080449F4);
        rt.r[1] = 0x30;
        rt.r[2] = ctx5;
        rt.r[3] = abi.read32(0x080449F8);
        if (!hw.drawDispatchCall(0x08044961)) return;
        rt.r[0] = rt.asrConst((@as(u32, abi.read16(abi.read32(r4_ptr) +% 0x3A)) +% 0x3E) << 16, 16);
        rt.r[1] = 0x30;
        rt.r[2] = ctx5;
        rt.r[3] = abi.read32(0x080449FC);
        if (!hw.drawDispatchCall(0x08044975)) return;
    }
    var set_flag_8d0 = (m_id > 0xA3);
    if (!set_flag_8d0) {
        rt.r[0] = m_id;
        if (!abi.call(campaign.world_map.campaignMissionFlagSetSlotAbi, 0x0804497F)) return;
        if ((rt.r[0] & 0xFF) == 0) {
            set_flag_8d0 = true;
        } else if (abi.read8(abi.read32(abi.read32(0x080449C4)) +% (@as(u32, 0x8D) << 4)) == 0) {
            const hud_tbl = abi.read32(0x080449C0);
            rt.r[0] = 0x98;
            rt.r[1] = 0x10;
            rt.r[2] = abi.read8(hud_tbl);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449A1)) return;
            rt.r[0] = 0xB0;
            rt.r[1] = 0x10;
            rt.r[2] = abi.read8(hud_tbl +% 1);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449AB)) return;
            rt.r[0] = 0xC8;
            rt.r[1] = 0x10;
            rt.r[2] = abi.read8(hud_tbl +% 2);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449B5)) return;
            rt.r[0] = 0xE0;
            rt.r[1] = 0x10;
            rt.r[2] = abi.read8(hud_tbl +% 3);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449BF)) return;
        }
    }
    if (set_flag_8d0) {
        abi.write8(abi.read32(abi.read32(0x08044AB0)) +% (@as(u32, 0x8D) << 4), 1);
    }
    rt.r[0] = 0x90;
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x08044AB4);
    rt.r[3] = abi.read32(0x08044AB8);
    if (!hw.drawDispatchCall(0x08044A1B)) return;
    rt.r[0] = 0x60;
    rt.r[1] = 7;
    if (!abi.call(dialogs.uiDlgResultMenuStep33Abi, 0x08044A23)) return;
    if (abi.read8(abi.read32(0x08044ABC) +% 0x32) != 0 and m_id > 0xA3) {
        if (@as(i32, @bitCast(rt.sext8(abi.read8(abi.read32(abi.read32(0x08044AB0)) +% 0x3E)))) == 0 and abi.read16(abi.read32(0x08044AC0)) > 6) {
            rt.r[0] = m_id;
            if (!abi.call(campaign.world_map.campaignSaveSlotDivCalcAbi, 0x08044A4F)) return;
            var pal_off = ((rt.r[0] & 0xFF) << 5) -% 0x20;
            rt.r[0] = abi.read32(abi.read32(0x08044AC4)) >> 2;
            rt.r[1] = 0xF;
            if (!math.modUnsigned32Call(0x08044A63)) return;
            pal_off +%= (rt.r[0] << 1) +% abi.read32(0x08044AC8);
            rt.r[0] = pal_off;
            rt.r[1] = abi.read32(0x08044ACC);
            rt.r[2] = 2;
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08044A75)) return;
            const p2 = abi.read32(0x08044AD0);
            const v2 = abi.read16(p2);
            if (v2 <= 0xF or v2 > abi.read32(0x08044AD4)) {
                const v0 = abi.read16(abi.read32(0x08044AD8));
                const r3_c: u32 = @as(u32, 0x86) << 2;
                rt.r[0] = (r3_c -% v0) & (r3_c -% 0x19);
                rt.r[1] = (0xE8 -% v2) & 0xFF;
                rt.r[2] = abi.read32(0x08044ADC);
                rt.r[3] = abi.read32(0x08044AE0);
                if (!hw.drawDispatchCall(0x08044AA9)) return;
            }
        }
    }
    rt.r[13] +%= 8;
    abi.retLr();
}


pub fn uiIntelDrawArmyHudCardAbi() callconv(.c) void {
    if (!abi.enter(0x08040328)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r4_ptr = abi.read32(0x08040394);
    rt.r[0] = abi.read8(abi.read32(r4_ptr) +% 0x5F);
    if (!abi.call(unit.records.isArmyAlive, 0x08040337)) return;
    if ((rt.r[0] & 0xFF) != 0) {
        rt.r[0] = 0x98;
        rt.r[1] = 0x70;
        rt.r[2] = abi.read8(abi.read32(r4_ptr) +% 0x5F);
        if (!abi.call(battle.damage.showArmyHudOverlayCard, 0x0804034B)) return;
    }
    if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x0804034F)) return;
    const r5_flag = rt.r[0] & 0xFF;
    const k4 = abi.read16(abi.read32(abi.read32(0x08040398)) +% 4);
    if ((k4 & (@as(u32, 0xCC) << 2)) != 0) {
        const p5b = abi.read32(r4_ptr) +% 0x5B;
        abi.write8(p5b, abi.read8(p5b) +% 1);
        if ((k4 & (@as(u32, 0x88) << 2)) != 0) {
            const p5f = abi.read32(r4_ptr) +% 0x5F;
            const cur = abi.read8(p5f) -% 1;
            abi.write8(p5f, if (cur == 0) @truncate(r5_flag) else cur);
        } else {
            const p5f = abi.read32(r4_ptr) +% 0x5F;
            const cur = abi.read8(p5f);
            abi.write8(p5f, if (cur >= r5_flag) 1 else cur +% 1);
            const p5b_2 = abi.read32(abi.read32(0x08040448)) +% 0x5B;
            abi.write8(p5b_2, abi.read8(p5b_2) +% 1);
        }
        const r4_b = abi.read32(0x08040448);
        rt.r[0] = abi.read8(abi.read32(r4_b) +% 0x5F);
        if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x080403C9)) return;
        const st_x = abi.read32(r4_b);
        abi.write8(st_x +% 0x61, abi.read8(st_x +% 0x61) +% 1);
        abi.write8(st_x +% 0x5E, abi.read8(st_x +% 0x5E) +% 1);
    }
    const r4_c = abi.read32(0x08040448);
    const v5f: u32 = abi.read8(abi.read32(r4_c) +% 0x5F);
    rt.r[0] = 4;
    rt.r[1] = 0x28;
    rt.r[2] = abi.read32(0x0804044C);
    rt.r[3] = ((v5f << 2) +% (@as(u32, 0xAE) << 1)) | (@as(u32, 0x80) << 7);
    if (!hw.drawDispatchCall(0x080403FF)) return;
    rt.r[0] = 8;
    rt.r[1] = 0x20;
    rt.r[2] = abi.read32(0x08040450);
    rt.r[3] = abi.read32(0x08040454);
    if (!hw.drawDispatchCall(0x0804040B)) return;
    runIntelPaletteRowFrom0804040C(r4_c);
}


fn drawIntelMinimapRows(
    r10_tile: u32,
    w_addr: u32,
    dst_addr: u32,
    pal_addr: u32,
    fill_val_addr: u32,
    row_bias: u32,
    fill_y: u32,
    fill_h: u32,
    comptime fill_ret: u32,
) bool {
    const w: u32 = abi.read8(abi.read32(w_addr));
    const dst = abi.read32(dst_addr);
    const pal_bits = @as(u32, 0xCC) << 2 | abi.read32(pal_addr);
    var y: u32 = 0;
    while (@as(i32, @bitCast(y)) < 2) : (y = (y +% 1) & 0xFFFF) {
        const y_s: i32 = @bitCast(rt.asrConst(y << 16, 16));
        const row_off = @as(u32, @bitCast(y_s +% @as(i32, @intCast(row_bias)))) << 5;
        const src_row = w *% @as(u32, @bitCast(y_s +% 0x12));
        var x: u32 = 0;
        while (@as(i32, @bitCast(x)) < @as(i32, @intCast(w))) : (x = (x +% 1) & 0xFFFF) {
            const x_s: i32 = @bitCast(rt.asrConst(x << 16, 16));
            const src_idx = @as(u32, @bitCast(@as(i32, @bitCast(src_row)) +% x_s));
            const tile = abi.read16(r10_tile +% (src_idx << 1) +% 2) +% pal_bits;
            const dst_idx = @as(u32, @bitCast(@as(i32, @bitCast(row_off)) +% x_s));
            abi.write16(dst +% (dst_idx << 1), @truncate(tile));
        }
    }
    abi.write32(rt.r[13], fill_h);
    abi.write32(rt.r[13] +% 4, abi.read32(fill_val_addr));
    rt.r[0] = dst;
    rt.r[1] = 0;
    rt.r[2] = fill_y;
    rt.r[3] = 0x1E;
    return hw.fillTileRectCall(fill_ret);
}

pub fn uiIntelCopyAutoAndDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x08040BDC)) return;
    rt.r[13] -%= 0x14;
    const r10_tile = abi.read32(0x08040C1C);
    abi.write32(rt.r[13], abi.read32(0x08040C24));
    rt.r[0] = abi.read32(0x08040C20);
    rt.r[1] = r10_tile;
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!hw.copyTileRectCall(0x08040BFD)) return;
    const r4_a = abi.read32(0x08040C28);
    rt.r[0] = r4_a;
    rt.r[1] = 0x38;
    if (!battle.damage.resolveCombatStateCall(0x08040C07)) return;
    rt.r[0] = (rt.r[0] +% r4_a) & 0xFFFF;
    rt.r[1] = 0x3C;
    if (!battle.damage.resolveCombatStateCall(0x08040C15)) return;
    var r4_b: u32 = @as(u32, 0xB0) << 1;
    var i: u32 = 1;
    while (true) {
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040C55)) return;
        if (i > (rt.r[0] & 0xFF)) break;
        const entry = abi.read32(abi.read32(0x08040CD4)) +% (0x68 *% i);
        rt.r[0] = r4_b;
        rt.r[1] = (@as(u32, abi.read8(entry +% 0x1A)) -% 1) & 0xFFFF;
        if (!battle.damage.resolveCombatStateCall(0x08040C45)) return;
        r4_b = (r4_b +% rt.r[0]) & 0xFFFF;
        i = (i +% 1) & 0xFF;
    }
    rt.r[0] = @as(u32, 0xB8) << 1;
    rt.r[1] = 0x32;
    if (!battle.damage.resolveCombatStateCall(0x08040C69)) return;
    rt.r[0] = abi.read32(0x08040CD8);
    rt.r[1] = abi.read32(0x08040CDC);
    if (!dma.copyVramCheckedCall(0x08040C71)) return;
    rt.r[0] = abi.read32(0x08040CE0);
    rt.r[1] = abi.read32(0x08040CE4);
    if (!dma.copyVramCheckedCall(0x08040C79)) return;
    rt.r[0] = abi.read32(0x08040CE8);
    rt.r[1] = abi.read32(0x08040CEC);
    if (!dma.copyVramCheckedCall(0x08040C81)) return;
    const pal_tbl = abi.read32(0x08040CF0);
    const pal_src = abi.read32(0x08040CF4);
    rt.r[0] = (@as(u32, abi.read8(pal_tbl +% 4)) << 5) +% pal_src;
    rt.r[1] = @as(u32, 0xA0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08040C95)) return;
    rt.r[0] = (@as(u32, abi.read8(pal_tbl +% 0xCC)) << 5) +% pal_src;
    rt.r[1] = @as(u32, 0xA8) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08040CA9)) return;
    rt.r[0] = (@as(u32, abi.read8(pal_tbl +% 0x4C)) << 5) +% pal_src;
    rt.r[1] = @as(u32, 0xB0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08040CBB)) return;
    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x08040CC1)) return;
    if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040CC5)) return;
    const mode = rt.r[0] & 0xFF;
    if (mode == 2) {
        if (!drawIntelMinimapRows(r10_tile, 0x08040D78, 0x08040D7C, 0x08040D80, 0x08040D84, 0xE, 0x10, 4, 0x08040D75)) return;
    } else if (mode == 3) {
        if (!drawIntelMinimapRows(r10_tile, 0x08040EA4, 0x08040EA8, 0x08040EAC, 0x08040EB0, 0x10, 0x12, 2, 0x08040E05)) return;
    }
    rt.r[0] = abi.read32(0x08040EB4);
    rt.r[1] = @as(u32, 0x98) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08040E11)) return;
    rt.r[0] = abi.read32(0x08040EB8);
    rt.r[1] = abi.read32(0x08040EBC);
    rt.r[2] = @as(u32, 0xC0) << 1;
    if (!dma.copyAutoAbiCall(0x08040E1D)) return;
    rt.r[0] = abi.read32(0x08040EC0);
    rt.r[1] = abi.read32(0x08040EC4);
    rt.r[2] = 0xE0;
    if (!dma.copyAutoAbiCall(0x08040E27)) return;
    rt.r[0] = abi.read32(0x08040EC8);
    rt.r[1] = abi.read32(0x08040ECC);
    rt.r[2] = @as(u32, 0x90) << 1;
    if (!dma.copyAutoAbiCall(0x08040E33)) return;
    const st_holder = abi.read32(0x08040ED0);
    const st_base = abi.read32(st_holder);
    for (0..5) |k| {
        abi.write32(st_base +% 0x28 +% (@as(u32, @intCast(k)) << 2), 0);
    }
    const dims = abi.read32(abi.read32(0x08040ED4));
    const mw: i32 = @as(i32, abi.read16(dims));
    const mh: i32 = @as(i32, abi.read16(dims +% 2));
    const row_offs_base = abi.read32(dims) +% abi.read32(0x08040ED8);
    const tiles_base = abi.read32(dims) +% abi.read32(0x08040EDC);
    const jtbl = abi.read32(0x08040EE0);
    var my: i32 = 0;
    while (my < mh) : (my += 1) {
        const row_off = abi.read16(row_offs_base +% (@as(u32, @intCast(my)) << 1));
        var mx: i32 = 0;
        while (mx < mw) : (mx += 1) {
            const tile_byte = abi.read8(tiles_base +% row_off +% @as(u32, @intCast(mx)));
            const prop_kind = (tile_byte & 0x1F) -% 6;
            if (prop_kind <= 8) {
                const target = abi.read32(jtbl +% (@as(u32, prop_kind) << 2)) & ~@as(u32, 1);
                if (target == 0x08040F1E) {
                    const owner: u32 = tile_byte >> 5;
                    const cnt_ptr = abi.read32(st_holder) +% 0x28 +% (owner << 2);
                    abi.write32(cnt_ptr, abi.read32(cnt_ptr) +% 1);
                } else if (target != 0x08040F34) {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                }
            }
        }
    }
    const st_sum = abi.read32(st_holder);
    var total: u32 = 0;
    for (0..5) |k| {
        total +%= abi.read32(st_sum +% 0x28 +% (@as(u32, @intCast(k)) << 2));
    }
    abi.write32(st_sum +% 0x24, total);
    if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x08040F93)) return;
    const meta_ptr = rt.r[0];
    const spr_ctx = abi.read32(0x08040FD4);
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0x11;
    rt.r[1] = 1;
    rt.r[2] = spr_ctx;
    rt.r[3] = meta_ptr;
    if (!sprite_anim.spawnSpriteAnimCall(0x08040FAB)) return;
    const val_fd8 = abi.read16(abi.read32(0x08040FD8));
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = if (val_fd8 > 0x63) 0x1C else 0x1B;
    rt.r[1] = 3;
    rt.r[2] = spr_ctx;
    rt.r[3] = val_fd8;
    if (!sprite_anim.spawnSpriteAnimExCall(0x08040FC5)) return;
    var row_y: u32 = 8;
    var idx: u32 = 1;
    var flag_cnt: u32 = 0;
    while (true) {
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08041263)) return;
        flag_cnt = rt.r[0] & 0xFF;
        if (idx > flag_cnt) break;
        const arr = abi.read32(abi.read32(0x08041050));
        const entry_off = idx *% 0x68;
        const entry_ptr = arr +% entry_off;
        const v14 = abi.read16(entry_ptr +% 0x14);
        if (v14 != 0) {
            const y_s = rt.asrConst((idx << 17) +% (@as(u32, 0xC0) << 11), 16);
            const ctx_sp = abi.read32(0x08041054);
            const arg3_a = abi.read32(0x08041058);
            const arg3_b = abi.read32(0x08041060);
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, 0);
            rt.r[0] = 3;
            rt.r[1] = y_s;
            rt.r[2] = ctx_sp;
            rt.r[3] = arg3_a;
            if (!sprite_anim.spawnSpriteAnimCall(0x08041011)) return;
            abi.write32(abi.read32(abi.read32(0x0804105C)) +% 0x3C +% (idx << 2), 0xFF);
            const ry_s = rt.asrConst(row_y << 16, 16);
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, 0);
            rt.r[0] = 0xE;
            rt.r[1] = ry_s;
            rt.r[2] = ctx_sp;
            rt.r[3] = arg3_b;
            if (!sprite_anim.spawnSpriteAnimCall(0x08041039)) return;
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, 0);
            rt.r[0] = 0x15;
            rt.r[1] = y_s;
            rt.r[2] = ctx_sp;
            rt.r[3] = arg3_b;
            if (!sprite_anim.spawnSpriteAnimCall(0x08041049)) return;
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, 0);
            rt.r[0] = 0x1C;
            rt.r[1] = y_s;
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410D7)) return;
        } else {
            const v1b = abi.read8(entry_ptr +% 0x1B);
            if (v1b == 0) {
                const y_s = rt.asrConst((idx << 17) +% (@as(u32, 0xC0) << 11), 16);
                const ctx_sp = abi.read32(0x080410D8);
                const arg3_b = abi.read32(0x080410DC);
                abi.write32(rt.r[13], 0x8000);
                abi.write32(rt.r[13] +% 4, 0);
                rt.r[0] = 3;
                rt.r[1] = y_s;
                rt.r[2] = ctx_sp;
                rt.r[3] = arg3_b;
                if (!sprite_anim.spawnSpriteAnimCall(0x0804108B)) return;
                abi.write32(abi.read32(abi.read32(0x080410E0)) +% 0x3C +% (idx << 2), 0xFF);
                const ry_s = rt.asrConst(row_y << 16, 16);
                abi.write32(rt.r[13], 0x8000);
                abi.write32(rt.r[13] +% 4, 0);
                rt.r[0] = 0xE;
                rt.r[1] = ry_s;
                rt.r[2] = ctx_sp;
                rt.r[3] = arg3_b;
                if (!sprite_anim.spawnSpriteAnimCall(0x080410B3)) return;
                abi.write32(rt.r[13], 0x8000);
                abi.write32(rt.r[13] +% 4, 0);
                rt.r[0] = 0x15;
                rt.r[1] = y_s;
                rt.r[2] = ctx_sp;
                rt.r[3] = arg3_b;
                if (!sprite_anim.spawnSpriteAnimCall(0x080410C7)) return;
                abi.write32(rt.r[13], 0x8000);
                abi.write32(rt.r[13] +% 4, 0);
                rt.r[0] = 0x1C;
                rt.r[1] = y_s;
                rt.r[2] = ctx_sp;
                rt.r[3] = arg3_b;
                if (!sprite_anim.spawnSpriteAnimCall(0x080410D7)) return;
            } else {
                const y_odd = rt.asrConst(((idx << 1) +% 6) << 16, 16);
                const r10_spr = abi.read32(0x080411A4);
                const v1a_spr = abi.read32(abi.read32(0x080411A8) +% (@as(u32, abi.read8(entry_ptr +% 0x1A)) << 2));
                abi.write32(rt.r[13], 0x8000);
                abi.write32(rt.r[13] +% 4, 0);
                rt.r[0] = 3;
                rt.r[1] = y_odd;
                rt.r[2] = r10_spr;
                rt.r[3] = v1a_spr;
                if (!sprite_anim.spawnSpriteAnimCall(0x08041113)) return;
                const st_div = abi.read32(abi.read32(0x080411AC));
                rt.r[0] = 0x64 *% abi.read32(st_div +% 0x28 +% (idx << 2));
                rt.r[1] = abi.read32(st_div +% 0x24);
                if (!math.divUnsigned32Call(0x08041133)) return;
                abi.write32(st_div +% 0x3C +% (idx << 2), rt.r[0]);
                const r3_b = abi.read32(0x080411B0);
                var skip_81 = (abi.read8(r3_b +% 0xD) == 0);
                if (!skip_81) {
                    const arr2 = abi.read32(abi.read32(0x080411B4));
                    const team_cur = abi.read8(arr2 +% entry_off +% 0x26);
                    const team_p = abi.read8(arr2 +% (0x68 *% abi.read16(abi.read32(0x080411B8))) +% 0x26);
                    skip_81 = (team_cur == team_p);
                }
                const ry_s = rt.asrConst(row_y << 16, 16);
                if (skip_81) {
                    const arr2 = abi.read32(abi.read32(0x080411B4));
                    abi.write32(rt.r[13], 0x8000);
                    abi.write32(rt.r[13] +% 4, 0);
                    rt.r[0] = 0xE;
                    rt.r[1] = ry_s;
                    rt.r[2] = r10_spr;
                    rt.r[3] = abi.read8(arr2 +% entry_off +% 0x10);
                    if (!sprite_anim.spawnSpriteAnimExCall(0x08041179)) return;
                    const arr3 = abi.read32(abi.read32(0x080411B4));
                    abi.write32(rt.r[13], 0x8000);
                    abi.write32(rt.r[13] +% 4, 0);
                    rt.r[0] = 0x15;
                    rt.r[1] = y_odd;
                    rt.r[2] = r10_spr;
                    rt.r[3] = abi.read32(arr3 +% entry_off +% 8);
                    if (!sprite_anim.spawnSpriteAnimExCall(0x0804118F)) return;
                    const arr4 = abi.read32(abi.read32(0x080411B4));
                    abi.write32(rt.r[13], 0x8000);
                    abi.write32(rt.r[13] +% 4, 0);
                    rt.r[0] = 0x1C;
                    rt.r[1] = y_odd;
                    rt.r[2] = r10_spr;
                    rt.r[3] = abi.read32(arr4 +% entry_off);
                    if (!sprite_anim.spawnSpriteAnimExCall(0x080411A3)) return;
                } else {
                    const vis_flag = abi.read8(r3_b +% 0x30) | abi.read8(r3_b +% 0x31);
                    if (vis_flag != 0) {
                        const arr2 = abi.read32(abi.read32(0x080411B4));
                        abi.write32(rt.r[13], 0x8000);
                        abi.write32(rt.r[13] +% 4, 0);
                        rt.r[0] = 0xE;
                        rt.r[1] = ry_s;
                        rt.r[2] = r10_spr;
                        rt.r[3] = abi.read8(arr2 +% entry_off +% 0x10);
                        if (!sprite_anim.spawnSpriteAnimExCall(0x080411E5)) return;
                        const arr3 = abi.read32(abi.read32(0x08041200));
                        abi.write32(rt.r[13], 0x8000);
                        abi.write32(rt.r[13] +% 4, 0);
                        rt.r[0] = 0x15;
                        rt.r[1] = y_odd;
                        rt.r[2] = r10_spr;
                        rt.r[3] = abi.read32(arr3 +% entry_off +% 8);
                        if (!sprite_anim.spawnSpriteAnimExCall(0x080411FD)) return;
                    } else {
                        const q_spr = abi.read32(0x080412A8);
                        abi.write32(rt.r[13], 0x8000);
                        abi.write32(rt.r[13] +% 4, vis_flag);
                        rt.r[0] = 0xE;
                        rt.r[1] = ry_s;
                        rt.r[2] = r10_spr;
                        rt.r[3] = q_spr;
                        if (!sprite_anim.spawnSpriteAnimCall(0x0804121D)) return;
                        abi.write32(rt.r[13], 0x8000);
                        abi.write32(rt.r[13] +% 4, vis_flag);
                        rt.r[0] = 0x15;
                        rt.r[1] = y_odd;
                        rt.r[2] = r10_spr;
                        rt.r[3] = q_spr;
                        if (!sprite_anim.spawnSpriteAnimCall(0x0804122F)) return;
                    }
                    abi.write32(rt.r[13], 0x8000);
                    abi.write32(rt.r[13] +% 4, 0);
                    rt.r[0] = 0x1C;
                    rt.r[1] = rt.asrConst((idx +% 6) << 16, 16);
                    rt.r[2] = abi.read32(0x080412AC);
                    rt.r[3] = abi.read32(0x080412A8);
                    if (!sprite_anim.spawnSpriteAnimCall(0x0804124B)) return;
                }
            }
        }
        row_y = (row_y +% 2) & 0xFFFF;
        idx = (idx +% 1) & 0xFFFF;
    }
    const r1_b = abi.read32(0x080412B0);
    const ry_s = rt.asrConst(row_y << 16, 16);
    if (abi.read8(r1_b +% 0xD) == 0 or (abi.read8(r1_b +% 0x30) | abi.read8(r1_b +% 0x31)) != 0) {
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[0] = 0xE;
        rt.r[1] = ry_s;
        rt.r[2] = abi.read32(0x080412AC);
        rt.r[3] = abi.read8(abi.read32(abi.read32(0x080412B4)) +% 0x10);
        if (!sprite_anim.spawnSpriteAnimExCall(0x080412A7)) return;
    } else {
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[0] = 0xE;
        rt.r[1] = ry_s;
        rt.r[2] = abi.read32(0x08041318);
        rt.r[3] = abi.read32(0x0804131C);
        if (!sprite_anim.spawnSpriteAnimCall(0x080412D1)) return;
    }
    if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x080412D5)) return;
    const f_end = rt.r[0] & 0xFF;
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 3;
    rt.r[1] = rt.asrConst((((f_end << 24) >> 7) +% (@as(u32, 0x80) << 12)), 16);
    rt.r[2] = abi.read32(0x08041318);
    rt.r[3] = abi.read32(0x08041320);
    if (!sprite_anim.spawnSpriteAnimCall(0x080412F7)) return;
    const st_end = abi.read32(abi.read32(0x08041324));
    rt.r[0] = 0x64 *% abi.read32(st_end +% 0x28);
    rt.r[1] = abi.read32(st_end +% 0x24);
    if (!math.divUnsigned32Call(0x08041307)) return;
    abi.write32(st_end +% 0x3C, rt.r[0]);
    rt.r[13] +%= 0x14;
    abi.retLr();
}

pub fn uiIntelEvalMapMetaDivAAbi() callconv(.c) void {
    if (!abi.enter(0x08040EB8)) return;
    abi.retLr();
}

pub fn uiIntelEvalMapMetaDivBAbi() callconv(.c) void {
    if (!abi.enter(0x08040F1E)) return;
    abi.retLr();
}

pub fn uiIntelFillRectAndDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08043008)) return;
    rt.r[13] -%= 0x20;
    var r8_count: u32 = rt.r[0] & 0xFFFF;
    var r6_arg1: u32 = rt.r[1] & 0xFFFF;
    const r12_arg2: u32 = rt.r[2] & 0xFFFF;
    var r8_flag: u32 = 0;
    var sp18: u32 = 0;
    const r4_ptr = abi.read32(0x0804307C);
    const st0 = abi.read32(r4_ptr);
    if (@as(i32, @bitCast(rt.sext8(abi.read8(st0 +% 0x3E)))) < 0) {
        abi.write8(st0 +% 0x3E, abi.read8(st0 +% 0x3E) +% 1);
    }
    const st1 = abi.read32(r4_ptr);
    const v3e: i32 = @bitCast(rt.sext8(abi.read8(st1 +% 0x3E)));
    if (v3e == 0) {
        rt.r[13] +%= 0x20;
        abi.retLr();
        return;
    }
    const lim_count: u32 = @as(u32, abi.read8(abi.read32(0x08043080) +% 0x37)) +% 1;
    if (@as(i32, @bitCast(r8_count)) > @as(i32, @intCast(lim_count))) r8_count = lim_count;
    var sp10: u32 = 0;
    var sp14: u32 = 8;
    var run_tail_40 = false;
    var do_mode_3_tail = false;
    if (v3e <= 9) {
        if (v3e == 1) {
            abi.write8(st1 +% 0x3E, 0xFE);
        } else if (v3e == 2) {
            if ((abi.read8(st1 +% 0x40) & 1) != 0) r6_arg1 = (r6_arg1 -% 1) & 0xFFFF;
            sp18 = 1;
            abi.write8(st1 +% 0x3E, @truncate(@as(u32, @bitCast(v3e)) -% 1));
        }
        run_tail_40 = true;
    } else {
        const tbl_idx: i32 = @bitCast(rt.asrConst((@as(u32, @bitCast(v3e)) -% 0xA) << 24, 24));
        if (tbl_idx <= 0x10) {
            const target = abi.read32(abi.read32(0x080431F8) +% (@as(u32, @intCast(tbl_idx)) << 2)) & ~@as(u32, 1);
            if (target == 0x08043240) {
                abi.write8(st1 +% 0x3F, @truncate(r8_count));
                const r10_v: u32 = (abi.read8(st1 +% 0x3E) -% 9) & 0xFF;
                if ((abi.read8(st1 +% 0x40) & 1) != 0) {
                    sp10 = r10_v;
                } else {
                    sp14 = (8 -% r10_v) & 0xFF;
                }
                abi.write8(st1 +% 0x3E, abi.read8(st1 +% 0x3E) +% 1);
                r8_flag = 1;
            } else if (target == 0x08043288) {
                const v3f_s: i32 = @bitCast(rt.sext8(abi.read8(st1 +% 0x3F)));
                if (@as(i32, @bitCast(r8_count)) == v3f_s) {
                    rt.r[0] = 0;
                    if (!unit.records.lookupUnitRecordCall(0x0804329F)) return;
                    abi.write32(rt.r[13], 0xE);
                    abi.write32(rt.r[13] +% 4, @as(u32, 0xBA) << 1);
                    rt.r[0] = abi.read32(r4_ptr) +% 0x4A;
                    rt.r[1] = 0;
                    rt.r[2] = 0;
                    rt.r[3] = 0xB;
                    if (!hw.fillTileRectCall(0x080432B7)) return;
                    rt.r[0] = r12_arg2;
                    if (!abi.call(dialogs.uiDlgBgTileSetup13Abi, 0x080432BD)) return;
                }
                const st2 = abi.read32(r4_ptr);
                abi.write8(st2 +% 0x3F, abi.read8(st2 +% 0x3F) -% 1);
                rt.r[0] = r6_arg1;
                rt.r[1] = r12_arg2;
                rt.r[2] = abi.read8(st2 +% 0x3F);
                if (!abi.call(uiIntelMissionFlagSpawnAnimAbi, 0x080432D5)) return;
                const st3 = abi.read32(r4_ptr);
                if (@as(i32, @bitCast(rt.sext8(abi.read8(st3 +% 0x3F)))) == 0) {
                    abi.write8(st3 +% 0x3E, abi.read8(st3 +% 0x3E) +% 1);
                }
            } else if (target == 0x080432EE) {
                const r10_v: u32 = (0x1A -% abi.read8(st1 +% 0x3E)) & 0xFF;
                if ((abi.read8(st1 +% 0x40) & 1) != 0) {
                    sp14 = (8 -% r10_v) & 0xFF;
                } else {
                    sp10 = r10_v;
                }
                const v3e_s: i32 = @bitCast(rt.sext8(abi.read8(st1 +% 0x3E)));
                abi.write8(st1 +% 0x3E, if (v3e_s > 0x19) 1 else abi.read8(st1 +% 0x3E) +% 1);
                r8_flag = 1;
            } else {
                dispatch.awre_cpu_bx(target | 1);
                return;
            }
        }
        do_mode_3_tail = true;
    }

    if (run_tail_40) {
        abi.write32(rt.r[13], 0xF);
        abi.write32(rt.r[13] +% 4, @as(u32, 0xBA) << 1);
        rt.r[0] = abi.read32(r4_ptr) +% 0x4A;
        rt.r[1] = 0;
        rt.r[2] = 0;
        rt.r[3] = 0xB;
        if (!hw.fillTileRectCall(0x080430BB)) return;
        const total_flags: i32 = @as(i32, @bitCast(r8_count +% sp18));
        var k: i32 = 0;
        while (k < total_flags) : (k += 1) {
            rt.r[0] = r6_arg1;
            rt.r[1] = r12_arg2;
            rt.r[2] = @intCast(k);
            if (!abi.call(uiIntelMissionFlagSpawnAnimAbi, 0x080430D1)) return;
        }
        if (r8_count != 0) {
            const dst4 = abi.read32(0x080431C0);
            var row: u32 = 0;
            while (row < r8_count) : (row = (row +% 1) & 0xFF) {
                const dst_r = ((row << 1) +% sp18) << 5;
                const src_r = (((@as(u32, abi.read8(abi.read32(r4_ptr) +% 0x3C)) +% (row << 1)) << 5) +% 1);
                const src_base = abi.read32(r4_ptr) +% 0x4A;
                var col: u32 = 0;
                while (col <= 0xA) : (col = (col +% 1) & 0xFF) {
                    abi.write16(dst4 +% ((src_r +% col) << 1), abi.read16(src_base +% ((dst_r +% col) << 1)));
                    abi.write16(dst4 +% ((src_r +% 0x20 +% col) << 1), abi.read16(src_base +% ((dst_r +% 0x20 +% col) << 1)));
                }
            }
        }
        if (abi.read8(abi.read32(0x080431C4) +% 1) == 3) {
            rt.r[0] = r12_arg2;
            if (!abi.call(dialogs.uiDlgBgTileSetup13Abi, 0x08043169)) return;
            const dst4 = abi.read32(0x080431C0);
            const src_base = abi.read32(abi.read32(0x080431BC)) +% abi.read32(0x080431C8);
            var col: u32 = 0;
            while (col <= 7) : (col = (col +% 1) & 0xFF) {
                abi.write16(dst4 +% ((col +% 0x81) << 1), abi.read16(src_base +% (col << 1)));
                abi.write16(dst4 +% ((col +% 0xA1) << 1), abi.read16(src_base +% ((col +% 0x20) << 1)));
            }
        }
        const b1: u32 = abi.read8(abi.read32(0x080431D0) +% 1) & 0x1F;
        rt.r[0] = abi.read32(0x080431CC);
        rt.r[1] = (b1 << 11) +% abi.read32(0x080431D4);
        rt.r[2] = @as(u32, 0xF4) << 2;
        if (!dma.enqueueOrCopyAbiCall(0x080431BB)) return;
    } else if (do_mode_3_tail and r8_flag == 1) {
        const dst5 = abi.read32(0x08043460);
        abi.write32(rt.r[13], 0x10);
        abi.write32(rt.r[13] +% 4, @as(u32, 0xBA) << 1);
        rt.r[0] = dst5;
        rt.r[1] = 1;
        rt.r[2] = 4;
        rt.r[3] = 8;
        if (!hw.fillTileRectCall(0x0804335B)) return;
        const r4_tiles_ptr = abi.read32(0x08043464);
        if (sp10 < sp14) {
            const col_cnt = sp14 -% sp10;
            if (sp10 == 0) {
                var row: u32 = 0;
                while (row < r8_count) : (row = (row +% 1) & 0xFF) {
                    const src_base = abi.read32(r4_tiles_ptr) +% 0x4A;
                    const dst_row = (((@as(u32, abi.read8(abi.read32(r4_tiles_ptr) +% 0x3C)) +% (row << 1)) << 5) +% 1);
                    const src_row = row << 6;
                    var n: u32 = 0;
                    var c = sp10;
                    while (c < sp14) : ({
                        c = (c +% 1) & 0xFF;
                        n = (n +% 1) & 0xFF;
                    }) {
                        abi.write16(dst5 +% ((dst_row +% c) << 1), abi.read16(src_base +% ((src_row +% n) << 1)));
                        abi.write16(dst5 +% ((dst_row +% 0x20 +% c) << 1), abi.read16(src_base +% ((src_row +% 0x20 +% n) << 1)));
                    }
                }
            }
            if (r8_count == 0) {
                const src_base = abi.read32(r4_tiles_ptr) +% abi.read32(0x08043468);
                var n: u32 = 0;
                var c = sp10;
                while (c < sp14) : ({
                    c = (c +% 1) & 0xFF;
                    n = (n +% 1) & 0xFF;
                }) {
                    abi.write16(dst5 +% ((c +% 0x81) << 1), abi.read16(src_base +% (n << 1)));
                    abi.write16(dst5 +% ((c +% 0xA1) << 1), abi.read16(src_base +% ((n +% 0x20) << 1)));
                }
                _ = col_cnt;
            }
        }
        const b1: u32 = abi.read8(abi.read32(0x0804346C) +% 1) & 0x1F;
        rt.r[0] = abi.read32(0x08043474);
        rt.r[1] = (b1 << 11) +% abi.read32(0x08043470);
        rt.r[2] = @as(u32, 0xF4) << 2;
        if (!dma.enqueueOrCopyAbiCall(0x0804344F)) return;
    }

    rt.r[13] +%= 0x20;
    abi.retLr();
}

pub fn uiIntelInitOverviewScreenAbi() callconv(.c) void {
    if (!abi.enter(0x08043F04)) return;
    rt.r[13] -%= 4;

    rt.r[0] = 0xCE;
    if (!abi.call(sound.switchBgmAndSyncVolume, 0x08043F0F)) return;
    rt.r[0] = abi.read32(0x08043FC4);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08043F15)) return;
    if (!abi.call(dma.copyBgTilemapBlockA, 0x08043F19)) return;
    rt.r[0] = 5;
    if (!abi.call(state.init.stateUploadPaletteAndUpdateSaveAbi, 0x08043F1F)) return;

    const p_fc8 = abi.read32(0x08043FC8);
    abi.write8(p_fc8 +% 1, (abi.read8(p_fc8 +% 1) & 0x3F) | 0x40);
    if (!abi.call(uiIntelSummaryHelperAbi, 0x08043F31)) return;
    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x08043F37)) return;

    const st = abi.read32(abi.read32(0x08043FCC));
    abi.write16(st +% 0x1E, 0);
    abi.write16(st +% 0x20, 0);
    abi.write16(st +% 0x24, 0);
    abi.write16(st +% 0x38, 0);
    abi.write16(st +% 0x3A, 0);
    abi.write8(st +% 0x3D, 0);
    abi.write8(st +% 0x3E, 0);
    abi.write8(st +% 0x40, 0);
    abi.write8(st +% 0x41, 0);
    abi.write8(st +% 0x42, 0);

    const p_fd0 = abi.read32(0x08043FD0);
    abi.write8(p_fd0, 0);
    abi.write8(p_fd0 +% 1, 0);

    for (0..16) |row| {
        for (0..32) |col| {
            abi.write16(st +% 0x4A +% (@as(u32, @intCast(row)) * 64) +% (@as(u32, @intCast(col)) * 2), 0x174);
        }
    }

    if (abi.read8(abi.read32(0x08043FD4) +% 1) != 3) {
        rt.r[0] = abi.read8(abi.read32(0x08044154));
        rt.r[1] = abi.read8(abi.read32(0x08044158));
        if (!abi.call(uiIntelStateHelperAAbi, 0x08044039)) return;
        abi.write8(abi.read32(0x0804415C), 2);
    } else {
        const p_fd8 = abi.read32(0x08043FD8);
        if (abi.read8(p_fd8) <= 1) abi.write8(p_fd8, 2);
        rt.r[0] = abi.read8(p_fd8);
        if (!abi.call(campaign.minimap.populateAvailableMapsForMode, 0x08043FBB)) return;

        var call_helper = (rt.r[0] & 0xFF) != 0;
        if (!call_helper) {
            const p_020 = abi.read32(0x08044020);
            var slot_iter: u32 = 0;
            while (slot_iter <= 8) : (slot_iter = (slot_iter +% 1) & 0xFF) {
                rt.r[0] = abi.read8(p_020);
                if (!abi.call(campaign.minimap.populateAvailableMapsForMode, 0x08044001)) return;
                if ((rt.r[0] & 0xFF) == 1) {
                    call_helper = true;
                    break;
                }
                const nxt = abi.read8(p_020) +% 1;
                abi.write8(p_020, if (nxt <= 8) nxt else 2);
            }
        }
        if (call_helper) {
            const idx = @as(u32, abi.read8(abi.read32(0x08044020)));
            rt.r[0] = abi.read8(idx +% abi.read32(0x08044024));
            rt.r[1] = abi.read8(idx +% abi.read32(0x08044028));
            if (!abi.call(uiIntelStateHelperAAbi, 0x0804401D)) return;
        }
    }

    if (!abi.call(proc.winBoxStyleInitAAbi, 0x08044043)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x08044047)) return;
    rt.r[0] = abi.read32(0x08044160);
    rt.r[1] = abi.read32(0x08044164);
    rt.r[2] = @as(u32, 0x80) << 4;
    if (!dma.copyAutoAbiCall(0x08044053)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x08044057)) return;
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804405B)) return;

    const st_x = abi.read32(abi.read32(0x08044168));
    rt.r[0] = 0;
    rt.r[1] = (@as(u32, abi.read16(st_x +% 0x28)) +% ((@as(u32, abi.read16(st_x +% 0x1E)) -% @as(u32, abi.read16(st_x +% 0x20))) << 4)) & 0xFFFF;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload9Abi, 0x08044075)) return;

    var r4: u32 = 0x150;
    rt.r[0] = r4;
    rt.r[1] = 0x43;
    if (!battle.damage.resolveCombatStateCall(0x08044081)) return;
    rt.r[0] = (rt.r[0] +% r4) & 0xFFFF;
    rt.r[1] = 0x44;
    if (!battle.damage.resolveCombatStateCall(0x0804408D)) return;
    rt.r[0] = 0x28;
    rt.r[1] = 0x32;
    if (!battle.damage.resolveCombatStateCall(0x08044095)) return;
    r4 = (rt.r[0] +% 0x28) & 0xFFFF;
    inline for ([_]u32{ 0x33, 0x46, 0x47, 0x48, 0x49 }, [_]u32{ 0x080440A5, 0x080440B3, 0x080440C1, 0x080440CF, 0x080440DD }) |arg1, ret_lr| {
        rt.r[0] = r4;
        rt.r[1] = arg1;
        if (!battle.damage.resolveCombatStateCall(ret_lr)) return;
        r4 = (r4 +% rt.r[0]) & 0xFFFF;
    }
    rt.r[0] = 0x50;
    rt.r[1] = 0x4C;
    if (!battle.damage.resolveCombatStateCall(0x080440E5)) return;
    rt.r[0] = (rt.r[0] +% 0x50) & 0xFFFF;
    rt.r[1] = 0x4D;
    if (!battle.damage.resolveCombatStateCall(0x080440F1)) return;

    const r4_tbl = abi.read32(0x0804416C);
    const r5_src = abi.read32(0x08044170);
    rt.r[0] = (@as(u32, abi.read8(r4_tbl +% (@as(u32, 0xCA) << 1))) << 5) +% r5_src;
    rt.r[1] = @as(u32, 0xA8) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804410B)) return;
    rt.r[0] = (@as(u32, abi.read8(r4_tbl +% (@as(u32, 0x8D) << 2))) << 5) +% r5_src;
    rt.r[1] = @as(u32, 0x90) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08044121)) return;
    rt.r[0] = abi.read32(0x08044174);
    rt.r[1] = @as(u32, 0xF0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804412D)) return;
    rt.r[0] = abi.read32(0x08044178);
    rt.r[1] = 1;
    if (!proc.spawnProcCall(0x08044135)) return;

    if (abi.read8(abi.read32(0x0804417C) +% 1) == 3) {
        rt.r[0] = (@as(u32, abi.read8(r4_tbl +% (@as(u32, 0x99) << 2))) << 5) +% r5_src;
        rt.r[1] = @as(u32, 0xF8) << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x08044153)) return;
    } else {
        rt.r[0] = abi.read32(0x08044274);
        rt.r[1] = abi.read32(0x08044278);
        if (!dma.copyVramCheckedCall(0x08044189)) return;
        rt.r[0] = abi.read32(0x0804427C);
        rt.r[1] = abi.read32(0x08044280);
        if (!dma.copyVramCheckedCall(0x08044191)) return;
        rt.r[0] = abi.read32(0x08044284);
        rt.r[1] = @as(u32, 0xF8) << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x0804419D)) return;
    }

    rt.r[0] = 0x10;
    rt.r[1] = 0xB8;
    rt.r[2] = 0xC;
    if (!abi.call(uiIntelCopyPalSyncRegAbi, 0x080441A7)) return;

    const r7_pal = abi.read32(0x08044288);
    rt.r[0] = r7_pal;
    rt.r[1] = @as(u32, 0xA0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080441B5)) return;
    rt.r[0] = abi.read32(0x0804428C);
    rt.r[1] = 0x60;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080441BF)) return;
    rt.r[0] = abi.read32(0x08044290);
    rt.r[1] = abi.read32(0x08044294);
    rt.r[2] = @as(u32, 0x80) << 2;
    if (!dma.copyAutoAbiCall(0x080441CD)) return;
    rt.r[0] = abi.read32(0x08044298);
    rt.r[1] = 0xA0;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080441D7)) return;
    rt.r[0] = 0;
    if (!abi.call(uiIntelCopyPalAndScoreDivAbi, 0x080441DD)) return;

    const r4_st = abi.read32(0x0804429C);
    rt.r[0] = abi.read16(abi.read32(r4_st) +% 0x1E);
    if (!abi.call(uiIntelUploadSmallCoPortraitAbi, 0x080441E7)) return;

    const cur_st = abi.read32(r4_st);
    abi.write8(cur_st +% 0x3E, 1);
    rt.r[0] = abi.read16(cur_st +% 0x26);
    rt.r[1] = abi.read16(cur_st +% 0x20);
    rt.r[2] = 3;
    if (!abi.call(uiIntelFillRectAndDmaAbi, 0x080441FB)) return;

    rt.r[0] = abi.read32(0x080442A0);
    rt.r[1] = @as(u32, 0xB0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08044207)) return;
    const r4_p = abi.read32(0x080442A4);
    rt.r[0] = r4_p;
    rt.r[1] = 0x80;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08044213)) return;
    rt.r[0] = r4_p;
    rt.r[1] = @as(u32, 0xC0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804421F)) return;

    rt.r[0] = abi.read32(0x080442A8);
    rt.r[1] = abi.read32(0x080442AC);
    if (!hw.syncDisplayRegCall(0x08044227)) return;
    rt.r[0] = abi.read32(0x080442B0);
    rt.r[1] = abi.read32(0x080442B4);
    if (!hw.syncDisplayRegCall(0x0804422F)) return;

    const r5_dst = abi.read32(0x080442B8);
    const r4_h = @as(u32, 0x80) << 7;
    abi.write32(rt.r[13], r4_h);
    rt.r[0] = r5_dst;
    rt.r[1] = abi.read32(0x080442BC);
    rt.r[2] = 0;
    rt.r[3] = 1;
    if (!hw.copyTileRectCall(0x08044243)) return;

    if (abi.read8(abi.read32(0x080442C0) +% 1) == 2) {
        abi.write32(rt.r[13], r4_h);
        rt.r[0] = r5_dst;
        rt.r[1] = abi.read32(0x080442C4);
        rt.r[2] = 0;
        rt.r[3] = 4;
        if (!hw.copyTileRectCall(0x08044259)) return;
        rt.r[0] = abi.read32(0x080442C8);
        rt.r[1] = abi.read32(0x080442CC);
        rt.r[2] = @as(u32, 0x80) << 1;
        if (!dma.copyAutoAbiCall(0x08044265)) return;
        rt.r[0] = r7_pal -% 0x40;
        rt.r[1] = @as(u32, 0xA0) << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x08044271)) return;
    } else {
        abi.write32(rt.r[13], r4_h);
        rt.r[0] = r5_dst;
        rt.r[1] = abi.read32(0x08044328);
        rt.r[2] = 0;
        rt.r[3] = 4;
        if (!hw.copyTileRectCall(0x080442DF)) return;
        abi.write32(rt.r[13], r4_h);
        rt.r[0] = r5_dst;
        rt.r[1] = abi.read32(0x0804432C);
        rt.r[2] = 0;
        rt.r[3] = 7;
        if (!hw.copyTileRectCall(0x080442ED)) return;
    }

    abi.write32(rt.r[13], @as(u32, 0x80) << 7);
    rt.r[0] = abi.read32(0x08044330);
    rt.r[1] = abi.read32(0x08044334);
    rt.r[2] = 0x11;
    rt.r[3] = 1;
    if (!hw.copyTileRectCall(0x080442FF)) return;

    rt.r[0] = 1;
    rt.r[1] = 0x60;
    rt.r[2] = 7;
    rt.r[3] = 0;
    if (!abi.call(dialogs.uiDlgResultMenuStep32Abi, 0x0804430B)) return;
    if (!hw.markDisplayDirtyCall(0x0804430F)) return;
    if (!hw.markBgDirtyCall(0x08044313)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08044317)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0804431B)) return;
    if (!abi.call(uiIntelUploadCoTagsAndPalAbi, 0x0804431F)) return;

    rt.r[13] +%= 4;
    abi.retLr();
}


pub fn uiIntelDrawDispatchStubAbi() callconv(.c) void {
    if (!abi.enter(0x08040602)) return;
    rt.r[0] = rt.asrConst((@as(u32, abi.read8(rt.r[1])) +% rt.r[0] +% 0x83) << 16, 16);
    rt.r[1] = 1;
    rt.r[2] = abi.read32(0x08040624);
    rt.r[3] = abi.read32(0x08040628);
    if (!hw.drawDispatchCall(0x08040617)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiIntelSubScreenTailStubAbi() callconv(.c) void {
    if (!abi.enter(0x08044644)) return;
    abi.fetches(11);
    rt.r[1] = abi.read32(0x08044658);
    rt.r[0] = abi.read32(0x0804465C);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], 0x1E);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn uiIntelOpenSummaryPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08040A3E)) return;
    const r2_val = rt.r[2];
    rt.r[13] -%= 0x190;
    rt.r[6] = 0;
    const p5e = abi.read32(abi.read32(0x08040A60)) +% 0x5E;
    if (abi.read8(p5e) != 0) {
        abi.write8(p5e, @truncate(r2_val));
    } else {
        if (!abi.call(uiIntelBgShadowSfxUpdateAbi, 0x08040A69)) return;
    }
    if (!abi.call(uiIntelDrawArmyHudCardAbi, 0x08040A6D)) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiIntelKillProcCheckMetaAbi() callconv(.c) void {
    if (!abi.enter(0x08040A74)) return;
    var i: u32 = 0;
    while (true) {
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040A8B)) return;
        if (i >= (rt.r[0] & 0xFF)) break;
        rt.r[0] = abi.read32(0x08040A98);
        if (!proc.killProcByCallbackCall(0x08040A81)) return;
        i = (i +% 1) & 0xFFFF;
    }
    abi.retLr();
}

fn clearIntel4228Flags(r4_ptr: u32) void {
    abi.write8(abi.read32(r4_ptr) +% 0x41, 0);
    abi.write8(abi.read32(r4_ptr) +% 0x42, 0);
}

pub fn uiIntelRelease4228PanelAbi() callconv(.c) void {
    if (!abi.enter(0x080438B0)) return;
    const r4_ptr = abi.read32(0x080438DC);
    if (abi.read8(abi.read32(r4_ptr) +% abi.read32(0x080438E0)) == 0) {
        if (!abi.call(uiIntelPanelHelperStubAbi, 0x080438C5)) return;
    }
    if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x080438C9)) return;
    clearIntel4228Flags(r4_ptr);
    abi.retLr();
}

pub fn uiIntelKillProcAndRelease4228Abi() callconv(.c) void {
    if (!abi.enter(0x080438E4)) return;
    const r4_ptr = abi.read32(0x08043910);
    if (abi.read8(abi.read32(r4_ptr) +% 0x41) != 0) {
        if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x080438F7)) return;
        clearIntel4228Flags(r4_ptr);
    }
    rt.r[0] = abi.read32(0x08043914);
    if (!proc.killProcByCallbackCall(0x0804390B)) return;
    abi.retLr();
}


fn runIntelStateHelper(p_mode: u32, p_dst_a: u32, p_idx_a: u32, p_dst_b: u32, p_st: u32, off: u32) void {
    const mode = abi.read8(abi.read32(p_mode) +% 1);
    if (mode != 4) {
        const dst = if (mode == 3) abi.read8(abi.read32(p_idx_a)) +% abi.read32(p_dst_a) else abi.read32(p_dst_b);
        abi.write8(dst, @truncate(abi.read16(abi.read32(abi.read32(p_st)) +% off)));
    }
    abi.retLr();
}

pub fn uiIntelStateHelperBAbi() callconv(.c) void {
    if (!abi.enter(0x08043E80)) return;
    runIntelStateHelper(0x08043E98, 0x08043E9C, 0x08043EA0, 0x08043EB0, 0x08043EB4, 0x1E);
}

pub fn uiIntelStateHelperCAbi() callconv(.c) void {
    if (!abi.enter(0x08043EB8)) return;
    runIntelStateHelper(0x08043ED0, 0x08043ED4, 0x08043ED8, 0x08043EE8, 0x08043EEC, 0x20);
}

pub fn uiIntelInitBg1StyleDirtyAbi() callconv(.c) void {
    if (!abi.enter(0x080443AC)) return;
    const val = rt.r[0] & 0xFF;
    const r5_ptr = abi.read32(0x080443D4);
    if (abi.read8(abi.read32(r5_ptr) +% 0x40) != 0) {
        if (!abi.call(proc.winBoxStyleInitBAbi, 0x080443C3)) return;
        if (!hw.markBgDirtyCall(0x080443C7)) return;
    }
    abi.write8(abi.read32(r5_ptr) +% 0x40, @truncate(val));
    abi.retLr();
}

pub fn uiIntelRefreshPortraitWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0804486C)) return;
    const r0_ptr = abi.read32(0x080448A8);
    const st = abi.read32(r0_ptr);
    if (abi.read8(st +% abi.read32(0x080448AC)) != 0 and abi.read8(st +% 0x42) == 0) {
        if (!abi.call(uiIntelSetupPortraitScreenAbi, 0x0804488B)) return;
    }
    const st2 = abi.read32(r0_ptr);
    const diff = abi.read16(st2 +% 0x1E) -% abi.read16(st2 +% 0x20);
    rt.r[0] = 0;
    rt.r[1] = (@as(u32, abi.read16(st2 +% 0x28)) +% (diff << 4)) & 0xFFFF;
    if (!abi.call(uiIntelDrawMaskedParticleAbi, 0x080448A5)) return;
    abi.retLr();
}

pub fn uiIntelClearProcScoreWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08044B6C)) return;
    if (@as(i32, @bitCast(rt.sext8(abi.read8(abi.read32(abi.read32(0x08044B90)) +% 0x3E)))) == 0) {
        rt.r[0] = 1;
        if (!abi.call(uiIntelCopyPalAndScoreDivAbi, 0x08044B85)) return;
        rt.r[0] = abi.read8(abi.read32(0x08044B94));
        if (!proc.clearProcSlotCall(0x08044B8D)) return;
    }
    abi.retLr();
}

pub fn uiIntelClearProcSlotEndAbi() callconv(.c) void {
    if (!abi.enter(0x08044E34)) return;
    const p3 = abi.read32(0x08044E60);
    if (abi.read16(p3) <= 0xE) abi.write16(p3, abi.read16(p3) +% 1);
    abi.write16(abi.read32(0x08044E64), 0xF -% abi.read16(p3));
    if (abi.read16(p3) == 0xF) {
        rt.r[0] = abi.read8(abi.read32(0x08044E68));
        if (!proc.clearProcSlotCall(0x08044E5D)) return;
    }
    abi.retLr();
}


pub fn uiIntelCopyRectAndCommitAbi() callconv(.c) void {
    if (!abi.enter(0x080408F8)) return;
    const r5_dst = rt.r[5];
    const r4_arg = abi.read32(0x08040944);
    abi.write32(rt.r[13], r4_arg);
    rt.r[0] = r5_dst;
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!hw.copyTileRectCall(0x08040907)) return;
    abi.write32(rt.r[13], r4_arg);
    rt.r[0] = r5_dst;
    rt.r[1] = abi.read32(0x08040948);
    rt.r[2] = 0;
    rt.r[3] = 4;
    if (!hw.copyTileRectCall(0x08040915)) return;
    const idx5f: u32 = abi.read8(abi.read32(abi.read32(0x0804094C)) +% 0x5F);
    rt.r[0] = abi.read8(abi.read32(abi.read32(0x08040930)) +% (0x68 *% idx5f) +% 0x1D);
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload3Abi, 0x0804092D)) return;
    var j: u32 = 0;
    while (true) {
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040971)) return;
        if (j >= (rt.r[0] & 0xFF)) break;
        rt.r[0] = ((0x16 *% j) +% 0x24) & 0xFFFF;
        rt.r[1] = 0x10;
        rt.r[2] = (j << 18) >> 16;
        rt.r[3] = 4;
        if (!abi.call(dialogs.uiDlgAnimSlotSpawn1Abi, 0x08040967)) return;
        j = (j +% 1) & 0xFFFF;
    }
    if (!hw.markDisplayDirtyCall(0x0804097D)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08040981)) return;
    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiIntelBgShadowSfxUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08040988)) return;
    const keys = abi.read16(abi.read32(abi.read32(0x080409B4)) +% 4);
    if ((keys & 0xC0) == 0) {
        abi.retLr();
        return;
    }
    const is_up = (keys & 0x40) != 0;
    const ptr = if (is_up) abi.read32(0x080409B8) else abi.read32(0x080409F8);
    const p56 = abi.read32(ptr) +% 0x56;
    const v56 = abi.read8(p56);
    if (is_up) {
        if (v56 == 0) {
            abi.retLr();
            return;
        }
        abi.write8(p56, v56 -% 1);
    } else {
        if (v56 > 1) {
            abi.retLr();
            return;
        }
        abi.write8(p56, v56 +% 1);
    }
    const idx5f: u32 = abi.read8(abi.read32(ptr) +% 0x5F);
    rt.r[0] = abi.read8(abi.read32(abi.read32(0x080409FC)) +% (0x68 *% idx5f) +% 0x1D);
    if (!abi.call(dialogs.uiDlgProcSpawn3Abi, 0x080409E5)) return;
    if (!hw.markDisplayDirtyCall(0x080409E9)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080409ED)) return;
    if (!sound.playSfxCall(0x67, 0x080409F3)) return;
    abi.retLr();
}

fn runIntelTeardownAndPlaySfxTail(r4_ptr: u32, key_ptr: u32) void {
    const k = abi.read16(key_ptr +% 4) & 3;
    if (k == 0) {
        const p5e = abi.read32(abi.read32(0x08040A60)) +% 0x5E;
        if (abi.read8(p5e) != 0) {
            abi.write8(p5e, 0);
        } else {
            if (!abi.call(uiIntelBgShadowSfxUpdateAbi, 0x08040A69)) return;
        }
        if (!abi.call(uiIntelDrawArmyHudCardAbi, 0x08040A6D)) return;
    } else {
        if (!sound.playSfxCall(0x66, 0x08040A17)) return;
        rt.r[0] = abi.read32(0x08040A40);
        if (!proc.killProcByCallbackCall(0x08040A1D)) return;
        if (!abi.call(uiIntelKillProcCheckMetaAbi, 0x08040A21)) return;
        rt.r[0] = abi.read8(abi.read32(0x08040A44));
        if (!proc.clearProcSlotCall(0x08040A29)) return;
        if ((abi.read16(abi.read32(r4_ptr) +% 4) & 2) != 0) {
            abi.write16(abi.read32(0x08040A48), 1);
        }
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiIntelTeardownAndPlaySfxAAbi() callconv(.c) void {
    if (!abi.enter(0x08040A00)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4_ptr = abi.read32(0x08040A3C);
    runIntelTeardownAndPlaySfxTail(r4_ptr, abi.read32(r4_ptr));
}

pub fn uiIntelTeardownAndPlaySfxBAbi() callconv(.c) void {
    if (!abi.enter(0x08040A06)) return;
    runIntelTeardownAndPlaySfxTail(rt.r[4], rt.r[0]);
}

pub fn uiIntelSummaryHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08042E8C)) return;
    const is_mode2 = (abi.read8(abi.read32(0x08042EC4) +% 1) == 2);
    const dst = abi.read32(abi.read32(if (is_mode2) @as(u32, 0x08042EC8) else 0x08042F00));
    const vals: [10]u32 = if (is_mode2) blk: {
        const base = abi.read32(0x08042ECC);
        break :blk .{ 4, 0x29, base, base +% 0x58, 0x46, 0x50, 0x57, 0x30, 0x2C, 5 };
    } else blk: {
        const base = abi.read32(0x08042F04);
        break :blk .{ 6, 0x41, base, base +% 0x48, 0x4B, 0x43, 0x4F, 0x48, 0x4B, 8 };
    };
    for (0..9) |i| {
        abi.write16(dst +% 0x26 +% @as(u32, @intCast(i * 2)), @truncate(vals[i]));
    }
    abi.write8(dst +% 0x3C, @truncate(vals[9]));
    abi.retLr();
}


pub fn uiIntelPanelHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x08043780)) return;
    const st6 = abi.read32(abi.read32(0x080437EC));
    const st3 = abi.read32(abi.read32(0x080437F4));
    const bias = abi.read32(0x080437F0);
    const v0 = abi.read16(st6);
    const r4_x: u32 = if ((v0 & 1) != 0) bias else 0;
    const r2_x: u32 = @as(u32, v0) << 1;
    const lim_x = abi.read16(st3 +% 0x2E);
    const r5_x: u32 = if (@as(i32, @bitCast(r2_x)) > lim_x) (r2_x -% lim_x) & 0xFF else 0;
    abi.write16(abi.read32(0x080437F8), @truncate(abi.read16(st3 +% 0x2A) +% r5_x +% r4_x +% r2_x));
    const v1 = abi.read16(st6 +% 2);
    const r4_y: u32 = if ((v1 & 1) != 0) bias else 0;
    const r2_y: u32 = @as(u32, v1) << 1;
    const lim_y = abi.read16(st3 +% 0x30);
    const r5_y: u32 = if (@as(i32, @bitCast(r2_y)) > lim_y) (r2_y -% lim_y) & 0xFF else 0;
    abi.write16(abi.read32(0x080437FC), @truncate(abi.read16(st3 +% 0x2C) +% r5_y +% r4_y +% r2_y));
    abi.retLr();
}

pub fn uiIntelCopyPalSyncRegAbi() callconv(.c) void {
    if (!abi.enter(0x08043CC4)) return;
    const x0 = rt.r[0] & 0xFFFF;
    const r5 = rt.r[1] & 0xFFFF;
    const r6 = rt.r[2] & 0xFFFF;
    const dst_base = abi.read32(0x08043D20);
    rt.r[0] = abi.read32(0x08043D1C);
    rt.r[1] = ((x0 << 16) >> 11) +% dst_base;
    if (!hw.syncDisplayRegCall(0x08043CE1)) return;
    if (r5 != 0) {
        const tbl = abi.read32(0x08043D24);
        var i: u32 = 0;
        while (i <= 0x12) : (i = (i +% 1) & 0xFFFF) {
            rt.r[0] = abi.read32(tbl +% (i << 2));
            rt.r[1] = ((r5 +% (i << 3)) << 5) +% dst_base;
            if (!hw.syncDisplayRegCall(0x08043CFF)) return;
        }
        rt.r[0] = abi.read32(0x08043D28);
        rt.r[1] = ((r6 +% 0x11) << 21) >> 16;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x08043D15)) return;
    }
    abi.retLr();
}

pub fn uiIntelStateHelperAAbi() callconv(.c) void {
    if (!abi.enter(0x08043E28)) return;
    const v0 = rt.r[0] & 0xFF;
    const v1 = rt.r[1] & 0xFF;
    const holder = abi.read32(0x08043E78);
    const st = abi.read32(holder);
    abi.write16(st +% 0x1E, @truncate(v0));
    abi.write16(st +% 0x20, @truncate(v1));
    const lim: i32 = @as(i32, abi.read8(abi.read32(0x08043E7C) +% 0x37));
    var bad = (@as(i32, @bitCast(rt.sext16(abi.read16(st +% 0x1E)))) > lim);
    if (v1 != 0 and @as(i32, @bitCast(rt.sext16(abi.read16(st +% 0x20)))) +% @as(i32, abi.read16(st +% 0x26)) > lim + 1) {
        bad = true;
    }
    if (bad) {
        const st2 = abi.read32(holder);
        abi.write16(st2 +% 0x1E, 0);
        abi.write16(st2 +% 0x20, 0);
    }
    abi.retLr();
}

pub fn uiIntelDrawStatsRowWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08044AE4)) return;
    if (!abi.call(uiIntelDrawDivPanelAbi, 0x08044AEB)) return;
    const mode = abi.read8(abi.read32(0x08044AFC) +% 1);
    if (mode == 3 or mode == 2) {
        const st = abi.read32(abi.read32(if (mode == 3) @as(u32, 0x08044B18) else 0x08044B38));
        const tbl = abi.read32(if (mode == 3) @as(u32, 0x08044B1C) else 0x08044B3C);
        rt.r[0] = rt.sext16(abi.read16(st +% 0x32));
        rt.r[1] = rt.sext16(abi.read16(st +% 0x34));
        rt.r[2] = abi.read32(tbl +% if (mode == 3) @as(u32, 0) else 4);
        rt.r[3] = abi.read32(0x08044B40);
        if (!hw.drawDispatchCall(0x08044B37)) return;
    } else if (mode == 4) {
        const st = abi.read32(abi.read32(0x08044B60));
        rt.r[0] = rt.sext16(abi.read16(st +% 0x32));
        rt.r[1] = rt.sext16(abi.read16(st +% 0x34));
        rt.r[2] = abi.read32(abi.read32(0x08044B64) +% 8);
        rt.r[3] = abi.read32(0x08044B68);
        if (!hw.drawDispatchCall(0x08044B5B)) return;
    }
    abi.retLr();
}

pub fn uiIntelClearProcPlaySfxFlagAbi() callconv(.c) void {
    if (!abi.enter(0x08044B98)) return;
    const r5_ptr = abi.read32(0x08044BFC);
    const st = abi.read32(r5_ptr);
    const m_id = abi.read8(rt.sext16(abi.read16(st +% 0x1E)) +% abi.read32(0x08044BF8) +% 4);
    if (abi.read8(st +% 0x42) == 0) {
        rt.r[0] = m_id;
        if (!abi.call(campaign.world_map.campaignMissionFlagSetSlotAbi, 0x08044BBB)) return;
        if ((rt.r[0] & 0xFF) != 0) {
            if (!sound.playSfxCall(0x76, 0x08044BC7)) return;
        }
        if (!abi.call(uiIntelPanelHelperStubAbi, 0x08044BCB)) return;
        if (m_id > 0xA3) {
            const st2 = abi.read32(r5_ptr);
            if (abi.read8(st2 +% abi.read32(0x08044C00)) != 0) {
                abi.write16(abi.read32(0x08044C04), abi.read16(st2 +% 0x2A) +% 0x28);
                abi.write16(abi.read32(0x08044C08), abi.read16(st2 +% 0x2C) +% 0x20);
            }
        }
        rt.r[0] = abi.read8(abi.read32(0x08044C0C));
        if (!proc.clearProcSlotCall(0x08044BF3)) return;
    }
    abi.retLr();
}

