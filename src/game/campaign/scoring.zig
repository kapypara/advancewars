//! Lifted Advance Wars campaign/save unlock bitsets (`0x0201_F9A8`) and mission record accessors (`0x0201_F9F0`).

const std = @import("std");
const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const abi = @import("../abi.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");
const pathfinding = @import("../pathfinding.zig");

const save_flags = @import("save_flags.zig");

const bios = @import("../bios.zig");
const dispatch = @import("../dispatch.zig");
const main_loop = @import("../main_loop.zig");
const turn = @import("../turn.zig");
const battle = @import("../battle.zig");
const flow = @import("flow.zig");
const minimap = @import("minimap.zig");
const tutorials = @import("tutorials.zig");

const briefings = @import("briefings.zig");
const world_map = @import("world_map.zig");


/// Look up CO display metric `0x08040310([0x0803B390])`, offset/mask, and draw label via `0x0801B888` (`0x0803B368`).
pub fn campaignCoDisplayMetricDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0803B368)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x0803B390));
    if (!abi.call(save_flags.campaignMissionEntryField08Abi, 0x0803B373)) return;

    abi.fetches(14);
    const val = (abi.read16(abi.read32(0x0803B394)) +% rt.r[0]) & abi.read32(0x0803B398);
    abi.setRegNz(&rt.r[0], val);
    rt.r[1] = abi.read8(abi.read32(0x0803B39C));
    rt.r[2] = abi.read32(0x0803B3A0);
    rt.r[3] = abi.read32(0x0803B3A4);
    if (!hw.drawDispatchCall(0x0803B38B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Stop/release War Room sound (`0x0803D968`) and return to menu `0x08000C54(0)` (`0x0803DDFC`).
pub fn campaignStopWarRoomMusicToMenuAbi() callconv(.c) void {
    if (!abi.enter(0x0803DDFC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sound.startWarRoomMusicProcAbi, 0x0803DE03)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(menu.system.menuSetFlagAndSpawnProcAbi, 0x0803DE09)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set campaign mode `1` (`[0x0803DF2C]`) and select active War Room map from `[0x0803DF30] + 4` (`0x0803DF00`).
pub fn campaignSelectWarRoomMode1Abi() callconv(.c) void {
    if (!abi.enter(0x0803DF00)) return;
    world_map.setCampaignModeAndUnlock(1, 0x0803DF2C, 0x0803DF30, 0x0803DF34, false, 0x0803DF38, 0x0803DF0D, 0x0803DF25);
}

/// Update War Room slot `0x0803F314(u8(r0))` and commit `[0x0803F35C]` via `0x0803F628` (`0x0803F348`).
pub fn campaignWarRoomSlotUpdateCommitAbi() callconv(.c) void {
    if (!abi.enter(0x0803F348)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(campaignWarRoomSlotResetAndBuildAbi, 0x0803F353)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803F35C);
    if (!abi.call(campaignScoringApplyRankAndUnitsAbi, 0x0803F359)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Populate War Room / campaign map badge via `0x0803F3AC`, `0x080395A8`, `0x0803FB18`, and `0x0803902C` (`0x0803F244`).
pub fn campaignWarRoomBadgePopulateAbi() callconv(.c) void {
    if (!abi.enter(0x0803F244)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const a0 = rt.r[0];
    const a1 = rt.r[1];
    const buf = abi.read32(0x0803F288);
    rt.r[0] = abi.read32(0x0803F28C);
    rt.r[1] = buf;
    abi.setRegNz(&rt.r[2], 1);
    if (!abi.call(campaignWarRoomEvalPassAAbi, 0x0803F259)) return;

    abi.fetches(5);
    rt.r[0] = buf;
    if (!abi.call(state.loop.setTileInfoProcPtr, 0x0803F25F)) return;

    abi.fetches(4);
    if (!abi.call(unit.records.snapshotArmyTeamIds, 0x0803F263)) return;

    abi.fetches(17);
    const char_bank = ((abi.read32(abi.read32(0x0803F290)) << 28) >> 30) << 14;
    abi.write32(rt.r[13], 5);
    rt.r[0] = char_bank +% (@as(u32, 0xC0) << 19);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = a0;
    rt.r[3] = a1;
    if (!abi.call(state.init.stateResetPanelAndSpawnPromptAbi, 0x0803F281)) return;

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

/// Apply War Room CO/turn card `r0`/`r1` via `0x0801AC1C`, `0x0803F7BC`, `0x080246E4`, and `0x08021DF8` (`0x0803F2C8`).
pub fn campaignWarRoomCoTurnCardApplyAbi() callconv(.c) void {
    if (!abi.enter(0x0803F2C8)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a1 = rt.r[1];
    const buf = abi.read32(0x0803F30C);
    const tile_idx = ((rt.r[0] << 24) +% (@as(u32, 0xA0) << 19)) >> 24;
    abi.setRegNz(&rt.r[0], tile_idx);
    rt.r[1] = buf;
    if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x0803F2DF)) return;

    abi.fetches(6);
    rt.r[0] = a1;
    rt.r[1] = buf;
    if (!abi.call(world_map.campaignMissionResultCommitAbi, 0x0803F2E7)) return;

    abi.fetches(16);
    const cfg = abi.read32(0x0803F310);
    rt.r[0] = abi.read8(cfg +% 0x34);
    rt.r[1] = abi.read8(cfg +% 0x35);
    rt.r[2] = abi.read8(cfg +% 0x36);
    rt.r[3] = abi.read8(cfg +% 0x37);
    if (!abi.call(unit.actions.reorderUnitsByArmyOrder, 0x0803F303)) return;

    abi.fetches(4);
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0803F307)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

const CampaignDmaPair = struct {
    src_pool: u32,
    dst_pool: u32,
    ret: u32,
};

inline fn sext8i(v: u32) i32 {
    return @as(i8, @bitCast(@as(u8, @truncate(v))));
}

pub fn campaignScoringDrawDigitsAAbi() callconv(.c) void {
    if (!abi.enter(0x0803B1DC)) return;
    const saved_lr = rt.r[14];
    const ptr_addr = abi.read32(0x0803B278);
    const st = abi.read32(ptr_addr);
    const idx = sext8i(abi.read8(st +% 0x42));
    if (sext8i(abi.read8(st +% 0x36 +% @as(u32, @bitCast(idx)))) == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const x = (sext8i(abi.read8(st +% 0x20)) << 4) +% 4;
    const y = (sext8i(abi.read8(st +% 0x2B)) << 4) +% 4;
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    rt.r[2] = 8;
    rt.r[3] = 8;
    _ = abi.call(campaignScoringTableStepCAbi, 0);
    if ((rt.r[0] & 0xFF) == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const st2 = abi.read32(ptr_addr);
    const cam = abi.read32(abi.read32(0x0803B27C));
    const sx = @as(u32, @bitCast((sext8i(abi.read8(st2 +% 0x20)) << 4) -% @as(i32, abi.read16(cam +% 4)) +% 4)) & abi.read32(0x0803B280);
    const sy = @as(u32, @bitCast((sext8i(abi.read8(st2 +% 0x2B)) << 4) -% @as(i32, abi.read16(cam +% 6)) +% 4)) & 0xFF;
    const idx2 = sext8i(abi.read8(st2 +% 0x42));
    const val = sext8i(abi.read8(st2 +% 0x36 +% @as(u32, @bitCast(idx2))));
    rt.r[0] = sx;
    rt.r[1] = sy;
    rt.r[2] = @bitCast(val);
    _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0);
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringDrawSummaryRowAbi() callconv(.c) void {
    if (!abi.enter(0x0803B284)) return;
    const saved_lr = rt.r[14];
    const st_ptr_addr = abi.read32(0x0803B33C);
    var idx = sext8i(abi.read8(abi.read32(st_ptr_addr) +% 0x42));
    if (idx <= 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const tbl = abi.read32(0x0803B340);
    while (idx >= 0) : (idx -= 1) {
        const st = abi.read32(st_ptr_addr);
        const idx_u: u32 = @intCast(idx);
        const px = sext8i(abi.read8(st +% 0x20 +% idx_u)) << 4;
        const py = sext8i(abi.read8(st +% 0x2B +% idx_u)) << 4;
        rt.r[0] = @bitCast(px);
        rt.r[1] = @bitCast(py);
        rt.r[2] = 0x10;
        rt.r[3] = 0x10;
        _ = abi.call(campaignScoringTableStepCAbi, 0);
        if ((rt.r[0] & 0xFF) == 0) continue;

        const cam = abi.read32(abi.read32(0x0803B344));
        const dx = (@as(u32, @bitCast(px)) -% abi.read16(cam +% 4)) & abi.read32(0x0803B348);
        const dy = (@as(u32, @bitCast(py)) -% abi.read16(cam +% 6)) & 0xFF;

        rt.r[0] = idx_u;
        _ = abi.call(campaignScoringTableStepBAbi, 0);
        const row_b = rt.r[0] & 0xFF;

        rt.r[0] = idx_u;
        _ = abi.call(campaignScoringTableStepAAbi, 0);
        const row_a = rt.r[0] & 0xFF;

        const entry = abi.read16(tbl +% (row_a << 1) +% (row_b *% 10));
        rt.r[0] = dx;
        rt.r[1] = dy;
        rt.r[2] = abi.read32(0x0803B34C);
        rt.r[3] = entry | 0x3000;
        _ = hw.drawDispatchCall(0);
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringCopyAndWinFrameAbi() callconv(.c) void {
    if (!abi.enter(0x0803B690)) return;
    const saved_lr = rt.r[14];
    const str_ptr = rt.r[0];
    rt.r[0] = 0x3000;
    _ = abi.call(proc.winFrameTileApplyAbi, 0);
    const oam_dst = rt.r[0];

    rt.r[0] = abi.read32(0x0803B6F8);
    rt.r[1] = oam_dst;
    _ = dma.copyVramCheckedCall(0);

    var char_idx: u16 = 0;
    var slot_idx: u16 = 0;
    const glyph_tbl = abi.read32(0x0803B6FC);
    const vram_base = abi.read32(0x0803B700);
    const lut_base = abi.read32(0x0803B704);

    while (true) {
        const ch = abi.read8(str_ptr +% char_idx);
        if (ch == 0) break;
        char_idx +%= 1;
        if (ch != 0x20) {
            if (abi.read8(glyph_tbl) != 0) {
                var g: u16 = 0;
                while (true) {
                    const gc = abi.read8(glyph_tbl +% g);
                    if (gc == 0) break;
                    if (gc == ch) {
                        rt.r[0] = oam_dst +% (@as(u32, g) << 8);
                        rt.r[1] = vram_base +% (@as(u32, slot_idx) << 8) +% lut_base;
                        rt.r[2] = 0x100;
                        _ = dma.copyAutoAbiCall(0);
                        break;
                    }
                    g +%= 1;
                }
            }
            slot_idx +%= 1;
        }
    }

    rt.r[0] = oam_dst;
    _ = abi.call(proc.winFrameAttrApplyAbi, 0);
    rt.recompReturn(saved_lr);
}

inline fn sext16i(v: u32) i32 {
    return @as(i16, @bitCast(@as(u16, @truncate(v))));
}

pub fn campaignScoringTrigAnimateAbi() callconv(.c) void {
    if (!abi.enter(0x0803BDE0)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const cur: i32 = abi.read16(proc_ptr +% 0x24);
    var diff: i32 = 0x100 - cur;
    if (diff < 0) diff += 3;
    const next_scale: u16 = @truncate(@as(u32, @bitCast((diff >> 2) + cur)));
    abi.write16(proc_ptr +% 0x24, next_scale);

    rt.r[0] = 0;
    _ = math.cosDegCall(0);
    const pa: i16 = @truncate(math.divSigned32(sext16i(rt.r[0]) << 2, next_scale));

    rt.r[0] = 0;
    _ = math.sinDegCall(0);
    const pb: i16 = @truncate(math.divSigned32(-(sext16i(rt.r[0]) << 2), next_scale));

    rt.r[0] = 0;
    _ = math.sinDegCall(0);
    const pc: i16 = @truncate(math.divSigned32(sext16i(rt.r[0]) << 2, next_scale));

    rt.r[0] = 0;
    _ = math.cosDegCall(0);
    const pd: i16 = @truncate(math.divSigned32(sext16i(rt.r[0]) << 2, next_scale));

    const anim_id = sext16i(abi.read16(proc_ptr +% 0x28));
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], @bitCast(@as(i32, pd)));
    rt.r[0] = @bitCast(anim_id);
    rt.r[1] = @bitCast(@as(i32, pa));
    rt.r[2] = @bitCast(@as(i32, pb));
    rt.r[3] = @bitCast(@as(i32, pc));
    _ = sprite_anim.stepSpriteAnimCall(0);
    rt.r[13] +%= 4;

    if (abi.read16(proc_ptr +% 0x24) > 0xF9) {
        abi.write16(proc_ptr +% 0x24, 0);
        rt.r[0] = @bitCast(sext16i(abi.read16(proc_ptr +% 0x28)));
        _ = abi.call(state.init.stateStepAnimatorAndOamAbi, 0);
        rt.r[0] = abi.read8(abi.read32(0x0803BE88));
        _ = proc.clearProcSlotCall(0);
        rt.recompReturn(saved_lr);
        return;
    }

    const cam = abi.read32(abi.read32(0x0803BEF4));
    const dx = @as(i32, @intCast(abi.read8(proc_ptr +% 0x1E) << 4)) -% sext16i(abi.read16(cam +% 4)) +% 8;
    const dy = @as(i32, @intCast(abi.read8(proc_ptr +% 0x1F) << 4)) -% sext16i(abi.read16(cam +% 6)) +% 8;
    rt.r[0] = @bitCast(dx);
    rt.r[1] = @bitCast(dy);
    rt.r[2] = 0x40;
    _ = abi.call(proc.fadeSlotClearAllAbi, 0);
    if ((rt.r[0] & 0xFF) != 0) {
        const attr_x = (@as(u32, @bitCast(dx)) & abi.read32(0x0803BEF8)) | (@as(u32, abi.read16(proc_ptr +% 0x28)) << 9);
        const attr_y = (@as(u32, @bitCast(dy)) & 0xFF) | 0x100;
        const attr_tile = (@as(u32, abi.read16(proc_ptr +% 0x20)) +% (@as(u32, abi.read16(proc_ptr +% 0x22)) << 12)) & 0xFFFF;
        rt.r[0] = @bitCast(sext16i(attr_x));
        rt.r[1] = attr_y;
        rt.r[2] = abi.read32(0x0803BEFC);
        rt.r[3] = attr_tile;
        _ = hw.drawDispatchCall(0);
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringClearAllAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0803BF00)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const st_val = abi.read16(proc_ptr +% 0x24);
    if (st_val -% 3 <= 0x11) {
        const target = abi.read32(abi.read32(0x0803BF18) +% (@as(u32, st_val) << 2));
        switch (target & ~@as(u32, 1)) {
            0x0803BF64 => abi.write16(proc_ptr +% 0x20, abi.read16(proc_ptr +% 0x20) +% 0x10),
            0x0803BF84 => {},
            0x0803BF6C => {
                abi.write16(proc_ptr +% 0x20, abi.read16(proc_ptr +% 0x20) +% 0x10);
                abi.write16(proc_ptr +% 0x24, 0);
                rt.r[0] = abi.read8(abi.read32(0x0803BF80));
                _ = proc.clearProcSlotCall(0);
                rt.recompReturn(saved_lr);
                return;
            },
            else => {
                rt.r[4] = proc_ptr;
                rt.r[14] = saved_lr;
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }

    const cam = abi.read32(abi.read32(0x0803BFE8));
    const dx = @as(i32, @intCast(abi.read8(proc_ptr +% 0x1E) << 4)) -% sext16i(abi.read16(cam +% 4));
    const dy = @as(i32, @intCast(abi.read8(proc_ptr +% 0x1F) << 4)) -% sext16i(abi.read16(cam +% 6));
    rt.r[0] = @bitCast(dx);
    rt.r[1] = @bitCast(dy);
    rt.r[2] = 0x40;
    _ = abi.call(proc.fadeSlotClearAllAbi, 0);
    if ((rt.r[0] & 0xFF) != 0) {
        const sx = @as(u32, @bitCast(dx +% 8)) & abi.read32(0x0803BFEC);
        const sy = @as(u32, @bitCast(dy +% 8)) & 0xFF;
        const tile = (@as(u32, abi.read16(proc_ptr +% 0x20)) +% (@as(u32, abi.read16(proc_ptr +% 0x22)) << 12)) & 0xFFFF;
        rt.r[0] = sx;
        rt.r[1] = sy;
        rt.r[2] = abi.read32(0x0803BFF0);
        rt.r[3] = tile;
        _ = hw.drawDispatchCall(0);
    }
    abi.write16(proc_ptr +% 0x24, abi.read16(proc_ptr +% 0x24) +% 1);
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringDrawResultDigitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803CF20)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    rt.r[0] = @bitCast(sext16i(abi.read16(proc_ptr +% 0x1E)));
    _ = abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0);
    var rank = sext8i(rt.r[0]);
    if (rank <= 0) rank = 1;

    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x0803CF84);
    _ = dma.copyOamOrTilesCall(0);

    rt.r[0] = 0;
    rt.r[1] = 8;
    rt.r[2] = abi.read32(0x0803CF88);
    _ = dma.copyOamOrTilesCall(0);

    rt.r[0] = 0x28;
    rt.r[1] = 8;
    rt.r[2] = @bitCast(sext16i(abi.read16(proc_ptr +% 0x1E)));
    _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0);

    rt.r[0] = 0x38;
    rt.r[1] = 8;
    rt.r[2] = abi.read32(abi.read32(0x0803CF8C) +% (@as(u32, @bitCast(rank)) << 2));
    _ = dma.copyOamOrTilesCall(0);

    const key = abi.read32(abi.read32(0x0803CF90));
    const k4 = abi.read16(key +% 0x4);
    if ((k4 & 0x3) != 0) {
        _ = abi.call(state.init.stateResetFieldAndPaletteSyncAbi, 0);
        rt.r[0] = abi.read8(abi.read32(0x0803CF94));
        _ = proc.clearProcSlotCall(0);
        rt.recompReturn(saved_lr);
        return;
    }
    if ((k4 & 0x20) != 0) {
        rt.r[0] = @bitCast(sext16i(abi.read16(proc_ptr +% 0x1E)));
        rt.r[1] = 0;
        _ = abi.call(world_map.campaignMissionFlagReadSlotAbi, 0);
        rt.recompReturn(saved_lr);
        return;
    }
    if ((k4 & 0x10) != 0) {
        rt.r[0] = @bitCast(sext16i(abi.read16(proc_ptr +% 0x1E)));
        rt.r[1] = 1;
        _ = abi.call(world_map.campaignMissionFlagReadSlotAbi, 0);
        rt.recompReturn(saved_lr);
        return;
    }

    if ((abi.read16(key +% 0x2) & 0x40) != 0) {
        const cur = sext16i(abi.read16(proc_ptr +% 0x1E));
        if (cur > 0) abi.write16(proc_ptr +% 0x1E, @truncate(@as(u32, @bitCast(cur - 1))));
    }
    const key2 = abi.read32(abi.read32(0x0803CFFC));
    if ((abi.read16(key2 +% 0x2) & 0x80) != 0) {
        const cur = sext16i(abi.read16(proc_ptr +% 0x1E));
        if (cur <= 5) abi.write16(proc_ptr +% 0x1E, @truncate(@as(u32, @bitCast(cur + 1))));
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringApplyRankAndUnitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803F628)) return;
    const saved_lr = rt.r[14];
    const src_map = rt.r[0];
    const saved_c8 = abi.read16(abi.read32(0x0803F64C));
    const saved_d0 = abi.read16(abi.read32(0x0803F650));
    _ = abi.call(unit.records.clearAllUnitSlots, 0);

    const dims_ptr_addr = abi.read32(0x0803F6D4);
    const team_ptr = abi.read32(0x0803F6C8);
    const slot_ptr = abi.read32(0x0803F6D0);
    const map_data_base = abi.read32(0x0803F6CC) +% src_map;

    var offset: u32 = 0;
    var y: i32 = 0;
    while (y < @as(i32, abi.read16(abi.read32(dims_ptr_addr) +% 0x2))) : (y += 1) {
        var x: i32 = 0;
        while (x < @as(i32, abi.read16(abi.read32(dims_ptr_addr) +% 0x0))) : (x += 1) {
            const cell = abi.read8(map_data_base +% offset);
            if (cell != 0) {
                const army = cell >> 6;
                abi.write16(team_ptr, @truncate(army +% 1));
                abi.write16(slot_ptr, @truncate(army << 6));
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                rt.r[2] = cell & 0x3F;
                _ = abi.call(unit.records.spawnMapUnit, 0);
            }
            offset +%= 1;
        }
    }

    abi.write16(team_ptr, saved_c8);
    abi.write16(slot_ptr, saved_d0);
    rt.recompReturn(saved_lr);
}

fn scoringTailRemapCore(r1_in: u32, r5_in: u32) void {
    var r1 = r1_in;
    var i: u32 = r5_in;
    while (i <= 4) : (i += 1) {
        const addr = rt.r[13] +% i;
        if (abi.read8(addr) != 0) {
            abi.write8(addr, 0);
            abi.write8(rt.r[13] +% r1, @truncate(i));
            r1 = (r1 + 1) & 0xFF;
        }
    }

    var j: u32 = 0;
    while (j <= 4) : (j += 1) {
        const val = abi.read8(rt.r[13] +% j);
        if (val != 0) {
            abi.write8(rt.r[9] +% val, 0x20);
        }
    }

    const base_ptr_addr = abi.read32(0x0803FAF0);
    const row_off = abi.read32(0x0803FAF4);
    const tile_off = abi.read32(0x0803FAF8);
    var y: i32 = 0;
    while (y < @as(i32, abi.read16(abi.read32(base_ptr_addr) +% 0x0))) : (y += 1) {
        var x: i32 = 0;
        while (x < @as(i32, abi.read16(abi.read32(base_ptr_addr) +% 0x2))) : (x += 1) {
            const d = abi.read32(base_ptr_addr);
            const cell_addr = d +% tile_off +% (abi.read16(d +% row_off +% (@as(u32, @bitCast(x)) << 1)) +% @as(u32, @bitCast(y)));
            const cell = abi.read8(cell_addr);
            abi.write8(cell_addr, @truncate(abi.read8(rt.r[9] +% (cell >> 5)) +% (cell & 0x1F)));
        }
    }

    const players_ptr = abi.read32(abi.read32(0x0803FAFC));
    for (0..5) |k| {
        const idx: u32 = @truncate(k);
        abi.write8(players_ptr +% (idx *% 0x68) +% 0x1A, @truncate(abi.read8(rt.r[13] +% idx)));
    }

    rt.r[13] +%= 0x10;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    const ret = abi.popReg();
    rt.r[15] = ret;
    rt.recompReturn(ret);
}

pub fn campaignScoringTailNoopAAbi() callconv(.c) void {
    if (!abi.enter(0x0803F9F2)) return;
    scoringTailRemapCore(1, 0);
}

pub fn campaignScoringTailNoopBAbi() callconv(.c) void {
    if (!abi.enter(0x0803F9F6)) return;
    scoringTailRemapCore(rt.r[1], rt.r[5]);
}

fn hudCoAdjustedStat(hud_st: u32, unit_type: u32, base_stat: u32, tbl: u32, players_pp: u32, flag_ptr: u32) u32 {
    if (base_stat <= 1) return base_stat;
    const players = abi.read32(players_pp);
    const player = players +% @as(u32, abi.read8(hud_st +% 8)) *% 0x68;
    const slot_off = @as(u32, abi.read8(player +% 0x1E)) << 7;
    const co_off: u32 = if (abi.read8(flag_ptr +% 8) == 0)
        0x124
    else
        @as(u32, abi.read8(player +% 0x1D)) *% 0x124;
    const mod_ptr = abi.read32(tbl +% 0x40 +% (unit_type << 2) +% slot_off +% co_off);
    const delta: i32 = @as(i8, @bitCast(abi.read8(mod_ptr +% 9)));
    return @bitCast(@as(i32, @intCast(base_stat)) +% delta);
}

pub fn campaignScoringDrawHudDigitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803BFF4)) return;
    const saved_lr = rt.r[14];
    const st = abi.read32(0x0803C0B0);
    const hud_st = abi.read32(st);
    const unit_ptr = abi.read32(hud_st +% 4);
    const utbl = abi.read32(0x0803C0B4);
    const unit_type: u32 = abi.read8(unit_ptr);
    const u_entry = utbl +% unit_type *% 0x70;
    if (abi.read8(u_entry +% 0xD) == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const ammo: u32 = (@as(u32, abi.read16(unit_ptr +% 4)) >> 7) & 0xF;
    const ammo_off: i32 = if (ammo > 9) 0 else -4;
    rt.r[0] = @as(u32, @bitCast(@as(i32, @intCast(abi.read8(hud_st))) +% (0x38 + ammo_off))) & 0xFFFF;
    rt.r[1] = 0x38;
    rt.r[2] = ammo;
    if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C035)) return;

    const u_entry2 = utbl +% @as(u32, abi.read8(unit_ptr)) *% 0x70;
    const max_ammo: u32 = abi.read8(u_entry2 +% 0xD);
    const max_off: i32 = if (max_ammo > 9) 0 else -4;
    rt.r[0] = @as(u32, @bitCast(@as(i32, @intCast(abi.read8(abi.read32(st)))) +% (0x44 + max_off))) & 0xFFFF;
    rt.r[1] = 0x40;
    rt.r[2] = max_ammo;
    if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C061)) return;

    rt.r[0] = @as(u32, abi.read8(abi.read32(st))) +% 0x3B;
    rt.r[1] = 0x3C;
    rt.r[2] = abi.read32(0x0803C0B8);
    rt.r[3] = abi.read32(0x0803C0BC);
    if (!hw.drawDispatchCall(0x0803C071)) return;

    const utype2: u32 = abi.read8(unit_ptr);
    const stat1: u32 = abi.read8(utbl +% utype2 *% 0x70 +% 0x11);
    const adj1: i32 = @bitCast(hudCoAdjustedStat(abi.read32(st), utype2, stat1, abi.read32(0x0803C0C0), abi.read32(0x0803C0C4), abi.read32(0x0803C0C8)));
    if (adj1 <= 1) {
        rt.recompReturn(saved_lr);
        return;
    }

    const st2 = abi.read32(0x0803C170);
    rt.r[0] = @as(u32, abi.read8(abi.read32(st2))) +% 0x54;
    rt.r[1] = 0x38;
    rt.r[2] = abi.read32(0x0803C174);
    rt.r[3] = abi.read32(0x0803C178);
    if (!hw.drawDispatchCall(0x0803C101)) return;

    const utbl2 = abi.read32(0x0803C17C);
    rt.r[0] = @as(u32, abi.read8(abi.read32(st2))) +% 0x50;
    rt.r[1] = 0x40;
    rt.r[2] = abi.read8(utbl2 +% @as(u32, abi.read8(unit_ptr)) *% 0x70 +% 0x10);
    if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C11B)) return;

    rt.r[0] = @as(u32, abi.read8(abi.read32(st2))) +% 0x58;
    rt.r[1] = 0x41;
    rt.r[2] = abi.read32(0x0803C180);
    rt.r[3] = abi.read32(0x0803C184);
    if (!hw.drawDispatchCall(0x0803C12B)) return;

    const hud_st3 = abi.read32(st2);
    const utype3: u32 = abi.read8(unit_ptr);
    const stat2: u32 = abi.read8(utbl2 +% utype3 *% 0x70 +% 0x11);
    rt.r[0] = @as(u32, abi.read8(hud_st3)) +% 0x60;
    rt.r[1] = 0x40;
    rt.r[2] = hudCoAdjustedStat(hud_st3, utype3, stat2, abi.read32(0x0803C188), abi.read32(0x0803C18C), abi.read32(0x0803C190));
    if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C1B7)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringDrawCoRosterDigitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C1BC)) return;
    const saved_lr = rt.r[14];
    const st_pp = abi.read32(0x0803C300);
    const unit_ptr = abi.read32(abi.read32(st_pp) +% 4);
    const tbl = abi.read32(0x0803C304);
    var idx: u32 = 0;
    while (true) {
        const entry = tbl +% idx *% 12;
        const ex: i32 = @as(i16, @bitCast(abi.read16(entry)));
        if (ex == -1) break;
        const hud_x: i32 = @intCast(abi.read8(abi.read32(st_pp)));
        rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(ex +% hud_x))));
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 2)))));
        rt.r[2] = abi.read32(entry +% 4);
        rt.r[3] = (@as(u32, abi.read16(entry +% 8)) +% abi.read32(0x0803C308)) & 0xFFFF;
        if (!hw.drawDispatchCall(0x0803C213)) return;
        idx = (idx +% 1) & 0xFFFF;
    }

    const hud_x0: u32 = abi.read8(abi.read32(st_pp));
    rt.r[0] = abi.read8(abi.read32(st_pp) +% 8);
    if (!abi.call(co.coLookupRosterSlotAAbi, 0x0803C23B)) return;
    const co_slot = rt.r[0] & 0xFF;
    const unit_type: u32 = abi.read8(unit_ptr);
    rt.r[0] = hud_x0 +% 0x30;
    rt.r[1] = 0x39;
    rt.r[2] = abi.read32(abi.read32(0x0803C30C) +% (co_slot << 2) +% unit_type *% 0x3C);
    rt.r[3] = abi.read32(0x0803C310);
    if (!hw.drawDispatchCall(0x0803C25D)) return;

    const move_type: u32 = abi.read8(abi.read32(0x0803C318) +% @as(u32, abi.read8(unit_ptr)));
    rt.r[0] = @as(u32, abi.read8(abi.read32(st_pp))) +% 0x3A;
    rt.r[1] = 8;
    rt.r[2] = abi.read32(0x0803C314);
    rt.r[3] = ((move_type << 3) +% abi.read32(0x0803C31C)) | (0xA0 << 7);
    if (!hw.drawDispatchCall(0x0803C283)) return;

    const val1: u32 = @as(u32, abi.read8(unit_ptr +% 6)) & 0x7F;
    const off1: i32 = if (val1 > 9) 0 else -4;
    rt.r[0] = @as(u32, @bitCast(@as(i32, @intCast(abi.read8(abi.read32(st_pp)))) +% 0x58 +% off1)) & 0xFFFF;
    rt.r[1] = 0x28;
    rt.r[2] = val1;
    if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C2AB)) return;

    const utbl = abi.read32(0x0803C320);
    const max_fuel: u32 = abi.read8(utbl +% @as(u32, abi.read8(unit_ptr)) *% 0x70 +% 0x12);
    const off2: i32 = if (max_fuel > 9) 0 else -4;
    rt.r[0] = @as(u32, @bitCast(@as(i32, @intCast(abi.read8(abi.read32(st_pp)))) +% 0x64 +% off2)) & 0xFFFF;
    rt.r[1] = 0x30;
    rt.r[2] = max_fuel;
    if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C2DF)) return;

    rt.r[0] = @as(u32, abi.read8(abi.read32(st_pp))) +% 0x5B;
    rt.r[1] = 0x2C;
    rt.r[2] = abi.read32(0x0803C324);
    rt.r[3] = abi.read32(0x0803C328);
    if (!hw.drawDispatchCall(0x0803C2EF)) return;
    if (!abi.call(briefings.campaignBriefingDrawWrapAbi, 0x0803C2F3)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringUploadCoPortraitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C348)) return;
    const saved_lr = rt.r[14];
    const x_off = rt.r[0] & 0xFF;
    const unit_ptr = rt.r[1];
    const st_pp = abi.read32(0x0803C454);
    const hud_st = abi.read32(st_pp);
    const players_pp = abi.read32(0x0803C458);
    const player_idx: u32 = abi.read8(hud_st +% 8);
    const player = abi.read32(players_pp) +% player_idx *% 0x68;
    const faction_m1 = @as(u32, abi.read8(player +% 0x1A)) -% 1;

    rt.r[0] = player_idx;
    if (!abi.call(co.coLookupRosterSlotAAbi, 0x0803C375)) return;
    const co_slot = rt.r[0] & 0xFF;
    const unit_type: u32 = abi.read8(unit_ptr);
    const base_tbl = abi.read32(0x0803C45C);

    rt.r[0] = abi.read32(base_tbl +% 0x14 +% (co_slot << 2) +% unit_type *% 0x3C);
    rt.r[1] = abi.read32(0x0803C460);
    if (!dma.copyVramCheckedCall(0x0803C399)) return;

    rt.r[0] = abi.read32(0x0803C464);
    if (!abi.call(hw.resetWindowAndBlendShadowAbi, 0x0803C39F)) return;

    var pal_ptr = abi.read32(base_tbl +% 0x28 +% (faction_m1 << 2) +% unit_type *% 0x3C);
    if (pal_ptr == 0) {
        pal_ptr = abi.read32(abi.read32(0x0803C468) +% (faction_m1 << 2) +% (unit_type -% 1) *% 20);
    }
    rt.r[0] = pal_ptr;
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x40;
    if (!dma.copyPaletteCall(0x0803C3D1)) return;

    const map_base = abi.read32(0x0803C46C);
    const tile_x0 = x_off >> 3;
    var row: u32 = 0;
    while (row <= 0x13) : (row += 1) {
        const row_base = tile_x0 +% (row << 5);
        var col: u32 = 0;
        while (col <= 0xE) : (col += 1) {
            abi.write16(map_base +% ((row_base +% col) << 1), 0xBA << 1);
        }
    }

    const sprite_x = (0x60 +% x_off) >> 3;
    const utype1: u32 = abi.read8(unit_ptr);
    const stat_c: i32 = @intCast(abi.read8(abi.read32(0x0803C470) +% utype1 *% 0x70 +% 0xC));
    const cur_hud1 = abi.read32(st_pp);
    const cur_p1 = abi.read32(players_pp) +% @as(u32, abi.read8(cur_hud1 +% 8)) *% 0x68;
    const slot_off1 = @as(u32, abi.read8(cur_p1 +% 0x1E)) << 7;
    const co_off1: u32 = if (abi.read8(abi.read32(0x0803C478) +% 8) == 0)
        0x124
    else
        @as(u32, abi.read8(cur_p1 +% 0x1D)) *% 0x124;
    const mod_ptr1 = abi.read32(abi.read32(0x0803C474) +% 0x40 +% (utype1 << 2) +% slot_off1 +% co_off1);
    const delta_c: i32 = @as(i8, @bitCast(abi.read8(mod_ptr1 +% 7)));

    rt.r[13] -%= 0xC;
    abi.write32(rt.r[13] +% 0, 0x80 << 8);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = sprite_x;
    rt.r[1] = 1;
    rt.r[2] = map_base;
    rt.r[3] = @bitCast(stat_c +% delta_c);
    if (!sprite_anim.spawnSpriteAnimExCall(0x0803C4A5)) return;

    abi.write32(rt.r[13] +% 8, sprite_x);
    const utbl2 = abi.read32(0x0803C4FC);
    const utype2: u32 = abi.read8(unit_ptr);
    const stat_e: i32 = @intCast(abi.read8(utbl2 +% utype2 *% 0x70 +% 0xE));
    const mod_tbl2 = abi.read32(0x0803C500);
    const cur_hud2 = abi.read32(abi.read32(0x0803C504));
    const cur_p2 = abi.read32(abi.read32(0x0803C508)) +% @as(u32, abi.read8(cur_hud2 +% 8)) *% 0x68;
    const slot_off2 = @as(u32, abi.read8(cur_p2 +% 0x1E)) << 7;
    const flag_s = abi.read32(0x0803C50C);
    const co_off2: u32 = if (abi.read8(flag_s +% 8) == 0)
        0x124
    else
        @as(u32, abi.read8(cur_p2 +% 0x1D)) *% 0x124;
    const mod_ptr2 = abi.read32(mod_tbl2 +% 0x40 +% (utype2 << 2) +% slot_off2 +% co_off2);
    const delta_e: i32 = @as(i8, @bitCast(abi.read8(mod_ptr2 +% 8)));
    const range_val = stat_e +% delta_e;
    const flag_2c = abi.read8(flag_s +% 0x2C);
    var anim_arg3: i32 = 1;
    if (!((flag_2c == 2 and range_val == 1) or (flag_2c != 2 and range_val == 0))) {
        const stat_e2: i32 = @intCast(abi.read8(utbl2 +% utype2 *% 0x70 +% 0xE));
        const cur_p3 = abi.read32(abi.read32(0x0803C578)) +% @as(u32, abi.read8(cur_hud2 +% 8)) *% 0x68;
        const slot_off3 = @as(u32, abi.read8(cur_p3 +% 0x1E)) << 7;
        const co_off3: u32 = if (abi.read8(flag_s +% 8) == 0)
            0x124
        else
            @as(u32, abi.read8(cur_p3 +% 0x1D)) *% 0x124;
        const mod_ptr3 = abi.read32(mod_tbl2 +% 0x40 +% (utype2 << 2) +% slot_off3 +% co_off3);
        const delta_e2: i32 = @as(i8, @bitCast(abi.read8(mod_ptr3 +% 8)));
        anim_arg3 = stat_e2 +% delta_e2;
        if (abi.read8(flag_s +% 0x2C) == 2) {
            anim_arg3 -%= 1;
        }
    }
    abi.write32(rt.r[13] +% 0, 0x80 << 8);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = abi.read32(rt.r[13] +% 8);
    rt.r[1] = 3;
    rt.r[2] = abi.read32(0x0803C5C8);
    rt.r[3] = @bitCast(anim_arg3);
    if (!sprite_anim.spawnSpriteAnimExCall(0x0803C5B7)) return;
    rt.r[13] +%= 0xC;
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringUpdateAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0803D098)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    if (!abi.call(save_flags.campaignFlowNoopCallbackAbi, 0x0803D0A5)) return;

    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x0803D118);
    if (!dma.copyOamOrTilesCall(0x0803D0AF)) return;

    const tbl = abi.read32(0x0803D11C);
    var slot: u32 = 0;
    while (slot <= 7) : (slot += 1) {
        const tile_y = ((slot << 19) +% (0x80 << 12)) >> 16;
        rt.r[0] = 0;
        rt.r[1] = tile_y;
        rt.r[2] = abi.read32(tbl +% (slot << 2));
        if (!dma.copyOamOrTilesCall(0x0803D0D1)) return;

        rt.r[0] = 0x68;
        rt.r[1] = tile_y;
        rt.r[2] = abi.read16(obj +% 0x20 +% (slot << 1));
        if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803D0E3)) return;
    }

    const cur_idx: u32 = abi.read8(obj +% 0x1E);
    rt.r[0] = 0;
    rt.r[1] = ((cur_idx << 19) +% (0x80 << 12)) >> 16;
    rt.r[2] = abi.read32(0x0803D120);
    if (!dma.copyOamOrTilesCall(0x0803D101)) return;

    const pad = abi.read32(abi.read32(0x0803D124));
    const btn_new = abi.read16(pad +% 4);
    if ((btn_new & 1) != 0) {
        abi.write32(obj +% 8, 0);
        rt.recompReturn(saved_lr);
        return;
    }
    if ((btn_new & 2) != 0) {
        abi.write16(abi.read32(0x0803D138), 1);
        abi.write32(obj +% 8, 0);
        rt.recompReturn(saved_lr);
        return;
    }

    const btn_rep = abi.read16(pad +% 2);
    if ((btn_rep & 0x40) != 0) {
        const c = abi.read8(obj +% 0x1E);
        if (c != 0) abi.write8(obj +% 0x1E, c - 1);
    }
    if ((btn_rep & 0x80) != 0) {
        const c = abi.read8(obj +% 0x1E);
        if (c <= 5) abi.write8(obj +% 0x1E, c + 1);
    }

    const pad2_pp = abi.read32(0x0803D1F8);
    const btn2_new = abi.read16(abi.read32(pad2_pp) +% 4);
    if ((btn2_new & (0x80 << 1)) != 0) {
        const src = abi.read32(0x0803D1FC);
        var i: u32 = 0;
        while (i <= 7) : (i += 1) {
            abi.write16(obj +% 0x20 +% (i << 1), abi.read16(src +% (i << 1)));
        }
    }
    if ((btn2_new & (0x80 << 2)) != 0) {
        var i: u32 = 0;
        while (i <= 7) : (i += 1) {
            abi.write16(obj +% 0x20 +% (i << 1), 0);
        }
        if (!abi.call(world_map.campaignUnlockBitUpdateAllAAbi, 0x0803D1B9)) return;
        const st2 = abi.read32(0x0803D200);
        abi.write8(st2 +% 0x24, 0);
        abi.write32(st2 +% 0x24, abi.read32(st2 +% 0x24) & abi.read32(0x0803D204));
    }

    const btn3_rep = abi.read16(abi.read32(pad2_pp) +% 2);
    if ((btn3_rep & 0x10) != 0) {
        const idx: u32 = abi.read8(obj +% 0x1E);
        const max_v: u32 = abi.read16(abi.read32(0x0803D1FC) +% (idx << 1));
        const step: u32 = abi.read16(abi.read32(0x0803D208) +% (idx << 1));
        const cur: u32 = abi.read16(obj +% 0x20 +% (idx << 1));
        const next_v = if (@as(i32, @bitCast(max_v -% step)) < @as(i32, @intCast(cur))) max_v else cur +% step;
        abi.write16(obj +% 0x20 +% (idx << 1), @truncate(next_v));
    }
    if ((abi.read16(abi.read32(pad2_pp) +% 2) & 0x20) != 0) {
        const idx: u32 = abi.read8(obj +% 0x1E);
        const step: u32 = abi.read16(abi.read32(0x0803D234) +% (idx << 1));
        const cur: u32 = abi.read16(obj +% 0x20 +% (idx << 1));
        abi.write16(obj +% 0x20 +% (idx << 1), if (step >= cur) 0 else @truncate(cur -% step));
    }
    rt.recompReturn(saved_lr);
}

fn warRoomEvalFinish(out: u32, flag: u32, hq_count: u32, faction_counts: *[6]u8) void {
    for (0..5) |i| {
        if (faction_counts[0] < faction_counts[i]) {
            faction_counts[0] = faction_counts[i];
        }
    }

    abi.write8(out +% abi.read32(0x0803F5DC), faction_counts[5]);
    abi.write8(out +% abi.read32(0x0803F5E0), faction_counts[0] +% 1);
    if (flag == 1) {
        abi.write8(out +% abi.read32(0x0803F5E4), @truncate(hq_count));
    } else {
        abi.write8(out +% abi.read32(0x0803F61C), 0);
    }

    const dst_tail = out +% abi.read32(0x0803F620);
    const src_tail = abi.read32(0x0803F624);
    for (0..5) |i| {
        const idx_u: u32 = @intCast(i);
        abi.write8(dst_tail +% idx_u, abi.read8(src_tail +% idx_u));
    }
}

fn warRoomEvalTerrainStep(terrain: u32, hq_count: *u32, faction_counts: *[6]u8) void {
    const t_low = terrain & 0x1F;
    const t_sw = t_low -% 6;
    if (t_sw <= 0xC) {
        const target = abi.read32(abi.read32(0x0803F518) +% (t_sw << 2)) & ~@as(u32, 1);
        if (target == 0x0803F550) {
            faction_counts[5] +%= 1;
            faction_counts[terrain >> 5] +%= 1;
        }
    }
    if (t_low == 8) {
        hq_count.* = (hq_count.* +% 1) & 0xFFFF;
    }
}

fn warRoomEvalRunRows(
    out: u32,
    flag: u32,
    mhdr_pp: u32,
    start_y: u32,
    start_x: u32,
    start_slot: u32,
    init_hq: u32,
    faction_counts: *[6]u8,
    bit_slots: *const [8]u8,
) void {
    var hq_count = init_hq;
    var slot_idx = start_slot;
    var y = start_y;
    var x = start_x;
    while (y < abi.read16(abi.read32(mhdr_pp) +% 2)) : ({
        y = (y +% 1) & 0xFFFF;
        x = 0;
    }) {
        while (x < abi.read16(abi.read32(mhdr_pp) +% 0)) : (x = (x +% 1) & 0xFFFF) {
            const mhdr = abi.read32(mhdr_pp);
            const row_off = abi.read16(mhdr +% abi.read32(0x0803F4A8) +% (y << 1));
            const tile_id: u32 = abi.read8(mhdr +% 0x12 +% row_off +% x);
            if (tile_id == 0) {
                abi.write8(out +% abi.read32(0x0803F508) +% slot_idx, 0);
            } else {
                const tinfo = abi.read32(abi.read32(0x0803F4AC)) +% tile_id *% 12;
                const faction = abi.read8(tinfo);
                const bit = bit_slots[(tile_id >> 6) + 1];
                abi.write8(out +% abi.read32(0x0803F4B0) +% slot_idx, faction | bit);
            }

            const coord_off = abi.read16(mhdr +% abi.read32(0x0803F50C) +% (y << 1)) +% x;
            const tile16 = abi.read16(mhdr +% abi.read32(0x0803F510) +% (coord_off << 1));
            abi.write16(out +% 4 +% (slot_idx << 1), tile16);
            slot_idx = (slot_idx +% 1) & 0xFFFF;

            const terrain: u32 = abi.read8(mhdr +% abi.read32(0x0803F514) +% coord_off);
            warRoomEvalTerrainStep(terrain, &hq_count, faction_counts);
        }
    }
    warRoomEvalFinish(out, flag, hq_count, faction_counts);
}

fn warRoomEvalInitBitSlots(bit_slots: *[8]u8) void {
    const bit_idx_tbl = abi.read32(0x0803F464);
    for (0..5) |i| {
        const idx_u: u32 = @intCast(i);
        const slot = abi.read8(bit_idx_tbl +% idx_u);
        bit_slots[slot] = @truncate((idx_u -% 1) << 6);
    }
}

fn warRoomEvalPopFrame() void {
    rt.r[13] +%= 0x2C;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn campaignWarRoomEvalPassAAbi() callconv(.c) void {
    if (!abi.enter(0x0803F3AC)) return;
    const saved_lr = rt.r[14];
    const map_id = rt.r[0];
    const out = rt.r[1];
    const flag = rt.r[2] & 0xFF;

    rt.r[0] = out +% abi.read32(0x0803F454);
    rt.r[1] = map_id;
    if (!abi.call(world_map.campaignMapWorkspaceResetAbi, 0x0803F3CD)) return;

    abi.write8(out +% abi.read32(0x0803F458), 0);
    const mhdr_pp = abi.read32(0x0803F45C);
    const mhdr0 = abi.read32(mhdr_pp);
    abi.write16(out +% 0, abi.read16(mhdr0 +% 0));
    abi.write16(out +% 2, abi.read16(mhdr0 +% 2));

    const off_zero = abi.read32(0x0803F460);
    for (0..5) |i| {
        abi.write8(out +% off_zero +% @as(u32, @intCast(i)), 0);
    }

    var faction_counts: [6]u8 = @splat(0);
    var bit_slots: [8]u8 = @splat(0);
    warRoomEvalInitBitSlots(&bit_slots);
    warRoomEvalRunRows(out, flag, mhdr_pp, 0, 0, 0, 0, &faction_counts, &bit_slots);
    rt.recompReturn(saved_lr);
}

pub fn campaignWarRoomEvalPassBAbi() callconv(.c) void {
    if (!abi.enter(0x0803F3F0)) return;
    const out = rt.r[7];
    const flag = abi.read32(rt.r[13] +% 0x18);
    var i = rt.r[5];
    while (i <= 4) : (i = (i +% 1) & 0xFFFF) {
        abi.write8(rt.r[1] +% i, 0);
    }
    var faction_counts: [6]u8 = @splat(0);
    var bit_slots: [8]u8 = @splat(0);
    warRoomEvalInitBitSlots(&bit_slots);
    warRoomEvalRunRows(out, flag, abi.read32(0x0803F45C), 0, 0, 0, 0, &faction_counts, &bit_slots);
    warRoomEvalPopFrame();
}

pub fn campaignWarRoomEvalPassCAbi() callconv(.c) void {
    if (!abi.enter(0x0803F4E4)) return;
    const out = rt.r[7];
    const flag = abi.read32(rt.r[13] +% 0x18);
    const mhdr_pp = rt.r[9];
    const y = rt.r[10];
    var x = rt.r[6];
    const slot_idx = rt.r[5];
    var hq_count = abi.read32(rt.r[13] +% 0x1C);
    const fc_ptr = rt.r[12];
    var faction_counts: [6]u8 = undefined;
    for (0..6) |i| {
        faction_counts[i] = abi.read8(fc_ptr +% @as(u32, @intCast(i)));
    }
    const bs_ptr = abi.read32(rt.r[13] +% 0x20);
    var bit_slots: [8]u8 = @splat(0);
    for (0..5) |i| {
        bit_slots[i] = abi.read8(bs_ptr +% @as(u32, @intCast(i)));
    }

    abi.write16(abi.read32(rt.r[13] +% 0x28), @truncate(rt.r[0]));
    const coord_off = abi.read16(rt.r[3]) +% x;
    const terrain: u32 = abi.read8(rt.r[2] +% abi.read32(0x0803F514) +% coord_off);
    warRoomEvalTerrainStep(terrain, &hq_count, &faction_counts);
    x = (x +% 1) & 0xFFFF;
    const mhdr = abi.read32(mhdr_pp);
    const width = abi.read16(mhdr +% 0);
    if (x < width) {
        warRoomEvalRunRows(out, flag, mhdr_pp, y, x, slot_idx, hq_count, &faction_counts, &bit_slots);
    } else {
        warRoomEvalRunRows(out, flag, mhdr_pp, (y +% 1) & 0xFFFF, 0, slot_idx, hq_count, &faction_counts, &bit_slots);
    }
    warRoomEvalPopFrame();
}

pub fn campaignScoringCalcTotalsAbi() callconv(.c) void {
    if (!abi.enter(0x0803F940)) return;
    var arr_a: [5]u8 = @splat(0);
    var arr_b: [5]u8 = @splat(0);
    const mhdr_pp = abi.read32(0x0803FAF0);
    const mhdr0 = abi.read32(mhdr_pp);
    const width: i32 = @intCast(abi.read16(mhdr0 +% 0));
    const height: i32 = @intCast(abi.read16(mhdr0 +% 2));
    const row_tbl_off = abi.read32(0x0803FAF4);
    const terr_off = abi.read32(0x0803FAF8);

    var hq_count: u8 = 0;
    var x: i32 = 0;
    while (x < width) : (x += 1) {
        var y: i32 = 0;
        while (y < height) : (y += 1) {
            const ux: u32 = @bitCast(x);
            const uy: u32 = @bitCast(y);
            const off = abi.read16(mhdr0 +% row_tbl_off +% (uy << 1)) +% ux;
            const terrain = abi.read8(mhdr0 +% terr_off +% off);
            if ((terrain & 0x1F) == 8) {
                arr_a[terrain >> 5] = 1;
                hq_count +%= 1;
                if (hq_count == 4) {
                    abi.retLr();
                    return;
                }
            }
        }
    }

    var faction_slot: u8 = 1;
    for (0..5) |i| {
        if (arr_a[i] != 0) {
            arr_a[i] = faction_slot;
            faction_slot +%= 1;
        }
    }
    for (0..5) |i| {
        if (arr_a[i] != 0) {
            arr_b[arr_a[i]] = 0x20;
        }
    }

    x = 0;
    while (x < width) : (x += 1) {
        var y: i32 = 0;
        while (y < height) : (y += 1) {
            const ux: u32 = @bitCast(x);
            const uy: u32 = @bitCast(y);
            const off = abi.read16(mhdr0 +% row_tbl_off +% (uy << 1)) +% ux;
            const ptr = mhdr0 +% terr_off +% off;
            const terrain = abi.read8(ptr);
            abi.write8(ptr, (terrain & 0x1F) +% arr_b[terrain >> 5]);
        }
    }

    const players = abi.read32(abi.read32(0x0803FAFC));
    for (0..5) |i| {
        abi.write8(players +% @as(u32, @intCast(i)) *% 0x68 +% 0x1A, arr_a[i]);
    }
    abi.retLr();
}

fn scoringPowerCostDrawBody(cond: bool, pop_frame: bool) void {
    const obj = rt.r[6];
    const pad_pp = rt.r[2];
    const player_idx = rt.r[8];
    if (cond) {
        const players = abi.read32(abi.read32(0x0803FFC8));
        while (true) {
            const cur: i16 = @bitCast(abi.read16(obj +% 0x1E));
            const next: i16 = cur -% 1;
            abi.write16(obj +% 0x1E, @bitCast(if (next <= 0) @as(i16, 4) else next));
            const slot: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x1E)));
            if (abi.read8(players +% @as(u32, @bitCast(slot *% 0x68)) +% 0x1B) != 0) break;
        }
    }

    const pad = abi.read32(pad_pp);
    if ((abi.read16(pad +% 2) & 0x40) != 0) {
        const row: i16 = @bitCast(abi.read16(obj +% 0x20));
        if (row > 1) abi.write16(obj +% 0x20, @bitCast(row -% 1));
    }
    const pad_b = abi.read32(pad_pp);
    if ((abi.read16(pad_b +% 2) & 0x80) != 0) {
        const row: i16 = @bitCast(abi.read16(obj +% 0x20));
        if (row <= 6) abi.write16(obj +% 0x20, @bitCast(row +% 1));
    }

    const pad2 = abi.read32(abi.read32(0x0803FFE4));
    const btn2 = abi.read16(pad2 +% 2);
    var delta_val: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[9]))));
    if ((btn2 & 0x20) != 0) delta_val = -1;
    if ((btn2 & 0x10) != 0) delta_val = 1;

    if ((btn2 & 0x30) != 0) {
        const row_idx: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x20))) -% 1;
        switch (row_idx) {
            0 => {
                const players_pp = abi.read32(0x08040030);
                abi.write32(rt.r[13] +% 0, 1);
                rt.r[0] = abi.read8(abi.read32(players_pp) +% player_idx *% 0x68 +% 0x1B);
                rt.r[1] = @bitCast(delta_val);
                rt.r[2] = 0;
                rt.r[3] = 2;
                if (!ui.hud.drawUiPanelCall(0x08040027)) return;
                abi.write8(abi.read32(players_pp) +% player_idx *% 0x68 +% 0x1B, @truncate(rt.r[0]));
            },
            1 => {
                const players_pp = abi.read32(0x0804005C);
                abi.write32(rt.r[13] +% 0, 0);
                rt.r[0] = abi.read32(abi.read32(players_pp) +% player_idx *% 0x68);
                rt.r[1] = @bitCast(delta_val *% @as(i32, @bitCast(abi.read32(0x08040060))));
                rt.r[2] = 0;
                rt.r[3] = abi.read32(0x08040064);
                if (!ui.hud.drawUiPanelCall(0x08040057)) return;
                abi.write32(abi.read32(players_pp) +% player_idx *% 0x68, rt.r[0]);
            },
            2 => {
                rt.r[0] = player_idx;
                if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
                const cost = rt.r[0];
                const players_pp = abi.read32(0x08040098);
                abi.write32(rt.r[13] +% 0, 0);
                rt.r[0] = abi.read32(abi.read32(players_pp) +% player_idx *% 0x68 +% 0x20);
                rt.r[1] = @bitCast(delta_val *% @as(i32, @bitCast(abi.read32(0x0804009C))));
                rt.r[2] = 0;
                rt.r[3] = cost;
                if (!ui.hud.drawUiPanelCall(0x08040091)) return;
                abi.write32(abi.read32(players_pp) +% player_idx *% 0x68 +% 0x20, rt.r[0]);
            },
            3 => {
                const players_pp = abi.read32(0x080400CC);
                abi.write32(rt.r[13] +% 0, 0);
                rt.r[0] = abi.read8(abi.read32(players_pp) +% player_idx *% 0x68 +% 0x26);
                rt.r[1] = @bitCast(delta_val);
                rt.r[2] = 0;
                rt.r[3] = 3;
                if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
                abi.write8(abi.read32(players_pp) +% player_idx *% 0x68 +% 0x26, @truncate(rt.r[0]));
            },
            4 => {
                const players_pp = abi.read32(0x080400F8);
                abi.write32(rt.r[13] +% 0, 1);
                rt.r[0] = abi.read8(abi.read32(players_pp) +% player_idx *% 0x68 +% 0x1D);
                rt.r[1] = @bitCast(delta_val);
                rt.r[2] = 0;
                rt.r[3] = 0xB;
                if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
                abi.write8(abi.read32(players_pp) +% player_idx *% 0x68 +% 0x1D, @truncate(rt.r[0]));
            },
            5 => {
                const st = abi.read32(0x08040118);
                abi.write32(rt.r[13] +% 0, 1);
                rt.r[0] = abi.read8(st +% 0xD);
                rt.r[1] = @bitCast(delta_val);
                rt.r[2] = 0;
                rt.r[3] = 1;
                if (!ui.hud.drawUiPanelCall(0x08040113)) return;
                abi.write8(st +% 0xD, @truncate(rt.r[0]));
            },
            6 => {
                const st_pp = abi.read32(0x0804015C);
                abi.write32(rt.r[13] +% 0, 1);
                rt.r[0] = abi.read32(st_pp);
                rt.r[1] = @bitCast(delta_val);
                rt.r[2] = 0;
                rt.r[3] = 1;
                if (!ui.hud.drawUiPanelCall(0x08040133)) return;
                abi.write32(st_pp, rt.r[0]);
            },
            else => {},
        }
    }

    const pad3 = abi.read32(abi.read32(0x08040160));
    if ((abi.read16(pad3 +% 4) & 3) != 0) {
        if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
        rt.r[0] = abi.read8(abi.read32(0x08040164));
        if (!proc.clearProcSlotCall(0x0804014F)) return;
    }

    rt.r[13] +%= 4;
    if (pop_frame) {
        abi.popRegsSeq(&.{ 3, 4 });
        rt.r[8] = rt.r[3];
        rt.r[9] = rt.r[4];
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        abi.popRegsSeq(&.{ 0 });
        rt.r[15] = rt.r[0];
        rt.recompReturn(rt.r[0]);
    }
}

pub fn campaignScoringPowerCostDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0803FEFC)) return;
    scoringPowerCostDrawBody((rt.r[0] & abi.read16(rt.r[1] +% 4)) != 0, true);
}

pub fn campaignScoringPowerCostDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0803FF00)) return;
    scoringPowerCostDrawBody(rt.r[0] != 0, true);
}

fn scoringRankCardFromE(obj: u32, player_idx: u32, st5: u32, tile_cat: u32, pop_frame: bool) void {
    rt.r[0] = 0x50;
    rt.r[1] = 0;
    rt.r[2] = tile_cat;
    if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE09)) return;

    rt.r[0] = 0x40;
    rt.r[1] = 0;
    rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(obj +% 0x1E)))));
    if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE15)) return;

    const players_pp = abi.read32(0x0803FFC8);
    const p_off = player_idx *% 0x68;
    rt.r[0] = 0x40;
    rt.r[1] = 8;
    rt.r[2] = abi.read32(abi.read32(0x0803FFC4) +% (@as(u32, abi.read8(abi.read32(players_pp) +% p_off +% 0x1B)) << 2));
    if (!dma.copyOamOrTilesCall(0x0803FE33)) return;

    rt.r[0] = 0x68;
    rt.r[1] = 0x10;
    rt.r[2] = abi.read32(abi.read32(players_pp) +% p_off);
    if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE41)) return;

    rt.r[0] = 0x68;
    rt.r[1] = 0x18;
    rt.r[2] = abi.read32(abi.read32(players_pp) +% p_off +% 0x20);
    if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE4F)) return;

    rt.r[0] = 0x68;
    rt.r[1] = 0x20;
    rt.r[2] = abi.read8(abi.read32(players_pp) +% p_off +% 0x26);
    if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE5F)) return;

    rt.r[0] = 0x40;
    rt.r[1] = 0x28;
    rt.r[2] = abi.read32(abi.read32(0x0803FFCC) +% (@as(u32, abi.read8(abi.read32(players_pp) +% p_off +% 0x1D)) << 2));
    if (!dma.copyOamOrTilesCall(0x0803FE75)) return;

    rt.r[0] = 0x50;
    rt.r[1] = 0x30;
    rt.r[2] = abi.read32(abi.read32(0x0803FFD0) +% (@as(u32, abi.read8(st5 +% 0xD)) << 2));
    if (!dma.copyOamOrTilesCall(0x0803FE87)) return;

    rt.r[0] = 0x40;
    rt.r[1] = 0x38;
    rt.r[2] = abi.read32(abi.read32(0x0803FFD4) +% (abi.read32(abi.read32(0x0803FFD8)) << 2));
    if (!dma.copyOamOrTilesCall(0x0803FE9B)) return;

    rt.r[0] = 0x40;
    rt.r[1] = 0x40;
    rt.r[2] = abi.read32(abi.read32(0x0803FFDC) +% (@as(u32, abi.read8(abi.read32(players_pp) +% p_off +% 0x1A)) << 2));
    if (!dma.copyOamOrTilesCall(0x0803FEB1)) return;

    rt.r[0] = 0;
    rt.r[1] = (@as(u32, abi.read16(obj +% 0x20)) << 19) >> 16;
    rt.r[2] = abi.read32(0x0803FFE0);
    if (!dma.copyOamOrTilesCall(0x0803FEBF)) return;

    const pad_pp = abi.read32(0x0803FFE4);
    if ((abi.read16(abi.read32(pad_pp) +% 4) & (0x80 << 1)) != 0) {
        const players = abi.read32(players_pp);
        while (true) {
            const cur: i16 = @bitCast(abi.read16(obj +% 0x1E));
            const next: i16 = cur +% 1;
            abi.write16(obj +% 0x1E, @bitCast(if (next > 4) @as(i16, 1) else next));
            const slot: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x1E)));
            if (abi.read8(players +% @as(u32, @bitCast(slot *% 0x68)) +% 0x1B) != 0) break;
        }
    }

    const cond = (abi.read16(abi.read32(pad_pp) +% 4) & (0x80 << 2)) != 0;
    rt.r[6] = obj;
    rt.r[2] = pad_pp;
    rt.r[8] = player_idx;
    scoringPowerCostDrawBody(cond, pop_frame);
}

pub fn campaignScoringDrawRankCardEAbi() callconv(.c) void {
    if (!abi.enter(0x0803FE00)) return;
    scoringRankCardFromE(rt.r[6], rt.r[8], rt.r[5], rt.r[2], true);
}

pub fn campaignScoringDrawRankCardDAbi() callconv(.c) void {
    if (!abi.enter(0x0803FDFC)) return;
    scoringRankCardFromE(rt.r[6], rt.r[8], rt.r[5], rt.r[2] & 0xFF, true);
}

pub fn campaignScoringDrawRankCardCAbi() callconv(.c) void {
    if (!abi.enter(0x0803FDFA)) return;
    scoringRankCardFromE(rt.r[6], rt.r[8], rt.r[5], rt.r[0] & 0xFF, true);
}

pub fn campaignScoringDrawRankCardBAbi() callconv(.c) void {
    if (!abi.enter(0x0803FDF6)) return;
    const obj = rt.r[6];
    const player_idx = rt.r[8];
    const st5 = rt.r[5];
    if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803FDFB)) return;
    scoringRankCardFromE(obj, player_idx, st5, rt.r[0] & 0xFF, true);
}

pub fn campaignScoringDrawRankCardAAbi() callconv(.c) void {
    if (!abi.enter(0x0803FD88)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    const player_idx: u32 = abi.read8(obj +% 0x1E);
    const label_pool = [_]u32{
        0x0803FF9C, 0x0803FFA0, 0x0803FFA4, 0x0803FFA8, 0x0803FFAC,
        0x0803FFB0, 0x0803FFB4, 0x0803FFB8, 0x0803FFBC,
    };
    const label_rets = [_]u32{
        0x0803FDA3, 0x0803FDAD, 0x0803FDB7, 0x0803FDC1, 0x0803FDCB,
        0x0803FDD5, 0x0803FDDF, 0x0803FDE9, 0x0803FDF3,
    };
    inline for (label_pool, label_rets, 0..) |pool_addr, ret_addr, i| {
        rt.r[0] = 8;
        rt.r[1] = @as(u32, @intCast(i)) *% 8;
        rt.r[2] = abi.read32(pool_addr);
        if (!dma.copyOamOrTilesCall(ret_addr)) return;
    }
    const st5 = abi.read32(0x0803FFC0);
    rt.r[0] = abi.read8(st5 +% 2);
    if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803FDFB)) return;
    rt.r[13] -%= 4;
    scoringRankCardFromE(obj, player_idx, st5, rt.r[0] & 0xFF, false);
    rt.recompReturn(saved_lr);
}

pub fn campaignWarRoomSlotResetAndBuildAbi() callconv(.c) void {
    if (!abi.enter(0x0803F314)) return;
    const saved_lr = rt.r[14];
    const slot = rt.r[0] & 0xFF;
    const arg1 = rt.r[1];
    if (abi.read8(abi.read32(0x0803F340) +% 0x32) == 0) {
        rt.r[0] = (slot +% 5) & 0xFF;
        rt.r[1] = abi.read32(0x0803F344);
        if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x0803F333)) return;
    }
    rt.r[0] = arg1;
    rt.r[1] = abi.read32(0x0803F344);
    if (!abi.call(world_map.campaignMissionResultRecordAbi, 0x0803F33B)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignWarRoomRankClampAbi() callconv(.c) void {
    if (!abi.enter(0x0803F5FE)) return;
    var dst = rt.r[1];
    var val = rt.r[0];
    var idx = rt.r[5];
    while (true) {
        abi.write8(dst, @truncate(val));
        idx = (idx +% 1) & 0xFFFF;
        if (idx > 4) break;
        dst = rt.r[4] +% idx;
        val = abi.read8(idx +% rt.r[2]);
    }
    rt.r[13] +%= 0x2C;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn scoringTableComparePair(base: u32, idx_a: u32, idx_b: u32, lt1: u32, gt1: u32, lt2: u32, gt2: u32) u32 {
    const a1: i32 = @as(i8, @bitCast(abi.read8(base +% 0x20 +% idx_a)));
    const b1: i32 = @as(i8, @bitCast(abi.read8(base +% 0x20 +% idx_b)));
    if (a1 < b1) return lt1;
    if (a1 > b1) return gt1;
    const a2: i32 = @as(i8, @bitCast(abi.read8(base +% 0x2B +% idx_a)));
    const b2: i32 = @as(i8, @bitCast(abi.read8(base +% 0x2B +% idx_b)));
    if (a2 < b2) return lt2;
    if (a2 > b2) return gt2;
    return @bitCast(b2);
}

pub fn campaignScoringTableStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803B0C0)) return;
    const slot = rt.r[0] & 0xFF;
    if (slot == 0) {
        rt.r[0] = 0;
    } else {
        const base = abi.read32(abi.read32(0x0803B0F0));
        rt.r[0] = scoringTableComparePair(base, slot - 1, slot, 3, 1, 4, 2);
    }
    abi.retLr();
}

pub fn campaignScoringTableStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803B124)) return;
    const slot: i32 = @intCast(rt.r[0] & 0xFF);
    const base = abi.read32(abi.read32(0x0803B140));
    const limit: i32 = @as(i8, @bitCast(abi.read8(base +% 0x42)));
    if (slot == limit) {
        rt.r[0] = 0;
    } else {
        const u_slot = rt.r[0] & 0xFF;
        rt.r[0] = scoringTableComparePair(base, u_slot, u_slot + 1, 1, 3, 2, 4);
    }
    abi.retLr();
}

pub fn campaignScoringTableStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803B194)) return;
    const x: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const y: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[1]))));
    const w: i32 = @intCast(rt.r[2] & 0xFF);
    const h: i32 = @intCast(rt.r[3] & 0xFF);
    const cam = abi.read32(abi.read32(0x0803B1D0));
    const rel_y = y -% @as(i16, @bitCast(abi.read16(cam +% 6)));
    const rel_x = x -% @as(i16, @bitCast(abi.read16(cam +% 4)));
    rt.r[0] = if (rel_y +% h <= 0 or rel_y > 0x9F or rel_x +% w <= 0 or rel_x > 0xEF) 0 else 1;
    abi.retLr();
}

pub fn campaignScoringSpawnProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803B64C)) return;
    const saved_lr = rt.r[14];
    const src = rt.r[0];
    rt.r[0] = abi.read32(0x0803B68C);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x0803B659)) return;
    const dst = rt.r[0] +% 0x26;
    var i: u32 = 0;
    while (true) {
        const ch = abi.read8(src +% i);
        abi.write8(dst +% i, ch);
        if (ch == 0) break;
        i = (i +% 1) & 0xFF;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringSpawnProcWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803B9DC)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    const cnt: i16 = @bitCast(abi.read16(obj +% 0x1E));
    abi.write16(obj +% 0x1E, @bitCast(cnt +% 1));
    const state_ptr = abi.read32(0x0803BA38);
    if (cnt > 2) {
        abi.write16(state_ptr, abi.read16(state_ptr) +% 1);
        const ptr2 = abi.read32(0x0803BA3C);
        abi.write16(ptr2, abi.read16(ptr2) -% 1);
        abi.write16(obj +% 0x1E, 0);
    }
    if (abi.read16(state_ptr) == 8) {
        abi.write32(obj +% 8, 0);
        const slot: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x20)));
        const players = abi.read32(abi.read32(0x0803BA44));
        const co_id = abi.read8(players +% @as(u32, @bitCast(slot *% 0x68)) +% 0x1D);
        rt.r[0] = abi.read32(abi.read32(0x0803BA40) +% (@as(u32, co_id) << 2));
        if (!abi.call(campaignScoringSpawnProcAbi, 0x0803BA29)) return;
        const parent = abi.read32(obj +% 0x18);
        abi.write16(parent +% 0x1E, abi.read16(parent +% 0x1E) +% 1);
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignWarRoomSetupAndDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0803F360)) return;
    const saved_lr = rt.r[14];
    const slot = rt.r[0] & 0xFF;
    const arg1 = rt.r[1];
    const arg2 = rt.r[2] & 0xFF;
    const buf = abi.read32(0x0803F3A0);
    rt.r[0] = arg1;
    rt.r[1] = buf;
    rt.r[2] = arg2;
    if (!abi.call(campaignWarRoomEvalPassAAbi, 0x0803F375)) return;
    if (abi.read32(abi.read32(0x0803F3A4)) == 0) {
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x0803F381)) return;
        abi.write8(buf +% abi.read32(0x0803F3A8), @truncate(rt.r[0]));
    }
    rt.r[0] = (slot +% 5) & 0xFF;
    rt.r[1] = buf;
    rt.r[2] = 0xE5 << 3;
    if (!abi.call(state.init.stateSaveFlashEraseAndSyncAbi, 0x0803F397)) return;
    if (!abi.call(world_map.campaignMissionEntryWrapAbi, 0x0803F39B)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignScoringRankBadgeGetAbi() callconv(.c) void {
    if (!abi.enter(0x0803FD1C)) return;
    const val: i32 = @bitCast(rt.r[0]);
    const delta: i32 = @bitCast(rt.r[1]);
    const min_v: i32 = @bitCast(rt.r[2]);
    const max_v: i32 = @bitCast(rt.r[3]);
    const wrap = abi.read32(rt.r[13] +% 0xC) & 0xFF;
    var res: i32 = val;
    if (delta != 0) {
        if (wrap != 0 and val == min_v and delta < 0) {
            res = max_v;
        } else if (wrap != 0 and val == max_v and delta > 0) {
            res = min_v;
        } else if (delta < 0) {
            const neg_d = 0 -% delta;
            const diff = val -% min_v;
            if (diff < 0) {
                res = if ((min_v -% val) >= neg_d) val +% delta else min_v;
            } else {
                res = if (diff < neg_d) min_v else val +% delta;
            }
        } else if ((max_v -% val) < delta) {
            res = max_v;
        } else {
            res = val +% delta;
        }
    }
    rt.r[0] = @bitCast(res);
    abi.retLr();
}
