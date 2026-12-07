//! Lifted Advance Wars UI dialogs, result menus, BG tilemaps & fade transitions (`0x0803D038..0x0807660C`).

const std = @import("std");
const rt = @import("runtime");
const link = @import("../link.zig");
const save_flash = @import("../save_flash.zig");
const proc = @import("../proc.zig");
const cutscene = @import("../cutscene.zig");
const intel = @import("intel.zig");
const screens = @import("screens.zig");
const shop = @import("shop.zig");
const clusters = @import("../clusters.zig");
const text = @import("text.zig");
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


const world_map = @import("world_map.zig");
const design_maps = @import("design_maps.zig");


/// End `0x0806C374` UI proc (`0x0806C368`).
pub fn uiDlgProcTeardown11Abi() callconv(.c) void {
    if (!abi.enter(0x0806C368)) return;
    shared.endProcPool(0x0806C374, 0x0806C371);
}


/// Spawn `0x08042D98` UI proc (`0x08042D88`).
pub fn uiDlgProcSpawn5Abi() callconv(.c) void {
    if (!abi.enter(0x08042D88)) return;
    shared.spawnProcZero(0x08042D98, 0x08042D93);
}


/// Spawn `0x08042DE4` UI proc (`0x08042DD4`).
pub fn uiDlgProcSpawn6Abi() callconv(.c) void {
    if (!abi.enter(0x08042DD4)) return;
    shared.spawnProcZero(0x08042DE4, 0x08042DDF);
}


/// Initialize audio via `0x0803D920`, clear `[0x08073CC0]`, and spawn `0x08073CC4` (`0x08073CA8`).
pub fn uiDlgAudioCueStep1Abi() callconv(.c) void {
    if (!abi.enter(0x08073CA8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sound.setAudioConfigWordAbi, 0x08073CAF)) return;

    abi.fetches(9);
    abi.write8(abi.read32(0x08073CC0), 0);
    rt.r[0] = abi.read32(0x08073CC4);
    abi.setRegNz(&rt.r[1], 2);
    if (!proc_mod.spawnProcCall(0x08073CBD)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Fade screen via `0x080113E8([0x08075570], 9, 1, 1)` and zero `r0+0x1C/+0x44` (`0x08075550`).
pub fn uiDlgFadeStep4Abi() callconv(.c) void {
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
    if (!abi.call(proc.bgShadowStateClearAbi, 0x08075561)) return;

    abi.fetches(9);
    abi.setRegNz(&rt.r[0], 0);
    abi.write16(rt.r[4] +% 0x1C, 0);
    rt.r[4] +%= 0x44;
    abi.write16(rt.r[4], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Clear 4 UI dialogue tilemap entries (`0x174`) and cursor tiles, then finish via `0x0807B44C` (`0x0801862C`).
pub fn uiDlgCursorUpdate1Abi() callconv(.c) void {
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
    if (!abi.call(math.callViaR0, 0x08018669)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Upload dialogue portrait tiles `0x08012A68` and redraw window via `uiDlgCursorUpdate1Abi` (`0x08018678`).
pub fn uiDlgCoPortraitSetup1Abi() callconv(.c) void {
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
    if (!abi.call(uiDlgCursorUpdate1Abi, 0x0801869D)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Set cursor state `[0x08018C38] + 1..2 = (r1, r2)`, play transition `0x08035220`, bind `r0` after `0x08018400` (`0x08018C1C`).
pub fn uiDlgCursorUpdate2Abi() callconv(.c) void {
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
    if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x08018C2B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08018C3C);
    if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08018C31)) return;

    abi.fetches(6);
    abi.write32(rt.r[0] +% 0x14, saved);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Store callback/state `r0` at `[0x08018CB0]` (`0x08018CA8`).
pub fn uiDlgOverlayStep1Abi() callconv(.c) void {
    if (!abi.enter(0x08018CA8)) return;
    abi.fetches(5);
    const dst = abi.read32(0x08018CB0);
    abi.write32(dst, rt.r[0]);
    rt.r[1] = dst;
    abi.retLr();
}


/// Initialize overlay via `0x08019168`, clear tilebox `0x08010C70`, and bind layer `2` (`0x08019194`).
pub fn uiDlgBgTileSetup1Abi() callconv(.c) void {
    if (!abi.enter(0x08019194)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 8;
    if (!abi.call(map.overlay.mapClearHudCursorAndWakeProcAbi, 0x0801919D)) return;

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
    if (!abi.call(proc.bgControlShadowSetAbi, 0x080191B7)) return;

    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}


/// Interpolate dialogue cursor field `+0x1E` and reposition via `uiDlgBgTileSetup4Abi` (`0x08019208`).
pub fn uiDlgCursorUpdate3Abi() callconv(.c) void {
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
    if (!abi.call(uiDlgBgTileSetup4Abi, 0x08019243)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Reset HUD sprites `0x08018E38` and configure BG priority order via `uiDlgBgTileSetup6Abi` (`0x080198FC`).
pub fn uiDlgBgTileSetup2Abi() callconv(.c) void {
    if (!abi.enter(0x080198FC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state_mod.init.stateWinOverlayFlagSetEAbi, 0x08019903)) return;
    abi.fetches(4);
    if (!abi.call(uiDlgBgTileSetup6Abi, 0x08019907)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Scroll BG window `0x0802C11C` vertically and horizontally from pair `[0x0801F054]` (`0x0801F034`).
pub fn uiDlgBgTileSetup3Abi() callconv(.c) void {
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
    if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0801F043)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0xE0);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = abi.read16(pair +% 2);
    if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0801F04D)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// DMA UI palette `0x0800FFA8([0x08020374], [0x08020378], 0x20)` and refresh tile state `0x0801990C` (`0x0802035C`).
pub fn uiDlgDmaPaletteUpload1Abi() callconv(.c) void {
    if (!abi.enter(0x0802035C)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08020374);
    rt.r[1] = abi.read32(0x08020378);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.enqueueOrCopyAbiCall(0x08020369)) return;
    abi.fetches(6);
    rt.r[0] = abi.read16(abi.read32(0x0802037C));
    if (!abi.call(state_mod.init.stateUploadMapBgPaletteSlotAbi, 0x08020371)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Project world/tile coords `(r0, r1, r2)` via `0x08020B7C` and apply via `0x08020B48` (`0x08020CDC`).
pub fn uiDlgBgTileSetup4Abi() callconv(.c) void {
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
    if (!abi.call(map.cursor_fog.easeCursorPxTowards, 0x08020CFD)) return;

    abi.fetches(12);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(out_x)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(out_y)));
    rt.r[2] = a2;
    if (!abi.call(map.cursor_fog.drawMapCursorIfMenuInactive, 0x08020D0D)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Set BG priorities `(0, 1, 2, 3)` and commit DISPCNT/WIN via `0x080104B0`/`0x080104D4` (`0x08021F78`).
pub fn uiDlgBgTileSetup5Abi() callconv(.c) void {
    if (!abi.enter(0x08021F78)) return;
    shared.setBgPrioritiesAndSync(0x08021FB8, 0x08021FBC, 0x08021FC0, 0x08021FC4, 1, 2, 0x08021FB1, 0x08021FB5);
}


/// Set BG priorities `(0, 2, 1, 3)` and commit DISPCNT/WIN via `0x080104B0`/`0x080104D4` (`0x080220F8`).
pub fn uiDlgBgTileSetup6Abi() callconv(.c) void {
    if (!abi.enter(0x080220F8)) return;
    shared.setBgPrioritiesAndSync(0x08022138, 0x0802213C, 0x08022140, 0x08022144, 2, 1, 0x08022131, 0x08022135);
}


/// Set BG priorities `(0, 2, 1, 3)` (variant B) and commit DISPCNT/WIN via `0x080104B0`/`0x080104D4` (`0x080221D0`).
pub fn uiDlgBgTileSetup7Abi() callconv(.c) void {
    if (!abi.enter(0x080221D0)) return;
    shared.setBgPrioritiesAndSync(0x08022210, 0x08022214, 0x08022218, 0x0802221C, 2, 1, 0x08022209, 0x0802220D);
}


/// Clear/reset UI panel pair `[0x080238C8]` and `[0x080238CC]` via `0x080238B0` (`0x080238B4`).
pub fn uiDlgOverlayStep2Abi() callconv(.c) void {
    if (!abi.enter(0x080238B4)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080238C8);
    if (!abi.call(battle.damage.noopBattleHook, 0x080238BD)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080238CC);
    if (!abi.call(battle.damage.noopBattleHook, 0x080238C3)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Sync cursor `(x, y)` from `[0x0802613C]` into `*[0x08026138]` and refresh `0x08023EDC` (`0x08026118`).
pub fn uiDlgCursorUpdate4Abi() callconv(.c) void {
    if (!abi.enter(0x08026118)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.records.clearUnitMovedFlags, 0x0802611F)) return;
    abi.fetches(12);
    const dst = abi.read32(abi.read32(0x08026138));
    const src = abi.read32(0x0802613C);
    abi.write8(dst +% 2, @truncate(abi.read16(src)));
    abi.write8(dst +% 3, @truncate(abi.read16(src +% 2)));
    if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08026133)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Snap cursor and notify `0x0802CF04(u8(r0), 1)` (`0x08026140`).
pub fn uiDlgCursorUpdate5Abi() callconv(.c) void {
    if (!abi.enter(0x08026140)) return;
    shared.setActiveCursorModeAndNotify(1, 0x0802614D, 0x08026155);
}


/// Snap cursor and notify `0x0802CF04(u8(r0), 0)` (`0x0802615C`).
pub fn uiDlgCursorUpdate6Abi() callconv(.c) void {
    if (!abi.enter(0x0802615C)) return;
    shared.setActiveCursorModeAndNotify(0, 0x08026169, 0x08026171);
}


/// Play confirm cue `0x6D`, update flag `0x080136A4(i8(*(*[0x08027618])+0xA), 1)`, attach handler `[0x0802761C]` (`0x080275EC`).
pub fn uiDlgOverlayStep3Abi() callconv(.c) void {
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
    if (!abi.call(proc.procAnimFrameSetAbi, 0x08027607)) return;

    abi.fetches(7);
    rt.r[1] = abi.read32(0x0802761C);
    abi.write32(saved +% 8, rt.r[1]);
    rt.r[0] = saved;
    if (!abi.call(math.callViaR1, 0x08027611)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Tear down BG layers (`0x08011910`, `0x08011804`) and restore `(0, 2, 1, 3)` priority (`0x08027F30`).
pub fn uiDlgProcTeardown1Abi() callconv(.c) void {
    if (!abi.enter(0x08027F30)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x08027F37)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x08027F3B)) return;
    abi.fetches(4);
    if (!abi.call(uiDlgBgTileSetup6Abi, 0x08027F3F)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Sum `0x08029C1C(r0, 0) + 0x08029CEC(r0, 0)` (`0x0802A064`).
pub fn uiDlgOverlayStep4Abi() callconv(.c) void {
    if (!abi.enter(0x0802A064)) return;
    shared.sumDualMapChecks(0x0802A06F, 0x0802A079);
}


/// Sum `0x08029C1C(r0, 0) + 0x08029CEC(r0, 0)` (duplicate callsite `0x0802A784`).
pub fn uiDlgOverlayStep5Abi() callconv(.c) void {
    if (!abi.enter(0x0802A784)) return;
    shared.sumDualMapChecks(0x0802A78F, 0x0802A799);
}


/// Render tile block via `0x0801B888` and upload `0x80`-byte palette via `0x0800FFA8` (`0x0802BCA8`).
pub fn uiDlgDmaPaletteUpload2Abi() callconv(.c) void {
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
pub fn uiDlgProcSpawn1Abi() callconv(.c) void {
    if (!abi.enter(0x0802C898)) return;
    shared.syncUi25C70AndSpawn(0x0802C8AC, 0x0802C89F, 0x0802C8A7);
}


/// Sync cursor `0x08025C70` and spawn UI proc `[0x0802C8C4]` (`0x0802C8B0`).
pub fn uiDlgProcSpawn2Abi() callconv(.c) void {
    if (!abi.enter(0x0802C8B0)) return;
    shared.syncUi25C70AndSpawn(0x0802C8C4, 0x0802C8B7, 0x0802C8BF);
}


/// Refresh tactical overlay `0x08020D6C` and clear UI state `0x080381C4` (`0x0802C8C8`).
pub fn uiDlgOverlayStep6Abi() callconv(.c) void {
    if (!abi.enter(0x0802C8C8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x0802C8CF)) return;
    abi.fetches(4);
    if (!abi.call(campaign.world_map.campaignWorldBgLayersInitAbi, 0x0802C8D3)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Finalize range display (`0x080237C0`, `0x08023EDC`), set flag `[0x0802C8F0] = 1`, sync via `0x08035230` (`0x0802C8D8`).
pub fn uiDlgOverlayStep7Abi() callconv(.c) void {
    if (!abi.enter(0x0802C8D8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(battle.damage.commitCombatOutcome, 0x0802C8DF)) return;
    abi.fetches(4);
    if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802C8E3)) return;
    abi.fetches(7);
    const dst = abi.read32(0x0802C8F0);
    abi.write8(dst, 1);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x0802C8ED)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Clear War Room window region `(1, 11, 28, 8)` to `0x174` and commit `0x08041328` + `0x08011804` (`0x080416B8`).
pub fn uiDlgBgTileSetup11Abi() callconv(.c) void {
    if (!abi.enter(0x080416B8)) return;
    shared.fillBoxWith174ThenSync(shop.uiShopWriteTilemapAndAnimAAbi, 0x080416E0, 8, 1, 0xB, 0x1C, true, 0x080416D3, 0x080416D7, 0x080416DB);
}


/// Clear briefing window region `(1, 5, 15, 10)` to `0x174` after `0x080124D4` and commit `0x08011804` (`0x080420D0`).
pub fn uiDlgBgTileSetup12Abi() callconv(.c) void {
    if (!abi.enter(0x080420D0)) return;
    shared.fillBoxWith174ThenSync(sprite_anim.winOverlayProcsKillAllAbi, 0x080420F8, 0xA, 1, 5, 0xF, false, 0x080420D9, 0x080420EF, 0x080420F3);
}


/// Render War Room CO emblem slot `i8([*p+0x22] + [0x08042144])` via `0x080122D8` (`0x080420FC`).
pub fn uiDlgCoPortraitSetup2Abi() callconv(.c) void {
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
    if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x08042133)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Draw CO badge `0x080402D4` and upload CO unit palette `0x0801BEE4` to slot `r2 + 0x10` (`0x080422EC`).
pub fn uiDlgDmaPaletteUpload7Abi() callconv(.c) void {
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
    if (!abi.call(uiDlgBgTileSetup9Abi, 0x08042303)) return;

    abi.fetches(5);
    rt.r[0] = (raw_co << 16) >> 16;
    if (!abi.call(co.coUnitPalettePtrAbi, 0x08042309)) return;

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
pub fn uiDlgCoPortraitSetup3Abi() callconv(.c) void {
    if (!abi.enter(0x0804278C)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st_slot = abi.read32(0x080427C4);
    rt.r[4] = st_slot;
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(st_slot) +% 0x22)));
    rt.r[0] = abi.read8(idx +% abi.read32(0x080427C0));
    if (!abi.call(campaign.save_flags.campaignMissionEntryField08Abi, 0x080427A1)) return;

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
pub fn uiDlgDmaPaletteUpload8Abi() callconv(.c) void {
    if (!abi.enter(0x08042DE8)) return;
    shared.dmaPaletteAndResetPanel(0x08042E10, 0x08042E14, 0x08042E18, 0x08042E1C, 0x08042E20, 0x08042DF9, 0x08042E03, 0x08042E09);
}


/// Clear War Room BG layers (`0x0801193C`, `0x08011814`) around `0x0803942C` (`0x08043890`).
pub fn uiDlgBgTileSetup14Abi() callconv(.c) void {
    if (!abi.enter(0x08043890)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x08043897)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x080438A8);
    rt.r[1] = abi.read32(0x080438AC);
    if (!abi.call(campaign.minimap.fillTilemapRectSequential, 0x0804389F)) return;
    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x080438A3)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Upload cursor palette slice `[0x08043A70]` and draw `(x, y)` panel via `0x0801B888` (`0x08043A3C`).
pub fn uiDlgDmaPaletteUpload9Abi() callconv(.c) void {
    if (!abi.enter(0x08043A3C)) return;
    shared.clearPalAndDraw1B888(0x08043A70, 0x08043A74, 0x08043A78, 0x08043A57, 0x08043A6B);
}


/// Clear status panel `0x08043C64(8, 0)` and flush `0x08011834` (`0x08043EF0`).
pub fn uiDlgOverlayStep10Abi() callconv(.c) void {
    if (!abi.enter(0x08043EF0)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 8);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(uiDlgDmaPaletteUpload10Abi, 0x08043EFB)) return;
    abi.fetches(4);
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08043EFF)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Focus and spawn submenu proc `[0x08044350]` (`0x08044338`).
pub fn uiDlgProcSpawn7Abi() callconv(.c) void {
    if (!abi.enter(0x08044338)) return;
    shared.spawnUiProcAndZeroArg(0x08044350, 0x08044343, 0x0804434B);
}


/// Sync display regs `0x080104B0`, configure window blend masks, and tag byte in `0x08044398..0x080443A8` (`0x08044354`).
pub fn uiDlgBlendConfig1Abi() callconv(.c) void {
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
pub fn uiDlgProcTeardown5Abi() callconv(.c) void {
    if (!abi.enter(0x08046D98)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x08046D9F)) return;
    abi.fetches(4);
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x08046DA3)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x08046DA7)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// DMA `0x100`-byte result palette `[0x08046E18] -> [0x08046E1C]` and reset `[0x08046E20]` (`0x08046E00`).
pub fn uiDlgDmaPaletteUpload11Abi() callconv(.c) void {
    if (!abi.enter(0x08046E00)) return;
    shared.dmaPaletteAndResetPanel(0x08046E18, 0x08046E1C, null, null, 0x08046E20, 0x08046E0F, 0x08046E15, 0);
}


/// Upload UI palette slice `[0x08046FF0]` and draw `(x, y)` panel via `0x0801B888` (`0x08046FBC`).
pub fn uiDlgDmaPaletteUpload13Abi() callconv(.c) void {
    if (!abi.enter(0x08046FBC)) return;
    shared.clearPalAndDraw1B888(0x08046FF0, 0x08046FF4, 0x08046FF8, 0x08046FD7, 0x08046FEB);
}


/// Spawn campaign dialogue proc `[0x080471EC]` and play script indexed by `read16(*[0x080471F4] + 0x2A)` (`0x080471C8`).
pub fn uiDlgProcSpawn8Abi() callconv(.c) void {
    if (!abi.enter(0x080471C8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080471EC);
    if (!proc_mod.killProcByCallbackCall(0x080471D1)) return;
    abi.fetches(11);
    const idx = abi.read16(abi.read32(abi.read32(0x080471F4)) +% 0x2A);
    rt.r[0] = abi.read32(abi.read32(0x080471F0) +% (@as(u32, idx) << 2));
    if (!abi.call(state_mod.init.stateResolveAssetStringAbi, 0x080471E3)) return;
    abi.fetches(4);
    if (!abi.call(cutscene.cutsceneScriptLoadAndFlushAbi, 0x080471E7)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Spawn dialogue proc `[0x08047234]` and play script `u16(r0)` from `[0x08047238]` (`0x08047210`).
pub fn uiDlgProcSpawn9Abi() callconv(.c) void {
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
    if (!abi.call(state_mod.init.stateResolveAssetStringAbi, 0x0804722B)) return;
    abi.fetches(4);
    if (!abi.call(cutscene.cutsceneScriptLoadAndFlushAbi, 0x0804722F)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Wrap scroll coords via `0x08013578`/`0x08013550` and save `x` into animator `+0x24` (`0x08047944`).
pub fn uiDlgScrollAffineStep1Abi() callconv(.c) void {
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
    if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x08047965)) return;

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
pub fn uiDlgResultMenuStep11Abi() callconv(.c) void {
    if (!abi.enter(0x08048AA4)) return;
    shared.spawn48WindowWithMode(0, 0x08048AE0, 0x08048AE4, 0x08048AB5);
}


/// Spawn UI manager `[0x08048B24]` with mode `1` (`0x08048AE8`).
pub fn uiDlgResultMenuStep12Abi() callconv(.c) void {
    if (!abi.enter(0x08048AE8)) return;
    shared.spawn48WindowWithMode(1, 0x08048B24, 0x08048B28, 0x08048AF9);
}


/// Draw submenu cursor label relative to `*[0x080491FC]` via `0x0801B888` (`0x080491C0`).
pub fn uiDlgCursorUpdate7Abi() callconv(.c) void {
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
pub fn uiDlgResultMenuStep26Abi() callconv(.c) void {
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
    if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x080492CD)) return;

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
pub fn uiDlgBufferAlloc1Abi() callconv(.c) void {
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
    if (!abi.call(uiDlgResultMenuStep55Abi, 0x08049889)) return;

    abi.fetches(8);
    abi.write8(abi.read32(0x080498A8), @truncate(rt.r[0]));
    rt.r[6] = abi.read32(0x080498AC);
    abi.setRegNz(&rt.r[0], 0x28);
    if (!abi.call(proc.winFrameTileApplyAbi, 0x08049895)) return;

    abi.fetches(8);
    abi.write32(rt.r[6], rt.r[0]);
    rt.r[0] = a0;
    rt.r[1] = a1;
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(uiDlgResultMenuStep31Abi, 0x080498A1)) return;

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
pub fn uiDlgCoPortraitSetup4Abi() callconv(.c) void {
    if (!abi.enter(0x08049C9C)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08049CD8))));
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(proc.procAnimFrameSetAbi, 0x08049CAB)) return;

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
pub fn uiDlgCoPortraitSetup5Abi() callconv(.c) void {
    if (!abi.enter(0x08049D68)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08049D98))));
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procAnimFrameSetAbi, 0x08049D77)) return;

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
pub fn uiDlgDmaPaletteUpload18Abi() callconv(.c) void {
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
    if (!abi.call(uiDlgResultMenuStep39Abi, 0x08049DEF)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Query animator pos `0x08013578` for `[0x08049EFC]` and store Q8 coords `(x<<8, y<<8)` at `+0x28/+0x2C` (`0x08049EC0`).
pub fn uiDlgResultMenuStep42Abi() callconv(.c) void {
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
    if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x08049EE1)) return;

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
pub fn uiDlgBgTileSetup15Abi() callconv(.c) void {
    if (!abi.enter(0x0804A17C)) return;
    shared.fillBoxWith174ThenSync(sprite_anim.winOverlayProcsKillAllAbi, 0x0804A1A4, 4, 2, 0xE, 0x10, false, 0x0804A185, 0x0804A19B, 0x0804A19F);
}


/// Focus and spawn submenu proc `[0x0804A208]` (`0x0804A1F0`).
pub fn uiDlgProcSpawn10Abi() callconv(.c) void {
    if (!abi.enter(0x0804A1F0)) return;
    shared.spawnUiProcAndZeroArg(0x0804A208, 0x0804A1FB, 0x0804A203);
}


/// Sync field scroll counters `[0x0804B538..0x0804B548]`, mask BG via `0x08010AF8`, and spawn `[0x0804B550]` (`0x0804B50C`).
pub fn uiDlgBgTileSetup16Abi() callconv(.c) void {
    if (!abi.enter(0x0804B50C)) return;
    abi.fetches(17);
    abi.pushLr();
    abi.write16(abi.read32(0x0804B538), 0);
    abi.write16(abi.read32(0x0804B53C), abi.read16(abi.read32(0x0804B540)));
    abi.write16(abi.read32(0x0804B544), abi.read16(abi.read32(0x0804B548)));
    rt.r[0] = abi.read32(0x0804B54C);
    if (!abi.call(hw.registerIrqHandlers12Abi, 0x0804B52B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0804B550);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnRootAbi, 0x0804B533)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Focus procs `[0x0804C5C4]` and `[0x0804C5C8]` via `0x0801329C` (`0x0804C5B0`).
pub fn uiDlgResultMenuStep72Abi() callconv(.c) void {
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
pub fn uiDlgDmaPaletteUpload21Abi() callconv(.c) void {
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
pub fn uiDlgDmaPaletteUpload22Abi() callconv(.c) void {
    if (!abi.enter(0x0804D158)) return;
    shared.openOverlayTilemap4C7C0(true, 0x0804D198, 0x0804D19C, 0x0804D1A0, 0x0804D1A4, 4, 0x0804D167, 0x0804D18D, 0x0804D191);
}


/// Activate proc `[0x0804D230]`, open tilemap row (`stack=3`) via `0x0804C7C0`, and flush BG `0x08011804` (`0x0804D1F4`).
pub fn uiDlgBgTileSetup17Abi() callconv(.c) void {
    if (!abi.enter(0x0804D1F4)) return;
    shared.openOverlayTilemap4C7C0(false, 0x0804D230, 0x0804D234, 0x0804D238, 0x0804D23C, 3, 0x0804D1FF, 0x0804D225, 0x0804D229);
}


/// DMA `0x100`-byte UI tileset `[0x0804DA00] -> [0x0804DA04]` and reset `[0x0804DA08]` (`0x0804D9E8`).
pub fn uiDlgDmaPaletteUpload23Abi() callconv(.c) void {
    if (!abi.enter(0x0804D9E8)) return;
    shared.dmaPaletteAndResetPanel(0x0804DA00, 0x0804DA04, null, null, 0x0804DA08, 0x0804D9F7, 0x0804D9FD, 0);
}


/// Update dialogue CO index `+0x28 = +0x1E` and select portrait via `0x08018400` (`0x0804DBB8`).
pub fn uiDlgCoPortraitSetup6Abi() callconv(.c) void {
    if (!abi.enter(0x0804DBB8)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(state_mod.init.stateWinOverlayFlagSetAAbi, 0x0804DBBF)) return;

    abi.fetches(30);
    const ctx = abi.read32(abi.read32(0x0804DBFC));
    abi.write16(ctx +% 0x28, abi.read16(ctx +% 0x1E));
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(ctx +% 0x1E)));
    const entry_id = abi.read8(ctx +% 0x4D +% idx);
    rt.r[0] = abi.read32(shared.dialoguePortraitWordAddr(entry_id, 0x0804DC00, 0x0804DC04, 0x0804DC08));
    if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x0804DBF7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Focus dialogue proc `[0x0804DC54]`, set portrait `0x080183C0`, and clear panel `0x08016F30` (`0x0804DC0C`).
pub fn uiDlgCoPortraitSetup7Abi() callconv(.c) void {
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
    rt.r[0] = abi.read32(shared.dialoguePortraitWordAddr(entry_id, 0x0804DC58, 0x0804DC5C, 0x0804DC64));
    if (!abi.call(state_mod.init.stateResolveAssetStringAbi, 0x0804DC49)) return;

    abi.fetches(4);
    if (!abi.call(cutscene.cutsceneScriptLoadAndFlushAbi, 0x0804DC4D)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Initialize dialogue portrait window offsets from ROM table `[0x0804F070]` and run `0x0804EDE4` (`0x0804F018`).
pub fn uiDlgCoPortraitSetup8Abi() callconv(.c) void {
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
    if (!abi.call(uiDlgResultMenuStep112Abi, 0x0804F069)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Allocate `0x7C`-byte dialogue buffer into `[0x0804F81C]` and spawn proc `[0x0804F820]` (`0x0804F800`).
pub fn uiDlgProcSpawn11Abi() callconv(.c) void {
    if (!abi.enter(0x0804F800)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const slot_ptr = abi.read32(0x0804F81C);
    rt.r[4] = slot_ptr;
    abi.setRegNz(&rt.r[0], 0x7C);
    if (!abi.call(proc.winFrameTileApplyAbi, 0x0804F80B)) return;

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
pub fn uiDlgResultMenuStep134Abi() callconv(.c) void {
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
    if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x0804FA31)) return;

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


/// Close overlay `0x08016F30` and restore portrait `[0x08050354]` via `0x08018400` (`0x08050344`).
pub fn uiDlgCoPortraitSetup9Abi() callconv(.c) void {
    if (!abi.enter(0x08050344)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(cutscene.cutsceneScriptLoadAndFlushAbi, 0x0805034B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08050354);
    if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08050351)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Draw dialogue frame `[0x0805044C]` (`0xD`, `0`), clear `[0x08050450]`, and render `[0x08050454]` (`0x38`) via `0x080495C0` (`0x0805041C`).
pub fn uiDlgTextPanelDraw3Abi() callconv(.c) void {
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
    if (!abi.call(uiDlgBufferAlloc1Abi, 0x0805042D)) return;

    abi.fetches(13);
    abi.write8(abi.read32(0x08050450), 0);
    abi.write32(rt.r[13], 0);
    rt.r[0] = abi.read32(0x08050454);
    abi.setRegNz(&rt.r[1], 0x38);
    abi.copyRegFlags(&rt.r[2], frame_ptr);
    abi.setRegNz(&rt.r[3], 0xD);
    if (!abi.call(uiDlgResultMenuStep30Abi, 0x08050443)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// DMA `0x180` UI tiles `[0x080508B4] -> [0x080508B8]` and upload `0x20`-byte palette `[0x080508BC]` at `0x3A0` (`0x08050894`).
pub fn uiDlgDmaPaletteUpload26Abi() callconv(.c) void {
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
pub fn uiDlgDmaPaletteUpload27Abi() callconv(.c) void {
    if (!abi.enter(0x08050A54)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08050A6C);
    abi.setRegNz(&rt.r[1], @as(u32, 0x88) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08050A63)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08050A70);
    if (!abi.call(hw.uploadObjTiles580Abi, 0x08050A69)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Sync window `0x080104D4`, reset palette `0x0801B8D4(0)`, update map focus `0x080199A0`, and clear scene flags (`0x08050DE4`).
pub fn uiDlgDmaPaletteUpload28Abi() callconv(.c) void {
    if (!abi.enter(0x08050DE4)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(proc.fadeChannelInitAbi, 0x08050DEB)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.records.lookupUnitRecordCall(0x08050DF1)) return;

    abi.fetches(8);
    const ctx_ptr = abi.read32(0x08050E14);
    rt.r[4] = ctx_ptr;
    rt.r[0] = abi.read8(abi.read32(ctx_ptr) +% 0x2E);
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x08050DFD)) return;

    abi.fetches(13);
    abi.write16(abi.read32(0x08050E18), 0);
    abi.write8(abi.read32(ctx_ptr) +% 0x46, 0);
    abi.write8(abi.read32(0x08050E1C), 0);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Clear `[0x08051B20]`, upload `0x20`-byte palette `[0x08051B24]` at `0x260`, and decompress `[0x08051B28] -> [0x08051B2C]` (`0x08051B00`).
pub fn uiDlgDmaPaletteUpload29Abi() callconv(.c) void {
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


/// DMA `0x400`-byte tile slice from `*(0x08054678 + 0x18 + u16(r0)*32) + ((r2<<26)>>16)` to VRAM (`0x08054644`).
pub fn uiDlgDmaPaletteUpload30Abi() callconv(.c) void {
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


/// Reset BG2/BG3 affine transforms `[0x0806CE7C]` and `[0x0806CE80]` to identity centered at `(120, 80)` (`0x0806CE3C`).
pub fn uiDlgBgTileSetup20Abi() callconv(.c) void {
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
    if (!abi.call(bios.bgAffineSetAbi, 0x0806CE6D)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x0806CE80);
    abi.setRegNz(&rt.r[2], 1);
    if (!abi.call(bios.bgAffineSetAbi, 0x0806CE77)) return;

    abi.fetches(5);
    rt.r[13] +%= 0x14;
    abi.popReturn();
}


/// LZ77-decompress pair of ROM tile assets `[0x0806CEF0][r0]` and `[0x0806CEF4][r0]` to OBJ VRAM tiles `r1` and `r1 + 8` (`0x0806CEBC`).
pub fn uiDlgLz77Decompress2Abi() callconv(.c) void {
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
pub fn uiDlgTextPanelDraw4Abi() callconv(.c) void {
    if (!abi.enter(0x0806DA04)) return;
    shared.drawPanelCopy1B888(0x0806DA44, 0x0806DA48, 0x0806DA15, 0x0806DA3B);
}


/// Copy `[0x0806DCB4]` tile IDs to stack and draw text at `(x, y+12)` via `0x0801B888` (`0x0806DC74`).
pub fn uiDlgTextPanelDraw5Abi() callconv(.c) void {
    if (!abi.enter(0x0806DC74)) return;
    shared.drawPanelCopy1B888(0x0806DCB4, 0x0806DCB8, 0x0806DC85, 0x0806DCAB);
}


/// Compute tilemap char/OAM coords from `[0x0806DE90]` and render via `0x0801B888` (`0x0806DE4C`).
pub fn uiDlgBgTileSetup21Abi() callconv(.c) void {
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
pub fn uiDlgDmaPaletteUpload34Abi() callconv(.c) void {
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
    if (!abi.call(bios.lz77UnCompWramAbi, 0x080737E9)) return;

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
pub fn uiDlgScrollAffineStep3Abi() callconv(.c) void {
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
    if (!abi.call(bios.bgAffineSetAbi, 0x0807387B)) return;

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


/// Fade out BGM `0x080787CC(0xB00)`, zero UI bytes `[0x080754C4..0x080754CC]`, play `0xDF`, and spawn `[0x080754D0]` (`0x08075490`).
pub fn uiDlgFadeStep3Abi() callconv(.c) void {
    if (!abi.enter(0x08075490)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], @as(u32, 0xB0) << 4);
    if (!abi.call(sound.m4aSongNumStartOrChangeAbi, 0x0807549B)) return;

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
    if (!abi.call(sound.switchBgmAndSyncVolume, 0x080754B9)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x080754D0);
    abi.setRegNz(&rt.r[1], 0x80);
    if (!proc_mod.spawnProcCall(0x080754C1)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Measure/decompress asset `[0x08075B58]` to WRAM (`0x02000000`) and DMA `[0x08075B5C]` bytes (`0x08075B2C`).
pub fn uiDlgDmaPaletteUpload36Abi() callconv(.c) void {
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
    if (!abi.call(battle.fx.linkFxIrqHookStateResetAbi, 0x08075B3B)) return;

    abi.fetches(7);
    const sz = rt.r[0];
    rt.r[4] = sz;
    rt.r[0] = src;
    rt.r[1] = wram_buf;
    if (!abi.call(bios.lz77UnCompWramAbi, 0x08075B45)) return;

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
pub fn uiDlgBgTileSetup8Abi() callconv(.c) void {
    if (!abi.enter(0x0802C604)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = 0x180;
    rt.r[0] = abi.read32(0x0802C630);
    rt.r[1] = abi.read32(0x0802C634);
    abi.setRegNz(&rt.r[2], 0x180);
    if (!abi.call(battle.combat_flow.copyBytes, 0x0802C615)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x0802C638);
    rt.r[1] = abi.read32(0x0802C63C);
    abi.setRegNz(&rt.r[2], 0x180);
    if (!abi.call(battle.combat_flow.copyBytes, 0x0802C61F)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(proc.bgControlShadowSetAbi, 0x0802C625)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 2);
    if (!abi.call(proc.bgControlShadowSetAbi, 0x0802C62B)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Tear down tactical HUD (`0x08021DF8`, `0x08011910`, `0x08011804`, `0x0803906C`) and set `r0+0x1E = 6` (`0x0802C808`).
pub fn uiDlgProcTeardown2Abi() callconv(.c) void {
    if (!abi.enter(0x0802C808)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st = rt.r[0];
    rt.r[4] = st;
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0802C811)) return;
    abi.fetches(4);
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x0802C815)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0802C819)) return;
    abi.fetches(4);
    if (!abi.call(state_mod.init.stateUnpackScreenBufAndEndProcAbi, 0x0802C81D)) return;

    abi.fetches(7);
    abi.write16(st +% 0x1E, 6);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Write shop item index `r0` to `[[0x0804076C]]+0x62`, clear dual menu boxes, and spawn proc `[0x08040774]` (`0x0804071C`).
pub fn uiDlgProcSpawn3Abi() callconv(.c) void {
    if (!abi.enter(0x0804071C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    abi.write8(abi.read32(abi.read32(0x0804076C)) +% 0x62, @truncate(rt.r[0]));
    if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0804072D)) return;

    if (!shared.fillDualBgBoxesAndFlush(0x08040770, 7, 2, 9, 0xF, 0xA, 0x08040745, 0x08040757, 0x0804075B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08040774);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnRootAbi, 0x08040763)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Open CO/shop detail header via `0x080402D4`, `0x0801BEE4`, palette `0x3E0`, clear top box, and run `uiDlgProcSpawn3Abi` (`0x08040778`).
pub fn uiDlgDmaPaletteUpload3Abi() callconv(.c) void {
    if (!abi.enter(0x08040778)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const item_u16 = rt.r[0] & 0xFFFF;
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(item_u16)));
    abi.setRegNz(&rt.r[1], 0x19C);
    if (!abi.call(uiDlgBgTileSetup9Abi, 0x0804078B)) return;

    abi.fetches(5);
    rt.r[0] = item_u16;
    if (!abi.call(co.coUnitPalettePtrAbi, 0x08040791)) return;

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
    if (!abi.call(uiDlgProcSpawn3Abi, 0x080407B7)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Clear shop/map overlay dual BG boxes via `0x080124D4` + `0x08010C70` and call `0x0801990C([0x08040AE8])` (`0x08040A9C`).
pub fn uiDlgBgTileSetup10Abi() callconv(.c) void {
    if (!abi.enter(0x08040A9C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08040AA5)) return;

    if (!shared.fillDualBgBoxesAndFlush(0x08040AE4, 5, 4, 9, 0xF, 0xA, 0x08040ABD, 0x08040ACF, 0x08040AD3)) return;

    abi.fetches(6);
    rt.r[0] = abi.read16(abi.read32(0x08040AE8));
    if (!abi.call(state_mod.init.stateUploadMapBgPaletteSlotAbi, 0x08040ADB)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Draw shop/War Room option strip rows (`0x08020414` + `0x0801B888`) indexed by `[[0x08041EEC]+0x57]` (`0x08041E94`).
pub fn uiDlgOverlayStep9Abi() callconv(.c) void {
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
    if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08041EAF)) return;

    abi.fetches(16);
    const val1 = abi.read8(abi.read32(state_ref) +% 0x57);
    const signed_x = rt.asrConst(((@as(u32, val1) *% 5) << 19) +% (@as(u32, 0xB0) << 14), 16);
    abi.setRegNz(&rt.r[0], signed_x);
    abi.setRegNz(&rt.r[1], 0x12);
    abi.setRegNz(&rt.r[2], 3);
    if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08041ECB)) return;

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


/// Draw indexed menu cursor icon (`0x0801B888`) and DMA blink palette `0x08011374` (`0x08041F90`).
pub fn uiDlgDmaPaletteUpload5Abi() callconv(.c) void {
    if (!abi.enter(0x08041F90)) return;
    shared.drawAnimatedMenuIconPalette(true, 0x08041FE4, 0x08041FE8, 0x08041FEC, 0x08041FBB, 0x08041FC7, 0x08041FDF);
}


/// Draw fixed menu cursor icon (`0x0801B888`) and DMA blink palette `0x08011374` (`0x08041FF0`).
pub fn uiDlgDmaPaletteUpload6Abi() callconv(.c) void {
    if (!abi.enter(0x08041FF0)) return;
    shared.drawAnimatedMenuIconPalette(false, 0x0804203C, 0x08042040, 0x08042044, 0x08042011, 0x0804201D, 0x08042035);
}


/// Reposition menu cursor via `0x08013578`/`0x08013550`, spawn proc `[0x080420CC]`, and play cue `0x72` (`0x08042084`).
pub fn uiDlgProcSpawn4Abi() callconv(.c) void {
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
    if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x0804209B)) return;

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
pub fn uiDlgProcTeardown3Abi() callconv(.c) void {
    if (!abi.enter(0x08042D9C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08042DA3)) return;
    inline for ([_]u32{ 0x08042DB8, 0x08042DBC, 0x08042DC0 }, [_]u32{ 0x08042DA9, 0x08042DAF, 0x08042DB5 }) |ref, ret_addr| {
        abi.fetches(5);
        rt.r[0] = abi.read32(ref);
        if (!abi.call(proc.procKillByScriptDefAbi, ret_addr)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}


/// Clear `8x2` UI box and strip-draw `[0x08043000][[0x08043004]]` via `0x08012A68` (`0x08042FA8`).
pub fn uiDlgBgTileSetup13Abi() callconv(.c) void {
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
pub fn uiDlgDmaPaletteUpload10Abi() callconv(.c) void {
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
pub fn uiDlgProcTeardown4Abi() callconv(.c) void {
    if (!abi.enter(0x08044EB8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08044ED8);
    if (!proc_mod.killProcByCallbackCall(0x08044EC1)) return;
    inline for ([_]u32{ 0x08044EDC, 0x08044EE0, 0x08044EE4 }, [_]u32{ 0x08044EC7, 0x08044ECD, 0x08044ED3 }) |ref, ret_addr| {
        abi.fetches(5);
        rt.r[0] = abi.read32(ref);
        if (!abi.call(proc.procKillByScriptDefAbi, ret_addr)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}


/// Draw UI detail dialog for slot `r0` via `0x08045AC8`, clear BG regions, draw strip `0x08012B04`, and refresh (`0x08046564`).
pub fn uiDlgTextPanelDraw1Abi() callconv(.c) void {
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
    if (!abi.call(screens.uiScreenStateHelperStubAbi, 0x08046571)) return;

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
    if (!abi.call(screens.uiScreenDivCopyTilemapAnimAbi, 0x080465B9)) return;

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
pub fn uiDlgDmaPaletteUpload12Abi() callconv(.c) void {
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
pub fn uiDlgProcTeardown6Abi() callconv(.c) void {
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
        if (!abi.call(proc.procKillByScriptDefAbi, ret_addr)) return;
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
pub fn uiDlgDmaPaletteUpload14Abi() callconv(.c) void {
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
    if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x08049237)) return;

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
    if (!abi.call(uiDlgResultMenuStep21Abi, 0x08049263)) return;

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
    if (!abi.call(proc.procSpawnRootAbi, 0x08049283)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// DMA two-digit countdown glyphs (`0x61 - r1`) into BG VRAM row `r0` (`0x08049674`).
pub fn uiDlgDmaPaletteUpload15Abi() callconv(.c) void {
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
pub fn uiDlgDmaPaletteUpload16Abi() callconv(.c) void {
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
pub fn uiDlgLz77Decompress1Abi() callconv(.c) void {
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
pub fn uiDlgProcTeardown7Abi() callconv(.c) void {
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
        if (!abi.call(proc.procKillByScriptDefAbi, ret_addr)) return;
    }
    abi.fetches(4);
    if (!abi.call(facade.screens.uiFreeWorkBuf498C0Abi, 0x08049859)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Load active page background (`0x0800FE18`), palette `0x380`, and run `0x08049C8C` after `0x080136A4` (`0x08049CF0`).
pub fn uiDlgDmaPaletteUpload17Abi() callconv(.c) void {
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
    if (!abi.call(proc.procAnimFrameSetAbi, 0x08049CFF)) return;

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
    if (!abi.call(uiDlgResultMenuStep39Abi, 0x08049D47)) return;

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
pub fn uiDlgDmaPaletteUpload19Abi() callconv(.c) void {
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
pub fn uiDlgDmaPaletteUpload20Abi() callconv(.c) void {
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
    if (!battle.damage.resolveCombatStateCall(0x0804B743)) return;

    abi.fetches(9);
    cur_y = (cur_y +% rt.r[0]) & 0xFFFF;
    rt.r[0] = cur_y;
    abi.setRegNz(&rt.r[1], 0x6E);
    if (!battle.damage.resolveCombatStateCall(0x0804B751)) return;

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
pub fn uiDlgProcTeardown8Abi() callconv(.c) void {
    if (!abi.enter(0x0804C69C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 8;

    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(state_mod.init.stateWinOverlayFlagSetBAbi, 0x0804C6A7)) return;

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
    if (!abi.call(state_mod.init.stateResolveAssetStringAbi, 0x0804C6D5)) return;

    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}


/// Enable UI overlay window + alpha blend registers (`[0x0804CC70..0x0804CC94]`) around `0x080104B0` (`0x0804CBE0`).
pub fn uiDlgBlendConfig2Abi() callconv(.c) void {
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

    if (!abi.call(proc.fadeChannelInitAbi, 0x0804CBEB)) return;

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
pub fn uiDlgDmaPaletteUpload24Abi() callconv(.c) void {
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
pub fn uiDlgBlendConfig3Abi() callconv(.c) void {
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
    if (!abi.call(hw.setVBlankHookAbi, 0x0804F889)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Clear dialog overlay (`uiDlgDmaPaletteUpload12Abi(0,0,0)`), hide BG3 (`0x08011834`), VBlank wait, and fade in (`0x0804F944`).
pub fn uiDlgFadeStep1Abi() callconv(.c) void {
    if (!abi.enter(0x0804F944)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(uiDlgDmaPaletteUpload12Abi, 0x0804F951)) return;
    abi.fetches(4);
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0804F955)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x0804F959)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0);
    rt.cpuSub(&rt.r[1], 0, 1, true);
    if (!abi.call(proc.bgLayerPaletteSetupAbi, 0x0804F963)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Render battle preview header lines (`0x080501DC`, `0x0802FC70` ids `0x54..0x56`), palette `0x260`, and chars `0x0800FE18` (`0x08050568`).
pub fn uiDlgDmaPaletteUpload25Abi() callconv(.c) void {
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
    if (!abi.call(design_maps.uiDlgDesignCardStep8Abi, 0x0805058F)) return;

    abi.fetches(7);
    var y_cur = abi.read32(0x080505DC);
    rt.r[0] = y_cur;
    abi.setRegNz(&rt.r[1], 0x54);
    if (!battle.damage.resolveCombatStateCall(0x08050599)) return;

    abi.fetches(10);
    y_cur = (y_cur +% rt.r[0]) & 0xFFFF;
    rt.r[0] = y_cur;
    abi.setRegNz(&rt.r[1], 0x55);
    if (!battle.damage.resolveCombatStateCall(0x080505A9)) return;

    abi.fetches(9);
    y_cur = (y_cur +% rt.r[0]) & 0xFFFF;
    rt.r[0] = y_cur;
    abi.setRegNz(&rt.r[1], 0x56);
    if (!battle.damage.resolveCombatStateCall(0x080505B7)) return;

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
pub fn uiDlgBgTileSetup18Abi() callconv(.c) void {
    if (!abi.enter(0x08050E74)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.write16(abi.read32(0x08050E98), 0);
    abi.write16(abi.read32(0x08050E9C), 3);
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x08050E87)) return;
    abi.fetches(4);
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x08050E8B)) return;
    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08050E8F)) return;
    abi.fetches(4);
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08050E93)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Tear down primary `[0x08051CD0]` and four shared `[0x08051CD4]` overlay procs (`0x08051CA8`).
pub fn uiDlgProcTeardown10Abi() callconv(.c) void {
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
        if (!abi.call(proc.procKillByScriptDefAbi, ret_addr)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Setup tactical unit/CO action panel slot `u16(r0)` (`0x08053368`, `0x0800FE24`, `0x08013330`) (`0x0805390C`).
pub fn uiDlgCoPortraitSetup10Abi() callconv(.c) void {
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
    if (!abi.call(battle.scene_bg.sceneSpawnSideCoBackdropAbi, 0x08053935)) return;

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
    if (!abi.call(proc.procAnimSlotSpawnAbi, 0x0805397D)) return;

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
pub fn uiDlgCursorUpdate8Abi() callconv(.c) void {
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
    if (!abi.call(text.textDrawEntryDirectAbi, 0x0806E0F9)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[7] +% 0x28)))) +% 0x20;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[7] +% 0x2A)))) +% 0x10;
    rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
    if (!abi.call(hw.drawMaskedObjOffsetAbi, 0x0806E10B)) return;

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
pub fn uiDlgCursorUpdate9Abi() callconv(.c) void {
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
    if (!abi.call(world_map.uiDlgWorldMapStep2Abi, 0x0806F2C9)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)))) +% 9;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x2A)))) +% (rt.r[5] -% 4);
    if (!abi.call(facade.fx.linkObjAttrDrawDispatchAAbi, 0x0806F2DB)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)))) +% 9;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x2A)))) +% (rt.r[5] +% 0x1C);
    if (!abi.call(facade.fx.linkObjAttrDrawDispatchBAbi, 0x0806F2ED)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Configure dialog/results BG layers, scroll state, and effect timers on proc `r0` (`0x08071F68`).
pub fn uiDlgTextPanelDraw6Abi() callconv(.c) void {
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
pub fn uiDlgTextPanelDraw8Abi() callconv(.c) void {
    if (!abi.enter(0x08072DB0)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x34;

    rt.r[4] = rt.r[0];
    rt.r[0] = 0;
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08072DBD)) return;

    abi.fetches(10);
    const step_ptr = abi.read32(0x08072E2C);
    const step_idx = abi.read8(step_ptr);
    abi.write8(step_ptr, step_idx +% 1);
    rt.r[0] = step_idx;
    if (!abi.call(text.textClearAiOverlayBufferAbi, 0x08072DCD)) return;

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
    if (!abi.call(campaign.briefings.campaignPreBattleCompareSetupAbi, 0x08072E07)) return;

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
    if (!abi.call(facade.screens.uiConfigFullBlendMaskStore3Abi, 0x08072E25)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x34;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Enable blend/window BG layers and clear transition countdown on proc `r0` (`0x080747F8`).
pub fn uiDlgBlendConfig4Abi() callconv(.c) void {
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
pub fn uiDlgProcTeardown12Abi() callconv(.c) void {
    if (!abi.enter(0x08074C84)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(campaign.briefings.campaignChildProcsTeardownAbi, 0x08074C8B)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x08074C8F)) return;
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
pub fn uiDlgBgTileSetup22Abi() callconv(.c) void {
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
    if (!abi.call(battle.fx.linkFxIrqHookStateSetAbi, 0x08075507)) return;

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
        if (!abi.call(hw.fillBgTilemapRectAbi, f[1])) return;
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
pub fn uiDlgTextPanelDraw9Abi() callconv(.c) void {
    if (!abi.enter(0x08075808)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    if (!abi.call(turn.cycle.scoreToRankGrade, 0x08075815)) return;

    abi.fetches(15);
    const rank_val: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    abi.write16(abi.read32(0x08075870), 0);
    rt.r[4] = abi.read32(0x08075874);
    rt.r[0] = rt.r[4];
    rt.r[1] = (5 -% rank_val) & 0xFFFF;
    if (!abi.call(design_maps.uiDlgDesignCardStep8Abi, 0x0807582F)) return;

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
    if (!abi.call(uiDlgAnimSlotSpawn9Abi, 0x08075859)) return;

    abi.fetches(10);
    abi.write32(rt.r[13] +% 0, abi.read32(0x08075888));
    rt.r[0] = 0x46;
    rt.r[1] = 0x8A;
    rt.r[2] = abi.read32(0x08075884);
    rt.r[3] = 2;
    if (!abi.call(uiDlgAnimSlotSpawn9Abi, 0x08075869)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Set summary timer `(0xAD, 0x20)`, fade-in BGM track `0x79`, and reset OAM (`0x08075EB8`).
pub fn uiDlgFadeStep5Abi() callconv(.c) void {
    if (!abi.enter(0x08075EB8)) return;
    abi.fetches(12);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x44, 0x20);
    abi.write16(rt.r[0] +% 0x42, 0xAD);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x08075ECD)) return;

    abi.fetches(7);
    rt.r[0] = 0x11;
    rt.r[1] = 0xFFFF_FFFF;
    if (!abi.call(proc.bgLayerPaletteSetupAbi, 0x08075ED7)) return;

    abi.fetches(4);
    if (!abi.call(hw.fadePaletteChannels, 0x08075EDB)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, 0x08075EDF)) return;

    abi.fetches(5);
    rt.r[0] = 0x79;
    if (!abi.call(sound.playSignedSfxAbi, 0x08075EE5)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Spawn UI animator slot `(a0, a1, a2 + 0x160, a3)` with `slot+0x1C = a2 >> 2` (`0x08040218`).
pub fn uiDlgAnimSlotSpawn1Abi() callconv(.c) void {
    if (!abi.enter(0x08040218)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgDmaPaletteUpload4Abi() callconv(.c) void {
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
    if (!battle.damage.resolveCombatStateCall(0x08041AA3)) return;

    abi.fetches(8);
    rt.r[0] = (rt.r[0] +% tile_base) & 0xFFFF;
    abi.setRegNz(&rt.r[1], 0x3B);
    if (!battle.damage.resolveCombatStateCall(0x08041AAF)) return;

    abi.fetches(9);
    const idx_ptr = abi.read32(0x08041B78);
    rt.r[0] = abi.read16(idx_ptr);
    rt.r[1] = 0x160;
    if (!abi.call(screens.uiScreenResolveCombatStubAbi, 0x08041ABD)) return;

    abi.fetches(7);
    rt.r[0] = tile_base +% 0x1F;
    abi.setRegNz(&rt.r[1], 0x19);
    if (!battle.damage.resolveCombatStateCall(0x08041AC7)) return;

    const lz_pairs = [_]struct { src: u32, dst: u32, ret: u32 }{
        .{ .src = 0x08041B7C, .dst = 0x08041B80, .ret = 0x08041ACF },
        .{ .src = 0x08041B84, .dst = 0x08041B88, .ret = 0x08041AD7 },
        .{ .src = 0x08041B8C, .dst = 0x08041B90, .ret = 0x08041ADF },
    };
    inline for (lz_pairs) |p| {
        abi.fetches(6);
        rt.r[0] = abi.read32(p.src);
        rt.r[1] = abi.read32(p.dst);
        if (!abi.call(hw.dispatchDmaCallbackAbi, p.ret)) return;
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
    if (!unit.records.lookupUnitRecordCall(0x08041B0B)) return;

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
    if (!abi.call(shop.uiShopTilemapStepAAbi, 0x08041B5D)) return;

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
pub fn uiDlgOverlayStep8Abi() callconv(.c) void {
    if (!abi.enter(0x08041BB0)) return;
    abi.fetches(27);
    abi.pushLr();

    const ptr_ref = abi.read32(0x08041C30);
    for ([_]u32{ 0x57, 0x50, 0x53, 0x54 }) |off| {
        abi.write8(abi.read32(ptr_ref) +% off, 0);
    }
    abi.write8(abi.read32(ptr_ref) +% 0x5F, @truncate(abi.read16(abi.read32(0x08041C34))));
    abi.write8(abi.read32(ptr_ref) +% 0x5A, 0);

    if (!abi.call(proc.winBoxStyleInitAAbi, 0x08041BE3)) return;
    abi.fetches(4);
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x08041BE7)) return;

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
        .{ .func = intel.uiIntelCopyAutoAndDispatchAbi, .ret = 0x08041C1F },
        .{ .func = facade.screens.uiCopyTileRect40B1CAbi, .ret = 0x08041C23 },
        .{ .func = proc.bg0OffsetShadowSetAbi, .ret = 0x08041C27 },
        .{ .func = proc.bg2OffsetShadowSetAbi, .ret = 0x08041C2B },
    };
    inline for (tail_calls) |tc| {
        abi.fetches(4);
        if (!abi.call(tc.func, tc.ret)) return;
    }

    abi.fetches(4);
    abi.popReturn();
}


/// Spawn UI animator slot `(a0, a1, a2 + 0xD4, state[0x2F] + 2)` (`0x080421EC`).
pub fn uiDlgAnimSlotSpawn2Abi() callconv(.c) void {
    if (!abi.enter(0x080421EC)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgAnimSlotSpawn3Abi() callconv(.c) void {
    if (!abi.enter(0x08047AB0)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgResultMenuStep22Abi() callconv(.c) void {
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
pub fn uiDlgAnimSlotSpawn4Abi() callconv(.c) void {
    if (!abi.enter(0x0804A06C)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgAnimSlotSpawn5Abi() callconv(.c) void {
    if (!abi.enter(0x0804A0F0)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgTextPanelDraw2Abi() callconv(.c) void {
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
pub fn uiDlgAnimSlotSpawn6Abi() callconv(.c) void {
    if (!abi.enter(0x0804FC40)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgAnimSlotSpawn7Abi() callconv(.c) void {
    if (!abi.enter(0x0804FD1C)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgAnimSlotSpawn9Abi() callconv(.c) void {
    if (!abi.enter(0x0804FF1C)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgAnimSlotSpawn10Abi() callconv(.c) void {
    if (!abi.enter(0x08050134)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgBgTileSetup19Abi() callconv(.c) void {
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
        if (!abi.call(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, g.ret)) return;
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
        if (!abi.call(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, g.ret)) return;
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
pub fn uiDlgProcTeardown9Abi() callconv(.c) void {
    if (!abi.enter(0x080518B4)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    if (!abi.call(uiDlgProcTeardown7Abi, 0x080518BB)) return;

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
        if (!abi.call(proc.procKillByScriptDefAbi, k.ret)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Spawn UI animator slot `(a0, a1, 0, 6)` with `0x0801490C` (`0x08051DE8`).
pub fn uiDlgAnimSlotSpawn11Abi() callconv(.c) void {
    if (!abi.enter(0x08051DE8)) return;
    shared.spawnUiAnimatorSlot(.{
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
pub fn uiDlgDmaPaletteUpload31Abi() callconv(.c) void {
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
        if (!abi.call(bios.cpuFastSetAbi, d.ret)) return;
    }

    abi.fetches(12);
    const tbl_ptr = abi.read32(0x0805DE4C);
    const side_ptr = abi.read32(0x0805DE50);
    rt.r[0] = abi.read32(tbl_ptr +% (@as(u32, abi.read8(side_ptr)) << 2));
    rt.r[1] = abi.read32(0x0805DE54);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.cpuFastSetAbi, 0x0805DD99)) return;

    abi.fetches(10);
    rt.r[0] = abi.read32(tbl_ptr +% (@as(u32, abi.read8(side_ptr +% 1)) << 2));
    rt.r[1] = abi.read32(0x0805DE58);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.cpuFastSetAbi, 0x0805DDA9)) return;

    abi.fetches(6);
    const pair_ptr = abi.read32(0x0805DE5C);
    rt.r[0] = abi.read16(pair_ptr);
    if (!abi.call(unit.overlay.unitDrawPrimaryDetailRowsAbi, 0x0805DDB1)) return;

    abi.fetches(5);
    rt.r[0] = abi.read16(pair_ptr +% 2);
    if (!abi.call(unit.overlay.unitDrawSecondaryDetailRowsAbi, 0x0805DDB7)) return;

    abi.fetches(7);
    const gauge_ptr = abi.read32(0x0805DE60);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[1] = abi.read16(gauge_ptr);
    if (!abi.call(design_maps.uiDlgDesignCardStep69Abi, 0x0805DDC1)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 1);
    rt.r[1] = abi.read16(gauge_ptr +% 2);
    if (!abi.call(design_maps.uiDlgDesignCardStep69Abi, 0x0805DDC9)) return;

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
    if (!abi.call(bios.cpuFastSetAbi, 0x0805DE05)) return;

    abi.fetches(10);
    rt.r[0] = src1_off +% abi.read32(0x0805DE74);
    rt.r[1] = abi.read32(0x0805DE78);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!abi.call(bios.cpuFastSetAbi, 0x0805DE15)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x0805DE7C);
    rt.r[1] = abi.read32(0x0805DE80);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.cpuFastSetAbi, 0x0805DE1F)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0x30);
    if (!abi.call(unit.overlay.unitDrawTerrainStatBadgeBarAbi, 0x0805DE27)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 1);
    abi.setRegNz(&rt.r[1], 0x40);
    if (!abi.call(unit.overlay.unitDrawTerrainStatBadgeBarAbi, 0x0805DE2F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Apply compressed UI tile strip for entry `(index_u8, offset_s16)` using LUT `[0x08040308]` (`0x080402D4`).
pub fn uiDlgBgTileSetup9Abi() callconv(.c) void {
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
    if (!abi.call(co.coAliasRemapAbi, 0x080402E7)) return;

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
pub fn uiDlgAnimSlotSpawn8Abi() callconv(.c) void {
    if (!abi.enter(0x0804FE74)) return;
    shared.spawnUiAnimatorSlot(.{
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


/// Draw unit/CO statistics summary two-column grid (`0x0805EC80`).
pub fn uiDlgCoPortraitSetup11Abi() callconv(.c) void {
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
    if (!shared.callTextLabel(h0, h1, abi.read32(0x0805EE58), 0x0805ECA9)) return;

    abi.fetches(12);
    const h2 = abi.read16(abi.read32(0x0805EE5C) +% (abi.read16(abi.read32(0x0805EE60)) << 1));
    if (!shared.callTextLabel(h2, 0x64, abi.read32(0x0805EE64), 0x0805ECBD)) return;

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
        if (!shared.callTextLabel(row.x, row.y, abi.read32(row.pool), row.ret)) return;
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
        if (!shared.callTextNum(0x48, v.y, abi.read16(stats_ptr +% v.off), v.ret)) return;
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
        if (!shared.callTextLabel(row.x, row.y, abi.read32(row.pool), row.ret)) return;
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
        if (!shared.callTextNum(0xC0, v.y, abi.read16(stats_ptr +% v.off), v.ret)) return;
    }

    abi.fetches(7);
    if (!shared.callTextLabel(0x10, 0x7C, abi.read32(0x0805EE94), 0x0805EE2F)) return;
    abi.fetches(8);
    if (!shared.callTextNum(0x50, 0x7C, abi.read16(abi.read32(0x0805EE98)), 0x0805EE3B)) return;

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


/// Initialize ending/map gallery menu state, palette fades, and 5 option buttons (`0x0806A484`).
pub fn uiDlgFadeStep2Abi() callconv(.c) void {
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
    if (!abi.call(intel.uiIntelFillRectAndDmaAbi, 0x0806A4D9)) return;

    abi.fetches(9);
    const pal_base = abi.read32(0x0806A5C0);
    rt.r[0] = pal_base;
    rt.r[1] = pal_base +% 0x80;
    abi.setRegNz(&rt.r[2], 0xC0);
    if (!abi.call(crt.cMemcpy, 0x0806A4E7)) return;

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
        if (!abi.call(crt.cMemset, d.ret)) return;
    }

    inline for ([_]struct { f: fn () callconv(.c) void, r: u32 }{
        .{ .f = battle.scene_ui.battleAnimDmaTilesAndInitBankAbi, .r = 0x0806A511 },
        .{ .f = proc.bg0OffsetShadowSetAbi, .r = 0x0806A515 },
        .{ .f = proc.bg1OffsetShadowSetAbi, .r = 0x0806A519 },
        .{ .f = proc.bg2OffsetShadowSetAbi, .r = 0x0806A51D },
        .{ .f = proc.bg3OffsetShadowSetAbi, .r = 0x0806A521 },
    }) |c| {
        abi.fetches(4);
        if (!abi.call(c.f, c.r)) return;
    }

    abi.fetches(7);
    rt.r[0] = 0xE;
    rt.r[1] = abi.read32(0x0806A5C8);
    rt.r[2] = 7;
    rt.updateNz(7);
    if (!abi.call(facade.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0806A52B)) return;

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
        if (!abi.call(battle.fx.linkFxSpawnOverlayProcAbi, b.ret)) return;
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
pub fn uiDlgScrollAffineStep2Abi() callconv(.c) void {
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
    if (!abi.call(math.buildRotXMat3Q12Abi, 0x0806AAC3)) return;

    abi.fetches(7);
    const m1 = rt.r[13] +% 0x30;
    rt.r[4] = m1;
    rt.r[0] = abi.read32(ang_ptr);
    rt.r[1] = scale_arg;
    if (!math.modUnsigned32Call(0x0806AACD)) return;

    abi.fetches(8);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[0] << 1)));
    rt.r[0] = m1;
    if (!abi.call(math.buildRotYMat3Q12Abi, 0x0806AAD9)) return;

    abi.fetches(8);
    const m2 = rt.r[13] +% 0x60;
    rt.r[8] = m2;
    rt.r[0] = abi.read32(ang_ptr);
    rt.r[1] = scale_arg;
    if (!math.modUnsigned32Call(0x0806AAE5)) return;

    abi.fetches(9);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate((rt.r[0] << 1) +% rt.r[0])));
    rt.r[0] = m2;
    if (!abi.call(math.buildRotZMat3Q12Abi, 0x0806AAF3)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13];
    rt.r[1] = m1;
    rt.r[2] = m1;
    if (!abi.call(facade.fx.linkRot3dTransformProjAbi, 0x0806AAFD)) return;

    abi.fetches(7);
    rt.r[0] = m1;
    rt.r[1] = m2;
    rt.r[2] = abi.read32(0x0806AB18);
    if (!abi.call(facade.fx.linkRot3dTransformProjAbi, 0x0806AB07)) return;

    abi.fetches(8);
    rt.r[13] +%= 0x90;
    rt.r[8] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


/// Reset BG layers, load dual palette banks, and allocate 5 gallery buttons (`0x0806BF30`).
pub fn uiDlgDmaPaletteUpload32Abi() callconv(.c) void {
    if (!abi.enter(0x0806BF30)) return;
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(4);
    inline for ([_]struct { f: fn () callconv(.c) void, r: u32 }{
        .{ .f = proc.winBoxStyleInitAAbi, .r = 0x0806BF37 },
        .{ .f = proc.winBoxStyleInitBAbi, .r = 0x0806BF3B },
        .{ .f = proc.winBoxStyleInitCAbi, .r = 0x0806BF3F },
        .{ .f = proc.bg0OffsetShadowSetAbi, .r = 0x0806BF43 },
        .{ .f = proc.bg1OffsetShadowSetAbi, .r = 0x0806BF47 },
        .{ .f = proc.bg2OffsetShadowSetAbi, .r = 0x0806BF4B },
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
    if (!abi.call(battle.scene_ui.battleAnimDmaTilesAndInitBankAbi, 0x0806BF7D)) return;

    abi.fetches(4);
    if (!abi.call(battle.fx.linkFxTimerMaskResetAbi, 0x0806BF81)) return;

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
        if (!abi.call(battle.scene_ui.battleAnimSpawnPrimaryParticleProcAbi, b.ret)) return;
        if (i < 4) abi.write32(btn_base +% b.off, rt.r[0]);
    }
    abi.fetches(6);
    abi.write32(btn_base +% 0xC, rt.r[0]);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}


/// Initialize world-map/credits banner mode with two DMA/RL decompression buffers (`0x080715F4`).
pub fn uiDlgDmaPaletteUpload33Abi() callconv(.c) void {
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
    if (!abi.call(text.textClearAiOverlayBufferAbi, 0x08071615)) return;

    abi.fetches(7);
    abi.write16(state +% 0x42, @truncate(rt.r[0]));
    if (!abi.call(proc.fadeChannelInitAbi, 0x0807161F)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08071623)) return;
    abi.fetches(4);
    if (!abi.call(uiDlgBgTileSetup20Abi, 0x08071627)) return;

    abi.fetches(33);
    const disp_ptr = abi.read32(0x08071708);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) | 0x1C);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0x28) | 0x44);

    rt.r[0] = abi.read32(0x0807170C);
    rt.r[1] = abi.read32(0x08071710);
    if (!abi.call(bios.rlUnCompVramAbi, 0x08071665)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08071714);
    rt.r[1] = 0x80 << 2;
    abi.setRegNz(&rt.r[2], 0xE0);
    if (!dma.copyPaletteCall(0x08071671)) return;

    abi.fetches(6);
    const work_buf: u32 = 0x80 << 18;
    rt.r[0] = abi.read32(0x08071718);
    rt.r[1] = work_buf;
    if (!abi.call(bios.lz77UnCompWramAbi, 0x08071679)) return;

    abi.fetches(14);
    const dma_blk = abi.read32(0x0807171C);
    const dma_ctrl = abi.read32(0x08071720);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, 0xC0 << 19);
    abi.write32(dma_blk +% 8, dma_ctrl);
    rt.r[0] = abi.read32(0x08071724);
    rt.r[1] = work_buf;
    if (!abi.call(bios.lz77UnCompWramAbi, 0x08071691)) return;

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
        if (!abi.call(proc.procSpawnChildAbi, s.ret)) return;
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
pub fn uiDlgTextPanelDraw7Abi() callconv(.c) void {
    if (!abi.enter(0x08072CE8)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 0x34;
    const state = rt.r[0];

    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(battle.fx.linkFxIrqHookStateSetAbi, 0x08072CF5)) return;
    abi.fetches(6);
    rt.r[0] = 0x80 << 2;
    rt.updateNz(rt.r[0]);
    if (!abi.call(battle.fx.linkFxIrqHookStateSetAbi, 0x08072CFD)) return;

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
        if (!abi.call(hw.fillBgTilemapRectAbi, m.r)) return;
    }

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08072D27)) return;

    abi.fetches(10);
    const inc_ptr = abi.read32(0x08072DA0);
    const prev_cnt = abi.read8(inc_ptr);
    abi.write8(inc_ptr, prev_cnt +% 1);
    rt.r[0] = prev_cnt;
    rt.updateNz(prev_cnt);
    if (!abi.call(text.textClearAiOverlayBufferAbi, 0x08072D37)) return;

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
    if (!abi.call(campaign.briefings.campaignPreBattleCompareSetupAbi, 0x08072D71)) return;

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
    if (!abi.call(facade.screens.uiConfigFullBlendMaskStore3Abi, 0x08072D8F)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x34;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


/// Set up dual-layer scroll & DMA gradient showcase (`0x080738CC`).
pub fn uiDlgDmaPaletteUpload35Abi() callconv(.c) void {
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
    if (!abi.call(text.textClearAiOverlayBufferAbi, 0x080738EB)) return;

    abi.fetches(19);
    abi.write16(state +% 0x42, @truncate(rt.r[0]));
    const disp_ptr = abi.read32(0x08073A10);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0xF8) | 0x02);
    if (!abi.call(proc.fadeChannelInitAbi, 0x0807390D)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08073911)) return;
    abi.fetches(4);
    if (!abi.call(uiDlgBgTileSetup20Abi, 0x08073915)) return;

    const l0 = abi.read32(0x08073A14);
    const l1 = abi.read32(0x08073A18);
    abi.fetches(7);
    rt.r[0] = l0;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.fadeParamShiftRight14Abi, 0x0807391F)) return;
    abi.fetches(7);
    rt.r[0] = l0;
    rt.r[1] = 0xF0 << 7;
    if (!abi.call(proc.fadeParamShiftRight11Abi, 0x08073929)) return;
    abi.fetches(8);
    rt.r[0] = l1;
    rt.r[1] = 0x80 << 8;
    if (!abi.call(proc.fadeParamShiftRight14Abi, 0x08073935)) return;
    abi.fetches(7);
    rt.r[0] = l1;
    rt.r[1] = 0xF8 << 8;
    if (!abi.call(proc.fadeParamShiftRight11Abi, 0x0807393F)) return;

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
    if (!abi.call(proc.fadeParamShiftLeft6Abi, 0x08073993)) return;
    abi.fetches(6);
    rt.r[0] = l1;
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(proc.fadeParamShiftLeft6Abi, 0x0807399B)) return;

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


/// Draw 4 wrapped parallax OAM overlay sprites using camera phase table (`0x08076074`).
pub fn uiDlgScrollAffineStep4Abi() callconv(.c) void {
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
        if (!abi.call(hw.callIwramHandler6725Abi, c.ret)) return;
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
pub fn uiDlgTextPanelDraw10Abi() callconv(.c) void {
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
    if (!abi.call(text.textDrawEntryDirectAbi, 0x080764FD)) return;

    abi.fetches(11);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(card +% 0x28)) +% 0x20);
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(card +% 0x2A)) +% 0x10);
    rt.r[2] = abi.read16(card +% 0x1C);
    if (!abi.call(hw.drawMaskedObjOffsetAbi, 0x0807650F)) return;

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










pub fn uiDlgResultMenuStep141Abi() callconv(.c) void {
    if (!abi.enter(0x0804FEF2)) return;
    runDlgAnimatorStackSlotBody(6);
}

pub fn uiDlgResultMenuStep142Abi() callconv(.c) void {
    if (!abi.enter(0x0804FEF6)) return;
    runDlgAnimatorStackSlotBody(7);
}

pub fn uiDlgResultMenuStep143Abi() callconv(.c) void {
    if (!abi.enter(0x0804FF04)) return;
    runDlgAnimatorStackSlotBody(10);
}

pub fn uiDlgResultMenuStep144Abi() callconv(.c) void {
    if (!abi.enter(0x0804FF0A)) return;
    runDlgAnimatorStackSlotBody(11);
}

pub fn uiDlgResultMenuStep1Abi() callconv(.c) void {
    if (!abi.enter(0x08048000)) return;
    const ptr_addr = abi.read32(0x08048060);
    const st = abi.read32(ptr_addr);
    const count = abi.read8(st +% 0x5F);
    const target = abi.read8(abi.read32(0x08048064));

    var hits: u8 = 0;
    var i: u8 = 0;
    while (i < count) : (i += 1) {
        const ch = abi.read8(st +% 0x2C +% i);
        if (ch != target and ch != 0) hits +%= 1;
    }

    const st2 = abi.read32(ptr_addr);
    if (hits == 0) {
        abi.write8(st2 +% 0x63, 1);
        if (!abi.call(screens.uiDispatchIndexed487D0Abi, 0x08048079)) return;
        if (!sound.playSfxCall(0x68, 0x0804807F)) return;
    } else {
        abi.write8(st2 +% 0x63, 2);
        const tbl = abi.read32(0x08048068);
        const idx = abi.read8(st2 +% 0x5C);
        rt.r[0] = abi.read32(tbl +% (idx << 2));
        if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08048059)) return;
        if (!sound.playSfxCall(0x71, 0x0804805F)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep4Abi() callconv(.c) void {
    if (!abi.enter(0x080484A0)) return;
    const st = abi.read32(abi.read32(0x080484CC));
    const b68_u: u8 = abi.read8(st +% 0x68);
    const b68_s: i8 = @bitCast(b68_u);
    if (b68_s >= 0) {
        if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x08048575)) return;
        if ((rt.r[0] & 0xFF) == 0) {
            if (!abi.call(uiDlgResultMenuStep3Abi, 0x0804857F)) return;
        }
        abi.retLr();
        return;
    }

    const b69 = abi.read8(st +% 0x69);
    if (b69 <= 1) {
        if (b69 == 0) {
            rt.r[0] = 0;
            if (!unit.records.lookupUnitRecordCall(0x080484DD)) return;
        }
        const base2 = abi.read32(abi.read32(0x0804851C));
        const b69b: u32 = abi.read8(base2 +% 0x69);
        const y_coord = rt.asrConst((b69b << 17) +% (0xC0 << 11), 16);
        const r2 = abi.read32(0x08048520);
        const tbl5 = abi.read32(0x08048524);
        const bit: u32 = abi.read8(base2 +% 0x68) & 1;
        const idx = b69b +% (bit *% 5);
        rt.r[13] -%= 0x8;
        abi.write32(rt.r[13] +% 0x0, 0x80 << 8);
        abi.write32(rt.r[13] +% 0x4, 0);
        rt.r[0] = 0x6;
        rt.r[1] = y_coord;
        rt.r[2] = r2;
        rt.r[3] = abi.read32(tbl5 +% (idx << 2));
        const ok = sprite_anim.spawnSpriteAnimCall(0x08048519);
        rt.r[13] +%= 0x8;
        if (!ok) return;
    } else if (b69 == 5) {
        const masked = b68_u & 1;
        abi.write8(st +% 0x68, masked);
        if (masked != 0) {
            rt.r[0] = abi.read32(0x0804853C);
            rt.r[1] = abi.read32(0x08048540);
            if (!dma.copyVramCheckedCall(0x0804853B)) return;
        } else {
            rt.r[0] = abi.read32(0x08048564);
            rt.r[1] = abi.read32(0x08048568);
            if (!dma.copyVramCheckedCall(0x0804854D)) return;
        }
        rt.r[0] = 0xB0;
        if (!unit.records.lookupUnitRecordCall(0x08048553)) return;
    }

    const p69 = abi.read32(abi.read32(0x0804856C)) +% 0x69;
    abi.write8(p69, @truncate(abi.read8(p69) +% 1));
    if (!hw.markDisplayDirtyCall(0x08048563)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep8Abi() callconv(.c) void {
    if (!abi.enter(0x0804883C)) return;
    const p1 = abi.read32(0x080488BC);
    abi.write16(p1, abi.read16(p1) +% 0x6);
    const p2 = abi.read32(0x080488C0);
    abi.write16(p2, abi.read16(p2) +% 0x6);

    const limit: u16 = 0xEC << 1;
    if (abi.read16(p2) > limit) {
        abi.write16(p1, @truncate(abi.read32(0x080488C4)));
        abi.write16(p2, limit);
    }

    const col_start: i32 = (@as(i32, @bitCast(rt.asrConst(@as(u32, abi.read16(p2)) +% abi.read32(0x080488C8), 3))) +% 3) & 0x1F;
    const col_end: i32 = col_start +% 3;
    const dst_base = abi.read32(0x080488CC);
    const src_base = abi.read32(0x080488D0);
    for (0..20) |row| {
        var col: i32 = col_start;
        while (col < col_end) : (col += 1) {
            const off: u32 = @as(u32, @bitCast((@as(i32, @intCast(row)) << 5) +% col)) << 1;
            abi.write16(dst_base +% off, abi.read16(src_base +% off));
        }
    }

    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080488A9)) return;

    const st = abi.read32(abi.read32(0x080488D4));
    const cur2a: i32 = @as(i16, @bitCast(@as(u16, abi.read16(st +% 0x2A))));
    const next2a: u16 = if (cur2a > 0xEF) 0xF0 else @truncate(@as(u32, @bitCast(cur2a)) +% 3);
    abi.write16(st +% 0x2A, next2a);

    if (abi.read16(abi.read32(0x08048900)) == limit and abi.read16(abi.read32(abi.read32(0x08048904)) +% 0x2A) == 0xF0) {
        rt.r[0] = abi.read8(abi.read32(0x08048908));
        if (!proc.clearProcSlotCall(0x080488FB)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep15Abi() callconv(.c) void {
    if (!abi.enter(0x08048D14)) return;
    rt.r[0] = 0;
    if (!abi.call(uiDlgResultMenuStep55Abi, 0x08048D21)) return;

    const limit = abi.read8(abi.read32(0x08048D48));
    if (limit == (rt.r[0] & 0xFF)) {
        abi.write8(abi.read32(abi.read32(0x08048E48)) +% 0x20, 0xFF);
    } else {
        const st_val: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x08048D4C)) +% 0x20));
        if (st_val == 0) {
            rt.r[0] = abi.read32(0x08048DE4);
            rt.r[1] = (abi.read16(abi.read32(abi.read32(0x08048D4C)) +% 0x4) << 5) +% abi.read32(0x08048DE8);
            if (!hw.syncDisplayRegCall(0x08048D65)) return;

            rt.r[0] = abi.read32(0x08048DEC);
            rt.r[1] = 0x80 << 2;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x08048D71)) return;

            const p20 = abi.read32(abi.read32(0x08048D4C)) +% 0x20;
            abi.write8(p20, @truncate(abi.read8(p20) +% 1));
        }
        if (st_val == 0 or st_val == 1) {
            rt.r[13] -%= 0x4;
            abi.write32(rt.r[13], 0);
            rt.r[0] = abi.read32(0x08048DF0);
            rt.r[1] = 0;
            rt.r[2] = abi.read32(0x08048DF4);
            rt.r[3] = 0;
            const ok_sp = abi.call(proc.procEntitySlotSpawnAbi, 0x08048D89);
            rt.r[13] +%= 0x4;
            if (!ok_sp) return;

            const slot = rt.asrConst(rt.r[0] << 24, 24);
            const p5 = abi.read32(0x08048DF8);
            rt.r[0] = slot;
            rt.r[1] = (abi.read16(abi.read32(p5) +% 0x4) +% 0xEC) & 0xFFFF;
            rt.r[2] = 0;
            if (!abi.call(proc.procOamAttrTilePalUpdateAbi, 0x08048DA3)) return;

            const st5 = abi.read32(p5);
            rt.r[0] = slot;
            rt.r[1] = rt.asrConst(@as(u32, abi.read16(st5 +% 0x14) -% 0x61) << 16, 16);
            rt.r[2] = rt.asrConst(@as(u32, abi.read16(st5 +% 0x16) +% 0x1A) << 16, 16);
            if (!sprite_anim.updateSpriteAnimCall(0x08048DBB)) return;

            rt.r[0] = slot;
            if (!abi.call(proc.procOamPalettePriorityBindAbi, 0x08048DC1)) return;
            rt.r[0] = slot;
            if (!abi.call(sprite_anim.animUnhideOamAbi, 0x08048DC7)) return;
            rt.r[0] = slot;
            rt.r[1] = 0;
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08048DCF)) return;
            rt.r[0] = slot;
            rt.r[1] = 0x80 << 1;
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x08048DD9)) return;

            const p20c = abi.read32(abi.read32(0x08048D4C)) +% 0x20;
            abi.write8(p20c, @truncate(abi.read8(p20c) +% 1));
        } else if (st_val == 2) {
            rt.r[0] = 0;
            if (!abi.call(uiDlgResultMenuStep55Abi, 0x08048E03)) return;
            const slot_u8 = rt.r[0] & 0xFF;
            const st_ptr = abi.read32(abi.read32(0x08048D4C));
            rt.r[0] = abi.read16(st_ptr +% 0x4);
            rt.r[1] = slot_u8;
            if (!abi.call(uiDlgDmaPaletteUpload15Abi, 0x08048E13)) return;

            rt.r[0] = slot_u8;
            rt.r[1] = abi.read16(abi.read32(abi.read32(0x08048D4C)) +% 0x4);
            if (!abi.call(uiDlgLz77Decompress1Abi, 0x08048E1D)) return;

            const p20d = abi.read32(abi.read32(0x08048D4C)) +% 0x20;
            abi.write8(p20d, @truncate(abi.read8(p20d) +% 1));
        }
    }

    rt.r[0] = (abi.read8(abi.read32(abi.read32(0x08048E48)) +% 0x20) +% 1) & 0xFF;
    abi.retLr();
}

pub fn uiDlgResultMenuStep21Abi() callconv(.c) void {
    if (!abi.enter(0x08048F5C)) return;
    const a = rt.r[0] & 0xFFFF;
    const b = rt.r[1] & 0xFFFF;
    const c = rt.r[2] & 0xFFFF;

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], 0x7E);
    rt.r[0] = abi.read32(0x08048FC8);
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x08048FCC);
    rt.r[3] = 0;
    const ok = abi.call(proc.procEntitySlotSpawnAbi, 0x08048F87);
    rt.r[13] +%= 0x4;
    if (!ok) return;

    const slot_u16: u32 = rt.asrConst(rt.r[0] << 24, 8) >> 16;
    const slot_s8: u32 = rt.asrConst(rt.r[0] << 24, 24);
    rt.r[0] = slot_s8;
    rt.r[1] = c;
    rt.r[2] = 0;
    if (!abi.call(proc.procOamAttrTilePalUpdateAbi, 0x08048F9B)) return;

    rt.r[0] = slot_s8;
    rt.r[1] = rt.asrConst(a << 16, 16);
    rt.r[2] = rt.asrConst(b << 16, 16);
    if (!sprite_anim.updateSpriteAnimCall(0x08048FAD)) return;

    rt.r[0] = slot_s8;
    if (!abi.call(proc.procOamPalettePriorityBindAbi, 0x08048FB3)) return;

    const flag = abi.read16(abi.read32(abi.read32(0x08048FD0)) +% 0x8);
    const coord_y: u32 = if (flag > 1) blk_y: {
        rt.r[0] = slot_s8;
        if (!abi.call(sprite_anim.animUnhideOamAbi, 0x08048FDB)) return;
        break :blk_y 0x80 << 1;
    } else blk_y: {
        rt.r[0] = slot_s8;
        if (!abi.call(sprite_anim.animHideOamAbi, 0x08048FC3)) return;
        break :blk_y 0x80 << 2;
    };

    const slot_s16 = rt.asrConst(slot_u16 << 16, 16);
    rt.r[0] = slot_s16;
    rt.r[1] = coord_y;
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08048FED)) return;
    rt.r[0] = slot_s16;
    rt.r[1] = coord_y;
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x08048FF5)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep30Abi() callconv(.c) void {
    if (!abi.enter(0x080495C0)) return;
    const a = rt.r[0] & 0xFFFF;
    const b = rt.r[1] & 0xFFFF;
    const c = rt.r[2] & 0xFFFF;
    const d = rt.r[3] & 0xFFFF;
    const e = abi.read32(rt.r[13]) & 0xFFFF;

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], 0x7F);
    rt.r[0] = if (e > 1) abi.read32(0x08049664) else abi.read32(0x08049668);
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x0804966C);
    rt.r[3] = 0;
    const ok = abi.call(proc.procEntitySlotSpawnAbi, 0x080495FF);
    rt.r[13] +%= 0x4;
    if (!ok) return;

    const slot = rt.asrConst(rt.r[0] << 24, 24);
    rt.r[0] = slot;
    rt.r[1] = c;
    rt.r[2] = d;
    if (!abi.call(proc.procOamAttrTilePalUpdateAbi, 0x0804960D)) return;

    rt.r[0] = slot;
    rt.r[1] = rt.asrConst(a << 16, 16);
    rt.r[2] = rt.asrConst(b << 16, 16);
    if (!sprite_anim.updateSpriteAnimCall(0x0804961F)) return;

    const st = abi.read32(abi.read32(0x08049670));
    abi.write8(st +% 0x22, 0);
    abi.write16(st +% 0x4, @truncate(c));
    abi.write16(st +% 0x6, @truncate(d));
    abi.write16(st +% 0x8, @truncate(e));

    rt.r[0] = slot;
    if (!abi.call(proc.procOamPalettePriorityBindAbi, 0x08049637)) return;
    rt.r[0] = slot;
    if (!abi.call(sprite_anim.animUnhideOamAbi, 0x0804963D)) return;

    const y_coord: u32 = if (e > 1) 0x80 << 1 else 0;
    rt.r[0] = slot;
    rt.r[1] = 0x80 << 1;
    rt.r[2] = y_coord;
    if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x08049655)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep32Abi() callconv(.c) void {
    if (!abi.enter(0x080498C4)) return;
    const a = rt.r[0] & 0xFFFF;
    const b = rt.r[1] & 0xFFFF;
    const c = rt.r[2] & 0xFFFF;
    const d = rt.r[3] & 0xFFFF;

    var idx: u32 = abi.read8(abi.read32(0x08049934));
    if ((d & 0x100) != 0) idx = (idx -% 1) & 0xFFFF;
    if (d == 0) idx = 0;

    const entry_idx = abi.read8(idx +% abi.read32(0x0804993C));
    var pal_slot: u32 = abi.read8(abi.read32(0x08049938) +% (entry_idx *% 12) +% 0x8);

    rt.r[0] = abi.read32(abi.read32(0x08049940) +% (a << 2));
    rt.r[1] = (b << 5) +% abi.read32(0x08049944);
    if (!hw.syncDisplayRegCall(0x0804991D)) return;

    const mode = d & 0xFF;
    if (mode != 2) {
        if (mode > 2) {
            if (mode == 3) {
                pal_slot = 2;
                abi.write16(abi.read32(0x0804998C), @truncate(mode));
                abi.write8(abi.read32(0x08049990), 0);
            } else if (mode == 0x64) {
                if (abi.read8(abi.read32(0x0804995C)) == 0) pal_slot = 0;
                abi.write16(abi.read32(0x0804998C), @truncate(mode));
                abi.write8(abi.read32(0x08049990), 0);
            }
        } else {
            if (mode == 0) {
                abi.write16(abi.read32(0x0804998C), @truncate(mode));
                abi.write8(abi.read32(0x08049990), 0);
            } else if (mode == 1) {
                if (abi.read8(abi.read32(0x0804995C)) == 0) pal_slot = 0;
                abi.write16(abi.read32(0x0804998C), @truncate(mode));
                abi.write8(abi.read32(0x08049990), 0);
            }
        }
    }

    rt.r[0] = (pal_slot << 5) +% abi.read32(0x08049994);
    rt.r[1] = ((c +% 0x10) << 21) >> 16;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08049981)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep33Abi() callconv(.c) void {
    if (!abi.enter(0x08049998)) return;
    const a = rt.r[0] & 0xFFFF;
    const b = rt.r[1] & 0xFFFF;
    const mode = abi.read8(abi.read32(0x080499B8));

    var ptr: u32 = undefined;
    if (mode == 1) {
        ptr = abi.read32(0x080499F8);
        const next: i16 = @bitCast(abi.read16(ptr) -% 0x5);
        abi.write16(ptr, @bitCast(next));
        if (next < 0) abi.write16(ptr, 0);
    } else if (mode == 0) {
        ptr = abi.read32(0x080499E4);
        const next: i16 = @bitCast(abi.read16(ptr) +% 0x5);
        abi.write16(ptr, @bitCast(next));
        if (next > 0xBE) abi.write16(ptr, 0xBE);
    } else if (mode == 2) {
        ptr = abi.read32(0x08049A04);
        abi.write16(ptr, 0xBE);
    } else if (mode == 3) {
        ptr = abi.read32(0x08049A1C);
        abi.write16(ptr, 0);
    } else {
        ptr = abi.read32(0x080499CC);
    }

    const v: i32 = @as(i16, @bitCast(@as(u16, abi.read16(ptr))));
    const x: u32 = if (v > 0x63)
        (@as(u32, @bitCast(v -% 0xBE)) << 16) >> 16
    else
        abi.read32(0x08049A20);

    rt.r[0] = x & abi.read32(0x08049A48);
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x08049A4C);
    rt.r[3] = ((b << 12) | a) & 0xFFFF;
    if (!hw.drawDispatchCall(0x08049A43)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep35Abi() callconv(.c) void {
    if (!abi.enter(0x08049A94)) return;
    var res: u32 = 1;
    rt.r[0] = 2;
    if (!abi.call(map.overlay.mapLookupIndexAndPopulateMapsAbi, 0x08049AA5)) return;

    const flag_ptr = abi.read32(0x08049AF4);
    const saved_b1 = abi.read8(flag_ptr +% 1);
    abi.write8(flag_ptr +% 1, 2);

    const base = abi.read32(0x08049AF8);
    const count: i32 = @as(i32, @intCast(abi.read8(base +% 0x37))) +% 1;
    const tbl = abi.read32(0x08049AFC);
    var i: i32 = 0;
    while (i < count) : (i += 1) {
        const entry = @as(u32, @bitCast(@as(i32, @intCast(abi.read8(base +% 0x4 +% @as(u32, @bitCast(i))))) -% 0x60));
        const rec = tbl +% (entry *% 40);
        if (abi.read16(rec +% 0x2) == 0) {
            res = 0;
            break;
        }
        rt.r[0] = rt.sext16(abi.read16(rec +% 0x4));
        if (!abi.call(turn.cycle.scoreToRankGrade, 0x08049AE7)) return;
        if (@as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) <= 4) {
            res = 0;
            break;
        }
    }

    abi.write8(abi.read32(0x08049B24) +% 1, saved_b1);
    rt.r[0] = res;
    abi.retLr();
}

fn checkStep38Slot5F() ?u8 {
    const p = abi.read32(0x08049C84);
    rt.r[0] = abi.read32(p +% 0x14);
    rt.r[1] = 0x14;
    if (!bios.divSwiCall(0x08049C55)) return null;
    if (@as(i32, @bitCast(rt.r[0])) +% 1 > 0x5F) return 0xD;
    rt.r[0] = abi.read32(p +% 0x14);
    rt.r[1] = 0x14;
    if (!bios.divSwiCall(0x08049C63)) return null;
    return if (rt.r[0] == 0x5F) 0xD else 0xFF;
}

pub fn uiDlgResultMenuStep38Abi() callconv(.c) void {
    if (!abi.enter(0x08049B9C)) return;
    for (0..24) |idx| {
        var out: u8 = 0xFF;
        const target = abi.read32(abi.read32(0x08049BB0) +% (@as(u32, @intCast(idx)) << 2));
        switch (target & ~@as(u32, 1)) {
            0x08049C14 => {
                if (!abi.call(campaign.world_map.campaignSaveDataVerifyViaR1Abi, 0x08049C19)) return;
                if ((rt.r[0] & 0xFF) == 0) out = 0xD;
            },
            0x08049C20 => {
                if (!abi.call(uiDlgResultMenuStep36Abi, 0x08049C25)) return;
                if ((rt.r[0] & 0xFF) != 0) out = 0xD;
            },
            0x08049C68 => {},
            0x08049C2C => {
                if (!abi.call(uiDlgResultMenuStep35Abi, 0x08049C31)) return;
                if ((rt.r[0] & 0xFF) != 0) out = 0xD;
            },
            0x08049C32 => {
                if (!abi.call(uiDlgResultMenuStep34Abi, 0x08049C37)) return;
                if ((rt.r[0] & 0xFF) != 0) out = 0xD;
            },
            0x08049C38 => {
                if (!abi.call(uiDlgResultMenuStep37Abi, 0x08049C3D)) return;
                if ((rt.r[0] & 0xFF) != 0) {
                    out = checkStep38Slot5F() orelse return;
                }
            },
            0x08049C44 => {
                if (!abi.call(uiDlgResultMenuStep37Abi, 0x08049C49)) return;
                if ((rt.r[0] & 0xFF) != 0) out = 0xD;
            },
            0x08049C4A => {
                out = checkStep38Slot5F() orelse return;
            },
            else => {
                abi.pushRegs(&.{ 4, 5, 6, 14 });
                rt.r[6] = @intCast(idx);
                rt.r[5] = 0xFF;
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
        abi.write8(abi.read32(abi.read32(0x08049C88)) +% 0x80 +% @as(u32, @intCast(idx)), out);
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep43Abi() callconv(.c) void {
    if (!abi.enter(0x08049F04)) return;
    const slot_ptr = abi.read32(0x08049FB4);
    const slot = rt.sext16(abi.read16(slot_ptr));
    const entry = @as(u32, @bitCast(@as(i32, @bitCast(slot)) *% 96)) +% abi.read32(0x08049FB8);

    const v28: i32 = @bitCast(abi.read32(entry +% 0x28));
    const x_diff_pos = v28 +% @as(i32, @bitCast(abi.read32(0x08049FBC)));
    const x_diff = if (x_diff_pos >= 0) x_diff_pos else v28 +% @as(i32, @bitCast(abi.read32(0x08049FC0)));
    const dx: i32 = x_diff >> 2;

    const v2c: i32 = @bitCast(abi.read32(entry +% 0x2C));
    const y_off: i32 = @bitCast(abi.read32(0x08049FC4));
    const y_diff_pos = v2c +% y_off;
    const y_diff = if (y_diff_pos >= 0) y_diff_pos else v2c +% (y_off +% 3);
    const dy: i32 = y_diff >> 2;

    abi.write32(entry +% 0x28, @bitCast(if (dx <= 0xFF) @as(i32, 0x84 << 6) else v28 -% dx));
    abi.write32(entry +% 0x2C, @bitCast(if (dy <= 0xFF) @as(i32, 0xC0 << 4) else v2c -% dy));

    const v28_new: i32 = @bitCast(abi.read32(entry +% 0x28));
    const v28_adj: u32 = @bitCast(if (v28_new < 0) v28_new +% 0xFF else v28_new);
    const v2c_new: i32 = @bitCast(abi.read32(entry +% 0x2C));
    const v2c_adj: u32 = @bitCast(if (v2c_new < 0) v2c_new +% 0xFF else v2c_new);

    rt.r[0] = rt.sext16(abi.read16(slot_ptr));
    rt.r[1] = rt.asrConst(v28_adj << 8, 16);
    rt.r[2] = rt.asrConst(v2c_adj << 8, 16);
    if (!sprite_anim.updateSpriteAnimCall(0x08049F77)) return;

    if (dx == 0 and dy == 0) {
        abi.write8(abi.read32(0x08049FC8), 2);
        const b = abi.read8(abi.read32(0x08049FD4)) -% 1;
        const e = abi.read8(abi.read32(0x08049FD0) +% b);
        rt.r[0] = abi.read8(abi.read32(0x08049FCC) +% (e *% 12) +% 0xA);
        rt.r[1] = 0;
        rt.r[2] = 0x4;
        rt.r[3] = 0x81 << 1;
        if (!abi.call(uiDlgResultMenuStep32Abi, 0x08049FA9)) return;

        rt.r[0] = abi.read8(slot_ptr);
        if (!proc.clearProcSlotCall(0x08049FAF)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep44Abi() callconv(.c) void {
    if (!abi.enter(0x08049FD8)) return;
    const slot_ptr = abi.read32(0x0804A064);
    const slot = rt.sext16(abi.read16(slot_ptr));
    const entry = @as(u32, @bitCast(@as(i32, @bitCast(slot)) *% 96)) +% abi.read32(0x0804A068);

    const v28: i32 = @bitCast(abi.read32(entry +% 0x28));
    const target_x: i32 = 0xAA << 7;
    const x_diff = target_x -% v28;
    const dx: i32 = (if (x_diff >= 0) x_diff else x_diff +% 3) >> 2;

    const v2c: i32 = @bitCast(abi.read32(entry +% 0x2C));
    const target_y: i32 = 0xA0 << 7;
    const y_diff = target_y -% v2c;
    const dy: i32 = (if (y_diff >= 0) y_diff else y_diff +% 3) >> 2;

    abi.write32(entry +% 0x28, @bitCast(if (dx <= 0xFF) target_x else v28 +% dx));
    abi.write32(entry +% 0x2C, @bitCast(if (dy <= 0xFF) target_y else v2c +% dy));

    const v28_new: i32 = @bitCast(abi.read32(entry +% 0x28));
    const v28_adj: u32 = @bitCast(if (v28_new < 0) v28_new +% 0xFF else v28_new);
    const v2c_new: i32 = @bitCast(abi.read32(entry +% 0x2C));
    const v2c_adj: u32 = @bitCast(if (v2c_new < 0) v2c_new +% 0xFF else v2c_new);

    rt.r[0] = rt.sext16(abi.read16(slot_ptr));
    rt.r[1] = rt.asrConst(v28_adj << 8, 16);
    rt.r[2] = rt.asrConst(v2c_adj << 8, 16);
    if (!sprite_anim.updateSpriteAnimCall(0x0804A04B)) return;

    if (dx == 0 and dy == 0) {
        rt.r[0] = abi.read8(slot_ptr);
        if (!proc.clearProcSlotCall(0x0804A05B)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep45Abi() callconv(.c) void {
    if (!abi.enter(0x0804A27C)) return;
    const p_a0 = abi.read32(0x0804A3A0);
    const st0 = abi.read32(p_a0);
    const idx_b = abi.read8(st0 +% 0x2F);
    const val_c = abi.read8(st0 +% 0x30 +% idx_b) & 0x7F;
    const tbl4 = abi.read32(0x0804A3A4);
    const b0: u32 = abi.read8(tbl4 +% (val_c *% 12));
    const r4: u32 = (b0 -% 0xC) & 0xFFFF;
    const r8: u32 = (0x7B -% b0) & 0xFFFF;

    const timer = abi.read32(abi.read32(0x0804A3A8));
    var r7: u32 = (timer & 0x1F) >> 1;
    if ((r7 & 0x8) != 0) r7 = (0xF -% r7) & 0xFF;

    const mask = abi.read32(0x0804A3AC);
    const r5 = abi.read32(0x0804A3B0);
    const r6 = abi.read32(0x0804A3B4);

    rt.r[0] = (r4 +% abi.read32(st0 +% 0x38 +% (idx_b << 2)) -% r7) & mask;
    rt.r[1] = rt.asrConst((abi.read32(st0 +% 0x50 +% (idx_b << 2)) +% 0x8) << 16, 16);
    rt.r[2] = r5;
    rt.r[3] = r6;
    if (!hw.drawDispatchCall(0x0804A305)) return;

    const st1 = abi.read32(p_a0);
    const idx_b2 = abi.read8(st1 +% 0x2F);
    rt.r[0] = ((abi.read32(st1 +% 0x38 +% (idx_b2 << 2)) +% r8 +% r7) & mask) | (0x80 << 5);
    rt.r[1] = rt.asrConst((abi.read32(st1 +% 0x50 +% (idx_b2 << 2)) +% 0x8) << 16, 16);
    rt.r[2] = r5;
    rt.r[3] = r6;
    if (!hw.drawDispatchCall(0x0804A33D)) return;

    for (0..8) |i| {
        const st_loop = abi.read32(p_a0);
        const idx_c = abi.read8(st_loop +% 0x2F);
        const val_c2 = abi.read8(st_loop +% 0x30 +% idx_c) & 0x7F;
        const base_pal: u32 = @as(u32, abi.read8(tbl4 +% (val_c2 *% 12) +% 0x9)) << 5;

        rt.r[0] = abi.read32(abi.read32(0x0804A3A8)) +% @as(u32, @intCast(i));
        rt.r[1] = 0xF;
        if (!math.modUnsigned32Call(0x0804A36D)) return;

        rt.r[0] = base_pal +% (rt.r[0] << 1) +% abi.read32(0x0804A3B8);
        rt.r[1] = (((@as(u32, @intCast(i)) +% 1) << 17) +% (0x90 << 18)) >> 16;
        rt.r[2] = 0x2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804A389)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep53Abi() callconv(.c) void {
    if (!abi.enter(0x0804B26C)) return;
    rt.r[0] = 0x98;
    rt.r[1] = 0x4;
    rt.r[2] = abi.read32(0x0804B31C);
    rt.r[3] = abi.read32(0x0804B320);
    if (!hw.drawDispatchCall(0x0804B27F)) return;

    rt.r[0] = 0;
    rt.r[1] = 0x4;
    if (!abi.call(uiDlgResultMenuStep33Abi, 0x0804B287)) return;

    const ptr_addr = abi.read32(0x0804B324);
    var i: u32 = 0;
    while (i < abi.read8(abi.read32(ptr_addr) +% 0x2D)) : (i += 1) {
        const st = abi.read32(ptr_addr);
        const b = abi.read8(st +% 0x30 +% i);
        const off4 = i << 2;
        if ((b & 0x80) != 0) {
            const idx2f = abi.read8(st +% 0x2F);
            const p50 = st +% 0x50;
            const thresh = abi.read16(p50 +% (idx2f << 2));
            const cur_x = (abi.read32(p50 +% off4) +% 0x18) & 0xFF;
            const pal_flag: u32 = if (cur_x <= thresh or cur_x >= thresh +% 0x20) 0xE else 0xF;
            rt.r[0] = (0x42 +% abi.read32(st +% 0x38 +% off4)) & abi.read32(0x0804B328);
            rt.r[1] = cur_x;
            rt.r[2] = abi.read32(0x0804B330);
            rt.r[3] = ((pal_flag << 12) | abi.read32(0x0804B32C)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x0804B2FF)) return;
        }
        const st2 = abi.read32(ptr_addr);
        const b2 = abi.read8(st2 +% 0x30 +% i) & 0x7F;
        const r4_val: u32 = if (abi.read8(st2 +% 0x80 +% b2) == 0xD) 0xD else i +% 6;
        rt.r[0] = abi.read32(st2 +% 0x38 +% off4) & abi.read32(0x0804B3AC);
        rt.r[1] = abi.read8(st2 +% 0x50 +% off4);
        rt.r[2] = abi.read32(0x0804B3B0);
        rt.r[3] = ((i << 6) +% (0xBC << 1) | (r4_val << 12) | (0xC0 << 4)) & 0xFFFF;
        if (!hw.drawDispatchCall(0x0804B36D)) return;
    }

    rt.r[0] = abi.read32(abi.read32(0x0804B3B4));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x0804B389)) return;
    rt.r[0] = (rt.r[0] << 14) >> 16;
    rt.r[1] = 0xF;
    if (!math.modUnsigned32Call(0x0804B393)) return;
    rt.r[0] = ((rt.r[0] << 16) >> 15) +% abi.read32(0x0804B3B8);
    rt.r[1] = abi.read32(0x0804B3BC);
    rt.r[2] = 0x2;
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804B3A3)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep65Abi() callconv(.c) void {
    if (!abi.enter(0x0804C0F8)) return;
    const ptr_addr = abi.read32(0x0804C190);
    var y_row: u32 = 0xA;

    if (abi.read8(abi.read32(0x0804C18C) +% 0x1) != 3) {
        const st = abi.read32(ptr_addr);
        rt.r[13] -%= 0xC;
        abi.write32(rt.r[13] +% 0x0, 0xA);
        abi.write32(rt.r[13] +% 0x4, abi.read8(st +% 0x3C));
        abi.write32(rt.r[13] +% 0x8, 0x80 << 8);
        rt.r[0] = 0xDC;
        rt.r[1] = 0xA;
        rt.r[2] = abi.read16(st +% 0x26);
        rt.r[3] = (abi.read16(st +% 0x3A) +% 0x10) & 0xFFFF;
        if (!abi.call(uiDlgResultMenuStep58Abi, 0x0804C12B)) {
            rt.r[13] +%= 0xC;
            return;
        }

        const st2 = abi.read32(ptr_addr);
        abi.write32(rt.r[13] +% 0x0, 0xC);
        abi.write32(rt.r[13] +% 0x4, abi.read8(st2 +% 0x3C));
        abi.write32(rt.r[13] +% 0x8, 0x80 << 8);
        rt.r[0] = 0xDC;
        rt.r[1] = 0xA;
        rt.r[2] = abi.read16(abi.read32(0x0804C194) +% 0xC);
        rt.r[3] = (abi.read16(st2 +% 0x3A) +% 0x10) & 0xFFFF;
        const ok = abi.call(uiDlgResultMenuStep58Abi, 0x0804C14D);
        rt.r[13] +%= 0xC;
        if (!ok) return;
        y_row = 0x8;
    }

    const st3 = abi.read32(ptr_addr);
    rt.r[0] = (((abi.read16(st3 +% 0x3A) +% 0xF) << 3) -% abi.read16(abi.read32(0x0804C198))) & abi.read32(0x0804C19C);
    rt.r[1] = y_row << 3;
    rt.r[2] = abi.read32(0x0804C1A0);
    rt.r[3] = abi.read32(0x0804C1A4);
    if (!hw.drawDispatchCall(0x0804C16F)) return;

    const p3c = abi.read32(ptr_addr) +% 0x3C;
    if (abi.read8(p3c) != 0) {
        abi.write8(p3c, 0);
        if (!hw.markDisplayDirtyCall(0x0804C183)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep69Abi() callconv(.c) void {
    if (!abi.enter(0x0804C240)) return;
    const ptr_addr = abi.read32(0x0804C2D8);
    if (abi.read8(abi.read32(ptr_addr) +% 0x33) <= 5) {
        const tbl = abi.read32(0x0804C2DC);
        for (0..0xC0) |i| {
            const idx: u32 = @intCast(i);
            abi.write16(tbl +% (idx << 1), abi.read16(tbl +% ((idx +% 0x20) << 1)));
        }
        const st = abi.read32(ptr_addr);
        abi.write16(st +% 0x36, abi.read16(st +% 0x36) -% 1);
        if (abi.read8(st +% 0x33) > 1) {
            const p5 = abi.read32(0x0804C2E0);
            const p4 = abi.read32(0x0804C2E4);
            for (0..0x60) |i| {
                const idx: u32 = @intCast(i);
                abi.write16(tbl +% ((p5 -% idx) << 1), abi.read16(tbl +% ((p4 -% idx) << 1)));
            }
            const st2 = abi.read32(ptr_addr);
            abi.write16(st2 +% 0x38, abi.read16(st2 +% 0x38) +% 1);
        }
        const p33 = abi.read32(ptr_addr) +% 0x33;
        abi.write8(p33, @truncate(abi.read8(p33) +% 1));
    }

    const st = abi.read32(ptr_addr);
    const v34 = rt.sext16(abi.read16(st +% 0x34));
    if (@as(i32, @bitCast(v34)) > 0x100) {
        abi.write16(st +% 0x34, 0);
    } else {
        rt.r[0] = v34;
        rt.r[1] = 0;
        if (!abi.call(screens.uiDialogStateWrite1A1EAbi, 0x0804C2CB)) return;
        const st2 = abi.read32(ptr_addr);
        abi.write16(st2 +% 0x34, @truncate((abi.read16(st2 +% 0x34) +% 7) & abi.read32(0x0804C2E8)));
    }

    const is3 = abi.read8(abi.read32(0x0804C300) +% 0x1) == 3;
    const limit: u32 = if (is3) 0xC8 else 0x90;
    const step: u32 = if (is3) 2 else 1;
    const p_scroll = abi.read32(0x0804C350);
    if (abi.read16(p_scroll) >= limit) {
        rt.r[0] = abi.read32(0x0804C390);
        if (!proc.killProcByCallbackCall(0x0804C36B)) return;
        abi.write16(p_scroll, 0);
        abi.write16(abi.read32(0x0804C394), 0);
        rt.r[0] = abi.read8(abi.read32(0x0804C398));
        if (!proc.clearProcSlotCall(0x0804C37B)) return;
    } else {
        rt.r[13] -%= 0x8;
        abi.write32(rt.r[13] +% 0x0, 0x14);
        abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
        rt.r[0] = abi.read32(0x0804C354);
        rt.r[1] = abi.read16(p_scroll) >> 3;
        rt.r[2] = 0;
        rt.r[3] = step;
        if (!hw.fillTileRectCall(0x0804C329)) {
            rt.r[13] +%= 0x8;
            return;
        }
        const p_scroll2 = abi.read32(0x0804C35C);
        abi.write32(rt.r[13] +% 0x0, 0x14);
        abi.write32(rt.r[13] +% 0x4, abi.read32(0x0804C360));
        rt.r[0] = abi.read32(0x0804C358);
        rt.r[1] = abi.read16(p_scroll2) >> 3;
        rt.r[2] = 0;
        rt.r[3] = step;
        const ok2 = hw.fillTileRectCall(0x0804C33F);
        rt.r[13] +%= 0x8;
        if (!ok2) return;
        abi.write16(p_scroll, abi.read16(p_scroll) +% @as(u16, @truncate(step << 3)));
        abi.write16(p_scroll2, abi.read16(p_scroll2) +% @as(u16, @truncate(step << 3)));
    }

    if (!hw.markDisplayDirtyCall(0x0804C37F)) return;
    if (!hw.markBgDirtyCall(0x0804C383)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804C387)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep76Abi() callconv(.c) void {
    if (!abi.enter(0x0804C714)) return;
    const a = rt.r[0] & 0xFFFF;
    const b = rt.r[1] & 0xFFFF;

    rt.r[0] = abi.read32(abi.read32(0x0804C7A4));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x0804C729)) return;

    const base_idx = (rt.r[0] << 14) >> 16;
    for (0..8) |i| {
        const idx: u32 = @intCast(i);
        rt.r[0] = base_idx +% idx;
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x0804C737)) return;

        rt.r[0] = (rt.r[0] << 1) +% abi.read32(0x0804C7A8);
        rt.r[1] = (((idx +% 1) << 17) +% (0xBC << 18)) >> 16;
        rt.r[2] = 0x2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804C74D)) return;
    }

    rt.r[0] = rt.asrConst(a << 16, 16);
    rt.r[1] = rt.asrConst(b << 16, 16);
    rt.r[2] = abi.read32(0x0804C7AC);
    rt.r[3] = abi.read32(0x0804C7B0);
    if (!hw.drawDispatchCall(0x0804C767)) return;

    const ptr_addr = abi.read32(0x0804C7B4);
    const st = abi.read32(ptr_addr);
    if (abi.read8(st +% abi.read32(0x0804C7B8)) > 3) {
        if (abi.read16(st +% 0x20) != 0) {
            rt.r[0] = 0x3C;
            rt.r[1] = 0x2A;
            rt.r[2] = 0x4;
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x0804C785)) return;
        }
        const st2 = abi.read32(ptr_addr);
        if (abi.read8(abi.read16(st2 +% 0x20) +% 4 +% abi.read32(0x0804C7BC)) != 0xFF) {
            rt.r[0] = 0x3C;
            rt.r[1] = 0x68;
            rt.r[2] = 0x5;
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x0804C79F)) return;
        }
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep77Abi() callconv(.c) void {
    if (!abi.enter(0x0804C84C)) return;
    const a = rt.r[0] & 0xFFFF;
    const b = rt.r[1] & 0xFFFF;

    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x0804C85F)) return;

    const ptr_addr = abi.read32(0x0804C8C4);
    rt.r[13] -%= 0x8;
    abi.write32(rt.r[13] +% 0x0, 0xA);
    abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
    rt.r[0] = abi.read32(ptr_addr) +% 0x32;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x11;
    if (!hw.fillTileRectCall(0x0804C879)) {
        rt.r[13] +%= 0x8;
        return;
    }

    const tbl = abi.read32(0x0804C8C8);
    const limit: i32 = @as(i32, @intCast(a)) + 4;
    var i: i32 = 0;
    while (i < limit) : (i += 1) {
        const ch = abi.read8(b +% @as(u32, @bitCast(i)) +% tbl);
        if (ch == 0xFF) break;
        abi.write32(rt.r[13] +% 0x0, 3);
        rt.r[0] = 0;
        rt.r[1] = (@as(u32, @bitCast(i)) << 25) >> 24;
        rt.r[2] = abi.read32(ptr_addr) +% 0x32;
        rt.r[3] = ch;
        if (!abi.call(uiDlgTextPanelDraw2Abi, 0x0804C8A7)) {
            rt.r[13] +%= 0x8;
            return;
        }
    }

    rt.r[13] +%= 0x8;
    abi.retLr();
}

pub fn uiDlgResultMenuStep78Abi() callconv(.c) void {
    if (!abi.enter(0x0804C8CC)) return;
    const ptr_addr = abi.read32(0x0804C8F8);
    const st = abi.read32(ptr_addr);
    const mode = abi.read8(st +% 0x30);
    if (mode != 0) {
        var param_a: u32 = 0;
        var param_b: u32 = abi.read16(st +% 0x20);
        if (mode == 2) {
            param_a = 1;
            abi.write8(abi.read32(abi.read32(0x0804C97C)) +% 0x30, 1);
        } else if (mode == 3) {
            param_b = (param_b -% 1) & 0xFFFF;
            param_a = 1;
            abi.write8(abi.read32(abi.read32(0x0804C97C)) +% 0x30, 1);
        } else if (mode == 1) {
            abi.write8(st +% 0x30, 0);
        }

        rt.r[0] = param_a;
        rt.r[1] = param_b;
        if (!abi.call(uiDlgResultMenuStep77Abi, 0x0804C92B)) return;

        const dst_base = abi.read32(0x0804C980);
        const src_ptr_addr = abi.read32(0x0804C97C);
        for (0..8) |row| {
            const r_u32: u32 = @intCast(row);
            const src_base = abi.read32(src_ptr_addr) +% 0x32;
            for (0..17) |col| {
                const c_u32: u32 = @intCast(col);
                const d_off = ((r_u32 +% 5) << 5) +% (c_u32 +% 1);
                const s_off = ((r_u32 +% param_a) << 5) +% c_u32;
                abi.write16(dst_base +% (d_off << 1), abi.read16(src_base +% (s_off << 1)));
            }
        }
        if (!hw.markDisplayDirtyCall(0x0804C96F)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep82Abi() callconv(.c) void {
    if (!abi.enter(0x0804CD1C)) return;
    const st = abi.read32(abi.read32(0x0804CD64));
    const p30 = st +% 0x30;
    if (abi.read8(p30) == 0) {
        const key = abi.read16(abi.read32(abi.read32(0x0804CD68)) +% 0x2);
        if ((key & 0xC0) != 0) {
            if ((key & 0x40) != 0) {
                const v1e = abi.read16(st +% 0x1E);
                if (v1e == 0) {
                    abi.retLr();
                    return;
                }
                const nv1e = v1e -% 1;
                abi.write16(st +% 0x1E, nv1e);
                if (nv1e == abi.read16(st +% 0x20) and nv1e != 0) {
                    abi.write16(st +% 0x20, nv1e -% 1);
                    abi.write8(p30, 2);
                }
                if (!sound.playSfxCall(0x67, 0x0804CD9D)) return;
            } else {
                const tbl = abi.read32(0x0804CDA8);
                const nv1e = abi.read16(st +% 0x1E) +% 1;
                if (abi.read8(nv1e +% tbl) == 0xFF) {
                    abi.retLr();
                    return;
                }
                abi.write16(st +% 0x1E, nv1e);
                const v20 = abi.read16(st +% 0x20);
                const diff = nv1e -% v20;
                if (diff == 3 and abi.read8(v20 +% 4 +% tbl) != 0xFF) {
                    abi.write16(st +% 0x20, v20 +% 1);
                    abi.write8(p30, @truncate(diff));
                }
                if (!sound.playSfxCall(0x67, 0x0804CD9D)) return;
            }
        }
    }
    if (!abi.call(uiDlgResultMenuStep78Abi, 0x0804CDA1)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep83Abi() callconv(.c) void {
    if (!abi.enter(0x0804CDAC)) return;
    if (!abi.call(uiDlgResultMenuStep81Abi, 0x0804CDB5)) return;
    if ((rt.r[0] & 0xFFFF) != 0) {
        abi.retLr();
        return;
    }

    const p3 = abi.read32(0x0804CE34);
    const st = abi.read32(p3);
    const val1c = abi.read8(abi.read32(0x0804CE38) +% 0x1C);
    const off_3c = abi.read32(0x0804CE3C);
    abi.write8(st +% off_3c, val1c);

    var done_flag: u8 = 1;
    if (val1c > 1) {
        const off_40 = abi.read32(0x0804CE40);
        if (abi.read8(st +% off_40) == 0) {
            abi.write8(st +% off_3c, 2);
        } else {
            var count: u8 = 0;
            const cb_tbl = abi.read32(0x0804CE44);
            const off_48 = abi.read32(0x0804CE48);
            for (0..0x14) |i| {
                rt.r[0] = abi.read32(cb_tbl +% ((@as(u32, @intCast(i)) +% 3) << 3));
                if (!abi.call(math.callViaR0, 0x0804CDED)) return;
                if ((rt.r[0] & 0xFF) == 1) {
                    abi.write8(abi.read32(p3) +% off_48 +% count, @truncate(i));
                    count +%= 1;
                }
            }
            rt.r[0] = abi.read32(abi.read32(0x0804CE4C));
            rt.r[1] = count;
            if (!math.modUnsigned32Call(0x0804CE1F)) return;
            const st2 = abi.read32(p3);
            abi.write8(st2 +% off_3c, @truncate(abi.read8(st2 +% off_48 +% rt.r[0]) +% 3));
            done_flag = 0;
        }
    }

    if (done_flag != 0) {
        const tbl = abi.read32(0x0804CE7C);
        const idx = abi.read8(abi.read32(p3) +% abi.read32(0x0804CE80));
        rt.r[0] = abi.read32(tbl +% (idx << 3));
        if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804CE6F)) return;
    }

    rt.r[0] = abi.read8(abi.read32(0x0804CE84));
    if (!proc.clearProcSlotCall(0x0804CE77)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep84Abi() callconv(.c) void {
    if (!abi.enter(0x0804CE88)) return;
    const ptr_a = abi.read32(0x0804CED0);
    const ptr_b = abi.read32(0x0804CED4);
    const off_d8 = abi.read32(0x0804CED8);
    const off_dc = abi.read32(0x0804CEDC);

    if ((abi.read16(abi.read32(ptr_a) +% 0xC) & 0x2) != 0) {
        if (!abi.call(uiDlgProcTeardown8Abi, 0x0804CE9F)) return;
        const p = abi.read32(ptr_b) +% off_d8;
        abi.write8(p, @truncate(abi.read8(p) +% 1));
    }

    const st = abi.read32(ptr_b);
    if (abi.read8(st +% off_dc) == 0 or abi.read8(st +% off_d8) != 0) {
        rt.r[0] = abi.read8(abi.read32(0x0804CEE0));
        if (!proc.clearProcSlotCall(0x0804CECD)) return;
        abi.retLr();
        return;
    }

    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804CEE9)) return;
    if ((rt.r[0] & 0xFF) != 0) {
        abi.retLr();
        return;
    }
    if (!abi.call(uiDlgResultMenuStep80Abi, 0x0804CEF3)) return;
    if ((rt.r[0] & 0xFFFF) != 0) {
        abi.retLr();
        return;
    }

    const p3c = abi.read32(ptr_b) +% abi.read32(0x0804CF3C);
    abi.write8(p3c, @truncate(abi.read8(p3c) +% 1));
    if (abi.read8(abi.read32(ptr_b) +% off_dc) != 0) {
        rt.r[13] -%= 0x8;
        abi.write32(rt.r[13] +% 0x0, 4);
        abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
        rt.r[0] = abi.read32(0x0804CF40);
        rt.r[1] = 0x7;
        rt.r[2] = 0xF;
        rt.r[3] = 0x17;
        const ok = hw.fillTileRectCall(0x0804CF25);
        rt.r[13] +%= 0x8;
        if (!ok) return;
    }

    if (!sound.playSfxCall(0x71, 0x0804CF2B)) return;
    rt.r[0] = abi.read8(abi.read32(0x0804CF44));
    if (!proc.clearProcSlotCall(0x0804CF33)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep85Abi() callconv(.c) void {
    if (!abi.enter(0x0804CF50)) return;
    const proc_ptr = rt.r[0];
    const p_st = abi.read32(0x0804CF80);
    const st = abi.read32(p_st);
    if (abi.read8(st +% abi.read32(0x0804CF84)) == 0 or abi.read8(st +% abi.read32(0x0804CF88)) != 0) {
        rt.r[0] = abi.read8(abi.read32(0x0804CF8C));
        if (!proc.clearProcSlotCall(0x0804CF7D)) return;
        abi.retLr();
        return;
    }

    const step1e: i32 = @as(i16, @bitCast(@as(u16, abi.read16(proc_ptr +% 0x1E))));
    if (step1e == 0) {
        const p_b0 = st +% abi.read32(0x0804CFB0);
        abi.write8(p_b0, @truncate(abi.read8(p_b0) +% 1));
        rt.r[0] = 0;
        rt.r[1] = 0;
        if (!abi.call(uiDlgResultMenuStep77Abi, 0x0804CFAD)) return;
    } else if (step1e >= 2 and step1e <= 9) {
        const r0_s: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(proc_ptr +% 0x1E) -% 1))));
        if (r0_s > 0) {
            const dst_base = abi.read32(0x0804D058);
            var row: i32 = 0;
            while (row < r0_s) : (row += 1) {
                const src_base = abi.read32(p_st) +% 0x32;
                const r_u: u32 = @bitCast(row);
                const d_row = (r_u +% 0xD -% @as(u32, @bitCast(r0_s))) << 5;
                const s_row = r_u << 5;
                for (0..17) |col| {
                    const c_u: u32 = @intCast(col);
                    abi.write16(dst_base +% ((d_row +% c_u +% 1) << 1), abi.read16(src_base +% ((s_row +% c_u) << 1)));
                }
            }
        }
    }

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], abi.read32(0x0804D064));
    rt.r[0] = abi.read32(0x0804D05C);
    rt.r[1] = abi.read32(0x0804D060);
    rt.r[2] = 0;
    rt.r[3] = (0xD -% abi.read16(proc_ptr +% 0x1E)) & 0xFFFF;
    const ok_rect = hw.copyTileRectCall(0x0804D02B);
    rt.r[13] +%= 0x4;
    if (!ok_rect) return;

    if (!hw.markDisplayDirtyCall(0x0804D02F)) return;
    if (!hw.markBgDirtyCall(0x0804D033)) return;

    const next1e: i16 = @bitCast(abi.read16(proc_ptr +% 0x1E) +% 1);
    abi.write16(proc_ptr +% 0x1E, @bitCast(next1e));
    if (next1e > 9) {
        rt.r[0] = abi.read8(abi.read32(0x0804D068));
        if (!proc.clearProcSlotCall(0x0804D04B)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep86Abi() callconv(.c) void {
    if (!abi.enter(0x0804D06C)) return;
    const proc_ptr = rt.r[0];
    const v1e: i32 = @as(i16, @bitCast(@as(u16, abi.read16(proc_ptr +% 0x1E))));

    if (v1e > 9) {
        rt.r[0] = abi.read8(abi.read32(0x0804D148));
        if (!proc.clearProcSlotCall(0x0804D0FD)) return;
    } else {
        rt.r[13] -%= 0x8;
        abi.write32(rt.r[13] +% 0x0, 1);
        abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
        const dst = abi.read32(0x0804D0EC);
        rt.r[0] = dst;
        rt.r[1] = 0;
        rt.r[2] = (@as(u32, @bitCast(v1e)) +% 5) & 0xFFFF;
        rt.r[3] = 0x12;
        const ok_fill = hw.fillTileRectCall(0x0804D099);
        rt.r[13] +%= 0x8;
        if (!ok_fill) return;

        const rows: i32 = 7 -% v1e;
        if (rows > 0) {
            const src_ptr = abi.read32(0x0804D0F0);
            const d_row = (@as(u32, @bitCast(v1e)) +% 6) << 5;
            var row: i32 = 0;
            while (row < rows) : (row += 1) {
                const src_base = abi.read32(src_ptr) +% 0x32;
                const s_row = @as(u32, @bitCast(row)) << 5;
                for (0..17) |col| {
                    const c_u: u32 = @intCast(col);
                    abi.write16(dst +% ((d_row +% c_u +% 1) << 1), abi.read16(src_base +% ((s_row +% c_u) << 1)));
                }
            }
        }
    }

    rt.r[13] -%= 0x8;
    abi.write32(rt.r[13] +% 0x0, 1);
    abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
    rt.r[0] = abi.read32(0x0804D14C);
    rt.r[1] = 0;
    rt.r[2] = (abi.read16(proc_ptr +% 0x1E) +% 4) & 0xFFFF;
    rt.r[3] = 0x12;
    if (!hw.fillTileRectCall(0x0804D11B)) {
        rt.r[13] +%= 0x8;
        return;
    }

    abi.write32(rt.r[13] +% 0x0, abi.read32(0x0804D154));
    rt.r[0] = abi.read32(0x0804D14C);
    rt.r[1] = abi.read32(0x0804D150);
    rt.r[2] = 0;
    rt.r[3] = (abi.read16(proc_ptr +% 0x1E) +% 5) & 0xFFFF;
    const ok_rect = hw.copyTileRectCall(0x0804D131);
    rt.r[13] +%= 0x8;
    if (!ok_rect) return;

    if (!hw.markDisplayDirtyCall(0x0804D135)) return;
    if (!hw.markBgDirtyCall(0x0804D139)) return;
    abi.write16(proc_ptr +% 0x1E, abi.read16(proc_ptr +% 0x1E) +% 1);
    abi.retLr();
}

pub fn uiDlgResultMenuStep92Abi() callconv(.c) void {
    if (!abi.enter(0x0804D8C4)) return;
    rt.r[13] -%= 0xC;
    rt.r[0] = 0x50;
    rt.r[1] = 0x3;
    rt.r[2] = abi.read32(0x0804D95C);
    rt.r[3] = abi.read32(0x0804D960);
    if (!hw.drawDispatchCall(0x0804D8D5)) return;
    rt.r[0] = 0x0;
    rt.r[1] = 0x5;
    if (!abi.call(uiDlgResultMenuStep33Abi, 0x0804D8DD)) return;
    abi.write32(rt.r[13] +% 0x0, 0x8);
    rt.r[0] = 0xAC;
    rt.r[1] = 0x60;
    rt.r[2] = 0x0;
    rt.r[3] = 0x53;
    if (!abi.call(hw.drawPackedObj5ArgAbi, 0x0804D8ED)) return;
    rt.r[0] = 0x90;
    rt.r[1] = 0x0;
    rt.r[2] = abi.read32(0x0804D964);
    rt.r[3] = abi.read32(0x0804D968);
    if (!hw.drawDispatchCall(0x0804D8F9)) return;
    const ptr_addr = abi.read32(0x0804D96C);
    const st = abi.read32(ptr_addr);
    const r1_off = abi.read32(0x0804D970);
    const mask = abi.read32(0x0804D974);
    rt.r[0] = ((abi.read16(st +% r1_off) +% 0x2) & mask) | (0x80 << 5);
    rt.r[1] = 0x70;
    rt.r[2] = abi.read32(0x0804D978);
    rt.r[3] = abi.read32(0x0804D97C);
    if (!hw.drawDispatchCall(0x0804D91D)) return;
    const st2 = abi.read32(ptr_addr);
    const r5_off = abi.read32(0x0804D980);
    abi.write32(rt.r[13] +% 0x0, 0x1);
    abi.write32(rt.r[13] +% 0x4, abi.read8(st2 +% r5_off));
    abi.write32(rt.r[13] +% 0x8, 0xC0 << 6);
    rt.r[0] = 0x28;
    rt.r[1] = 0x3;
    rt.r[2] = abi.read16(st2 +% 0x28);
    rt.r[3] = 0x10;
    if (!abi.call(uiDlgResultMenuStep58Abi, 0x0804D93D)) return;
    const st3 = abi.read32(ptr_addr);
    if (abi.read8(st3 +% r5_off) != 0) {
        abi.write8(st3 +% r5_off, 0);
        if (!hw.markDisplayDirtyCall(0x0804D94F)) return;
    }
    if (!abi.call(state_mod.loop.animateTitleBannerTiles, 0x0804D953)) return;
    rt.r[13] +%= 0xC;
    abi.retLr();
}

pub fn uiDlgResultMenuStep104Abi() callconv(.c) void {
    if (!abi.enter(0x0804E374)) return;
    const ptr_addr = abi.read32(0x0804E41C);
    rt.r[0] = rt.sext16(abi.read16(abi.read32(ptr_addr) +% 0x2A) +% 0xC3);
    rt.r[1] = 0x40;
    rt.r[2] = abi.read32(0x0804E420);
    rt.r[3] = abi.read32(0x0804E424);
    if (!hw.drawDispatchCall(0x0804E38D)) return;
    const tbl = abi.read32(0x0804E428);
    const idx = abi.read8(abi.read32(0x0804E42C) +% 0x20);
    if ((abi.read8((idx << 2) +% tbl +% 3) >> 5) != 0) {
        const st1 = abi.read32(ptr_addr);
        if (abi.read8(st1 +% 0x78) == 0) {
            rt.r[0] = rt.sext16(abi.read16(st1 +% 0x2A) +% 0xCB);
            rt.r[1] = 0x20;
            rt.r[2] = abi.read32(0x0804E430);
            rt.r[3] = abi.read32(0x0804E434);
            if (!hw.drawDispatchCall(0x0804E3BF)) return;
        }
    }
    rt.r[0] = rt.sext16((abi.read16(abi.read32(ptr_addr) +% 0x2A) +% 0xC2) | (0x80 << 5));
    rt.r[1] = 0x20;
    rt.r[2] = abi.read32(0x0804E438);
    rt.r[3] = abi.read32(0x0804E43C);
    if (!hw.drawDispatchCall(0x0804E3DD)) return;
    rt.r[0] = rt.sext16(abi.read16(abi.read32(ptr_addr) +% 0x2A) +% 0x90);
    rt.r[1] = 0x38;
    rt.r[2] = abi.read32(0x0804E440);
    rt.r[3] = 0x95;
    if (!hw.drawDispatchCall(0x0804E3F1)) return;
    rt.r[0] = rt.sext16(abi.read16(abi.read32(ptr_addr) +% 0x2A) +% 0x90);
    rt.r[1] = 0x87 << 3;
    rt.r[2] = abi.read32(0x0804E444);
    rt.r[3] = 0x90 << 8;
    if (!hw.drawDispatchCall(0x0804E409)) return;
    const st7 = abi.read32(ptr_addr);
    const mode = abi.read8(st7 +% 0x78) >> 5;
    if (mode == 1) {
        rt.r[0] = abi.read8(st7 +% 0x4B);
        if (!abi.call(uiDlgResultMenuStep94Abi, 0x0804E453)) return;
        rt.r[1] = abi.read32(0x0804E4A0);
        if (!hw.syncDisplayRegCall(0x0804E459)) return;
        if (!abi.call(hw.clearPaletteDirtyFlags, 0x0804E45D)) return;
        rt.r[0] = abi.read8(abi.read32(ptr_addr) +% 0x4B);
        if (!abi.call(co.coUnitPalettePtrAbi, 0x0804E467)) return;
        rt.r[1] = 0x18;
        rt.r[2] = 0x1;
        rt.r[3] = 0x1;
        if (!abi.call(proc.bgShadowStateClearAbi, 0x0804E471)) return;
        const p78 = abi.read32(ptr_addr) +% 0x78;
        abi.write8(p78, @truncate(abi.read8(p78) +% 0x20));
    } else if (mode != 2) {
        abi.retLr();
        return;
    }
    if (!abi.call(proc.shadowPaletteFlushAllAbi, 0x0804E47F)) return;
    const p2 = abi.read32(0x0804E4A4);
    const p78_a = abi.read32(p2) +% 0x78;
    abi.write8(p78_a, @truncate(abi.read8(p78_a) +% 0x1));
    const p78_b = abi.read32(p2) +% 0x78;
    const v78_b = abi.read8(p78_b);
    if (v78_b == 0) abi.write8(p78_b, @truncate(v78_b +% 0x20));
    abi.retLr();
}

pub fn uiDlgResultMenuStep106Abi() callconv(.c) void {
    if (!abi.enter(0x0804E57C)) return;
    const idx: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(0x0804E5AC))));
    const slot = @as(u32, @bitCast(idx *% 96)) +% abi.read32(0x0804E5B0);
    var ret: u32 = 0;
    if (rt.sext16(abi.read16(slot +% 0x22)) != 0) {
        if (abi.read16(slot +% 0x20) == 0x3C) {
            rt.r[0] = 0xDE;
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804E635)) return;
            rt.r[0] = abi.read32(0x0804E64C);
            rt.r[1] = 0x0;
            if (!proc.spawnProcCall(0x0804E63D)) return;
            ret = 1;
        }
        abi.write16(slot +% 0x20, @truncate(abi.read16(slot +% 0x20) +% 1));
        rt.r[0] = ret;
        abi.retLr();
        return;
    }
    const v1e: i32 = @bitCast(rt.sext16(abi.read16(slot +% 0x1E)));
    if (v1e == 0xF) {
        abi.write8(abi.read32(abi.read32(0x0804E618)) +% 0x4C, 0);
    }
    if (v1e == 0xF or v1e == 0x1E or v1e == 0x2D) {
        rt.r[0] = abi.read32(0x0804E61C);
        rt.r[1] = 0x0;
        if (!proc.spawnProcCall(0x0804E5CB)) return;
        const p18 = abi.read32(0x0804E618);
        const p4c = abi.read32(p18) +% 0x4C;
        const v4c = (abi.read8(p4c) +% 1) & 0xFF;
        abi.write8(p4c, @truncate(v4c));
        const v48 = abi.read8(abi.read32(p18) +% 0x48);
        const tbl = abi.read32(0x0804E620);
        const p20 = abi.read32(0x0804E624) +% 0x20;
        const bit1 = (@as(u32, abi.read8((abi.read8(p20) << 2) +% tbl +% 3)) << 30) >> 31;
        if (v4c == (v48 -% bit1)) {
            abi.write16(slot +% 0x22, @truncate(abi.read16(slot +% 0x22) +% 1));
            const flag2 = abi.read8((abi.read8(p20) << 2) +% tbl +% 3);
            if (@as(i32, @bitCast(@as(u32, flag2) << 30)) >= 0) ret = 1;
        }
    }
    abi.write16(slot +% 0x1E, @truncate(abi.read16(slot +% 0x1E) +% 1));
    rt.r[0] = ret;
    abi.retLr();
}

pub fn uiDlgResultMenuStep113Abi() callconv(.c) void {
    if (!abi.enter(0x0804EE80)) return;
    const ptr_addr = abi.read32(0x0804EEA8);
    const st0 = abi.read32(ptr_addr);
    const delta: u8 = if (abi.read8(st0 +% 0x79) != 0xFF or abi.read8(st0 +% 0x4A) != 0) 6 else 1;
    abi.write8(st0 +% 0x33, @truncate(abi.read8(st0 +% 0x33) +% delta));
    const st1 = abi.read32(ptr_addr);
    var v33: u32 = abi.read8(st1 +% 0x33);
    if (v33 > 0x77) v33 = 0x77;
    const scale = v33 +% 1;
    rt.r[0] = rt.sext16(abi.read16(st1 +% 0x34)) *% scale;
    rt.r[1] = 0x78;
    if (!math.divSigned32Call(0x0804EED3)) return;
    const dx = (rt.r[0] << 16) >> 16;
    if ((abi.read8(st1 +% 0x32) & 0x4) != 0) {
        abi.write16(abi.read32(0x0804EF50), @truncate(abi.read16(st1 +% 0x40) -% dx));
    }
    const st2 = abi.read32(ptr_addr);
    const f_b = abi.read8(st2 +% 0x32);
    if ((f_b & 0x8) != 0) {
        abi.write16(abi.read32(0x0804EF50), @truncate(abi.read16(st2 +% 0x40) +% dx));
    }
    rt.r[0] = rt.sext16(abi.read16(st2 +% 0x36)) *% scale;
    rt.r[1] = 0x78;
    if (!math.divSigned32Call(0x0804EF1B)) return;
    const dy = (rt.r[0] << 16) >> 16;
    if ((f_b & 0x1) != 0) {
        abi.write16(abi.read32(0x0804EF54), @truncate(abi.read16(st2 +% 0x42) -% dy));
    }
    if ((f_b & 0x2) != 0) {
        abi.write16(abi.read32(0x0804EF54), @truncate(abi.read16(st2 +% 0x42) +% dy));
    }
    abi.retLr();
}

fn runStep117Loop(y_off_init: u32) bool {
    const x_off = ((-%@as(u32, abi.read16(abi.read32(0x0804F10C)))) << 16) >> 16;
    const p1 = ((@as(u32, abi.read8(abi.read32(0x0804F110))) -% 1) << 16) >> 16;
    const ptr_addr = abi.read32(0x0804F114);
    const st = abi.read32(ptr_addr);
    const idx_a = abi.read8(st +% 0x5A +% p1);
    const idx_b = if (abi.read8(st +% 0x79) == 0xFF)
        abi.read8(st +% 0x5A +% (p1 +% 1))
    else
        abi.read8(st +% 0x79 +% rt.sext16(abi.read16(st +% 0x1E)));
    if (abi.read8(st +% 0x45) == 0) return true;

    const tbl = abi.read32(0x0804F1D4);
    const ptr_a = tbl +% (@as(u32, idx_a) << 2);
    const ptr_b = tbl +% (@as(u32, idx_b) << 2);
    const x_mask = abi.read32(0x0804F1D8);
    const draw_r2 = abi.read32(0x0804F1DC);
    const draw_r3 = abi.read32(0x0804F1E0);
    const count_ptr = abi.read32(0x0804F1E4);

    var step: u32 = 0;
    while (true) {
        step = (step +% 1) & 0xFFFF;
        rt.r[0] = abi.read16(ptr_b +% 0x0);
        rt.r[1] = 0x6;
        if (!math.divUnsigned32Call(0x0804F14D)) return false;
        const q_b0 = rt.r[0] & 0xFFFF;

        const r6_orig = abi.read16(ptr_a +% 0x0);
        rt.r[0] = r6_orig;
        rt.r[1] = 0x6;
        if (!math.divUnsigned32Call(0x0804F15F)) return false;
        const q_a0 = rt.r[0] & 0xFFFF;

        const x_val = ((r6_orig +% step *% ((q_b0 -% q_a0) & 0xFFFF)) & 0xFFFF) +% y_off_init;

        rt.r[0] = abi.read16(ptr_b +% 0x2);
        rt.r[1] = 0x6;
        if (!math.divUnsigned32Call(0x0804F177)) return false;
        const q_b1 = rt.r[0] & 0xFFFF;

        const r4_orig = abi.read16(ptr_a +% 0x2);
        rt.r[0] = r4_orig;
        rt.r[1] = 0x6;
        if (!math.divUnsigned32Call(0x0804F189)) return false;
        const q_a1 = rt.r[0] & 0xFFFF;

        const y_base = (r4_orig +% step *% ((q_b1 -% q_a1) & 0xFFFF) +% 0xA) & 0xFFFF;
        rt.r[0] = x_val & x_mask;
        rt.r[1] = (y_base +% x_off) & 0xFF;
        rt.r[2] = draw_r2;
        rt.r[3] = draw_r3;
        if (!hw.drawDispatchCall(0x0804F1B7)) return false;

        if (step >= abi.read8(abi.read32(count_ptr) +% 0x45)) break;
    }
    return true;
}

pub fn uiDlgResultMenuStep117Abi() callconv(.c) void {
    if (!abi.enter(0x0804F0BC)) return;
    const y_off_init = ((-%@as(u32, abi.read16(abi.read32(0x0804F108)))) << 16) >> 16;
    if (!runStep117Loop(y_off_init)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep118Abi() callconv(.c) void {
    if (!abi.enter(0x0804F0D0)) return;
    if (!runStep117Loop(rt.r[0] >> 16)) return;
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiDlgResultMenuStep120Abi() callconv(.c) void {
    if (!abi.enter(0x0804F22C)) return;
    const ptr_addr = abi.read32(0x0804F260);
    const limit: u32 = if (abi.read8(abi.read32(ptr_addr) +% 0x4A) == 0) 1 else 6;
    var i: u32 = 0;
    while (i < limit) : (i = (i +% 1) & 0xFFFF) {
        const v44 = abi.read8(abi.read32(ptr_addr) +% 0x44);
        if (v44 == 0) {
            rt.r[0] = abi.read32(0x0804F2BC);
            rt.r[1] = 0x7F;
            if (!proc.spawnProcCall(0x0804F277)) return;
            if (!sound.playSfxCall(0x7C, 0x0804F27D)) return;
            const p45 = abi.read32(ptr_addr) +% 0x45;
            abi.write8(p45, @truncate(abi.read8(p45) +% 1));
        } else if (v44 == 0x1E or v44 == 0x3C or v44 == 0x5A or v44 == 0x78) {
            if (!sound.playSfxCall(0x7C, 0x0804F27D)) return;
            const p45 = abi.read32(ptr_addr) +% 0x45;
            abi.write8(p45, @truncate(abi.read8(p45) +% 1));
        }
        const p44 = abi.read32(ptr_addr) +% 0x44;
        abi.write8(p44, @truncate(abi.read8(p44) +% 1));
    }
    const st_end = abi.read32(ptr_addr);
    if (abi.read8(st_end +% 0x44) >= 0xB4) {
        abi.write8(st_end +% 0x46, 0x2);
        rt.r[0] = abi.read8(abi.read32(0x0804F2C0));
        if (!proc.clearProcSlotCall(0x0804F2B5)) return;
    }
    abi.retLr();
}

fn step131NextCoord(cur_raw: u32, bias: u32) u32 {
    const cur: i32 = @bitCast(rt.asrConst(cur_raw << 16, 16));
    const sbias: i32 = @bitCast(bias);
    const half = @divTrunc(cur +% sbias, 2);
    const next_u16 = (@as(u32, @bitCast(cur -% half)) << 16) >> 16;
    const check = @divTrunc(@as(i32, @bitCast(rt.asrConst(next_u16 << 16, 16))) +% sbias, 2);
    return if (check == 0) 0x100 else next_u16;
}

pub fn uiDlgResultMenuStep131Abi() callconv(.c) void {
    if (!abi.enter(0x0804F968)) return;
    const slot_ptr = abi.read32(0x0804FA08);
    const bias = abi.read32(0x0804FA0C);
    rt.r[0] = rt.sext16(abi.read16(slot_ptr));
    if (!abi.call(proc.procAnimPosXSetAbi, 0x0804F975)) return;
    const next_x = step131NextCoord(rt.r[0], bias);
    rt.r[0] = rt.sext16(abi.read16(slot_ptr));
    rt.r[1] = rt.asrConst(next_x << 16, 16);
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0804F9A7)) return;

    rt.r[0] = rt.sext16(abi.read16(slot_ptr));
    if (!abi.call(proc.procAnimPosYSetAbi, 0x0804F9AF)) return;
    const next_y = step131NextCoord(rt.r[0], bias);
    rt.r[0] = rt.sext16(abi.read16(slot_ptr));
    rt.r[1] = rt.asrConst(next_y << 16, 16);
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0804F9E1)) return;

    if (next_y == 0x100) {
        rt.r[0] = rt.sext16(abi.read16(slot_ptr));
        if (!abi.call(sprite_anim.animUnhideOamAbi, 0x0804F9F1)) return;
        rt.r[0] = rt.sext16(abi.read16(slot_ptr));
        rt.r[1] = 0x1;
        if (!abi.call(proc.procAnimFrameSetAbi, 0x0804F9FB)) return;
        rt.r[0] = abi.read8(slot_ptr);
        if (!proc.clearProcSlotCall(0x0804FA01)) return;
    }
    abi.retLr();
}

fn fp256ToS16(v: i32) u32 {
    const adj = if (v < 0) v +% 0xFF else v;
    return rt.asrConst(@as(u32, @bitCast(adj)) << 8, 16);
}

pub fn uiDlgResultMenuStep135Abi() callconv(.c) void {
    if (!abi.enter(0x0804FA60)) return;
    const slot_ptr = abi.read32(0x0804FAF0);
    const anim = rt.sext16(abi.read16(slot_ptr)) *% 96 +% abi.read32(0x0804FAF4);
    if (abi.read8(abi.read32(0x0804FAF8)) <= 3) {
        abi.retLr();
        return;
    }
    const target_x: i32 = @bitCast(((@as(u32, abi.read16(anim +% 0x1C)) << 5) +% 0x18) << 8);
    const cur_x: i32 = @bitCast(abi.read32(anim +% 0x28));
    var diff_x = cur_x -% target_x;
    if (diff_x < 0) diff_x +%= 3;
    const step_x: i32 = @bitCast(rt.asrConst(@bitCast(diff_x), 2));
    abi.write32(anim +% 0x28, @bitCast(cur_x -% step_x));
    if (step_x == 0) abi.write32(anim +% 0x28, @bitCast(target_x));

    if (abi.read8(abi.read32(0x0804FAFC) +% 0x1) == 3) {
        rt.r[0] = rt.sext16(abi.read16(slot_ptr));
        rt.r[1] = fp256ToS16(@bitCast(abi.read32(anim +% 0x28)));
        rt.r[2] = fp256ToS16(@bitCast(abi.read32(anim +% 0x2C)));
        if (!sprite_anim.updateSpriteAnimCall(0x0804FB27)) return;
        if (step_x == 0) {
            rt.r[0] = abi.read8(slot_ptr);
            if (!proc.clearProcSlotCall(0x0804FB31)) return;
        }
        abi.retLr();
        return;
    }

    const cur_y: i32 = @bitCast(abi.read32(anim +% 0x2C));
    const bias_y: i32 = @bitCast(abi.read32(0x0804FB00));
    var sum_y = cur_y +% bias_y;
    if (sum_y < 0) sum_y +%= 3;
    const step_y: i32 = @bitCast(rt.asrConst(@bitCast(sum_y), 2));
    abi.write32(anim +% 0x2C, @bitCast(cur_y -% step_y));
    if (step_y == 0) abi.write32(anim +% 0x2C, 0x98 << 6);

    rt.r[0] = rt.sext16(abi.read16(slot_ptr));
    rt.r[1] = fp256ToS16(@bitCast(abi.read32(anim +% 0x28)));
    rt.r[2] = fp256ToS16(@bitCast(abi.read32(anim +% 0x2C)));
    if (!sprite_anim.updateSpriteAnimCall(0x0804FAE1)) return;
    if (step_x == 0 and step_y == 0) {
        rt.r[0] = abi.read8(slot_ptr);
        if (!proc.clearProcSlotCall(0x0804FAEF)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep137Abi() callconv(.c) void {
    if (!abi.enter(0x0804FB88)) return;
    const slot_ptr = abi.read32(0x0804FC2C);
    const anim = rt.sext16(abi.read16(slot_ptr)) *% 96 +% abi.read32(0x0804FC30);
    const cur_y: i32 = @bitCast(abi.read32(anim +% 0x2C));
    const bias: i32 = @bitCast(abi.read32(0x0804FC34));
    var sum_y = cur_y +% bias;
    if (sum_y < 0) sum_y +%= 3;
    const step_y: i32 = @bitCast(rt.asrConst(@bitCast(sum_y), 2));
    if (step_y != 0) {
        const next_y = cur_y -% step_y;
        abi.write32(anim +% 0x2C, @bitCast(next_y));
        rt.r[0] = rt.sext16(abi.read16(slot_ptr));
        rt.r[1] = fp256ToS16(@bitCast(abi.read32(anim +% 0x28)));
        rt.r[2] = fp256ToS16(next_y);
        if (!sprite_anim.updateSpriteAnimCall(0x0804FBD3)) return;
    }
    if (abi.read8(abi.read32(abi.read32(0x0804FC38)) +% 0x40) != 0) {
        const cur_x: i32 = @bitCast(abi.read32(anim +% 0x28));
        const step_x = @divTrunc(cur_x, 2);
        const next_x = cur_x -% step_x;
        abi.write32(anim +% 0x28, @bitCast(next_x));
        const r30 = abi.read32(anim +% 0x30) +% 2;
        abi.write32(anim +% 0x30, r30);
        const vx = if (next_x < 0) next_x +% 0xFF else next_x;
        const x_out = (rt.asrConst(@bitCast(vx), 8) -% r30) & abi.read32(0x0804FC3C);
        rt.r[0] = rt.sext16(abi.read16(slot_ptr));
        rt.r[1] = x_out;
        rt.r[2] = fp256ToS16(@bitCast(abi.read32(anim +% 0x2C)));
        if (!sprite_anim.updateSpriteAnimCall(0x0804FC1B)) return;
        if (step_x == 0) {
            rt.r[0] = abi.read8(slot_ptr);
            if (!proc.clearProcSlotCall(0x0804FC25)) return;
        }
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep5Abi() callconv(.c) void {
    if (!abi.enter(0x08048588)) return;
    const ptr_addr = abi.read32(0x08048628);
    const st0 = abi.read32(ptr_addr);
    if (abi.read8(st0 +% 0x62) != 0) {
        rt.r[0] = (abi.read8(st0 +% 0x1E) +% (rt.sext16(abi.read16(st0 +% 0x20)) *% 15)) & 0xFF;
        if (!abi.call(screens.uiScreenTailHelperStubAbi, 0x080485AF)) return;
        const r5_val = rt.r[0] & 0xFF;
        const st1 = abi.read32(ptr_addr);
        if (@as(i32, @bitCast(rt.sext16(abi.read16(st1 +% 0x22)))) >= 0x78) {
            abi.write16(st1 +% 0x22, 0x0);
        }
        const st2 = abi.read32(ptr_addr);
        var v22: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x22)));
        if (v22 < 0) v22 +%= 3;
        const r4_a = (@as(u32, @bitCast(rt.asrConst(@bitCast(v22), 2))) & 0xF) << 1;
        rt.r[0] = r4_a +% abi.read32(0x0804862C);
        rt.r[1] = abi.read32(0x08048630);
        rt.r[2] = 0x2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080485E1)) return;
        if (r5_val == 0x40 or r5_val == 0x24 or r5_val == 0x25 or r5_val == 0x23) {
            const pal_idx: u32 = switch (r5_val) {
                0x40 => 0x0,
                0x24 => 0x1,
                0x25 => 0x2,
                else => 0x3,
            };
            rt.r[0] = r4_a +% abi.read32(0x08048634);
            rt.r[1] = ((pal_idx +% 0x10) << 5) +% 0xC;
            rt.r[2] = 0x2;
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08048615)) return;
        }
        const st3 = abi.read32(ptr_addr);
        const v24 = abi.read16(st3 +% 0x24);
        if (rt.sext16(v24) != 0) {
            abi.write16(st3 +% 0x24, @truncate(v24 -% 1));
        } else {
            abi.write16(st3 +% 0x22, @truncate(abi.read16(st3 +% 0x22) +% 1));
        }

        const p94 = abi.read32(0x08048694);
        const st4 = abi.read32(p94);
        if (@as(i32, @bitCast(rt.sext16(abi.read16(st4 +% 0x26)))) >= 0x78) {
            abi.write16(st4 +% 0x26, 0x0);
        }
        const st5 = abi.read32(p94);
        var v26: i32 = @bitCast(rt.sext16(abi.read16(st5 +% 0x26)));
        if (v26 < 0) v26 +%= 3;
        const r4_b = (@as(u32, @bitCast(rt.asrConst(@bitCast(v26), 2))) & 0xF) << 1;
        const v65: i32 = @as(i32, abi.read8(st5 +% 0x65));
        const v60: i32 = @as(i32, abi.read8(st5 +% 0x60)) -% 2;
        const v5d: i32 = @as(i32, abi.read8(st5 +% 0x5D));
        const v5f: i32 = @as(i32, abi.read8(st5 +% 0x5F)) -% 1;
        if (v65 > v60 or v5d <= v5f) {
            rt.r[0] = r4_b +% abi.read32(0x08048698);
            rt.r[1] = abi.read32(0x0804869C);
            rt.r[2] = 0x2;
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08048693)) return;
        } else {
            rt.r[0] = r4_b +% abi.read32(0x080486C0);
            rt.r[1] = abi.read32(0x080486C4);
            rt.r[2] = 0x2;
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080486AD)) return;
        }

        const st6 = abi.read32(abi.read32(0x080486C8));
        const v28 = abi.read16(st6 +% 0x28);
        if (rt.sext16(v28) != 0) {
            abi.write16(st6 +% 0x28, @truncate(v28 -% 1));
        } else {
            abi.write16(st6 +% 0x26, @truncate(abi.read16(st6 +% 0x26) +% 1));
        }

        if (r5_val < 0x23 or (r5_val > 0x25 and r5_val != 0x40)) {
            const st7 = abi.read32(abi.read32(0x08048778));
            const x_off = abi.read16(abi.read32(0x0804877C));
            const mask = abi.read32(0x08048780);
            rt.r[0] = (abi.read8(rt.sext16(abi.read16(st7 +% 0x1E)) +% abi.read32(0x08048774)) +% 0x30 -% x_off) & mask;
            rt.r[1] = abi.read8(rt.sext16(abi.read16(st7 +% 0x20)) +% abi.read32(0x08048784)) +% 0x30;
            rt.r[2] = abi.read32(0x08048788);
            rt.r[3] = abi.read32(0x0804878C);
            if (!hw.drawDispatchCall(0x0804870F)) return;
        }

        const st8 = abi.read32(abi.read32(0x08048778));
        const v65_b = abi.read8(st8 +% 0x65);
        const lim_60: i32 = @as(i32, abi.read8(st8 +% 0x60)) -% 8;
        const r1_41: u32 = if (@as(i32, v65_b) > lim_60) (@as(u32, @bitCast(lim_60)) << 16) >> 16 else v65_b;
        rt.r[0] = (r1_41 +% (@as(u32, abi.read8(st8 +% 0x61)) << 3) -% abi.read16(abi.read32(0x0804877C))) & abi.read32(0x08048780);
        rt.r[1] = 0x20;
        rt.r[2] = abi.read32(0x08048790);
        rt.r[3] = abi.read32(0x08048794);
        if (!hw.drawDispatchCall(0x08048747)) return;
    }

    const st9 = abi.read32(abi.read32(0x08048778));
    rt.r[0] = ((@as(u32, abi.read8(st9 +% 0x61)) << 3) -% (abi.read16(abi.read32(0x0804877C)) +% 4)) & abi.read32(0x08048780);
    rt.r[1] = 0x8;
    rt.r[2] = abi.read32(0x08048798);
    rt.r[3] = abi.read32(0x0804879C);
    if (!hw.drawDispatchCall(0x08048769)) return;
    if (!abi.call(state_mod.loop.animateTitleBannerTiles, 0x0804876D)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep27Abi() callconv(.c) void {
    if (!abi.enter(0x08049310)) return;
    const anim = rt.sext16(abi.read16(abi.read32(0x08049344))) *% 96 +% abi.read32(0x08049348);
    const ptr_9 = abi.read32(0x0804934C);
    const st2 = abi.read32(ptr_9);
    const v12: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x12)));
    if (abi.read16(st2 +% 0x8) != 0) {
        if (v12 > -100) abi.write16(st2 +% 0x12, @truncate(@as(u32, @bitCast(v12 -% 3))));
    } else {
        if (v12 < 100) abi.write16(st2 +% 0x12, @truncate(@as(u32, @bitCast(v12 +% 5))));
    }

    const st4 = abi.read32(ptr_9);
    rt.r[0] = rt.sext16(abi.read16(abi.read32(0x080493D4)));
    rt.r[1] = (rt.sext16(abi.read16(st4 +% 0xA)) +% rt.sext16(abi.read16(st4 +% 0x12))) & abi.read32(0x080493D0);
    rt.r[2] = rt.sext16(abi.read16(st4 +% 0xC));
    if (!sprite_anim.updateSpriteAnimCall(0x08049385)) return;

    const st7 = abi.read32(ptr_9);
    abi.write16(st7 +% 0xE, @truncate(abi.read16(st7 +% 0xE) -% 1));
    rt.r[0] = rt.sext16(abi.read16(st7 +% 0xE));
    rt.r[1] = 0x28;
    if (!math.divSigned32Call(0x08049399)) return;
    var r5_val: i32 = @bitCast(rt.asrConst(rt.r[0] << 16, 16));
    if (r5_val <= 0) {
        abi.write16(st7 +% 0xE, 0x1);
        r5_val = 1;
    }

    abi.write16(anim +% 0x20, @truncate(0 -% abi.read16(anim +% 0x1E)));
    rt.r[0] = rt.sext16(abi.read16(abi.read32(0x080493D4)));
    if (!abi.call(proc.procAnimPosYSetAbi, 0x080493B5)) return;
    var r4_val: i16 = @truncate(@as(i32, @bitCast(rt.asrConst(rt.r[0] << 16, 16))));

    const st11 = abi.read32(ptr_9);
    const v10 = abi.read16(st11 +% 0x10);
    switch (v10 & 3) {
        1 => {
            r4_val -%= @truncate(r5_val);
            const lim: i16 = @bitCast(abi.read16(anim +% 0x20));
            if (r4_val < lim) r4_val = lim;
            if (r4_val == lim) abi.write16(st11 +% 0x10, @truncate(v10 +% 1));
        },
        0 => {
            r4_val -%= @truncate(r5_val);
            if (r4_val < 0) {
                rt.r[0] = abi.read16(st11 +% 0x4);
                rt.r[1] = abi.read16(st11 +% 0x6);
                rt.r[2] = 0x1;
                if (!abi.call(uiDlgResultMenuStep31Abi, 0x080493FF)) return;
                const st30 = abi.read32(ptr_9);
                abi.write16(st30 +% 0x10, @truncate(abi.read16(st30 +% 0x10) +% 1));
            }
        },
        2 => {
            r4_val +%= @truncate(r5_val);
            if (r4_val > 0) {
                rt.r[0] = abi.read16(st11 +% 0x4);
                rt.r[1] = abi.read16(st11 +% 0x6);
                rt.r[2] = 0x2;
                if (!abi.call(uiDlgResultMenuStep31Abi, 0x0804943B)) return;
                const st32 = abi.read32(ptr_9);
                abi.write16(st32 +% 0x10, @truncate(abi.read16(st32 +% 0x10) +% 1));
            }
        },
        else => {
            r4_val +%= @truncate(r5_val);
            const lim: i16 = @bitCast(abi.read16(anim +% 0x1E));
            if (r4_val > lim) r4_val = lim;
            if (r4_val == lim) abi.write16(st11 +% 0x10, @truncate(v10 +% 1));
        },
    }

    const v1e: i16 = @bitCast(abi.read16(anim +% 0x1E) +% 2);
    if (v1e <= 0x100) abi.write16(anim +% 0x1E, @bitCast(v1e));

    const p4ac = abi.read32(0x080494AC);
    rt.r[0] = rt.sext16(abi.read16(p4ac));
    rt.r[1] = @bitCast(@as(i32, r4_val));
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0804948F)) return;
    if (abi.read16(abi.read32(abi.read32(0x080494B0)) +% 0x10) == 0x28) {
        rt.r[0] = abi.read8(p4ac);
        if (!proc.clearProcSlotCall(0x0804949F)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep49Abi() callconv(.c) void {
    if (!abi.enter(0x0804A778)) return;
    rt.r[13] -%= 0x4;
    rt.r[0] = abi.read32(0x0804A7F4);
    if (!abi.call(state_mod.init.stateSetActiveSceneCallbackAbi, 0x0804A783)) return;
    rt.r[0] = abi.read32(0x0804A7F8);
    if (!abi.call(state_mod.loop.setVBlankCallback, 0x0804A789)) return;
    rt.r[0] = abi.read32(0x0804A7FC);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0804A78F)) return;

    const st2 = abi.read32(abi.read32(0x0804A800));
    abi.write8(st2 +% 0x2C, 0x0);
    abi.write8(st2 +% 0x2A, 0x0);
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x0804A7A3)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x0804A7A7)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x0804A7AB)) return;
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804A7AF)) return;
    rt.r[0] = 0x0;
    if (!unit.records.lookupUnitRecordCall(0x0804A7B5)) return;
    rt.r[0] = 0x0;
    rt.r[1] = 0x0;
    rt.r[2] = 0x0;
    if (!abi.call(uiDlgDmaPaletteUpload12Abi, 0x0804A7BF)) return;
    rt.r[0] = 0x0;
    if (!abi.call(uiDlgResultMenuStep48Abi, 0x0804A7C5)) return;
    if (!abi.call(uiDlgResultMenuStep38Abi, 0x0804A7C9)) return;

    const v804 = abi.read8(abi.read32(0x0804A804));
    if (v804 == 0) {
        rt.r[0] = 0x6;
        rt.r[1] = 0x0;
        rt.r[2] = 0x4;
        rt.r[3] = 0x1;
        if (!abi.call(uiDlgResultMenuStep32Abi, 0x0804A81D)) return;
    } else {
        const idx = abi.read8(abi.read32(0x0804A80C) +% (v804 -% 1));
        rt.r[0] = abi.read8(abi.read32(0x0804A808) +% (@as(u32, idx) *% 12) +% 0xA);
        rt.r[1] = 0x0;
        rt.r[2] = 0x4;
        rt.r[3] = 0x0;
        if (!abi.call(uiDlgResultMenuStep32Abi, 0x0804A7F1)) return;
    }

    rt.r[0] = 0x0;
    rt.r[1] = 0x28;
    if (!abi.call(uiDlgBgTileSetup9Abi, 0x0804A825)) return;
    rt.r[0] = 0x0;
    if (!abi.call(co.coUnitPalettePtrAbi, 0x0804A82B)) return;
    rt.r[1] = 0xA8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804A835)) return;

    const r4_a = abi.read32(0x0804A904);
    const r5_a = 0x80 << 1;
    rt.r[0] = r4_a;
    rt.r[1] = abi.read32(0x0804A908);
    rt.r[2] = r5_a;
    if (!dma.copyAutoAbiCall(0x0804A845)) return;
    rt.r[0] = r4_a;
    rt.r[1] = abi.read32(0x0804A90C);
    rt.r[2] = r5_a;
    if (!dma.copyAutoAbiCall(0x0804A84F)) return;
    rt.r[0] = abi.read32(0x0804A910);
    rt.r[1] = abi.read32(0x0804A914);
    rt.r[2] = 0x20;
    if (!dma.copyAutoAbiCall(0x0804A859)) return;

    const r4_b = abi.read32(0x0804A918);
    abi.write32(rt.r[13] +% 0x0, 0x81 << 7);
    rt.r[0] = r4_b;
    rt.r[1] = abi.read32(0x0804A91C);
    rt.r[2] = 0x0;
    rt.r[3] = 0x1;
    if (!hw.copyTileRectCall(0x0804A86D)) return;
    abi.write32(rt.r[13] +% 0x0, abi.read32(0x0804A924));
    rt.r[0] = r4_b;
    rt.r[1] = abi.read32(0x0804A920);
    rt.r[2] = 0x1;
    rt.r[3] = 0xD;
    if (!hw.copyTileRectCall(0x0804A87D)) return;

    rt.r[0] = abi.read32(0x0804A928);
    rt.r[1] = 0x80;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804A887)) return;
    const r4_c = abi.read32(0x0804A92C);
    rt.r[0] = r4_c;
    rt.r[1] = 0xF0 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804A895)) return;
    rt.r[0] = r4_c;
    rt.r[1] = 0xF8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804A8A1)) return;
    rt.r[0] = abi.read32(0x0804A930);
    rt.r[1] = abi.read32(0x0804A934);
    if (!hw.syncDisplayRegCall(0x0804A8A9)) return;
    rt.r[0] = (@as(u32, abi.read8(abi.read32(0x0804A938) +% (0x94 << 1))) << 5) +% r4_c;
    rt.r[1] = 0xE8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804A8C1)) return;
    rt.r[0] = r4_c;
    rt.r[1] = 0x90 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804A8CD)) return;
    rt.r[0] = abi.read32(0x0804A93C);
    rt.r[1] = abi.read32(0x0804A940);
    rt.r[2] = 0x80;
    if (!dma.copyAutoAbiCall(0x0804A8D7)) return;
    rt.r[0] = abi.read32(0x0804A944);
    rt.r[1] = 0x60;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804A8E1)) return;
    rt.r[0] = abi.read32(0x0804A948);
    rt.r[1] = 0x0;
    if (!proc.spawnProcCall(0x0804A8E9)) return;
    if (!hw.markDisplayDirtyCall(0x0804A8ED)) return;
    if (!hw.markBgDirtyCall(0x0804A8F1)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804A8F5)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0804A8F9)) return;
    if (!abi.call(screens.uiApplyBlendPreset4618Abi, 0x0804A8FD)) return;
    rt.r[13] +%= 0x4;
    abi.retLr();
}

pub fn uiDlgResultMenuStep57Abi() callconv(.c) void {
    if (!abi.enter(0x0804B554)) return;
    const anim = rt.sext16(abi.read16(abi.read32(0x0804B578))) *% 96 +% abi.read32(0x0804B57C);
    const v1e: i32 = @bitCast(rt.sext16(abi.read16(anim +% 0x1E)));
    switch (v1e) {
        0x3C => {
            const p2 = abi.read32(0x0804B5E8);
            const p3 = abi.read32(0x0804B5EC);
            if ((abi.read16(p2) | abi.read16(p3)) != 0) {
                var v2: i16 = @bitCast(abi.read16(p2) +% 7);
                if (v2 >= 0) v2 = 0;
                abi.write16(p2, @bitCast(v2));
                var v3: i16 = @bitCast(abi.read16(p3) -% 7);
                if (v3 <= 0) v3 = 0;
                abi.write16(p3, @bitCast(v3));
                if ((@as(u16, @bitCast(v2)) | @as(u16, @bitCast(v3))) == 0) {
                    const st36 = abi.read32(abi.read32(0x0804B5F0));
                    const v_f4 = abi.read32(0x0804B5F4);
                    abi.write16(st36 +% 0x2C, @truncate(v_f4));
                    abi.write16(st36 +% 0x2A, @truncate(v_f4));
                    abi.write16(st36 +% 0x30, 0x12);
                    abi.write16(st36 +% 0x2E, 0x12);
                    abi.write8(st36 +% 0x32, 0x0);
                    if (!sound.playSfxCall(0x78, 0x0804B5E5)) return;
                    abi.write16(anim +% 0x1E, @truncate(abi.read16(anim +% 0x1E) +% 1));
                }
            }
            rt.r[0] = abi.read32(0x0804B728);
            if (!abi.call(hw.resetWindowAndBlendShadowAbi, 0x0804B723)) return;
        },
        0x3D => {
            const ptr_69c = abi.read32(0x0804B69C);
            const st2 = abi.read32(ptr_69c);
            if ((abi.read8(st2 +% 0x32) & 1) == 0) {
                const p6a0 = abi.read32(0x0804B6A0);
                const t_a: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x2A)));
                const v_a = @divTrunc(@as(i32, @as(i16, @bitCast(abi.read16(p6a0)))) +% t_a, 2);
                abi.write16(p6a0, @truncate(@as(u32, @bitCast(v_a))));
                if (@divTrunc(@as(i32, @as(i16, @bitCast(abi.read16(p6a0)))) -% t_a, 2) == 0) abi.write16(p6a0, 0x0);

                const p6a4 = abi.read32(0x0804B6A4);
                const t_b: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x2E)));
                const v_b = @divTrunc(@as(i32, @as(i16, @bitCast(abi.read16(p6a4)))) +% t_b, 2);
                abi.write16(p6a4, @truncate(@as(u32, @bitCast(v_b))));
                if (@divTrunc(@as(i32, @as(i16, @bitCast(abi.read16(p6a4)))) -% t_b, 2) == 0) abi.write16(p6a4, 0x0);

                if ((abi.read16(p6a0) | abi.read16(p6a4)) == 0) {
                    const c2c = @divTrunc(@as(i32, @bitCast(rt.sext16(abi.read16(st2 +% 0x2C)))), 2);
                    abi.write16(st2 +% 0x2C, @truncate(@as(u32, @bitCast(c2c))));
                    abi.write16(st2 +% 0x2A, @truncate(@as(u32, @bitCast(c2c))));
                    const c30 = @divTrunc(@as(i32, @bitCast(rt.sext16(abi.read16(st2 +% 0x30)))), 2);
                    abi.write16(st2 +% 0x30, @truncate(@as(u32, @bitCast(c30))));
                    abi.write16(st2 +% 0x2E, @truncate(@as(u32, @bitCast(c30))));
                    abi.write8(st2 +% 0x32, @truncate(abi.read8(st2 +% 0x32) +% 1));
                }
            } else {
                const p6f0 = abi.read32(0x0804B6F0);
                if (abi.read16(st2 +% 0x2A) == abi.read16(p6f0)) abi.write16(p6f0, @truncate(abi.read16(p6f0) +% 1));
                const p6f4 = abi.read32(0x0804B6F4);
                if (abi.read16(st2 +% 0x2E) == abi.read16(p6f4)) abi.write16(p6f4, @truncate(abi.read16(p6f4) -% 1));
                if ((abi.read16(p6f0) | abi.read16(p6f4)) == 0) {
                    abi.write8(st2 +% 0x32, @truncate(abi.read8(st2 +% 0x32) +% 1));
                }
            }
            const st24 = abi.read32(ptr_69c);
            if ((abi.read16(st24 +% 0x2A) | abi.read16(st24 +% 0x2E)) == 0) {
                abi.write16(anim +% 0x1E, @truncate(abi.read16(anim +% 0x1E) +% 1));
            }
            rt.r[0] = abi.read32(0x0804B728);
            if (!abi.call(hw.resetWindowAndBlendShadowAbi, 0x0804B723)) return;
        },
        0x3E => {
            rt.r[0] = abi.read32(0x0804B708);
            if (!abi.call(hw.resetWindowAndBlendShadowAbi, 0x0804B6FF)) return;
            abi.write16(anim +% 0x1E, @truncate(abi.read16(anim +% 0x1E) +% 1));
        },
        else => {
            if (v1e <= 0x3D) abi.write16(anim +% 0x1E, @truncate(@as(u32, @bitCast(v1e +% 1))));
        },
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep58Abi() callconv(.c) void {
    if (!abi.enter(0x0804B77C)) return;
    const sp_entry = rt.r[13];
    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    const a4 = abi.read32(sp_entry +% 0x0) & 0xFFFF;
    const a5 = abi.read32(sp_entry +% 0x4) & 0xFF;
    const a6 = abi.read32(sp_entry +% 0x8) & 0xFFFF;
    rt.r[13] -%= 0x8;

    if (a5 != 0) {
        rt.r[0] = abi.read32(0x0804B800);
        rt.r[1] = (a3 -% 5) & 0xFFFF;
        rt.r[2] = a4;
        rt.r[3] = 0x6;
        abi.write32(rt.r[13] +% 0x0, 0x2);
        abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
        if (!hw.fillTileRectCall(0x0804B7D7)) return;
    }

    if (a2 == 0) {
        if (a5 != 0) {
            rt.r[0] = rt.asrConst(a3 << 16, 16);
            rt.r[1] = rt.asrConst(a4 << 16, 16);
            rt.r[2] = abi.read32(0x0804B800);
            rt.r[3] = 0x0;
            abi.write32(rt.r[13] +% 0x0, a6);
            abi.write32(rt.r[13] +% 0x4, a2);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804B7FD)) return;
        }
        rt.r[13] = sp_entry;
        abi.retLr();
        return;
    }

    if (a2 > 5) {
        var digits: u32 = 0;
        var pow10: u32 = 10;
        while (a2 >= pow10) {
            pow10 = ((pow10 *% 5) << 17) >> 16;
            digits = (digits +% 1) & 0xFFFF;
            if (digits > 9) break;
        }
        const mask = abi.read32(0x0804B918);
        const base_tile = abi.read16(abi.read32(0x0804B914));
        const pal = a1 << 12;

        rt.r[0] = (((a3 -% (digits +% 3)) << 3) -% base_tile) & mask;
        rt.r[1] = rt.asrConst(a4 << 19, 16);
        rt.r[2] = abi.read32(0x0804B910);
        rt.r[3] = (a0 | pal) & 0xFFFF;
        if (!hw.drawDispatchCall(0x0804B8B9)) return;

        rt.r[0] = (((a3 -% (digits +% 1)) << 3) -% base_tile) & mask;
        rt.r[1] = rt.asrConst(((a4 << 3) +% 6) << 16, 16);
        rt.r[2] = abi.read32(0x0804B91C);
        rt.r[3] = ((a0 +% 4) | pal) & 0xFFFF;
        if (!hw.drawDispatchCall(0x0804B8DF)) return;

        if (a5 != 0) {
            rt.r[0] = rt.asrConst(a3 << 16, 16);
            rt.r[1] = rt.asrConst(a4 << 16, 16);
            rt.r[2] = abi.read32(0x0804B920);
            rt.r[3] = a2;
            abi.write32(rt.r[13] +% 0x0, a6);
            abi.write32(rt.r[13] +% 0x4, 0x0);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804B901)) return;
        }
        rt.r[13] = sp_entry;
        abi.retLr();
        return;
    }

    const tile_attr = ((a1 << 12) | a0) & 0xFFFF;
    const y_draw = rt.asrConst(a4 << 19, 16);
    const base_tile = abi.read16(abi.read32(0x0804B850));
    const mask = abi.read32(0x0804B854);
    const draw_r2 = abi.read32(0x0804B858);
    var idx: u32 = 0;
    while (idx < a2) : (idx = (idx +% 1) & 0xFFFF) {
        rt.r[0] = (((a3 -% (a2 -% idx)) << 3) -% base_tile) & mask;
        rt.r[1] = y_draw;
        rt.r[2] = draw_r2;
        rt.r[3] = tile_attr;
        if (!hw.drawDispatchCall(0x0804B845)) return;
    }
    rt.r[13] = sp_entry;
    abi.retLr();
}

pub fn uiDlgResultMenuStep71Abi() callconv(.c) void {
    if (!abi.enter(0x0804C3CC)) return;
    rt.r[13] -%= 0x4;
    const tbl = abi.read32(0x0804C57C);
    const mask = abi.read32(0x0804C58C);
    const st_84 = abi.read32(0x0804C584);
    const p88 = abi.read32(0x0804C588);

    var count1: u32 = 0;
    while (count1 < 4) : (count1 += 1) {
        if (rt.sext8(abi.read8(tbl +% count1)) == @as(u32, 0xFFFFFFFF)) break;
    }
    if (count1 > 0) {
        var r7: u32 = 0;
        while (r7 < count1) : (r7 += 1) {
            const x_raw = (((r7 *% 0x1A) +% (((4 -% count1) << 2) +% 4)) -% abi.read16(abi.read32(0x0804C580))) -% ((count1 *% 5 << 1) -% 0x1E);
            const r5_val = x_raw & 0xFFFF;
            const r6_val = (@as(u32, abi.read16(abi.read32(st_84) +% 0x36)) << 19) >> 16;
            const r4_val = rt.sext8(abi.read8(tbl +% r7));
            rt.r[0] = tbl +% r7;
            if (!abi.call(unit.records.findFirstHumanArmy, 0x0804C443)) return;
            if (r4_val == (rt.r[0] & 0xFF) and abi.read8(p88 +% 0x32) != 0) {
                abi.write32(rt.r[13] +% 0x0, 0x0);
                rt.r[0] = (r5_val -% 8) & mask;
                rt.r[1] = (r6_val -% 8) & 0xFF;
                rt.r[2] = 0xD0;
                rt.r[3] = 0x0;
                if (!abi.call(uiDlgDmaPaletteUpload5Abi, 0x0804C473)) return;
            }
            rt.r[0] = r5_val & mask;
            rt.r[1] = r6_val & 0xFF;
            rt.r[2] = abi.read32(0x0804C590);
            rt.r[3] = (((r7 *% 9) << 2) | ((r7 +% 2) << 12)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x0804C497)) return;
        }
    }

    var count2: u32 = 0;
    while (count2 < 4) : (count2 += 1) {
        if (rt.sext8(abi.read8(tbl +% 4 +% count2)) == @as(u32, 0xFFFFFFFF)) break;
    }
    if (count2 > 0) {
        var r7: u32 = 0;
        while (r7 < count2) : (r7 += 1) {
            const x_raw = ((r7 *% 33) -% (abi.read16(abi.read32(0x0804C594)) -% 0x88)) -% (((count2 *% 3 << 3) -% count2) -% 0x45);
            const r5_val = x_raw & 0xFFFF;
            const r6_val = (@as(u32, abi.read16(abi.read32(st_84) +% 0x38)) << 19) >> 16;
            const r4_val = rt.sext8(abi.read8(tbl +% 4 +% r7));
            rt.r[0] = tbl +% 4 +% r7;
            if (!abi.call(unit.records.findFirstHumanArmy, 0x0804C50B)) return;
            if (r4_val == (rt.r[0] & 0xFF) and abi.read8(p88 +% 0x32) != 0) {
                abi.write32(rt.r[13] +% 0x0, 0x0);
                rt.r[0] = (r5_val -% 8) & mask;
                rt.r[1] = (r6_val -% 8) & 0xFF;
                rt.r[2] = 0xD0;
                rt.r[3] = 0x0;
                if (!abi.call(uiDlgDmaPaletteUpload6Abi, 0x0804C53B)) return;
            }
            rt.r[0] = (r5_val & mask) | (0x80 << 5);
            rt.r[1] = r6_val & 0xFF;
            rt.r[2] = abi.read32(0x0804C598);
            rt.r[3] = (((r7 << 4) +% 0x90) | ((r7 +% 6) << 12)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x0804C565)) return;
        }
    }
    rt.r[13] +%= 0x4;
    abi.retLr();
}

pub fn uiDlgResultMenuStep79Abi() callconv(.c) void {
    if (!abi.enter(0x0804C984)) return;
    rt.r[13] -%= 0x4;
    const p_save = abi.read32(0x0804CB58);
    rt.r[0] = p_save;
    if (!abi.call(campaign.world_map.campaignSaveDataTransformViaR1Abi, 0x0804C995)) return;

    const ptr_5c = abi.read32(0x0804CB5C);
    const st1 = abi.read32(ptr_5c);
    abi.write8(st1 +% 0x30, 0x0);
    abi.write8(st1 +% abi.read32(0x0804CB60), 0x0);
    abi.write8(st1 +% abi.read32(0x0804CB64), 0x0);
    abi.write16(st1 +% abi.read32(0x0804CB68), @truncate(abi.read32(0x0804CB6C)));
    abi.write8(st1 +% abi.read32(0x0804CB70), 0x0);
    rt.r[0] = 0x0;
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0804C9C7)) return;

    rt.r[0] = abi.read32(0x0804CB74);
    const v78 = (abi.read32(abi.read32(0x0804CB78)) << 28) >> 30;
    rt.r[1] = (v78 << 14) +% abi.read32(0x0804CB7C);
    if (!dma.copyVramCheckedCall(0x0804C9DB)) return;

    rt.r[0] = abi.read32(0x0804CB80);
    rt.r[1] = 0xA0 << 1;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804C9E7)) return;
    if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x0804C9EB)) return;

    const st5 = abi.read32(ptr_5c);
    abi.write16(st5 +% 0x20, 0x0);
    abi.write16(st5 +% 0x1E, 0x0);
    const v84 = abi.read32(abi.read32(0x0804CB84) +% 0x10);
    abi.write32(st5 +% 0x2C, v84);
    abi.write32(st5 +% 0x28, v84);
    rt.r[0] = 0x0;
    if (!unit.records.lookupUnitRecordCall(0x0804C9FF)) return;

    if (abi.read8(p_save) != 0xFF) {
        const tbl_88 = abi.read32(0x0804CB88);
        var idx: u32 = 0;
        while (true) {
            const entry = abi.read8(p_save +% idx);
            rt.r[0] = abi.read32((@as(u32, entry) *% 3 << 3) +% tbl_88);
            if (!abi.call(sprite_anim.spriteOamQueueAllocAbi, 0x0804CA1B)) return;
            idx = (idx +% 1) & 0xFFFF;
            if (abi.read8(p_save +% idx) == 0xFF) break;
        }
    }

    const st7 = abi.read32(ptr_5c);
    abi.write8(st7 +% abi.read32(0x0804CB8C), 0x0);
    abi.write8(st7 +% abi.read32(0x0804CB90), 0x0);
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x0804CA3D)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x0804CA41)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x0804CA45)) return;

    const st13 = abi.read32(ptr_5c);
    const diff_1e: u32 = abi.read16(st13 +% 0x1E) -% abi.read16(st13 +% 0x20);
    rt.r[0] = 0x2;
    rt.r[1] = ((diff_1e << 20) +% (@as(u32, 0xA4) << 14)) >> 16;
    if (!abi.call(uiDlgDmaPaletteUpload21Abi, 0x0804CA5D)) return;
    rt.r[0] = 0x4F;
    rt.r[1] = 0x39;
    if (!battle.damage.resolveCombatStateCall(0x0804CA65)) return;

    const v94 = abi.read8(abi.read32(0x0804CB94) +% (0xE6 << 1));
    rt.r[0] = (@as(u32, v94) << 5) +% abi.read32(0x0804CB98);
    rt.r[1] = 0xA0 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804CA7F)) return;
    rt.r[0] = 0x0;
    rt.r[1] = 0x0;
    rt.r[2] = 0x1;
    if (!abi.call(uiDlgDmaPaletteUpload12Abi, 0x0804CA89)) return;

    const pal_9c = abi.read32(0x0804CB9C);
    rt.r[0] = pal_9c;
    rt.r[1] = 0x60;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804CA97)) return;
    rt.r[0] = abi.read32(0x0804CBA0);
    rt.r[1] = 0xA0;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804CAA1)) return;

    const tile_dst = abi.read32(0x0804CBA4);
    const tile_arg = abi.read32(0x0804CBAC);
    abi.write32(rt.r[13] +% 0x0, tile_arg);
    rt.r[0] = tile_dst;
    rt.r[1] = abi.read32(0x0804CBA8);
    rt.r[2] = 0x0;
    rt.r[3] = 0x1;
    if (!hw.copyTileRectCall(0x0804CAB3)) return;
    abi.write32(rt.r[13] +% 0x0, tile_arg);
    rt.r[0] = tile_dst;
    rt.r[1] = abi.read32(0x0804CBB0);
    rt.r[2] = 0x0;
    rt.r[3] = 0x2;
    if (!hw.copyTileRectCall(0x0804CAC1)) return;
    abi.write32(rt.r[13] +% 0x0, tile_arg);
    rt.r[0] = tile_dst;
    rt.r[1] = abi.read32(0x0804CBB4);
    rt.r[2] = 0x9;
    rt.r[3] = 0x2;
    if (!hw.copyTileRectCall(0x0804CACF)) return;
    abi.write32(rt.r[13] +% 0x0, tile_arg);
    rt.r[0] = tile_dst;
    rt.r[1] = abi.read32(0x0804CBB8);
    rt.r[2] = 0x13;
    rt.r[3] = 0xC;
    if (!hw.copyTileRectCall(0x0804CADD)) return;
    abi.write32(rt.r[13] +% 0x0, abi.read32(0x0804CBC4));
    rt.r[0] = abi.read32(0x0804CBBC);
    rt.r[1] = abi.read32(0x0804CBC0);
    rt.r[2] = 0x0;
    rt.r[3] = 0xE;
    if (!hw.copyTileRectCall(0x0804CAED)) return;

    rt.r[0] = 0x3;
    rt.r[1] = 0x0;
    rt.r[2] = 0x5;
    rt.r[3] = 0x0;
    if (!abi.call(uiDlgResultMenuStep32Abi, 0x0804CAF9)) return;
    rt.r[0] = abi.read32(0x0804CBC8);
    rt.r[1] = abi.read32(0x0804CBCC);
    if (!hw.syncDisplayRegCall(0x0804CB01)) return;
    rt.r[0] = abi.read32(0x0804CBD0);
    rt.r[1] = 0xB0 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804CB0D)) return;
    rt.r[0] = abi.read32(0x0804CBD4);
    rt.r[1] = abi.read32(0x0804CBD8);
    if (!hw.syncDisplayRegCall(0x0804CB15)) return;
    rt.r[0] = 0x0;
    rt.r[1] = 0x53;
    rt.r[2] = 0x1;
    if (!abi.call(shop.uiShopCopyVramCheckedAbi, 0x0804CB1F)) return;
    rt.r[0] = pal_9c;
    rt.r[1] = 0xC0 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804CB2B)) return;

    abi.write8(abi.read32(ptr_5c) +% abi.read32(0x0804CBDC), 0x1);
    rt.r[0] = 0x28;
    rt.r[1] = 0x3;
    if (!abi.call(uiDlgDmaPaletteUpload20Abi, 0x0804CB3D)) return;
    if (!hw.markDisplayDirtyCall(0x0804CB41)) return;
    if (!hw.markBgDirtyCall(0x0804CB45)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804CB49)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0804CB4D)) return;
    rt.r[13] +%= 0x4;
    abi.retLr();
}

pub fn uiDlgResultMenuStep100Abi() callconv(.c) void {
    if (!abi.enter(0x0804E0A8)) return;
    const ptr_addr = abi.read32(0x0804E0DC);
    const st = abi.read32(ptr_addr);
    var dirty: u32 = 0;

    if (abi.read8(st +% 0x79) != 0xFF and abi.read8(st +% 0x46) != 2) {
        abi.retLr();
        return;
    }

    const v31 = abi.read8(st +% 0x31);
    switch (v31) {
        1 => {
            if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804E0F9)) return;
            if ((rt.r[0] & 0xFF) == 0) {
                rt.r[0] = abi.read32(0x0804E124);
                rt.r[1] = 0x0;
                if (!proc.spawnProcCall(0x0804E109)) return;
                if (!abi.call(uiDlgCoPortraitSetup6Abi, 0x0804E10D)) return;
                const p59 = abi.read32(ptr_addr) +% 0x59;
                abi.write8(p59, @truncate(abi.read8(p59) +% 1));
                const p31 = abi.read32(ptr_addr) +% 0x31;
                abi.write8(p31, @truncate(abi.read8(p31) +% 1));
            }
        },
        0 => {
            rt.r[0] = abi.read32(0x0804E0F0);
            if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x0804E0ED)) return;
            const p31 = abi.read32(ptr_addr) +% 0x31;
            abi.write8(p31, @truncate(abi.read8(p31) +% 1));
        },
        2 => {
            if (abi.read8(st +% 0x48) > 1 and abi.read16(st +% 0x2C) == 0) {
                if ((abi.read16(abi.read32(abi.read32(0x0804E15C)) +% 0x4) & 0x40) != 0) {
                    const v1e = rt.sext16(abi.read16(st +% 0x1E));
                    if (v1e == 0) {
                        abi.write16(st +% 0x1E, @truncate(abi.read8(st +% 0x48) -% 1));
                        abi.write16(st +% 0x2C, 0x30);
                        abi.write16(st +% 0x2E, @truncate(abi.read16(st +% 0x2E) +% 1));
                    } else {
                        abi.write16(st +% 0x1E, @truncate(v1e -% 1));
                        abi.write16(st +% 0x2C, 0x18);
                        abi.write16(st +% 0x2E, 0x0);
                    }
                    dirty = 1;
                    if (!sound.playSfxCall(0x67, 0x0804E179)) return;
                }
                if ((abi.read16(abi.read32(abi.read32(0x0804E1AC)) +% 0x4) & 0x80) != 0) {
                    const st2 = abi.read32(abi.read32(0x0804E1B0));
                    const v1e: i32 = @bitCast(rt.sext16(abi.read16(st2 +% 0x1E)));
                    const max_idx: i32 = @as(i32, abi.read8(st2 +% 0x48)) -% 1;
                    if (v1e < max_idx) {
                        abi.write16(st2 +% 0x1E, @truncate(abi.read16(st2 +% 0x1E) +% 1));
                        abi.write16(st2 +% 0x2C, 0x18);
                        abi.write16(st2 +% 0x2E, @truncate(abi.read16(st2 +% 0x2E) +% 1));
                    } else {
                        abi.write16(st2 +% 0x1E, 0x0);
                        abi.write16(st2 +% 0x2C, 0x30);
                        abi.write16(st2 +% 0x2E, 0x0);
                    }
                    dirty = 1;
                    if (!sound.playSfxCall(0x67, 0x0804E1C7)) return;
                }
                if (dirty == 1) {
                    if (!abi.call(uiDlgCoPortraitSetup7Abi, 0x0804E1CF)) return;
                    if (!abi.call(uiDlgCoPortraitSetup6Abi, 0x0804E1D3)) return;
                }
            }
            if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804E1D7)) return;
            if ((rt.r[0] & 0xFF) == 0) {
                if (!sound.playSfxCall(0x71, 0x0804E1E5)) return;
                if (abi.read16(abi.read32(0x0804E1F8)) == 1) {
                    if (!abi.call(uiDlgCoPortraitSetup7Abi, 0x0804E1F1)) return;
                    if (!abi.call(uiDlgCoPortraitSetup6Abi, 0x0804E1F5)) return;
                } else {
                    rt.r[0] = abi.read32(0x0804E22C);
                    if (!proc.killProcByCallbackCall(0x0804E203)) return;
                    const st_end = abi.read32(abi.read32(0x0804E230));
                    abi.write8(st_end +% 0x31, 0x0);
                    const val = abi.read8(st_end +% 0x4D +% rt.sext16(abi.read16(st_end +% 0x1E)));
                    abi.write8(abi.read32(0x0804E234) +% 0x3E, val);
                    rt.r[0] = abi.read8(abi.read32(0x0804E238));
                    if (!proc.clearProcSlotCall(0x0804E225)) return;
                }
            }
        },
        else => {},
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep107Abi() callconv(.c) void {
    if (!abi.enter(0x0804E67C)) return;
    rt.r[13] -%= 0x8;
    const ptr_addr = abi.read32(0x0804E6A0);
    const st0 = abi.read32(ptr_addr);
    const v2a: i32 = @bitCast(rt.sext16(abi.read16(st0 +% 0x2A)));
    if (v2a != 0) {
        const step_sub: i32 = if (abi.read8(st0 +% 0x4A) == 0) 4 else 6;
        const next_2a: i32 = @bitCast(rt.sext16(@truncate(@as(u32, @bitCast(v2a -% step_sub)))));
        abi.write16(st0 +% 0x2A, @truncate(@as(u32, @bitCast(next_2a))));
        if (next_2a > 0) {
            rt.r[13] +%= 0x8;
            abi.retLr();
            return;
        }
        abi.write16(abi.read32(ptr_addr) +% 0x2A, 0x0);
    }

    const v31 = abi.read8(abi.read32(ptr_addr) +% 0x31);
    switch (v31) {
        0 => {
            const flag = abi.read8((@as(u32, abi.read8(abi.read32(0x0804E720) +% 0x20)) << 2) +% abi.read32(0x0804E71C) +% 3);
            if ((flag & 1) == 0) {
                if (!abi.call(uiDlgResultMenuStep106Abi, 0x0804E70F)) return;
                if ((rt.r[0] & 0xFF) != 0) {
                    const p31 = abi.read32(abi.read32(0x0804E724)) +% 0x31;
                    abi.write8(p31, @truncate(abi.read8(p31) +% 1));
                }
            } else {
                const p31 = abi.read32(ptr_addr) +% 0x31;
                abi.write8(p31, @truncate(abi.read8(p31) +% 1));
            }
        },
        1 => {
            const idx = abi.read8(abi.read32(0x0804E760) +% 0x20);
            rt.r[0] = abi.read32((@as(u32, idx) *% 7 << 2) +% abi.read32(0x0804E75C));
            if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x0804E73F)) return;
            rt.r[0] = abi.read32(0x0804E764);
            rt.r[1] = 0x80 << 1;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x0804E74B)) return;
            rt.r[0] = abi.read32(0x0804E768);
            rt.r[1] = 0xA0 << 1;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x0804E757)) return;
            const p31 = abi.read32(abi.read32(0x0804E76C)) +% 0x31;
            abi.write8(p31, @truncate(abi.read8(p31) +% 1));
        },
        2 => {
            if (!abi.call(state_mod.loop.animateTitleBannerTiles, 0x0804E775)) return;
            if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804E779)) return;
            if ((rt.r[0] & 0xFF) == 0) {
                rt.r[0] = abi.read32(0x0804E7BC);
                if (!proc.killProcByCallbackCall(0x0804E785)) return;
                const idx = abi.read8(abi.read32(0x0804E7C4) +% 0x20);
                rt.r[0] = abi.read32((@as(u32, idx) *% 7 << 2) +% abi.read32(0x0804E7C0));
                if (!abi.call(state_mod.init.stateResolveAssetStringAbi, 0x0804E79B)) return;
                abi.write32(rt.r[13] +% 0x0, 0x6);
                abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
                rt.r[0] = abi.read32(0x0804E7C8);
                rt.r[1] = 0x0;
                rt.r[2] = 0xE;
                rt.r[3] = 0x1E;
                if (!hw.fillTileRectCall(0x0804E7B1)) return;
                if (!hw.markDisplayDirtyCall(0x0804E7B5)) return;
                const p31 = abi.read32(abi.read32(0x0804E7CC)) +% 0x31;
                abi.write8(p31, @truncate(abi.read8(p31) +% 1));
            }
        },
        3 => {
            const flag = abi.read8((@as(u32, abi.read8(abi.read32(0x0804E7F8) +% 0x20)) << 2) +% abi.read32(0x0804E7F4) +% 3);
            if ((flag & 1) == 0) {
                if (!abi.call(uiDlgResultMenuStep106Abi, 0x0804E7E9)) return;
                if ((rt.r[0] & 0xFF) != 0) {
                    const p31 = abi.read32(abi.read32(0x0804E7FC)) +% 0x31;
                    abi.write8(p31, @truncate(abi.read8(p31) +% 1));
                }
            } else {
                const p31 = abi.read32(ptr_addr) +% 0x31;
                abi.write8(p31, @truncate(abi.read8(p31) +% 1));
            }
        },
        4 => {
            rt.r[0] = abi.read8(abi.read32(0x0804E81C));
            if (!proc.clearProcSlotCall(0x0804E815)) return;
        },
        else => {},
    }
    rt.r[13] +%= 0x8;
    abi.retLr();
}

fn step123FillCol(dst: u32, st_ptr: u32, comptime full: bool) bool {
    const step_v = rt.sext16(abi.read16(abi.read32(st_ptr) +% 0x24)) -% 3;
    rt.r[0] = step_v;
    rt.r[1] = 0x3;
    if (!math.divSigned32Call(if (full) 0x0804F581 else 0x0804F62D)) return false;
    abi.write32(rt.r[13] +% 0x0, 0x1);
    abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
    rt.r[0] = dst;
    rt.r[1] = (0xD -% rt.r[0]) & 0xFFFF;
    rt.r[2] = 0x9;
    rt.r[3] = 0x1;
    if (!hw.fillTileRectCall(if (full) 0x0804F59D else 0x0804F649)) return false;

    rt.r[0] = rt.sext16(abi.read16(abi.read32(st_ptr) +% 0x24)) -% 3;
    rt.r[1] = 0x3;
    if (!math.divSigned32Call(if (full) 0x0804F5AB else 0x0804F657)) return false;
    abi.write32(rt.r[13] +% 0x0, 0x1);
    abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
    rt.r[0] = dst;
    rt.r[1] = (rt.r[0] +% 0x12) & 0xFFFF;
    rt.r[2] = 0xA;
    rt.r[3] = 0x1;
    if (!hw.fillTileRectCall(if (full) 0x0804F5C1 else 0x0804F66D)) return false;

    if (full) {
        rt.r[0] = rt.sext16(abi.read16(abi.read32(st_ptr) +% 0x24)) -% 3;
        rt.r[1] = 0x3;
        if (!math.divSigned32Call(0x0804F5CF)) return false;
        abi.write32(rt.r[13] +% 0x0, 0x1);
        abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
        rt.r[0] = dst;
        rt.r[1] = 0x10;
        rt.r[2] = (0x7 -% rt.r[0]) & 0xFFFF;
        rt.r[3] = 0x1;
        if (!hw.fillTileRectCall(0x0804F5E5)) return false;

        rt.r[0] = rt.sext16(abi.read16(abi.read32(st_ptr) +% 0x24)) -% 3;
        rt.r[1] = 0x3;
        if (!math.divSigned32Call(0x0804F5F3)) return false;
        abi.write32(rt.r[13] +% 0x0, 0x1);
        abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
        rt.r[0] = dst;
        rt.r[1] = 0xF;
        rt.r[2] = (rt.r[0] +% 0xC) & 0xFFFF;
        rt.r[3] = 0x1;
        if (!hw.fillTileRectCall(0x0804F609)) return false;
    }
    return hw.markBgDirtyCall(if (full) 0x0804F60D else 0x0804F671);
}

pub fn uiDlgResultMenuStep123Abi() callconv(.c) void {
    if (!abi.enter(0x0804F468)) return;
    rt.r[13] -%= 0x8;
    const ptr_addr = abi.read32(0x0804F4A4);
    const limit: u32 = if (abi.read8(abi.read32(ptr_addr) +% 0x4A) == 0) 1 else 2;
    var iter: u32 = 0;
    while (iter < limit) : (iter = (iter +% 1) & 0xFF) {
        const v24 = rt.sext16(abi.read16(abi.read32(ptr_addr) +% 0x24));
        if (v24 <= 0x27) {
            const target = abi.read32(abi.read32(0x0804F4A8) +% (v24 << 2)) & ~@as(u32, 1);
            switch (target) {
                0x0804F54C => {
                    abi.write32(rt.r[13] +% 0x0, 0x4);
                    abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
                    rt.r[0] = abi.read32(0x0804F568);
                    rt.r[1] = 0xE;
                    rt.r[2] = 0x8;
                    rt.r[3] = 0x4;
                    if (!hw.fillTileRectCall(0x0804F563)) return;
                    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804F567)) return;
                },
                0x0804F670 => {},
                0x0804F56C => if (!step123FillCol(abi.read32(0x0804F610), abi.read32(0x0804F614), true)) return,
                0x0804F618 => if (!step123FillCol(abi.read32(0x0804F6C4), abi.read32(0x0804F6C8), false)) return,
                else => {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                },
            }
        }
        const st = abi.read32(abi.read32(0x0804F6C8));
        abi.write16(st +% 0x24, @truncate(abi.read16(st +% 0x24) +% 1));
    }
    if (@as(i32, @bitCast(rt.sext16(abi.read16(abi.read32(ptr_addr) +% 0x24)))) >= 0x28) {
        abi.write32(rt.r[13] +% 0x0, 0x1);
        abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
        rt.r[0] = abi.read32(0x0804F6C4);
        rt.r[1] = 0x0;
        rt.r[2] = 0x9;
        rt.r[3] = 0x1;
        if (!hw.fillTileRectCall(0x0804F6A9)) return;
        if (!hw.markBgDirtyCall(0x0804F6AD)) return;
        rt.r[0] = abi.read8(abi.read32(0x0804F6CC));
        if (!proc.clearProcSlotCall(0x0804F6B5)) return;
    }
    rt.r[13] +%= 0x8;
    abi.retLr();
}

fn drawStep145Digit(digit: u32, x: u32, comptime ret_addr: u32) bool {
    rt.r[0] = x;
    rt.r[1] = 0x59;
    rt.r[2] = abi.read32(0x08050128);
    rt.r[3] = (((digit << 2) +% abi.read32(0x0805012C)) | abi.read32(0x08050130)) & 0xFFFF;
    return hw.drawDispatchCall(ret_addr);
}

fn runStep145Tail(r6: u32, r5_target: u32, r7_tbl: u32, r8_idx_ptr: u32, r9_base: u32, r10_stride: u32, q_raw: u32) bool {
    var r4: u32 = q_raw & 0xFFFF;
    if (r4 <= 1) r4 = 2;
    const cur20: i32 = @bitCast(rt.sext16(abi.read16(r6 +% 0x20)));
    if (cur20 < @as(i32, @bitCast(r5_target))) {
        abi.write16(r6 +% 0x20, @truncate(@as(u32, @bitCast(cur20 +% @as(i32, @bitCast(r4))))));
        const cur20_b: i32 = @bitCast(rt.sext16(abi.read16(r6 +% 0x20)));
        const tgt_b: i32 = @bitCast(rt.sext16(abi.read16(@as(u32, abi.read8(r8_idx_ptr)) *% r10_stride +% r7_tbl +% 0x32)));
        if (cur20_b >= tgt_b) {
            abi.write16(r6 +% 0x20, @truncate(@as(u32, @bitCast(tgt_b))));
            const p2f = r9_base +% 0x2F;
            abi.write8(p2f, @truncate(abi.read8(p2f) +% 1));
        }
        if ((abi.read32(abi.read32(0x08050124)) & 7) == 0) {
            if (!sound.playSfxCall(0x77, 0x08050043)) return false;
        }
    }

    rt.r[0] = rt.sext16(abi.read16(r6 +% 0x20));
    rt.r[1] = 0xFA << 2;
    if (!math.divSigned32Call(0x08050051)) return false;
    const d3 = rt.r[0] & 0xFFFF;
    if (d3 != 0) {
        if (!drawStep145Digit(d3, 0x33, 0x08050073)) return false;
    }

    rt.r[0] = rt.sext16(abi.read16(r6 +% 0x20));
    rt.r[1] = 0xFA << 2;
    if (!math.modSigned32Call(0x0805007D)) return false;
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 16);
    rt.r[1] = 0x64;
    if (!math.divSigned32Call(0x08050087)) return false;
    const d2 = rt.r[0] & 0xFFFF;
    var nz = d2 | d3;
    if (nz != 0) {
        if (!drawStep145Digit(d2, 0x40, 0x080500AD)) return false;
    }

    rt.r[0] = rt.sext16(abi.read16(r6 +% 0x20));
    rt.r[1] = 0x64;
    if (!math.modSigned32Call(0x080500B7)) return false;
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 16);
    rt.r[1] = 0xA;
    if (!math.divSigned32Call(0x080500C1)) return false;
    const d1 = rt.r[0] & 0xFFFF;
    nz |= d1;
    if (nz != 0) {
        if (!drawStep145Digit(d1, 0x4D, 0x080500E5)) return false;
    }

    rt.r[0] = rt.sext16(abi.read16(r6 +% 0x20));
    rt.r[1] = 0xA;
    if (!math.modSigned32Call(0x080500EF)) return false;
    return drawStep145Digit(rt.r[0] & 0xFFFF, 0x5A, 0x0805010D);
}

pub fn uiDlgResultMenuStep145Abi() callconv(.c) void {
    if (!abi.enter(0x0804FFC4)) return;
    const r6 = rt.r[0];
    const r9 = abi.read32(abi.read32(0x0805011C));
    const r8 = r9 +% 0x2E;
    const r7 = abi.read32(abi.read32(0x08050120));
    const r10: u32 = 0x68;
    const r5 = abi.read16(@as(u32, abi.read8(r8)) *% r10 +% r7 +% 0x32);
    rt.r[0] = r5;
    rt.r[1] = 0x7D;
    if (!math.divUnsigned32Call(0x0804FFF9)) return;
    if (!runStep145Tail(r6, r5, r7, r8, r9, r10, rt.r[0])) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep146Abi() callconv(.c) void {
    if (!abi.enter(0x0804FFEE)) return;
    const r5 = abi.read16(rt.r[0] +% 0x32);
    rt.r[0] = r5;
    rt.r[1] = 0x7D;
    if (!math.divUnsigned32Call(0x0804FFF9)) return;
    if (!runStep145Tail(rt.r[6], r5, rt.r[7], rt.r[8], rt.r[9], rt.r[10], rt.r[0])) return;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiDlgResultMenuStep147Abi() callconv(.c) void {
    if (!abi.enter(0x0804FFF8)) return;
    if (!runStep145Tail(rt.r[6], rt.r[5], rt.r[7], rt.r[8], rt.r[9], rt.r[10], rt.r[0])) return;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn callTileCharStub(st: u32, comptime ret_addr: u32) bool {
    const r1 = rt.sext16(abi.read16(st +% 0x20));
    rt.r[0] = (abi.read8(st +% 0x1E) +% (r1 *% 15)) & 0xFF;
    return abi.call(screens.uiScreenTailHelperStubAbi, ret_addr);
}

pub fn uiDlgResultMenuStep3Abi() callconv(.c) void {
    if (!abi.enter(0x0804810C)) return;
    var r6: u32 = 0;
    const ptr_addr = abi.read32(0x08048144);
    if (!callTileCharStub(abi.read32(ptr_addr), 0x08048129)) return;
    const r5_val = rt.r[0] & 0xFF;
    const st1 = abi.read32(ptr_addr);
    const v63 = abi.read8(st1 +% 0x63);
    switch (v63) {
        2 => {
            if (abi.read16(abi.read32(0x08048164)) == 1) {
                abi.write8(st1 +% 0x63, 0x0);
            } else {
                const dst58 = abi.read32(st1 +% 0x58);
                rt.r[0] = st1 +% 0x2C;
                if (!abi.call(proc.fadeSlotStatusCheckAbi, 0x08048161)) return;
                const n5f = abi.read8(abi.read32(ptr_addr) +% 0x5F);
                var idx: u32 = 0;
                while (idx < n5f) : (idx = (idx +% 1) & 0xFFFF) {
                    abi.write8(dst58 +% idx, abi.read8(abi.read32(ptr_addr) +% 0x2C +% idx));
                }
                rt.r[0] = abi.read8(abi.read32(0x0804819C));
                if (!proc.clearProcSlotCall(0x08048197)) return;
                abi.retLr();
                return;
            }
        },
        1 => abi.write8(st1 +% 0x63, 0x0),
        3 => {
            if (abi.read16(abi.read32(0x08048198)) == 1) {
                abi.write8(st1 +% 0x63, 0x0);
            } else {
                rt.r[0] = abi.read8(abi.read32(0x0804819C));
                if (!proc.clearProcSlotCall(0x08048197)) return;
                abi.retLr();
                return;
            }
        },
        else => {},
    }

    const key_ptr = abi.read32(0x080481BC);
    const key_held = abi.read16(abi.read32(key_ptr) +% 0x4);
    const key_mask = key_held & 0xB;
    switch (key_mask) {
        2 => {
            const st19 = abi.read32(abi.read32(0x080482D0));
            const v5d = abi.read8(st19 +% 0x5D);
            if (v5d != 0) {
                abi.write8(st19 +% 0x5D, @truncate(v5d -% 1));
                if (!abi.call(screens.uiScreenStateResetStubAbi, 0x080482C1)) return;
                rt.r[0] = 0x1;
                if (!abi.call(uiDlgResultMenuStep2Abi, 0x080482C7)) return;
                if (!sound.playSfxCall(0x66, 0x080482CD)) return;
            }
            abi.retLr();
            return;
        },
        8 => {
            const st28 = abi.read32(abi.read32(0x080481D8));
            abi.write16(st28 +% 0x1E, 0xE);
            abi.write16(st28 +% 0x20, 0x5);
            if (!abi.call(uiDlgResultMenuStep1Abi, 0x080481D7)) return;
            abi.retLr();
            return;
        },
        1 => {
            switch (r5_val) {
                0x24 => {
                    if (!sound.playSfxCall(0x65, 0x08048273)) return;
                    abi.write8(abi.read32(abi.read32(0x08048284)) +% 0x63, 0x3);
                    rt.r[0] = abi.read32(0x08048288);
                    if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08048283)) return;
                },
                0x25 => {
                    const st47 = abi.read32(abi.read32(0x080482A4));
                    const v5d = abi.read8(st47 +% 0x5D);
                    if (v5d != 0) {
                        abi.write8(st47 +% 0x5D, @truncate(v5d -% 1));
                        if (!abi.call(screens.uiScreenStateResetStubAbi, 0x080482C1)) return;
                        rt.r[0] = 0x1;
                        if (!abi.call(uiDlgResultMenuStep2Abi, 0x080482C7)) return;
                        if (!sound.playSfxCall(0x66, 0x080482CD)) return;
                    } else {
                        if (!sound.playSfxCall(0x68, 0x080482A1)) return;
                    }
                },
                0x23 => {
                    if (!abi.call(uiDlgResultMenuStep1Abi, 0x080481D7)) return;
                },
                0x40 => {
                    const st53 = abi.read32(abi.read32(0x08048268));
                    abi.write8(st53 +% 0x68, @truncate(((abi.read8(st53 +% 0x68) +% 1) & 0xFF) | 0x80));
                    abi.write8(st53 +% 0x69, 0x0);
                },
                else => {
                    const st52 = abi.read32(abi.read32(0x08048240));
                    const lim_a = @as(i32, abi.read8(st52 +% 0x65)) +% @as(i32, abi.read8(abi.read32(0x08048244) +% r5_val)) +% 1;
                    const v60: i32 = abi.read8(st52 +% 0x60);
                    const v5d: i32 = abi.read8(st52 +% 0x5D);
                    const v5f: i32 = @as(i32, abi.read8(st52 +% 0x5F)) -% 1;
                    if (lim_a > v60 or v5d > v5f) {
                        if (!sound.playSfxCall(0x68, 0x080482A1)) return;
                    } else {
                        if (!sound.playSfxCall(0x65, 0x08048229)) return;
                        if (!abi.call(screens.uiScreenForwardTailHelperAbi, 0x0804822D)) return;
                        rt.r[0] = 0x0;
                        if (!abi.call(uiDlgResultMenuStep2Abi, 0x08048233)) return;
                        const p5d = abi.read32(ptr_addr) +% 0x5D;
                        abi.write8(p5d, @truncate(abi.read8(p5d) +% 1));
                    }
                },
            }
            abi.retLr();
            return;
        },
        else => {},
    }

    if ((abi.read16(abi.read32(key_ptr)) & 0xF0) == 0) {
        abi.retLr();
        return;
    }

    while (true) {
        const d16 = abi.read16(abi.read32(abi.read32(0x0804833C)) +% 0x2);
        if ((d16 & 0x30) != 0) {
            if (!callTileCharStub(abi.read32(abi.read32(0x08048340)), 0x0804830B)) return;
            var r4_43 = rt.r[0] & 0xFF;
            if (r4_43 < 0x23 or (r4_43 > 0x25 and r4_43 != 0x40)) r4_43 = 0;
            while (true) {
                const d_lr = abi.read16(abi.read32(abi.read32(0x0804833C)) +% 0x2);
                if ((d_lr & 0x10) != 0) {
                    const st72 = abi.read32(abi.read32(0x08048340));
                    const v1e: i32 = @bitCast(rt.sext16(abi.read16(st72 +% 0x1E)));
                    abi.write16(st72 +% 0x1E, if (v1e > 0xD) 0x0 else @truncate(@as(u32, @bitCast(v1e +% 1))));
                } else {
                    const st73 = abi.read32(abi.read32(0x0804835C));
                    const v1e = rt.sext16(abi.read16(st73 +% 0x1E));
                    abi.write16(st73 +% 0x1E, if (v1e == 0) 0xE else @truncate(v1e -% 1));
                }
                const p3ac = abi.read32(0x080483AC);
                if (!callTileCharStub(abi.read32(p3ac), 0x0804837D)) return;
                if ((rt.r[0] & 0xFF) != r4_43) {
                    if (!callTileCharStub(abi.read32(p3ac), 0x0804839B)) return;
                    const st100 = abi.read32(p3ac);
                    switch (rt.r[0] & 0xFF) {
                        0x24 => abi.write16(st100 +% 0x1E, 0x5),
                        0x23 => abi.write16(st100 +% 0x1E, 0xD),
                        0x25 => abi.write16(st100 +% 0x1E, 0x9),
                        0x40 => abi.write16(st100 +% 0x1E, 0x2),
                        else => {},
                    }
                    r6 = 1;
                    break;
                }
            }
        }

        const d_ud = abi.read16(abi.read32(abi.read32(0x0804833C)) +% 0x2);
        if ((d_ud & 0xC0) != 0) {
            const st57 = abi.read32(abi.read32(0x08048400));
            const v20: i32 = @bitCast(rt.sext16(abi.read16(st57 +% 0x20)));
            if ((d_ud & 0x80) == 0) {
                abi.write16(st57 +% 0x20, if (v20 > 4) 0x0 else @truncate(@as(u32, @bitCast(v20 +% 1))));
            } else {
                abi.write16(st57 +% 0x20, if (v20 == 0) 0x5 else @truncate(@as(u32, @bitCast(v20 -% 1))));
            }
            r6 = 1;
        }

        const st51 = abi.read32(abi.read32(0x08048400));
        if (abi.read8(st51 +% 0x5C) == 0) {
            if (!callTileCharStub(st51, 0x0804843F)) return;
            if ((rt.r[0] & 0xFF) == 0x24) continue;
        }
        if (r6 != 1) {
            abi.retLr();
            return;
        }
        if (r5_val == 0x40 or r5_val == 0x24 or r5_val == 0x25 or r5_val == 0x23) {
            const pal_idx: u32 = switch (r5_val) {
                0x40 => 0x0,
                0x24 => 0x1,
                0x25 => 0x2,
                else => 0x3,
            };
            rt.r[0] = abi.read32(0x08048498);
            rt.r[1] = ((pal_idx +% 0x10) << 21) >> 16;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x08048481)) return;
        }
        const st90 = abi.read32(abi.read32(0x0804849C));
        abi.write16(st90 +% 0x22, 0x1E);
        abi.write16(st90 +% 0x24, 0x7);
        if (!sound.playSfxCall(0x67, 0x08048493)) return;
        break;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep48Abi() callconv(.c) void {
    if (!abi.enter(0x0804A4A0)) return;
    const arg: i32 = @bitCast(rt.asrConst(rt.r[0] << 16, 16));
    const ptr_f8 = abi.read32(0x0804A4F8);
    const p_fc = abi.read32(0x0804A4FC);
    var cnt: u32 = 0;
    while (abi.read8(p_fc +% cnt) != 0xFF) : (cnt = (cnt +% 1) & 0xFFFF) {}
    const st1 = abi.read32(ptr_f8);
    abi.write8(st1 +% 0x2E, @truncate(cnt));
    abi.write8(st1 +% 0x2D, if (cnt > 4) 0x6 else 0x4);

    var r12: u32 = 0;
    if (cnt > 0) {
        const r1_orig = abi.read8(abi.read32(0x0804A560));
        const diff_u8 = (r1_orig -% 0x16) & 0xFF;
        const r8_a = abi.read32(0x0804A564);
        const r7_a = abi.read32(0x0804A568);
        const r6_a = abi.read32(0x0804A56C);
        var idx: u32 = 0;
        while (idx < cnt) : (idx = (idx +% 1) & 0xFFFF) {
            const mask = abi.read8(r8_a +% idx) & 0x7F;
            const b = abi.read8(abi.read8(r6_a) +% r7_a) & 0x7F;
            if (diff_u8 > 1) {
                if (mask != b) r12 = idx;
            } else {
                if (mask == b or b == r1_orig) r12 = idx;
            }
        }
    }

    const p_70c = abi.read32(0x0804A70C);
    const tbl_710 = abi.read32(0x0804A710);
    const half_2d: i16 = @intCast(abi.read8(abi.read32(p_70c) +% 0x2D) >> 1);
    var r4_off: i16 = @truncate(@as(i32, @bitCast(r12)));
    var r5_slot: i16 = 0;
    while (r5_slot < half_2d) : (r5_slot +%= 1) {
        const st = abi.read32(p_70c);
        const v2e_b: i16 = @intCast(abi.read8(st +% 0x2E));
        if (r4_off >= v2e_b) r4_off -%= v2e_b;
        abi.write8(st +% 0x30 +% @as(u16, @bitCast(r5_slot)), abi.read8(tbl_710 +% @as(u16, @bitCast(r4_off))));
        r4_off +%= 1;
    }

    const st10 = abi.read32(p_70c);
    const v2d_i16: i16 = @intCast(abi.read8(st10 +% 0x2D));
    const v2e_c: i16 = @intCast(abi.read8(st10 +% 0x2E));
    r4_off = v2e_c -% half_2d +% @as(i16, @truncate(@as(i32, @bitCast(rt.asrConst(r12 << 16, 16)))));
    while (r5_slot < v2d_i16) : (r5_slot +%= 1) {
        const st = abi.read32(p_70c);
        if (r4_off >= v2e_c) r4_off -%= v2e_c;
        abi.write8(st +% 0x30 +% @as(u16, @bitCast(r5_slot)), abi.read8(tbl_710 +% @as(u16, @bitCast(r4_off))));
        r4_off +%= 1;
    }

    const v2d_u8 = abi.read8(abi.read32(p_70c) +% 0x2D);
    rt.r[0] = 0xD8;
    rt.r[1] = v2d_u8;
    if (!math.divSigned32Call(0x0804A675)) return;
    abi.write16(abi.read32(p_70c) +% 0x26, @truncate(rt.r[0]));

    if (v2d_u8 > 0) {
        const tbl_714 = abi.read32(0x0804A714);
        var idx26: u32 = 0;
        while (idx26 < v2d_u8) : (idx26 += 1) {
            const st28 = abi.read32(p_70c);
            const entry = abi.read8(st28 +% 0x30 +% idx26) & 0x7F;
            const row_off = @as(u32, entry) *% 12;
            rt.r[0] = abi.read32(tbl_714 +% row_off +% 0x4);
            rt.r[1] = (idx26 << 11) +% abi.read32(0x0804A718);
            if (!hw.syncDisplayRegCall(0x0804A6B1)) return;
            rt.r[0] = (@as(u32, abi.read8(tbl_714 +% row_off +% 0x8)) << 5) +% abi.read32(0x0804A71C);
            rt.r[1] = ((idx26 +% 0x16) << 21) >> 16;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x0804A6C9)) return;

            const st30 = abi.read32(p_70c);
            var v4: i16 = @truncate(@as(i32, @bitCast(rt.sext16(abi.read16(st30 +% 0x26)))) *% @as(i32, @intCast(idx26)) +% 0x40);
            if (v4 > 0xB7) v4 -%= 0xD8;
            const val_u8: u32 = @as(u16, @bitCast(v4)) & 0xFF;
            abi.write32(st30 +% 0x68 +% (idx26 << 2), val_u8);
            abi.write32(st30 +% 0x50 +% (idx26 << 2), val_u8);
            if (arg == 1) {
                abi.write32(st30 +% 0x38 +% (idx26 << 2), 0x80 << 1);
            } else if (arg == 2) {
                abi.write32(st30 +% 0x50 +% (idx26 << 2), 0xC0);
                abi.write32(st30 +% 0x38 +% (idx26 << 2), 0x80 << 1);
            } else if (arg == 0) {
                rt.r[0] = idx26;
                if (!abi.call(uiDlgResultMenuStep46Abi, 0x0804A72F)) return;
            }
        }
    }
    abi.write8(abi.read32(abi.read32(0x0804A774)) +% 0x2F, 0x0);
    abi.retLr();
}

fn step50RunCase3(ptr_addr: u32) bool {
    var changed: u32 = 0;
    const v2d = abi.read8(abi.read32(ptr_addr) +% 0x2D);
    var idx: u32 = 0;
    while (idx < v2d) : (idx = (idx +% 1) & 0xFFFF) {
        const st = abi.read32(ptr_addr);
        if (idx != abi.read8(st +% 0x2F)) {
            const p50 = st +% 0x50 +% (idx << 2);
            const v50 = abi.read32(p50);
            if ((v50 -% 0x40) > 0x80) {
                const next = @divTrunc(@as(i32, @bitCast(v50)) +% 0xB8, 2);
                abi.write32(p50, @bitCast(next));
                if (@divTrunc(next -% 0xB8, 2) == 0) {
                    abi.write32(p50, 0xB8);
                } else {
                    changed = 1;
                }
            } else {
                var v5: i32 = @bitCast(rt.asrConst(v50 << 16, 16));
                if (v5 > 0xBF) v5 = @bitCast(((@as(u32, @bitCast(v5)) | 0x100) << 16) >> 16);
                const next = @divTrunc(v5 +% 0xE0, 2);
                abi.write32(p50, @bitCast(next));
                if (@divTrunc(next -% 0xE0, 2) == 0) {
                    abi.write32(p50, 0xE0);
                } else {
                    changed = 1;
                }
            }
            rt.r[0] = idx;
            if (!abi.call(uiDlgResultMenuStep46Abi, 0x0804AC49)) return false;
            if (changed == 0) {
                abi.write8(abi.read32(abi.read32(0x0804AC70)) +% 0x2C, 0x5);
            }
        }
    }
    return true;
}

fn step50RunCase5(ptr_addr: u32) bool {
    var changed: u32 = 0;
    const v2d = abi.read8(abi.read32(ptr_addr) +% 0x2D);
    const step_pool = abi.read32(0x0804AD4C);
    var idx: u32 = 0;
    while (idx < v2d) : (idx = (idx +% 1) & 0xFFFF) {
        rt.r[0] = idx;
        if (!abi.call(uiDlgResultMenuStep47Abi, 0x0804ACB9)) return false;
        const r9_val: i32 = @bitCast(rt.asrConst(rt.r[0] << 16, 16));
        const p38 = abi.read32(ptr_addr) +% 0x38 +% (idx << 2);
        const cur38: i32 = @bitCast(rt.sext16(abi.read16(p38)));
        if (r9_val != cur38) {
            var r5_v = cur38;
            if (r9_val < 0x100 and cur38 < r9_val +% 0x7F) {
                r5_v = @bitCast(((@as(u32, @bitCast(cur38)) +% 0x100) << 16) >> 16);
            }
            const next_shifted = (@as(u32, @bitCast(r5_v)) << 16) +% step_pool;
            const next_s: i32 = @bitCast(rt.asrConst(next_shifted, 16));
            const clamped: u32 = if (next_s >= r9_val) @bitCast(r9_val) else next_shifted >> 16;
            const masked = (clamped << 9) >> 9;
            abi.write32(p38, masked);
            if (@as(i32, @bitCast(masked)) != r9_val) {
                changed = (changed +% 1) & 0xFFFF;
            }
        }
    }
    if (changed == 0) {
        rt.r[0] = abi.read32(0x0804AD50);
        if (!proc.killProcByCallbackCall(0x0804AF7D)) return false;
        if (!abi.call(uiDlgProcSpawn10Abi, 0x0804AF81)) return false;
        abi.write8(abi.read32(abi.read32(0x0804AF9C)) +% 0x2C, 0x0);
    }
    return true;
}

pub fn uiDlgResultMenuStep50Abi() callconv(.c) void {
    if (!abi.enter(0x0804A94C)) return;
    const ptr_r8 = abi.read32(0x0804A974);
    const v2c = abi.read8(abi.read32(ptr_r8) +% 0x2C) -% 1;
    if (v2c > 9) {
        abi.retLr();
        return;
    }
    const target = abi.read32(abi.read32(0x0804A978) +% (@as(u32, v2c) << 2)) & ~@as(u32, 1);
    switch (target) {
        0x0804A9A4 => {
            const st = abi.read32(ptr_r8);
            abi.write16(st +% 0x28, @truncate(abi.read16(st +% 0x28) -% 4));
            const v2d = abi.read8(st +% 0x2D);
            if (v2d > 0) {
                const p_e4 = abi.read32(0x0804A9E4);
                const is_fwd = (abi.read8(abi.read32(p_e4) +% 0x2C) & 1) != 0;
                const step_tbl = abi.read32(0x0804AA78);
                var idx: u32 = 0;
                while (idx < v2d) : (idx = (idx +% 1) & 0xFFFF) {
                    const p50 = abi.read32(p_e4) +% 0x50 +% (idx << 2);
                    var val = abi.read32(p50);
                    if (is_fwd) {
                        val = (val +% 4) & 0xFF;
                    } else {
                        val = (val -% 4) & 0xFF;
                        if (@as(i32, @bitCast(val +% 0x20)) < 0xD8) {
                            val = (val +% step_tbl) & 0xFF;
                        }
                    }
                    abi.write32(p50, val);
                    if ((val -% 0xB8) <= 0x27) {
                        abi.write32(p50, (val -% 0x20) & 0xFF);
                    }
                    rt.r[0] = idx;
                    if (!abi.call(uiDlgResultMenuStep46Abi, 0x0804AA33)) return;
                }
                if (@as(i32, @bitCast(rt.sext16(abi.read16(abi.read32(ptr_r8) +% 0x28)))) <= 0) {
                    const st85 = abi.read32(ptr_r8);
                    const fwd_b = (abi.read8(st85 +% 0x2C) & 1) != 0;
                    var i: u32 = 0;
                    while (i < v2d) : (i = (i +% 1) & 0xFFFF) {
                        const src_idx: u32 = if (fwd_b)
                            (if (i == v2d -% 1) 0 else i +% 1)
                        else
                            (if (i == 0) v2d -% 1 else i -% 1);
                        const val = abi.read8(st85 +% 0x68 +% (src_idx << 2));
                        abi.write32(st85 +% 0x50 +% (i << 2), val);
                        rt.r[0] = i;
                        if (!abi.call(uiDlgResultMenuStep46Abi, 0x0804AAB5)) return;
                    }
                    const st94 = abi.read32(abi.read32(0x0804AB14));
                    var j: u32 = 0;
                    while (j < v2d) : (j = (j +% 1) & 0xFFFF) {
                        abi.write32(st94 +% 0x68 +% (j << 2), abi.read32(st94 +% 0x50 +% (j << 2)));
                    }
                    if (!abi.call(uiDlgProcSpawn10Abi, 0x0804AB05)) return;
                    abi.write8(abi.read32(abi.read32(0x0804AB14)) +% 0x2C, 0x0);
                }
            }
        },
        0x0804AB2C => {
            const p_fc = abi.read32(0x0804ABFC);
            const st = abi.read32(p_fc);
            const v2f = abi.read8(st +% 0x2F);
            rt.r[0] = (abi.read32(st +% 0x38 +% (@as(u32, v2f) << 2)) +% 0x41) & abi.read32(0x0804AC00);
            rt.r[1] = (abi.read32(st +% 0x50 +% (@as(u32, v2f) << 2)) +% 0x10) & 0xFFFF;
            rt.r[2] = 0xC;
            if (!abi.call(uiDlgAnimSlotSpawn4Abi, 0x0804AB5D)) return;
            const st15 = abi.read32(p_fc);
            const idx15 = abi.read8(st15 +% 0x30 +% abi.read8(st15 +% 0x2F)) & 0x7F;
            rt.r[0] = abi.read32(abi.read32(0x0804AC04) +% 4 +% (@as(u32, idx15) *% 12));
            rt.r[1] = abi.read32(0x0804AC08);
            if (!hw.syncDisplayRegCall(0x0804AB83)) return;
            abi.write8(abi.read32(0x0804AC0C), 0x1);
            abi.write8(abi.read32(p_fc) +% 0x2C, 0x4);
            if (!step50RunCase3(p_fc)) return;
        },
        0x0804AB90 => {
            if (!step50RunCase3(abi.read32(0x0804ABFC))) return;
        },
        0x0804AC74 => {
            const p_d44 = abi.read32(0x0804AD44);
            const st = abi.read32(p_d44);
            rt.r[0] = abi.read8(st +% 0x30 +% abi.read8(st +% 0x2F));
            if (!abi.call(campaign.world_map.campaignSaveSyncStepBAbi, 0x0804AC89)) return;
            rt.r[0] = 0x1;
            if (!abi.call(uiDlgResultMenuStep48Abi, 0x0804AC8F)) return;
            const p_d48 = abi.read32(0x0804AD48);
            abi.write8(p_d48, @truncate(abi.read8(p_d48) +% 1));
            abi.write8(abi.read32(p_d44) +% 0x2C, 0x6);
            if (!step50RunCase5(p_d44)) return;
        },
        0x0804AC9E => {
            if (!step50RunCase5(abi.read32(0x0804AD44))) return;
        },
        0x0804AD54 => {
            const p78 = abi.read32(0x0804AD78);
            abi.write8(p78, @truncate(abi.read8(p78) -% 1));
            abi.write8(abi.read32(0x0804AD7C), 0x3);
            rt.r[0] = 0x20;
            rt.r[1] = 0xC;
            rt.r[2] = 0xC;
            if (!abi.call(uiDlgAnimSlotSpawn5Abi, 0x0804AD6D)) return;
            abi.write8(abi.read32(abi.read32(0x0804AD80)) +% 0x2C, 0x8);
        },
        0x0804AD84 => {
            const v = abi.read8(abi.read32(0x0804AE68));
            const r5: u32 = if (v == 0) 0x6 else blk: {
                const idx = abi.read8(abi.read32(0x0804AE70) +% (v -% 1));
                break :blk abi.read8(abi.read32(0x0804AE6C) +% (@as(u32, idx) *% 12) +% 0xA);
            };
            rt.r[0] = r5;
            rt.r[1] = 0x0;
            rt.r[2] = 0x4;
            rt.r[3] = 0xB2 << 1;
            if (!abi.call(uiDlgResultMenuStep32Abi, 0x0804ADB3)) return;
            abi.write8(abi.read32(abi.read32(0x0804AE74)) +% 0x2C, 0x9);
        },
        0x0804ADBC => {
            const p_74 = abi.read32(0x0804AE74);
            const v2d = abi.read8(abi.read32(p_74) +% 0x2D);
            const mask78 = abi.read32(0x0804AE78);
            const lim7c: i32 = @bitCast(abi.read32(0x0804AE7C));
            var changed: u32 = 0;
            var idx: u32 = 0;
            while (idx < v2d) : (idx = (idx +% 1) & 0xFFFF) {
                const p38 = abi.read32(p_74) +% 0x38 +% (idx << 2);
                const cur38: i32 = @bitCast(rt.sext16(abi.read16(p38)));
                if (cur38 != 0x100) {
                    const next: u32 = if (cur38 > lim7c) @as(u32, @bitCast(cur38)) +% 0x200 else @bitCast(cur38);
                    const next2 = ((next << 16) +% (@as(u32, 0xA0) << 12)) >> 16;
                    const clamped: u32 = if (@as(i32, @bitCast(rt.asrConst(next2 << 16, 16))) >= 0x300) 0x100 else next2;
                    const out = clamped & mask78;
                    abi.write32(p38, out);
                    if (out != 0x100) changed = (changed +% 1) & 0xFFFF;
                }
            }
            if (changed == 0) {
                if (!abi.call(campaign.world_map.campaignSaveSyncStepCAbi, 0x0804AE55)) return;
                rt.r[0] = 0x2;
                if (!abi.call(uiDlgResultMenuStep48Abi, 0x0804AE5B)) return;
                abi.write8(abi.read32(p_74) +% 0x2C, 0xA);
            }
        },
        0x0804AE80 => {
            const st = abi.read32(ptr_r8);
            const v2d = abi.read8(st +% 0x2D);
            var changed: u32 = 0;
            var idx: u32 = 1;
            while (idx < v2d) : (idx = (idx +% 1) & 0xFFFF) {
                const st_c = abi.read32(ptr_r8);
                const p50 = st_c +% 0x50 +% (idx << 2);
                const p68 = st_c +% 0x68 +% (idx << 2);
                const v50 = abi.read32(p50);
                const v68 = abi.read32(p68);
                var r5_v: u32 = undefined;
                if (idx < (v2d >> 1)) {
                    const avg = @divTrunc(@as(i32, @bitCast(v50 +% v68)), 2);
                    const diff = @divTrunc(@as(i32, @bitCast(rt.asrConst(@as(u32, @bitCast(avg)) << 16, 16))) -% @as(i32, @bitCast(v68)), 2);
                    if (diff == 0) {
                        r5_v = v68 & 0xFFFF;
                    } else {
                        changed = (changed +% 1) & 0xFFFF;
                        r5_v = @as(u32, @bitCast(avg)) & 0xFFFF;
                    }
                } else {
                    var v5: i32 = @bitCast(rt.asrConst(v68 << 16, 16));
                    if (v5 <= 0x3F and @as(i32, @bitCast(v50)) <= 0xBF) {
                        v5 = @bitCast(((@as(u32, @bitCast(v5)) | 0x100) << 16) >> 16);
                    }
                    const avg = @divTrunc(v5 +% @as(i32, @bitCast(v50)), 2) & 0xFF;
                    const diff = @divTrunc(@as(i32, @bitCast(v68)) -% @as(i32, @bitCast(avg)), 2);
                    if (diff == 0) {
                        r5_v = v68 & 0xFFFF;
                    } else {
                        changed = (changed +% 1) & 0xFFFF;
                        r5_v = @bitCast(avg);
                    }
                }
                abi.write32(p50, rt.asrConst(r5_v << 16, 16));
                rt.r[0] = idx;
                if (!abi.call(uiDlgResultMenuStep46Abi, 0x0804AF5B)) return;
            }
            if (changed == 0) {
                rt.r[0] = abi.read32(0x0804AF98);
                if (!proc.killProcByCallbackCall(0x0804AF7D)) return;
                if (!abi.call(uiDlgProcSpawn10Abi, 0x0804AF81)) return;
                abi.write8(abi.read32(abi.read32(0x0804AF9C)) +% 0x2C, 0x0);
            }
        },
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep51Abi() callconv(.c) void {
    if (!abi.enter(0x0804AFA0)) return;
    const ptr_r6 = abi.read32(0x0804B040);
    const st0 = abi.read32(ptr_r6);
    if (abi.read8(st0 +% 0x2C) == 0) {
        const p_key = abi.read32(0x0804B044);
        const key_s = abi.read32(p_key);
        const held = abi.read16(key_s +% 0x4);
        if ((held & 0xB) != 0) {
            const r5_48 = abi.read32(0x0804B048);
            const r4_4c = abi.read32(0x0804B04C);
            const cur = abi.read8(@as(u32, abi.read8(r4_4c)) +% r5_48);
            if (((cur -% 0x16) & 0xFF) <= 1) {
                abi.write8(abi.read32(0x0804B050), cur);
            }
            if ((abi.read16(abi.read32(p_key) +% 0x4) & 0x9) != 0) {
                const v2f30 = abi.read8(st0 +% 0x30 +% abi.read8(st0 +% 0x2F)) & 0x7F;
                abi.write8(@as(u32, abi.read8(r4_4c)) +% r5_48, v2f30);
                if (abi.read8(r4_4c) == 0) {
                    abi.write16(abi.read32(0x0804B054), abi.read8(@as(u32, abi.read8(r4_4c)) +% r5_48));
                }
                if (!sound.playSfxCall(0x71, 0x0804B01D)) return;
                const st21 = abi.read32(ptr_r6);
                rt.r[0] = abi.read8(st21 +% 0x30 +% abi.read8(st21 +% 0x2F));
                if (!abi.call(campaign.world_map.campaignSaveSyncStepAAbi, 0x0804B02F)) return;
                if ((rt.r[0] & 0xFF) != 0) {
                    abi.write8(abi.read32(ptr_r6) +% 0x2C, 0x3);
                    abi.retLr();
                    return;
                }
                abi.write8(abi.read32(0x0804B058), abi.read8(@as(u32, abi.read8(r4_4c)) +% r5_48));
            } else {
                if (!sound.playSfxCall(0x66, 0x0804B06D)) return;
                if (abi.read8(r4_4c) != 0) {
                    abi.write8(abi.read32(ptr_r6) +% 0x2C, 0x7);
                    abi.retLr();
                    return;
                }
                const p2a = abi.read32(ptr_r6) +% 0x2A;
                abi.write8(p2a, @truncate(abi.read8(p2a) +% 1));
            }
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0804B08B)) return;
            rt.r[0] = abi.read8(abi.read32(0x0804B094));
            if (!proc.clearProcSlotCall(0x0804B093)) return;
            abi.retLr();
            return;
        }

        const trig = abi.read16(key_s +% 0x0);
        if ((trig & 0xC0) != 0) {
            const v2d = abi.read8(st0 +% 0x2D);
            rt.r[0] = abi.read8(st0 +% 0x2F) +% (v2d >> 1);
            rt.r[1] = v2d;
            if (!math.modSigned32Call(0x0804B0B9)) return;
            const r7_mod = rt.r[0] & 0xFFFF;
            var r5_found: u32 = 0;
            var p_b1: u32 = undefined;
            var p_b2: u32 = undefined;

            if ((trig & 0x40) != 0) {
                abi.write8(st0 +% 0x2C, 0x1);
                const st19 = abi.read32(ptr_r6);
                const v2d_19 = abi.read8(st19 +% 0x2D);
                rt.r[0] = abi.read8(st19 +% 0x2F) +% (v2d_19 >> 1) +% 1;
                rt.r[1] = v2d_19;
                if (!math.modSigned32Call(0x0804B0E1)) return;
                const val30 = abi.read8(st19 +% 0x30 +% rt.r[0]);
                const v2e = abi.read8(st19 +% 0x2E);
                p_b1 = abi.read32(0x0804B12C);
                p_b2 = abi.read32(0x0804B130);
                const tbl = abi.read32(0x0804B134);
                var i: i32 = 0;
                while (i < v2e) : (i += 1) {
                    if (abi.read8(tbl +% @as(u32, @intCast(i))) == val30) {
                        r5_found = if (i -% 1 < 0) v2e -% 1 else @intCast(i -% 1);
                        break;
                    }
                }
                const st29 = abi.read32(ptr_r6);
                const v2f = abi.read8(st29 +% 0x2F);
                abi.write8(st29 +% 0x2F, @truncate((if (v2f == 0) abi.read8(st29 +% 0x2D) else v2f) -% 1));
            } else {
                abi.write8(st0 +% 0x2C, 0x2);
                const st20 = abi.read32(ptr_r6);
                const v2d_20 = abi.read8(st20 +% 0x2D);
                rt.r[0] = abi.read8(st20 +% 0x2F) +% (v2d_20 >> 1) -% 1;
                rt.r[1] = v2d_20;
                if (!math.modSigned32Call(0x0804B179)) return;
                const val30 = abi.read8(st20 +% 0x30 +% rt.r[0]);
                const v2e = abi.read8(st20 +% 0x2E);
                p_b1 = abi.read32(0x0804B1C4);
                p_b2 = abi.read32(0x0804B1C8);
                const tbl = abi.read32(0x0804B1CC);
                var i: i32 = 0;
                while (i < v2e) : (i += 1) {
                    if (abi.read8(tbl +% @as(u32, @intCast(i))) == val30) {
                        r5_found = if (i +% 1 <= @as(i32, v2e) -% 1) @intCast(i +% 1) else 0;
                        break;
                    }
                }
                const st31 = abi.read32(ptr_r6);
                const v2f = abi.read8(st31 +% 0x2F);
                abi.write8(st31 +% 0x2F, if (v2f == abi.read8(st31 +% 0x2D) -% 1) 0x0 else @truncate(v2f +% 1));
            }

            const st44 = abi.read32(abi.read32(0x0804B228));
            abi.write8(@as(u32, abi.read8(p_b1)) +% p_b2, abi.read8(st44 +% 0x30 +% abi.read8(st44 +% 0x2F)));
            abi.write16(st44 +% 0x28, abi.read16(st44 +% 0x26));
            rt.r[0] = r7_mod & 0xFF;
            rt.r[1] = r5_found & 0xFF;
            if (!abi.call(uiDlgDmaPaletteUpload19Abi, 0x0804B221)) return;
            if (!sound.playSfxCall(0x67, 0x0804B227)) return;
        } else {
            if (!abi.call(uiDlgResultMenuStep45Abi, 0x0804B231)) return;
        }
    }

    if (abi.read8(abi.read32(abi.read32(0x0804B24C)) +% 0x2C) != 0) {
        if (!abi.call(uiDlgResultMenuStep50Abi, 0x0804B241)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep59Abi() callconv(.c) void {
    if (!abi.enter(0x0804B924)) return;
    rt.r[13] -%= 0x4;
    rt.r[0] = 0x0;
    if (!unit.records.lookupUnitRecordCall(0x0804B939)) return;
    rt.r[0] = 0xCD;
    if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804B93F)) return;

    const st2 = abi.read32(abi.read32(0x0804BA44));
    abi.write16(st2 +% 0x1E, 0x0);
    abi.write16(st2 +% 0x26, 0x0);
    abi.write16(abi.read32(0x0804BA48), @truncate(abi.read32(0x0804BA4C)));
    abi.write16(abi.read32(0x0804BA50), 0x100);
    rt.r[0] = abi.read32(0x0804BA54);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0804B961)) return;
    rt.r[0] = 0x0;
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0804B967)) return;
    rt.r[0] = 0xE1;
    rt.r[1] = 0xD;
    rt.r[2] = 0x1;
    if (!abi.call(uiDlgBufferAlloc1Abi, 0x0804B971)) return;
    rt.r[0] = 0xE1;
    if (!abi.call(uiDlgResultMenuStep24Abi, 0x0804B977)) return;

    const p58 = abi.read32(0x0804BA58);
    abi.write8(p58 +% 0x1, (abi.read8(p58 +% 0x1) & 0x3F) | 0x40);
    abi.write16(abi.read32(0x0804BA5C), 0x4);
    abi.write16(abi.read32(0x0804BA60), 0x0);
    abi.write16(abi.read32(0x0804BA64), 0x100);
    abi.write16(abi.read32(0x0804BA68), 0x0);
    abi.write16(abi.read32(0x0804BA6C), 0x4);
    abi.write16(abi.read32(0x0804BA70), 0x0);
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x0804B9A5)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x0804B9A9)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x0804B9AD)) return;
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804B9B1)) return;
    rt.r[0] = abi.read32(0x0804BA74);
    rt.r[1] = abi.read32(0x0804BA78);
    if (!dma.copyVramCheckedCall(0x0804B9B9)) return;
    rt.r[0] = 0xDC;
    rt.r[1] = 0xA;
    if (!abi.call(uiDlgDmaPaletteUpload20Abi, 0x0804B9C1)) return;
    rt.r[0] = abi.read32(0x0804BA7C);
    rt.r[1] = abi.read32(0x0804BA80);
    if (!hw.syncDisplayRegCall(0x0804B9C9)) return;

    const tbl_84 = abi.read32(0x0804BA84);
    const first: i32 = @bitCast(rt.sext8(abi.read8(tbl_84)));
    var diff_team: u32 = 0;
    if (first != -1) {
        const base88 = abi.read32(abi.read32(0x0804BA88));
        const team0 = abi.read8(base88 +% (@as(u32, @intCast(first)) *% 0x68) +% 0x26);
        var idx: u32 = 1;
        while (idx <= 3) : (idx += 1) {
            const entry: i32 = @bitCast(rt.sext8(abi.read8(tbl_84 +% idx)));
            if (entry == -1) break;
            if (abi.read8(base88 +% (@as(u32, @intCast(entry)) *% 0x68) +% 0x26) != team0) {
                diff_team = 1;
                break;
            }
        }
        if (diff_team == 0) {
            rt.r[0] = abi.read32(0x0804BC3C);
            rt.r[1] = abi.read32(0x0804BC40);
            if (!hw.syncDisplayRegCall(0x0804BAA5)) return;
        } else {
            rt.r[0] = abi.read32(0x0804BA8C);
            rt.r[1] = abi.read32(0x0804BA90);
            if (!hw.syncDisplayRegCall(0x0804BA39)) return;
            rt.r[0] = abi.read32(0x0804BA94);
            rt.r[1] = abi.read32(0x0804BA98);
            if (!hw.syncDisplayRegCall(0x0804BA41)) return;
        }
    }

    const dst44 = abi.read32(0x0804BC44);
    const arg48 = abi.read32(0x0804BC48);
    const rect_c = abi.read32(0x0804BC4C);
    const rect_54 = abi.read32(0x0804BC54);
    const tbl_50 = abi.read32(0x0804BC50);
    const has_row2 = (@as(i32, @bitCast(rt.sext8(abi.read8(tbl_50 +% 0x4)))) != -1);

    var col: u32 = 0;
    while (col <= 0x1F) : (col += 1) {
        abi.write32(rt.r[13] +% 0x0, arg48);
        rt.r[0] = dst44;
        rt.r[1] = rect_c;
        rt.r[2] = col;
        rt.r[3] = 0x0;
        if (!hw.copyTileRectCall(0x0804BAC3)) return;
        if (has_row2) {
            abi.write32(rt.r[13] +% 0x0, arg48);
            rt.r[0] = dst44;
            rt.r[1] = rect_54;
            rt.r[2] = col;
            rt.r[3] = 0x11;
            if (!hw.copyTileRectCall(0x0804BAE1)) return;
        }
    }

    rt.r[0] = dst44;
    rt.r[1] = abi.read32(0x0804BC58);
    rt.r[2] = 0x80 << 4;
    if (!dma.copyAutoAbiCall(0x0804BAFB)) return;

    abi.write32(rt.r[13] +% 0x0, arg48);
    rt.r[0] = dst44;
    rt.r[1] = abi.read32(0x0804BC5C);
    rt.r[2] = 0x0;
    rt.r[3] = 0x0;
    if (!hw.copyTileRectCall(0x0804BB0B)) return;
    if (has_row2) {
        abi.write32(rt.r[13] +% 0x0, arg48);
        rt.r[0] = dst44;
        rt.r[1] = abi.read32(0x0804BC60);
        rt.r[2] = 0x0;
        rt.r[3] = 0x11;
        if (!hw.copyTileRectCall(0x0804BB27)) return;
    }

    rt.r[0] = abi.read32(0x0804BC64);
    rt.r[1] = 0x80;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804BB31)) return;

    const ptr_68 = abi.read32(0x0804BC68);
    const vram_6c = abi.read32(0x0804BC6C);
    var i: u32 = 0;
    while (i <= 3) : (i += 1) {
        const entry: i32 = @bitCast(rt.sext8(abi.read8(tbl_50 +% i)));
        if (entry == -1) break;
        const co_id = abi.read8(abi.read32(ptr_68) +% (@as(u32, @intCast(entry)) *% 0x68) +% 0x1D);
        rt.r[0] = co_id;
        rt.r[1] = if (diff_team == 0) 0x1 else 0x0;
        if (!abi.call(co.coSubtableEntryReadAbi, 0x0804BB65)) return;
        rt.r[1] = ((i *% 9) << 7) +% vram_6c;
        if (!dma.copyVramCheckedCall(0x0804BB77)) return;
        rt.r[0] = abi.read8(abi.read32(ptr_68) +% (@as(u32, @intCast(entry)) *% 0x68) +% 0x1D);
        rt.r[1] = i +% 0x2;
        if (!abi.call(co.coUnitPaletteUploadSlotAbi, 0x0804BB87)) return;
    }

    var j: u32 = 0;
    while (j <= 3) : (j += 1) {
        const entry: i32 = @bitCast(rt.sext8(abi.read8(tbl_50 +% 0x4 +% j)));
        if (entry == -1) break;
        const co_id = abi.read8(abi.read32(ptr_68) +% (@as(u32, @intCast(entry)) *% 0x68) +% 0x1D);
        rt.r[0] = co_id;
        rt.r[1] = ((j << 20) +% (@as(u32, 0x90) << 16)) >> 16;
        if (!abi.call(co.coTagTilesUploadAbi, 0x0804BBDD)) return;
        rt.r[0] = abi.read8(abi.read32(ptr_68) +% (@as(u32, @intCast(entry)) *% 0x68) +% 0x1D);
        rt.r[1] = j +% 0x6;
        if (!abi.call(co.coUnitPaletteUploadSlotAbi, 0x0804BBED)) return;
    }

    rt.r[0] = 0xD0;
    rt.r[1] = 0x0;
    if (!abi.call(screens.uiScreenRunCopyPalSyncBAbi, 0x0804BC0D)) return;
    rt.r[0] = 0x0;
    rt.r[1] = 0x0;
    if (!abi.call(uiDlgDmaPaletteUpload10Abi, 0x0804BC15)) return;
    rt.r[0] = abi.read32(0x0804BC70);
    rt.r[1] = 0x0;
    if (!abi.call(proc.procSpawnRootAbi, 0x0804BC1D)) return;
    if (!hw.markDisplayDirtyCall(0x0804BC21)) return;
    if (!hw.markBgDirtyCall(0x0804BC25)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804BC29)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0804BC2D)) return;
    rt.r[13] +%= 0x4;
    abi.retLr();
}

fn step64PopAndReturn() void {
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn step64RunCase4(g_ptr: u32) bool {
    const b1e = abi.read8(abi.read32(g_ptr) +% 0x1E);
    const r4: u32 = @as(u8, @truncate(@as(u32, 7) -% b1e));
    const mode = abi.read8(abi.read32(0x0804BE34) +% 0x1);
    const r1 = if (mode == 3) abi.read32(0x0804BE38) else abi.read32(0x0804BEE8);
    const r8 = if (mode == 3) abi.read32(0x0804BE3C) else abi.read32(0x0804BEEC);
    const r7 = if (mode == 3) abi.read32(0x0804BE40) else abi.read32(0x0804BEF0);
    const r5 = abi.read32(0x0804BEF4);
    const r6 = abi.read32(0x0804BEF8);

    abi.write32(rt.r[13] +% 0x0, r6);
    rt.r[0] = r5;
    rt.r[1] = r1;
    rt.r[2] = @as(u16, @truncate(abi.read16(abi.read32(g_ptr) +% 0x3A) +% (r4 +% 1)));
    rt.r[3] = 7;
    if (!hw.copyTileRectCall(0x0804BE69)) return false;

    abi.write32(rt.r[13] +% 0x0, r6);
    rt.r[0] = r5;
    rt.r[1] = r7;
    rt.r[2] = @as(u16, @truncate(abi.read16(abi.read32(g_ptr) +% 0x3A) +% (r4 -% 0x11)));
    rt.r[3] = 7;
    if (!hw.copyTileRectCall(0x0804BE85)) return false;

    var i: u8 = 0;
    while (true) {
        const limit: i32 = @as(i32, @bitCast(rt.sext16(abi.read16(abi.read32(g_ptr) +% 0x1E)))) + 1;
        if (@as(i32, i) >= limit) break;
        const base_y = abi.read16(abi.read32(g_ptr) +% 0x3A);
        abi.write32(rt.r[13] +% 0x0, r6);
        rt.r[0] = r5;
        rt.r[1] = r8;
        rt.r[2] = @as(u16, @truncate(base_y +% (@as(u32, i) -% 9)));
        rt.r[3] = 7;
        if (!hw.copyTileRectCall(0x0804BEB3)) return false;

        abi.write32(rt.r[13] +% 0x0, r6);
        rt.r[0] = r5;
        rt.r[1] = r8;
        rt.r[2] = @as(u16, @truncate(abi.read16(abi.read32(g_ptr) +% 0x3A) +% (@as(u32, i) +% 9)));
        rt.r[3] = 7;
        if (!hw.copyTileRectCall(0x0804BECD)) return false;
        i +%= 1;
    }

    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804BEE3)) return false;
    return abi.call(uiDlgResultMenuStep60Abi, 0x0804BEE7);
}

fn step64Read3ASext(g_ptr: u32, off: u16) u32 {
    return rt.sext16(@truncate(abi.read16(abi.read32(g_ptr) +% 0x3A) +% off));
}

fn step64RunCase5() bool {
    const base_ptr = abi.read32(0x0804C000);
    var r4: u8 = if (abi.read8(base_ptr +% 0x1) == 3) 0xA else 0x8;
    if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x0804BF0F)) return false;
    const r3_meta = rt.r[0];
    const g04 = abi.read32(0x0804C004);
    const r8 = abi.read32(0x0804C008);
    const r6: u32 = 0x8000;
    const r5: u32 = 0;

    abi.write32(rt.r[13] +% 0x0, r6);
    abi.write32(rt.r[13] +% 0x4, r5);
    rt.r[0] = step64Read3ASext(g04, 2);
    rt.r[1] = r4;
    rt.r[2] = r8;
    rt.r[3] = r3_meta;
    if (!sprite_anim.spawnSpriteAnimCall(0x0804BF31)) return false;

    abi.write32(rt.r[13] +% 0x0, r6);
    abi.write32(rt.r[13] +% 0x4, r5);
    rt.r[0] = step64Read3ASext(g04, 0xE);
    rt.r[1] = r4;
    rt.r[2] = r8;
    rt.r[3] = abi.read16(abi.read32(0x0804C00C) +% 0x0);
    if (!sprite_anim.spawnSpriteAnimExCall(0x0804BF4B)) return false;

    r4 +%= 2;
    if (abi.read8(base_ptr +% 0x1) != 3) {
        abi.write32(rt.r[13] +% 0x0, r6);
        abi.write32(rt.r[13] +% 0x4, r5);
        rt.r[0] = step64Read3ASext(g04, 2);
        rt.r[1] = r4;
        rt.r[2] = r8;
        rt.r[3] = abi.read32(0x0804C010);
        if (!sprite_anim.spawnSpriteAnimCall(0x0804BF71)) return false;

        abi.write32(rt.r[13] +% 0x0, r6);
        abi.write32(rt.r[13] +% 0x4, r5);
        rt.r[0] = step64Read3ASext(g04, 0xE);
        rt.r[1] = r4;
        rt.r[2] = r8;
        rt.r[3] = 0;
        if (!sprite_anim.spawnSpriteAnimExCall(0x0804BF89)) return false;

        r4 +%= 2;
        abi.write32(rt.r[13] +% 0x0, r6);
        abi.write32(rt.r[13] +% 0x4, r5);
        rt.r[0] = step64Read3ASext(g04, 2);
        rt.r[1] = r4;
        rt.r[2] = r8;
        rt.r[3] = abi.read32(0x0804C014);
        if (!sprite_anim.spawnSpriteAnimCall(0x0804BFA7)) return false;

        const c18 = abi.read32(0x0804C018);
        const val16 = abi.read16(c18 +% 0xC);
        if (val16 <= 5) {
            abi.write32(rt.r[13] +% 0x0, r6);
            abi.write32(rt.r[13] +% 0x4, r5);
            rt.r[0] = step64Read3ASext(g04, 0xE);
            rt.r[1] = r4;
            rt.r[2] = r8;
            rt.r[3] = val16;
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804BFC7)) return false;
        }
    }

    rt.r[0] = abi.read32(0x0804C01C);
    rt.r[1] = 0;
    if (!abi.call(proc.procSpawnRootAbi, 0x0804BFCF)) return false;
    if (!hw.markDisplayDirtyCall(0x0804BFD3)) return false;

    const p2 = abi.read32(0x0804C004);
    const c18 = abi.read32(0x0804C018);
    const diff: u8 = abi.read8(abi.read32(0x0804C020) +% 0x14) -% abi.read8(c18 +% 0xA);
    const slot3d = abi.read32(p2) +% 0x3D;
    abi.write8(slot3d, diff);
    var ptr_for_57 = p2;
    if (abi.read8(slot3d) != 0 or abi.read16(c18 +% 0xA) == 0) {
        const p58 = abi.read32(0x0804C058);
        abi.write8(abi.read32(p58) +% 0x3D, 0);
        ptr_for_57 = p58;
    } else {
        abi.write8(slot3d, 1);
    }

    if (abi.read8(abi.read32(ptr_for_57) +% 0x3D) == 1) {
        rt.r[0] = 6;
        if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus21Abi, 0x0804C045)) return false;
        if (@as(u8, @truncate(rt.r[0])) != 0) {
            abi.write8(abi.read32(ptr_for_57) +% 0x3D, 0);
        } else {
            rt.r[0] = 6;
            rt.r[1] = 1;
            if (!abi.call(campaign.world_map.campaignMissionFlagReadSlotAbi, 0x0804C065)) return false;
        }
    }
    return abi.call(uiDlgResultMenuStep60Abi, 0x0804BEE7);
}

pub fn uiDlgResultMenuStep64Abi() callconv(.c) void {
    if (!abi.enter(0x0804BD94)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    rt.r[13] -%= 0x8;

    const g_ptr = abi.read32(0x0804BDB8);
    const state = rt.sext16(abi.read16(abi.read32(g_ptr) +% 0x1E));
    if (state <= 0xD) {
        const target = abi.read32(abi.read32(0x0804BDBC) +% (state << 2));
        switch (target & ~@as(u32, 1)) {
            0x0804BDF8 => {
                const mode = abi.read8(abi.read32(0x0804BE08) +% 0x1);
                abi.write16(abi.read32(g_ptr) +% 0x3A, if (mode == 3) 6 else 0);
                if (!step64RunCase4(g_ptr)) return;
            },
            0x0804BE14 => {
                if (!step64RunCase4(g_ptr)) return;
            },
            0x0804BEFC => {
                if (!step64RunCase5()) return;
            },
            0x0804C066 => {
                if (abi.read16(abi.read32(0x0804C078) +% 0xA) == 0) {
                    rt.r[0] = abi.read8(abi.read32(0x0804C07C) +% 0x0);
                    if (!proc.clearProcSlotCall(0x0804C077)) return;
                } else {
                    if (!abi.call(uiDlgResultMenuStep60Abi, 0x0804C085)) return;
                    if (!abi.call(uiDlgResultMenuStep62Abi, 0x0804C089)) return;
                    if (@as(u16, @truncate(rt.r[0])) == 0) {
                        if (!abi.call(uiDlgResultMenuStep60Abi, 0x0804BEE7)) return;
                    }
                }
            },
            0x0804C084 => {
                if (!abi.call(uiDlgResultMenuStep62Abi, 0x0804C089)) return;
                if (@as(u16, @truncate(rt.r[0])) == 0) {
                    if (!abi.call(uiDlgResultMenuStep60Abi, 0x0804BEE7)) return;
                }
            },
            0x0804C090 => {
                rt.r[0] = 0x3C;
                if (!abi.call(uiDlgResultMenuStep61Abi, 0x0804C097)) return;
                if (@as(u16, @truncate(rt.r[0])) != 0) {
                    if (!abi.call(uiDlgResultMenuStep60Abi, 0x0804BEE7)) return;
                }
            },
            0x0804C09E => {
                if (!abi.call(uiDlgResultMenuStep63Abi, 0x0804C0A3)) return;
                if (@as(u16, @truncate(rt.r[0])) == 0) {
                    if (abi.read8(abi.read32(abi.read32(0x0804C0C0)) +% 0x3D) != 0) {
                        rt.r[0] = abi.read32(0x0804C0C4);
                        rt.r[1] = 0;
                        if (!abi.call(proc.procSpawnRootAbi, 0x0804C0BF)) return;
                    }
                    if (!abi.call(uiDlgResultMenuStep60Abi, 0x0804BEE7)) return;
                }
            },
            0x0804C0C8 => {
                rt.r[0] = abi.read32(0x0804C0F0);
                if (!proc.allocProcSlotCall(0x0804C0CF)) return;
                if (@as(u8, @truncate(rt.r[0])) == 0xFF) {
                    rt.r[0] = abi.read8(abi.read32(0x0804C0F4) +% 0x0);
                    if (!proc.clearProcSlotCall(0x0804C0E3)) return;
                }
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }
    step64PopAndReturn();
}

fn step88PopAndReturn() void {
    rt.r[13] +%= 0xC;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn step88RunBlock22(r6: u32) bool {
    const base = abi.read32(r6);
    const diff: u32 = abi.read16(base +% 0x1E) -% abi.read16(base +% 0x20);
    rt.r[0] = 2;
    rt.r[1] = ((diff << 20) +% (@as(u32, 0xA4) << 14)) >> 16;
    return abi.call(uiDlgResultMenuStep76Abi, 0x0804D839);
}

fn step88RunCase8() bool {
    var r5: u32 = 0;
    if (abi.read8(abi.read32(abi.read32(0x0804D300)) +% abi.read32(0x0804D304)) != 0) {
        if (!abi.call(uiDlgResultMenuStep82Abi, 0x0804D2EF)) return false;
        if ((abi.read16(abi.read32(abi.read32(0x0804D308)) +% 0x4) & 2) != 0) {
            r5 = 1;
        } else {
            const p88 = abi.read32(0x0804D388);
            if (abi.read8(abi.read32(p88) +% abi.read32(0x0804D38C)) == 0) {
                step88PopAndReturn();
                return false;
            }
            if ((abi.read16(abi.read32(abi.read32(0x0804D390)) +% 0x4) & 1) != 0) {
                const addr = abi.read32(p88) +% abi.read32(0x0804D394);
                abi.write8(addr, abi.read8(addr) +% 1);
            }
            return true;
        }
    } else {
        if ((abi.read16(abi.read32(abi.read32(0x0804D34C)) +% 0xC) & 2) != 0) {
            if (!abi.call(uiDlgProcTeardown8Abi, 0x0804D31F)) return false;
        }
        if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804D323)) return false;
        if (@as(u8, @truncate(rt.r[0])) == 0) {
            r5 = 1;
        } else {
            return true;
        }
    }
    if (r5 == 1) {
        const p1 = abi.read32(0x0804D350);
        abi.write8(p1 +% 0x1, abi.read8(p1 +% 0x1) & 0xDF);
        abi.write8(abi.read32(abi.read32(0x0804D354)) +% abi.read32(0x0804D358), 0xA);
    }
    return true;
}

fn step88RunCase13() bool {
    if ((abi.read32(abi.read32(0x0804D5E8)) & 1) != 0) {
        const r5 = abi.read32(0x0804D5E0);
        const r3 = abi.read32(r5);
        const r2 = abi.read32(0x0804D5EC);
        const r6 = abi.read32(0x0804D5F0);
        const idx = abi.read8(abi.read16(r3 +% 0x1E) +% r6);
        const val = abi.read32((@as(u32, idx) * 24) +% (r2 +% 0x4));
        const sp_off: u32 = if (val <= abi.read32(0x0804D5F4)) 0 else 2;
        const new_val = abi.read32(r3 +% 0x28) -% abi.read16(rt.r[13] +% sp_off +% 0x8);
        abi.write32(r3 +% 0x28, new_val);
        const target_val = abi.read32(r3 +% 0x2C);
        if (@as(i32, @bitCast(new_val)) < @as(i32, @bitCast(target_val))) {
            abi.write32(r3 +% 0x28, target_val);
            const idx69 = abi.read8(abi.read16(r3 +% 0x1E) +% r6);
            rt.r[0] = abi.read32((@as(u32, idx69) * 24) +% r2);
            if (!abi.call(cutscene.cutsceneScriptSlotSetAbi, 0x0804D5A9)) return false;
            abi.write32(rt.r[13] +% 0x0, 4);
            abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
            rt.r[0] = abi.read32(0x0804D5F8);
            rt.r[1] = 7;
            rt.r[2] = 0xF;
            rt.r[3] = 0x17;
            if (!hw.fillTileRectCall(0x0804D5BF)) return false;
            if (!sound.playSfxCall(0x6C, 0x0804D5C5)) return false;
            const addr106 = abi.read32(r5) +% abi.read32(0x0804D5E4);
            abi.write8(addr106, abi.read8(addr106) +% 1);
        }
        abi.write8(abi.read32(r5) +% abi.read32(0x0804D5FC), 1);
        if (!hw.markDisplayDirtyCall(0x0804D5DD)) return false;
    }
    return true;
}

fn step88RunCase14() bool {
    if (!abi.call(uiDlgResultMenuStep80Abi, 0x0804D605)) return false;
    if (@as(u16, @truncate(rt.r[0])) != 0) return true;

    const r6 = abi.read32(0x0804D624);
    const r2 = abi.read32(r6);
    const r4_addr = r2 +% abi.read32(0x0804D628);
    const b_val = abi.read8(r4_addr);
    if (b_val != 0) {
        abi.write8(r4_addr, b_val -% 1);
        return true;
    }

    var r3 = abi.read16(r2 +% 0x1E);
    const max_idx = abi.read8(r2 +% abi.read32(0x0804D6AC));
    if (r3 < max_idx) {
        var hit_ff = false;
        while (true) {
            const base_98 = abi.read32(0x0804D6B0);
            const dst = r3 +% base_98;
            r3 +%= 1;
            const src_val = abi.read8(r3 +% base_98);
            abi.write8(dst, src_val);
            if (src_val == 0xFF) {
                hit_ff = true;
                break;
            }
            if (r3 >= abi.read8(abi.read32(r6) +% abi.read32(0x0804D6E4))) break;
        }
        if (hit_ff) {
            const r4_108 = abi.read32(0x0804D6E4);
            const addr_108 = abi.read32(r6) +% r4_108;
            abi.write8(addr_108, abi.read8(addr_108) -% 1);
            const r2_108 = abi.read32(r6);
            const r0_108 = abi.read16(r2_108 +% 0x20);
            var go_110 = (r0_108 == 0);
            if (!go_110) {
                const diff_109: i32 = @as(i32, abi.read8(r2_108 +% r4_108)) - @as(i32, r0_108);
                if (diff_109 > 3) go_110 = true;
            }
            if (!go_110) {
                abi.write16(r2_108 +% 0x20, r0_108 -% 1);
                const r0_111 = abi.read16(r2_108 +% 0x1E);
                if (r0_111 == abi.read8(r2_108 +% r4_108)) {
                    const r1_112 = abi.read32(r6);
                    abi.write16(r1_112 +% 0x1E, abi.read16(r1_112 +% 0x1E) -% 1);
                } else {
                    abi.write16(r2_108 +% 0x1E, r0_111 -% 1);
                    go_110 = true;
                }
            }
            if (go_110) {
                const r1_110 = abi.read32(r6);
                if (abi.read16(r1_110 +% 0x1E) >= abi.read8(r1_110 +% abi.read32(0x0804D6AC))) {
                    abi.write16(r1_110 +% 0x1E, abi.read16(r1_110 +% 0x1E) -% 1);
                }
            }
            abi.write8(abi.read32(r6) +% 0x30, 1);
            if (!abi.call(uiDlgResultMenuStep78Abi, 0x0804D69D)) return false;
            const addr_115 = abi.read32(r6) +% abi.read32(0x0804D6B4);
            abi.write8(addr_115, abi.read8(addr_115) +% 1);
        }
    }

    const r0_89 = abi.read32(0x0804D6E8);
    if (abi.read8(abi.read32(r0_89) +% abi.read32(0x0804D6E4)) == 0) {
        abi.write8(abi.read32(r0_89) +% abi.read32(0x0804D6EC), 9);
        return true;
    }
    if (!step88RunBlock22(r0_89)) return false;
    step88PopAndReturn();
    return false;
}

pub fn uiDlgResultMenuStep88Abi() callconv(.c) void {
    if (!abi.enter(0x0804D240)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0xC;

    rt.r[0] = rt.r[13] +% 0x8;
    rt.r[1] = abi.read32(0x0804D294);
    rt.r[2] = 4;
    if (!abi.call(crt.cMemcpy, 0x0804D251)) return;

    const g_ptr = abi.read32(0x0804D298);
    if (abi.read8(abi.read32(g_ptr) +% abi.read32(0x0804D29C)) != 0) {
        if (!abi.call(uiDlgResultMenuStep81Abi, 0x0804D263)) return;
        if (@as(u16, @truncate(rt.r[0])) != 0) {
            step88PopAndReturn();
            return;
        }
        rt.r[0] = abi.read32(abi.read32(0x0804D2A0));
        if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804D273)) return;
        abi.write8(abi.read32(g_ptr) +% abi.read32(0x0804D2A4), 0xB);
    }

    const state = abi.read8(abi.read32(g_ptr) +% abi.read32(0x0804D2A4));
    if (state <= 0xB) {
        const target = abi.read32(abi.read32(0x0804D2A8) +% (@as(u32, state) << 2));
        switch (target & ~@as(u32, 1)) {
            0x0804D2DC => {
                if (!step88RunCase8()) return;
            },
            0x0804D398 => {
                if (!abi.call(uiDlgResultMenuStep81Abi, 0x0804D39D)) return;
                if (@as(u16, @truncate(rt.r[0])) == 0) {
                    const r4 = abi.read32(0x0804D3DC);
                    const idx = abi.read8(abi.read16(abi.read32(r4) +% 0x1E) +% abi.read32(0x0804D3D8));
                    rt.r[0] = abi.read32((@as(u32, idx) * 24) +% (abi.read32(0x0804D3D4) +% 0x14));
                    if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804D3C3)) return;
                    rt.r[0] = abi.read32(0x0804D3E0);
                    rt.r[1] = 0;
                    if (!abi.call(proc.procSpawnRootAbi, 0x0804D3CB)) return;
                    const addr = abi.read32(r4) +% abi.read32(0x0804D3E4);
                    abi.write8(addr, abi.read8(addr) +% 1);
                }
            },
            0x0804D3E8 => {
                if ((abi.read16(abi.read32(abi.read32(0x0804D404)) +% 0xC) & 2) != 0) {
                    if (!abi.call(uiDlgProcTeardown8Abi, 0x0804D3FB)) return;
                    abi.write8(abi.read32(abi.read32(0x0804D408)) +% abi.read32(0x0804D40C), 8);
                } else {
                    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804D415)) return;
                    if (@as(u8, @truncate(rt.r[0])) == 0) {
                        const r4 = abi.read32(0x0804D440);
                        abi.write8(abi.read32(r4) +% abi.read32(0x0804D444), 0);
                        if (abi.read16(abi.read32(0x0804D448)) == 1) {
                            rt.r[0] = abi.read32(0x0804D44C);
                            if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804D437)) return;
                            abi.write8(abi.read32(r4) +% abi.read32(0x0804D450), 7);
                        } else {
                            const r3 = abi.read32(r4);
                            const idx = abi.read8(abi.read16(r3 +% 0x1E) +% abi.read32(0x0804D488));
                            const limit = abi.read32((@as(u32, idx) * 24) +% (abi.read32(0x0804D484) +% 0x4));
                            if (abi.read32(r3 +% 0x28) >= limit) {
                                rt.r[0] = abi.read32(0x0804D4A4);
                                if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804D49B)) return;
                                const addr = abi.read32(r4) +% abi.read32(0x0804D4A8);
                                abi.write8(addr, abi.read8(addr) +% 1);
                            } else {
                                rt.r[0] = abi.read32(0x0804D48C);
                                if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804D479)) return;
                                abi.write8(abi.read32(r4) +% abi.read32(0x0804D490), 7);
                            }
                        }
                    }
                }
            },
            0x0804D4AC => {
                if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804D4B1)) return;
                if (@as(u8, @truncate(rt.r[0])) == 0) {
                    const r5 = abi.read32(0x0804D520);
                    abi.write8(abi.read32(r5) +% abi.read32(0x0804D524), 0x2D);
                    const r3 = abi.read32(r5);
                    const r4 = abi.read32(0x0804D52C);
                    const idx = abi.read8(abi.read16(r3 +% 0x1E) +% r4);
                    const val = abi.read32((@as(u32, idx) * 24) +% (abi.read32(0x0804D528) +% 0x4));
                    abi.write32(r3 +% 0x2C, abi.read32(r3 +% 0x28) -% val);
                    rt.r[0] = idx;
                    if (!abi.call(screens.uiDispatchSlotCallbackPairAbi, 0x0804D4ED)) return;
                    const r0_68 = abi.read32(r5);
                    const r3_68 = abi.read16(r0_68 +% 0x1E);
                    const diff_68: u32 = r3_68 -% abi.read16(r0_68 +% 0x20);
                    rt.r[0] = 1;
                    rt.r[1] = ((diff_68 << 25) +% (@as(u32, 0xA0) << 19)) >> 24;
                    rt.r[2] = abi.read32(0x0804D530);
                    rt.r[3] = abi.read8(r3_68 +% r4);
                    abi.write32(rt.r[13] +% 0x0, 4);
                    if (!abi.call(uiDlgTextPanelDraw2Abi, 0x0804D50F)) return;
                    if (!hw.markDisplayDirtyCall(0x0804D513)) return;
                    const addr = abi.read32(r5) +% abi.read32(0x0804D534);
                    abi.write8(addr, abi.read8(addr) +% 1);
                }
            },
            0x0804D538 => {
                if (!sound.playSfxCall(0x6B, 0x0804D53F)) return;
                const addr = abi.read32(abi.read32(0x0804D5E0)) +% abi.read32(0x0804D5E4);
                abi.write8(addr, abi.read8(addr) +% 1);
                if (!step88RunCase13()) return;
            },
            0x0804D54C => {
                if (!step88RunCase13()) return;
            },
            0x0804D600 => {
                if (!step88RunCase14()) return;
            },
            0x0804D6F0 => {
                if ((abi.read16(abi.read32(abi.read32(0x0804D71C)) +% 0xC) & 2) != 0) {
                    if (!abi.call(uiDlgProcTeardown8Abi, 0x0804D703)) return;
                }
                if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804D707)) return;
                if (@as(u8, @truncate(rt.r[0])) == 0) {
                    abi.write8(abi.read32(abi.read32(0x0804D720)) +% abi.read32(0x0804D724), 8);
                }
            },
            0x0804D728 => {
                if (!abi.call(uiDlgResultMenuStep80Abi, 0x0804D72D)) return;
                if (@as(u16, @truncate(rt.r[0])) == 0) {
                    if (!abi.call(uiDlgBgTileSetup17Abi, 0x0804D739)) return;
                    abi.write8(abi.read32(abi.read32(0x0804D744)) +% abi.read32(0x0804D748), 0);
                }
            },
            0x0804D74C => {
                if (!abi.call(uiDlgResultMenuStep81Abi, 0x0804D751)) return;
                if (@as(u16, @truncate(rt.r[0])) == 0) {
                    rt.r[0] = abi.read32(0x0804D76C);
                    if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804D75F)) return;
                    abi.write8(abi.read32(abi.read32(0x0804D770)) +% abi.read32(0x0804D774), 0);
                }
            },
            0x0804D778 => {
                const r4 = abi.read32(0x0804D7C4);
                const r0 = abi.read32(r4);
                var write_b = false;
                if (abi.read8(r0 +% abi.read32(0x0804D7C8)) != abi.read8(r0 +% abi.read32(0x0804D7CC))) {
                    write_b = true;
                } else {
                    if (!abi.call(uiDlgResultMenuStep81Abi, 0x0804D791)) return;
                    if (@as(u16, @truncate(rt.r[0])) == 0) {
                        const r1_77 = abi.read32(r4);
                        const r0_77 = abi.read8(abi.read32(0x0804D7D0)) & 3;
                        const r2_77 = abi.read32(0x0804D7D4);
                        abi.write8(r1_77 +% r2_77, r0_77);
                        const idx77 = abi.read8(abi.read32(r4) +% r2_77);
                        rt.r[0] = abi.read32((@as(u32, idx77) << 2) +% abi.read32(0x0804D7D8));
                        if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804D7B9)) return;
                        write_b = true;
                    }
                }
                if (write_b) {
                    abi.write8(abi.read32(r4) +% abi.read32(0x0804D7DC), 0xB);
                }
            },
            0x0804D7E0 => {
                if (abi.read8(abi.read32(abi.read32(0x0804D800)) +% abi.read32(0x0804D804)) != 0) {
                    rt.r[0] = abi.read32(0x0804D808);
                    rt.r[1] = 0;
                    if (!abi.call(proc.procSpawnRootAbi, 0x0804D7F7)) return;
                }
                rt.r[0] = abi.read8(abi.read32(0x0804D80C));
                if (!proc.clearProcSlotCall(0x0804D7FF)) return;
                step88PopAndReturn();
                return;
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }

    const r6_7 = abi.read32(0x0804D840);
    if (abi.read8(abi.read32(r6_7) +% abi.read32(0x0804D844)) != 0) {
        if (!step88RunBlock22(r6_7)) return;
    }
    step88PopAndReturn();
}

pub fn uiDlgResultMenuStep98Abi() callconv(.c) void {
    if (!abi.enter(0x0804DCA8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 0x4;

    rt.r[0] = 0x44;
    if (!abi.call(sprite_anim.spriteDescLoadSlotBAbi, 0x0804DCB3)) return;
    rt.r[0] = abi.read32(0x0804DD1C);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0804DCB9)) return;
    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x0804DCBF)) return;

    const r5 = abi.read32(0x0804DD20);
    const p5 = abi.read32(r5);
    abi.write16(p5 +% 0x1E, 0);
    abi.write16(p5 +% 0x2C, 0);
    abi.write16(p5 +% 0x2E, 0);
    abi.write8(p5 +% 0x49, 0);
    abi.write8(p5 +% 0x59, 0);
    abi.write8(p5 +% 0x78, 0);
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x0804DCE1)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x0804DCE5)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x0804DCE9)) return;
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804DCED)) return;

    const r2_7 = abi.read32(0x0804DD24);
    abi.write8(r2_7, 0);
    const r6_7 = abi.read32(0x0804DD28);
    while (true) {
        const idx = abi.read8(r2_7);
        abi.write8(abi.read32(r5) +% 0x5A +% idx, abi.read8((@as(u32, idx) << 2) +% r6_7 +% 0x24));
        const word = abi.read32((@as(u32, idx) << 2) +% r6_7 +% 0x24);
        if (((word << 12) >> 20) == 0) break;
        abi.write8(r2_7, idx +% 1);
    }

    if (!abi.call(uiDlgResultMenuStep119Abi, 0x0804DD31)) return;
    if (!abi.call(uiDlgResultMenuStep97Abi, 0x0804DD35)) return;

    abi.write8(abi.read32(r5) +% 0x48, 1);
    const r4_12 = abi.read32(0x0804DDE4);
    const table_base = (@as(u32, abi.read8(r6_7 +% 0x20)) << 2) +% r4_12;
    var r3_12 = abi.read8(table_base);
    abi.write8(abi.read32(r5) +% 0x4D, r3_12);
    if (@as(i8, @bitCast(abi.read8(table_base +% 1))) >= 0) {
        r3_12 = abi.read8(table_base +% 1);
        const p48 = abi.read32(r5) +% 0x48;
        abi.write8(p48, abi.read8(p48) +% 1);
    }
    abi.write8(abi.read32(r5) +% 0x4E, r3_12);
    const table_base2 = (@as(u32, abi.read8(r6_7 +% 0x20)) << 2) +% r4_12;
    if (@as(i8, @bitCast(abi.read8(table_base2 +% 2))) >= 0) {
        r3_12 = abi.read8(table_base2 +% 2);
        const p48 = abi.read32(r5) +% 0x48;
        abi.write8(p48, abi.read8(p48) +% 1);
    }
    abi.write8(abi.read32(r5) +% 0x4F, r3_12);

    if (!abi.call(uiDlgResultMenuStep96Abi, 0x0804DD95)) return;
    if (!abi.call(uiDlgResultMenuStep95Abi, 0x0804DD99)) return;
    abi.write8(abi.read32(r5) +% 0x4B, @truncate(rt.r[0]));

    rt.r[0] = abi.read8(abi.read32(r5) +% 0x4D);
    if (!abi.call(uiDlgResultMenuStep94Abi, 0x0804DDA9)) return;
    rt.r[1] = abi.read32(0x0804DDE8);
    rt.r[2] = 0x80;
    if (!dma.copyAutoAbiCall(0x0804DDB1)) return;

    rt.r[0] = abi.read8(abi.read32(r5) +% 0x4E);
    if (!abi.call(uiDlgResultMenuStep94Abi, 0x0804DDBB)) return;
    rt.r[1] = abi.read32(0x0804DDEC);
    rt.r[2] = 0x80;
    if (!dma.copyAutoAbiCall(0x0804DDC3)) return;

    rt.r[0] = abi.read8(abi.read32(r5) +% 0x4F);
    if (!abi.call(uiDlgResultMenuStep94Abi, 0x0804DDCD)) return;
    rt.r[1] = abi.read32(0x0804DDF0);
    rt.r[2] = 0x80;
    if (!dma.copyAutoAbiCall(0x0804DDD5)) return;

    const has_21 = abi.read8(r6_7 +% 0x21) != 0;
    rt.r[0] = if (has_21) @as(u32, 5) else 4;
    rt.r[1] = 0x28;
    rt.r[2] = 0xC;
    rt.r[3] = if (has_21) @as(u32, 3) else 0;
    if (!abi.call(uiDlgResultMenuStep32Abi, 0x0804DE03)) return;

    abi.write32(rt.r[13] +% 0x0, abi.read32(0x0804DEE8));
    rt.r[0] = abi.read32(0x0804DEE0);
    rt.r[1] = abi.read32(0x0804DEE4);
    rt.r[2] = 0;
    rt.r[3] = 1;
    if (!hw.copyTileRectCall(0x0804DE13)) return;

    rt.r[0] = abi.read32(0x0804DEEC);
    rt.r[1] = 0x40;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804DE1D)) return;

    var r4_loop: u8 = 0;
    const r5_loop = abi.read32(0x0804DEF0);
    const r6_loop = abi.read32(0x0804DEF4);
    while (r4_loop < abi.read8(abi.read32(r5_loop) +% 0x48)) : (r4_loop +%= 1) {
        rt.r[0] = abi.read8(abi.read32(r5_loop) +% 0x4D +% r4_loop);
        if (!abi.call(co.coUnitPalettePtrAbi, 0x0804DE3B)) return;
        rt.r[1] = (@as(u32, r4_loop) << 5) +% (@as(u32, 0xA8) << 2);
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x0804DE49)) return;

        const co_id = abi.read8(abi.read32(r5_loop) +% 0x4D +% r4_loop);
        const b_off = abi.read8((@as(u32, co_id) * 36) +% r6_loop +% 0xB);
        rt.r[0] = (@as(u32, b_off) << 8) +% abi.read32(0x0804DEF8);
        rt.r[1] = (@as(u32, r4_loop) << 8) +% abi.read32(0x0804DEFC);
        rt.r[2] = 0x80 << 1;
        if (!dma.copyAutoAbiCall(0x0804DE6F)) return;
    }

    const r6_32 = abi.read32(0x0804DF00);
    const r5_32 = abi.read32(0x0804DF04);
    rt.r[0] = (@as(u32, abi.read8(r6_32 +% 0xC)) << 5) +% r5_32;
    rt.r[1] = abi.read32(0x0804DF08);
    rt.r[2] = 0x80 << 2;
    if (!dma.copyAutoAbiCall(0x0804DE93)) return;

    rt.r[0] = abi.read32(0x0804DF0C);
    rt.r[1] = 0xD8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804DE9F)) return;

    const r4_36 = abi.read32(0x0804DEF0);
    rt.r[0] = abi.read8(abi.read32(r4_36) +% 0x4B);
    rt.r[1] = 0x7D;
    if (!abi.call(co.coTagTilesUploadAbi, 0x0804DEAD)) return;

    const b38 = abi.read8((@as(u32, abi.read8(abi.read32(0x0804DF14) +% 0x20)) << 2) +% abi.read32(0x0804DF10) +% 0x3);
    if ((b38 >> 5) == 0) {
        rt.r[0] = abi.read8(abi.read32(r4_36) +% 0x4B);
        if (!abi.call(uiDlgResultMenuStep94Abi, 0x0804DECB)) return;
        rt.r[1] = abi.read32(0x0804DF18);
        rt.r[2] = 0x80;
        if (!dma.copyAutoAbiCall(0x0804DED3)) return;
        rt.r[0] = abi.read8(abi.read32(r4_36) +% 0x4B);
        rt.r[1] = 8;
        if (!abi.call(co.coUnitPaletteUploadSlotAbi, 0x0804DEDF)) return;
    } else {
        rt.r[0] = (@as(u32, abi.read8(r6_32 +% 0x1)) << 5) +% r5_32;
        rt.r[1] = abi.read32(0x0804E010);
        rt.r[2] = 0x80;
        if (!dma.copyAutoAbiCall(0x0804DF2B)) return;
        rt.r[0] = abi.read32(0x0804E014);
        rt.r[1] = 0xC0 << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x0804DF37)) return;
        rt.r[0] = (@as(u32, abi.read8(r6_32 +% 0x0)) << 5) +% r5_32;
        rt.r[1] = abi.read32(0x0804E018);
        rt.r[2] = 0x80 << 1;
        if (!dma.copyAutoAbiCall(0x0804DF47)) return;
        rt.r[0] = abi.read32(0x0804E01C);
        rt.r[1] = 0x90 << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x0804DF53)) return;
    }

    rt.r[0] = abi.read32(0x0804E020);
    rt.r[1] = 0xC8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804DF5F)) return;

    const r6_49 = abi.read32(0x0804E024);
    const r5_49 = abi.read32(0x0804E028);
    rt.r[0] = (@as(u32, abi.read8(r6_49 +% 0x2)) << 5) +% r5_49;
    rt.r[1] = abi.read32(0x0804E02C);
    rt.r[2] = 0xE0 << 1;
    if (!dma.copyAutoAbiCall(0x0804DF73)) return;

    rt.r[0] = abi.read32(0x0804E030);
    rt.r[1] = 0xD0 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804DF7F)) return;

    rt.r[0] = (@as(u32, abi.read8(r6_49 +% 0x3)) << 5) +% r5_49;
    rt.r[1] = abi.read32(0x0804E034);
    rt.r[2] = 0x80;
    if (!dma.copyAutoAbiCall(0x0804DF8D)) return;

    rt.r[0] = (@as(u32, abi.read8(r6_49 +% 0x7)) << 5) +% r5_49;
    rt.r[1] = abi.read32(0x0804E038);
    rt.r[2] = 0x80;
    if (!dma.copyAutoAbiCall(0x0804DF9B)) return;

    rt.r[0] = abi.read32(0x0804E03C);
    rt.r[1] = abi.read32(0x0804E040);
    if (!hw.syncDisplayRegCall(0x0804DFA3)) return;

    const r4_54 = abi.read32(0x0804E044);
    rt.r[0] = r4_54;
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804DFB1)) return;

    rt.r[0] = r4_54;
    rt.r[1] = 0xA0 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804DFBD)) return;

    rt.r[0] = (@as(u32, abi.read8(r6_49 +% 0xB)) << 5) +% r5_49;
    rt.r[1] = abi.read32(0x0804E048);
    rt.r[2] = 0x20;
    if (!dma.copyAutoAbiCall(0x0804DFCB)) return;

    rt.r[0] = 0xA3;
    rt.r[1] = 0;
    rt.r[2] = 0xD;
    if (!abi.call(intel.uiIntelCopyPalSyncRegAbi, 0x0804DFD5)) return;

    rt.r[0] = abi.read32(0x0804E04C);
    rt.r[1] = 0xE8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804DFE1)) return;

    if (!hw.markDisplayDirtyCall(0x0804DFE5)) return;
    if (!hw.markBgDirtyCall(0x0804DFE9)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804DFED)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0804DFF1)) return;
    if (!abi.call(screens.uiApplyBlendPreset4418Abi, 0x0804DFF5)) return;

    const b64 = abi.read8(abi.read8(abi.read32(0x0804E054)) +% (abi.read32(abi.read32(0x0804E050)) +% 0x5A));
    rt.r[0] = if (b64 == 0x20) @as(u32, 0xDC) else 0xCE;
    if (!abi.call(sound.switchBgmAndSyncVolume, if (b64 == 0x20) @as(u32, 0x0804E00D) else 0x0804E05F)) return;

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiDlgResultMenuStep110Abi() callconv(.c) void {
    if (!abi.enter(0x0804E8E4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0xC;

    var cur_r9: u32 = rt.r[9];
    rt.r[0] = 0x28;
    rt.r[1] = 0xC;
    if (!abi.call(uiDlgResultMenuStep33Abi, 0x0804E8F9)) return;

    const p_a4 = abi.read32(0x0804E9A4);
    const p_a8 = abi.read32(0x0804E9A8);
    const count1: u8 = abi.read8(abi.read32(p_a8) +% 0x48);
    var sp8: u32 = abi.read16((@as(u32, count1 -% 1) << 1) +% p_a4) -% 1;
    var idx1: u16 = 0;
    while (@as(i16, @bitCast(idx1)) < @as(i32, abi.read8(abi.read32(p_a8) +% 0x48))) {
        const s_idx: i32 = @as(i16, @bitCast(idx1));
        const base = abi.read32(p_a8);
        const u16_50 = abi.read16(base +% 0x50 +% @as(u32, @bitCast(s_idx << 1)));
        const cnt = abi.read8(base +% 0x48);
        const b_pos = abi.read16((@as(u32, cnt -% 1) << 1) +% p_a4);
        const y_val: i32 = @as(i16, @truncate((@as(i32, b_pos) + s_idx * 3) * 8 + 6));
        rt.r[0] = (0x10 -% u16_50) & abi.read32(0x0804E9AC);
        rt.r[1] = @bitCast(y_val);
        rt.r[2] = abi.read32(0x0804E9B4);
        rt.r[3] = ((@as(u32, @bitCast(s_idx << 2)) +% 0x6D) | abi.read32(0x0804E9B0)) & 0xFFFF;
        if (!hw.drawDispatchCall(0x0804E96D)) return;

        const base6 = abi.read32(p_a8);
        if (abi.read8(base6 +% 0x59) != 0) {
            const p56 = base6 +% 0x56 +% @as(u32, @bitCast(s_idx));
            if (rt.sext16(abi.read16(base6 +% 0x1E)) == @as(u32, @bitCast(s_idx))) {
                var v: i8 = @bitCast(abi.read8(p56) +% 4);
                if (v > 0x24) v = 0x24;
                abi.write8(p56, @bitCast(v));
            } else {
                var v: i8 = @bitCast(abi.read8(p56) -% 6);
                if (v < 0) v = 0;
                abi.write8(p56, @bitCast(v));
            }
        }

        const base9 = abi.read32(p_a8);
        const v56: i32 = @as(i8, @bitCast(abi.read8(base9 +% 0x56 +% @as(u32, @bitCast(s_idx)))));
        const v50: u32 = abi.read16(base9 +% 0x50 +% @as(u32, @bitCast(s_idx << 1)));
        rt.r[0] = @as(u32, @bitCast(v56 -% @as(i32, @bitCast(v50)))) & abi.read32(0x0804EA2C);
        rt.r[1] = rt.sext16(@truncate(sp8 << 3));
        rt.r[2] = abi.read32(0x0804EA30);
        rt.r[3] = ((@as(u32, @bitCast(s_idx << 3)) +% 0x10) | (@as(u32, @bitCast(s_idx + 5)) << 12)) & 0xFFFF;
        if (!hw.drawDispatchCall(0x0804EA15)) return;

        const base14 = abi.read32(p_a8);
        const r5_21 = if (abi.read8(base14 +% 0x79) == 0xFF)
            abi.read8(base14 +% 0x5A +% abi.read8(abi.read32(0x0804EA34)))
        else
            abi.read8(base14 +% 0x79 +% @as(u32, @bitCast(s_idx)));

        if (s_idx == 1) {
            cur_r9 = @as(u16, @bitCast(@as(i16, @as(i8, @bitCast(abi.read8((@as(u32, r5_21) << 2) +% abi.read32(0x0804EA74) +% 1))))));
        } else if (s_idx == 0) {
            cur_r9 = @as(u16, @bitCast(@as(i16, @as(i8, @bitCast(abi.read8((@as(u32, r5_21) << 2) +% abi.read32(0x0804EA60)))))));
        } else if (s_idx == 2) {
            cur_r9 = @as(u16, @bitCast(@as(i16, @as(i8, @bitCast(abi.read8((@as(u32, r5_21) << 2) +% abi.read32(0x0804EBD8) +% 2))))));
        }

        rt.r[0] = r5_21;
        rt.r[1] = cur_r9;
        rt.r[2] = abi.read8(abi.read32(0x0804EBDC) +% 0x21);
        if (!abi.call(sprite_anim.spritePoolAllocBasicAbi, 0x0804EA99)) return;

        const r5_43 = @as(u16, @truncate(rt.r[0]));
        if (r5_43 <= 5) {
            const base48 = abi.read32(p_a8);
            const v56_48: i32 = @as(i8, @bitCast(abi.read8(base48 +% 0x56 +% @as(u32, @bitCast(s_idx)))));
            const v50_48: u32 = abi.read16(base48 +% 0x50 +% @as(u32, @bitCast(s_idx << 1)));
            rt.r[0] = (@as(u32, @bitCast(v56_48 -% @as(i32, @bitCast(v50_48)))) +% 0x1D) & abi.read32(0x0804EBE0);
            rt.r[1] = ((sp8 << 19) +% abi.read32(0x0804EBE4)) >> 16;
            rt.r[2] = (5 -% r5_43) & 0xFFFF;
            rt.r[3] = 1;
            abi.write32(rt.r[13] +% 0x0, 0xA3);
            abi.write32(rt.r[13] +% 0x4, 0xD);
            if (!abi.call(intel.uiIntelDrawRankBadgeAbi, 0x0804EAE3)) return;
        }

        sp8 = ((sp8 << 16) +% (@as(u32, 0xC0) << 10)) >> 16;
        idx1 +%= 1;
    }

    rt.r[0] = abi.read32(0x0804EBEC);
    rt.r[1] = 0x7F;
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x0804EB13)) return;

    const p_e8 = abi.read32(0x0804EBE8);
    const p30 = abi.read32(p_e8) +% 0x30;
    var r5_7 = abi.read8(p30);
    if (r5_7 > 0x17) {
        r5_7 = 0;
        abi.write8(p30, 0);
    }
    rt.r[0] = r5_7;
    rt.r[1] = 6;
    if (!math.divUnsigned32Call(0x0804EB33)) return;

    const r4_15 = @as(u8, @truncate(rt.r[0]));
    abi.write8(p30, r5_7 +% 1);
    const r6_15 = abi.read32(0x0804EBF0);
    const r5_15 = abi.read32(0x0804EBF4);
    rt.r[0] = (@as(u32, abi.read8(r6_15 +% r4_15 +% 3)) << 5) +% r5_15;
    rt.r[1] = abi.read32(0x0804EBF8);
    rt.r[2] = 0x80;
    if (!dma.copyAutoAbiCall(0x0804EB53)) return;

    rt.r[0] = (@as(u32, abi.read8(r6_15 +% r4_15 +% 7)) << 5) +% r5_15;
    rt.r[1] = abi.read32(0x0804EBFC);
    rt.r[2] = 0x80;
    if (!dma.copyAutoAbiCall(0x0804EB65)) return;

    const r10_22: u32 = (0 -% abi.read16(abi.read32(0x0804EC00))) & 0xFFFF;
    const r9_22: u32 = (0 -% abi.read16(abi.read32(0x0804EC04))) & 0xFFFF;
    const r8_22: u32 = abi.read8(abi.read32(0x0804EC08));
    const r3_22 = abi.read32(p_e8);
    var r7_44: u32 = 0;
    if (abi.read8(r3_22 +% 0x79) == 0xFF) {
        const r6_25: u32 = if (abi.read8(r3_22 +% 0x46) > 1) 0x60 else 0x68;
        const b_31 = abi.read8(r3_22 +% 0x5A +% r8_22);
        const entry_31 = (@as(u32, b_31) << 2) +% abi.read32(0x0804EC0C);
        rt.r[0] = (abi.read16(entry_31) +% r10_22) & abi.read32(0x0804EBE0);
        rt.r[1] = (abi.read16(entry_31 +% 2) +% r9_22) & 0xFF;
        rt.r[2] = abi.read32(0x0804EC10);
        rt.r[3] = r6_25 | (@as(u32, 0xE0) << 6);
        if (!hw.drawDispatchCall(0x0804EBD3)) return;
        r7_44 = r8_22 << 16;
    } else {
        var idx_26: u16 = 0;
        while (@as(i16, @bitCast(idx_26)) < @as(i32, abi.read8(abi.read32(p_e8) +% 0x48))) : (idx_26 +%= 1) {
            const base_26 = abi.read32(p_e8);
            const is_sel = (idx_26 == abi.read16(base_26 +% 0x1E));
            const r5_46: u32 = if (is_sel and abi.read8(base_26 +% 0x46) > 1) 4 else 3;
            const r6_46: u32 = if (is_sel) 0x60 else 0x68;
            const b_46 = abi.read8(base_26 +% 0x79 +% idx_26);
            const entry_46 = (@as(u32, b_46) << 2) +% abi.read32(0x0804ED70);
            rt.r[0] = (abi.read16(entry_46) +% r10_22) & abi.read32(0x0804ED74);
            rt.r[1] = (abi.read16(entry_46 +% 2) +% r9_22) & 0xFF;
            rt.r[2] = abi.read32(0x0804ED78);
            rt.r[3] = (r6_46 | (r5_46 << 12) | (@as(u32, 0x80) << 4)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x0804EC79)) return;
        }
        rt.r[0] = abi.read32(abi.read32(0x0804ED7C));
        rt.r[1] = 0x78;
        if (!math.modUnsigned32Call(0x0804EC97)) return;
        rt.r[0] >>= 2;
        rt.r[1] = 0xF;
        if (!math.modUnsigned32Call(0x0804EC9F)) return;
        rt.r[0] = ((rt.r[0] << 16) >> 15) +% abi.read32(0x0804ED80);
        rt.r[1] = 0xA7 << 2;
        rt.r[2] = 2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804ECB1)) return;
        r7_44 = r8_22 << 16;
    }

    if (r7_44 != 0) {
        var r4_50: i32 = @as(i32, abi.read8(abi.read32(0x0804ED84))) - 1;
        while (r4_50 >= 0) : (r4_50 -= 1) {
            const b_57 = abi.read8(abi.read32(abi.read32(0x0804ED88)) +% 0x5A +% @as(u32, @bitCast(r4_50)));
            const entry_57 = (@as(u32, b_57) << 2) +% abi.read32(0x0804ED70);
            rt.r[0] = (abi.read16(entry_57) +% r10_22) & abi.read32(0x0804ED74);
            rt.r[1] = (abi.read16(entry_57 +% 2) +% r9_22) & 0xFF;
            rt.r[2] = abi.read32(0x0804ED78);
            rt.r[3] = abi.read32(0x0804ED8C);
            if (!hw.drawDispatchCall(0x0804ECF1)) return;
        }
    }

    rt.r[0] = abi.read32(abi.read32(0x0804ED7C));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x0804ED03)) return;
    const r5_56 = (rt.r[0] << 14) >> 16;
    var r4_56: i16 = 0;
    while (true) {
        rt.r[0] = r5_56 +% @as(u32, @bitCast(@as(i32, r4_56)));
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x0804ED19)) return;
        rt.r[0] = (rt.r[0] << 1) +% abi.read32(0x0804ED90);
        const r4_next: u32 = @as(u32, @bitCast(@as(i32, r4_56))) +% 1;
        rt.r[1] = ((r4_next << 17) +% (@as(u32, 0xD0) << 18)) >> 16;
        rt.r[2] = 2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804ED31)) return;
        r4_56 = @truncate(@as(i32, @bitCast(r4_next)));
        if (r4_56 > 7) break;
    }

    const p_88 = abi.read32(abi.read32(0x0804ED88));
    abi.write8(p_88 +% 0x4A, 0);
    if ((abi.read16(abi.read32(abi.read32(0x0804ED94))) & 3) != 0) {
        abi.write8(p_88 +% 0x4A, abi.read8(p_88 +% 0x4A) +% 1);
    }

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

pub fn uiDlgResultMenuStep36Abi() callconv(.c) void {
    if (!abi.enter(0x08049B28)) return;
    const val = abi.read8(abi.read32(0x08049B38) +% 0x1D);
    rt.r[0] = if (val == 4) 1 else 0;
    abi.retLr();
}

pub fn uiDlgResultMenuStep39Abi() callconv(.c) void {
    if (!abi.enter(0x08049C8C)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08049C98);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn uiDlgResultMenuStep52Abi() callconv(.c) void {
    if (!abi.enter(0x0804B250)) return;
    const ptr = abi.read32(abi.read32(0x0804B264));
    if (abi.read8(ptr +% 0x2A) != 0) {
        abi.write16(abi.read32(0x0804B268), 1);
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep60Abi() callconv(.c) void {
    if (!abi.enter(0x0804BC74)) return;
    abi.fetches(11);
    rt.r[0] = abi.read32(0x0804BC88);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
    abi.setRegNz(&rt.r[2], 0x0);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
    abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[2]));
    abi.write16(rt.r[0] +% 0x28, @truncate(rt.r[2]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn uiDlgResultMenuStep61Abi() callconv(.c) void {
    if (!abi.enter(0x0804BC8C)) return;
    const target: u32 = rt.r[0] << 16;
    const ptr = abi.read32(abi.read32(0x0804BCA8));
    const next: u32 = (abi.read16(ptr +% 0x28) +% 1) & 0xFFFF;
    abi.write16(ptr +% 0x28, @truncate(next));
    rt.r[0] = if ((next << 16) == target) 1 else 0;
    abi.retLr();
}

pub fn uiDlgResultMenuStep74Abi() callconv(.c) void {
    if (!abi.enter(0x0804C61C)) return;
    const val: u8 = @truncate(abi.read8(abi.read32(0x0804C634) +% 0x1) -% 1);
    if (val > 1) {
        abi.write16(abi.read32(0x0804C638), 1);
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep94Abi() callconv(.c) void {
    if (!abi.enter(0x0804DA48)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 17);
    rt.r[1] = abi.read32(0x0804DA54);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.recompReturn(rt.r[14]); return;
}

pub fn uiDlgResultMenuStep95Abi() callconv(.c) void {
    if (!abi.enter(0x0804DA58)) return;
    abi.fetches(22);
    rt.r[3] = abi.read32(0x0804DA80);
    rt.r[1] = abi.read32(0x0804DA84);
    rt.r[0] = abi.read32(0x0804DA88);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
    rt.r[2] = abi.read8(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[2] << 2);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.r[0] = abi.read8(rt.r[0] +% 0x3);
    abi.setRegNz(&rt.r[1], rt.r[0] << 27);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 29);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x82, true);
    abi.setRegNz(&rt.r[0], rt.r[2] << 4);
    rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 2);
    rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
    rt.r[0] = abi.read8(rt.r[1] +% 0x0);
    rt.recompReturn(rt.r[14]); return;
}

pub fn uiDlgResultMenuStep132Abi() callconv(.c) void {
    if (!abi.enter(0x0804FA02)) return;
    abi.popReturnTo(0);
}

pub fn uiDlgResultMenuStep6Abi() callconv(.c) void {
    if (!abi.enter(0x080487D8)) return;
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x080487DF)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        const ptr = abi.read32(abi.read32(0x080487FC)) +% 0x62;
        abi.write8(ptr, @truncate(abi.read8(ptr) +% 1));
        rt.r[0] = abi.read8(abi.read32(0x08048800));
        if (!proc.clearProcSlotCall(0x080487F9)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep7Abi() callconv(.c) void {
    if (!abi.enter(0x08048814)) return;
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804881B)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = abi.read32(0x08048834);
        rt.r[1] = 0;
        if (!abi.call(proc.procSpawnRootAbi, 0x08048829)) return;
        rt.r[0] = abi.read8(abi.read32(0x08048838));
        if (!proc.clearProcSlotCall(0x08048831)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep10Abi() callconv(.c) void {
    if (!abi.enter(0x08048A28)) return;
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x08048A2F)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x08048A40));
        if (!proc.clearProcSlotCall(0x08048A3D)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep16Abi() callconv(.c) void {
    if (!abi.enter(0x08048DCC)) return;
    rt.r[0] = rt.r[4];
    rt.r[1] = 0x80 << 1;
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x08048DD9)) return;

    const p20 = abi.read32(rt.r[5]) +% 0x20;
    abi.write8(p20, @truncate(abi.read8(p20) +% 1));
    rt.r[0] = (abi.read8(abi.read32(abi.read32(0x08048E48)) +% 0x20) +% 1) & 0xFF;

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(1);
}

pub fn uiDlgResultMenuStep17Abi() callconv(.c) void {
    if (!abi.enter(0x08048E4C)) return;
    const ptr = abi.read32(abi.read32(0x08048E64));
    if (abi.read16(ptr +% 0x8) <= 1) {
        if (!sound.playSfxCall(0x79, 0x08048E5F)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep18Abi() callconv(.c) void {
    if (!abi.enter(0x08048E68)) return;
    const ptr = abi.read32(abi.read32(0x08048E84));
    const v: i8 = @bitCast(@as(u8, @truncate(abi.read8(ptr +% 0x21))));
    if (v == 0) {
        if (!abi.call(sprite_anim.animPositionRelativeToCameraAbi, 0x08048E91)) return;
    } else {
        rt.r[0] = abi.read8(abi.read32(0x08048E88));
        if (!proc.clearProcSlotCall(0x08048E83)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep23Abi() callconv(.c) void {
    if (!abi.enter(0x0804910C)) return;
    const ptr = abi.read32(abi.read32(0x08049128));
    abi.write16(ptr +% 0x1C, abi.read16(ptr +% 0x1A));
    if (abi.read8(ptr +% 0x22) == 0) {
        if (!abi.call(uiDlgResultMenuStep22Abi, 0x08049123)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep25Abi() callconv(.c) void {
    if (!abi.enter(0x080491A4)) return;
    const ptr = abi.read32(abi.read32(0x080491BC));
    if (abi.read16(ptr +% 0x8) != 3) {
        rt.r[0] = abi.read16(ptr +% 0x4);
        if (!abi.call(uiDlgResultMenuStep24Abi, 0x080491B7)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep28Abi() callconv(.c) void {
    if (!abi.enter(0x080494C4)) return;
    const ptr = abi.read32(abi.read32(0x080494F0));
    const mask = abi.read32(0x080494F4);
    const next: i32 = @bitCast((abi.read16(ptr +% 0x1A) -% 4) & mask);
    abi.write16(ptr +% 0x1A, @truncate(@as(u32, @bitCast(next))));
    const limit: i32 = @bitCast(abi.read32(0x080494F8));
    if (next <= limit) {
        abi.write16(ptr +% 0x1A, @truncate(0xCE << 1));
        rt.r[0] = abi.read8(abi.read32(0x080494FC));
        if (!proc.clearProcSlotCall(0x080494EB)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep56Abi() callconv(.c) void {
    if (!abi.enter(0x0804B4B0)) return;
    const val: u8 = @truncate(abi.read16(abi.read32(0x0804B4C8)));
    if (val == 0x30) {
        abi.write16(abi.read32(0x0804B4E0), abi.read16(abi.read32(0x0804B4E4)));
    } else if (val == 0xE2) {
        abi.write16(abi.read32(0x0804B4CC), abi.read16(abi.read32(0x0804B4D0)));
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep66Abi() callconv(.c) void {
    if (!abi.enter(0x0804C1B8)) return;
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804C1BF)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x0804C1D0));
        if (!proc.clearProcSlotCall(0x0804C1CD)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep67Abi() callconv(.c) void {
    if (!abi.enter(0x0804C1D4)) return;
    if (!abi.call(uiDlgResultMenuStep15Abi, 0x0804C1DB)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x0804C1EC));
        if (!proc.clearProcSlotCall(0x0804C1E9)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep68Abi() callconv(.c) void {
    if (!abi.enter(0x0804C1F0)) return;
    if (abi.read8(abi.read32(0x0804C214)) != 0) {
        const ctrl = abi.read32(abi.read32(0x0804C218));
        if ((abi.read16(ctrl +% 0x4) & 0x9) != 0) {
            rt.r[0] = abi.read8(abi.read32(0x0804C21C));
            if (!proc.clearProcSlotCall(0x0804C211)) return;
        }
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep70Abi() callconv(.c) void {
    if (!abi.enter(0x0804C39C)) return;
    if (!abi.call(world_map.uiDlgCheckProcActive1Abi, 0x0804C3A3)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x0804C3B4));
        if (!proc.clearProcSlotCall(0x0804C3B1)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep73Abi() callconv(.c) void {
    if (!abi.enter(0x0804C5CC)) return;
    const flag_addr = abi.read32(0x0804C5E4);
    abi.write8(flag_addr, 0);
    if (abi.read8(abi.read32(0x0804C5E8) +% 0x1) == 3) {
        abi.write8(flag_addr, 1);
    } else {
        rt.r[13] -%= 0x4;
        abi.write32(rt.r[13], 0x3);
        rt.r[0] = 0xC4 << 2;
        rt.r[1] = 0x58;
        rt.r[2] = 0xE1;
        rt.r[3] = 0xD;
        const ok = abi.call(uiDlgResultMenuStep30Abi, 0x0804C5FF);
        rt.r[13] +%= 0x4;
        if (!ok) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep75Abi() callconv(.c) void {
    if (!abi.enter(0x0804C668)) return;
    rt.r[0] = 0;
    if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus21Abi, 0x0804C671)) return;
    rt.r[0] = if ((rt.r[0] & 0xFF) != 0) 1 else 0;
    abi.retLr();
}

pub fn uiDlgResultMenuStep80Abi() callconv(.c) void {
    if (!abi.enter(0x0804CC98)) return;
    const ptr_ptr = abi.read32(0x0804CCB8);
    const addr = abi.read32(ptr_ptr) +% abi.read32(0x0804CCBC);
    const cur: u16 = abi.read16(addr);
    const cur_s16: i32 = @as(i16, @bitCast(cur));
    const next: u16 = if (cur_s16 <= -0x38) @truncate(abi.read32(0x0804CCD8)) else cur -% 8;
    abi.write16(addr, next);
    const addr2 = abi.read32(ptr_ptr) +% abi.read32(0x0804CCDC);
    rt.r[0] = (abi.read16(addr2) +% 0x38) & 0xFFFF;
    abi.retLr();
}

pub fn uiDlgResultMenuStep81Abi() callconv(.c) void {
    if (!abi.enter(0x0804CCE0)) return;
    const ptr_ptr = abi.read32(0x0804CCFC);
    const addr = abi.read32(ptr_ptr) +% abi.read32(0x0804CD00);
    const cur: u16 = abi.read16(addr);
    const cur_s16: i32 = @as(i16, @bitCast(cur));
    const next: u16 = if (cur_s16 >= 0) 0 else cur +% 8;
    abi.write16(addr, next);
    const addr2 = abi.read32(ptr_ptr) +% abi.read32(0x0804CD18);
    rt.r[0] = abi.read16(addr2);
    abi.retLr();
}

pub fn uiDlgResultMenuStep89Abi() callconv(.c) void {
    if (!abi.enter(0x0804D848)) return;
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804D84F)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x0804D860));
        if (!proc.clearProcSlotCall(0x0804D85D)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep90Abi() callconv(.c) void {
    if (!abi.enter(0x0804D864)) return;
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804D86B)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        if (!abi.call(uiDlgResultMenuStep81Abi, 0x0804D875)) return;
        if ((rt.r[0] & 0xFFFF) == 0) {
            rt.r[0] = abi.read32(0x0804D88C);
            if (!abi.call(screens.uiStoreAndLookupText4C694Abi, 0x0804D881)) return;
            rt.r[0] = abi.read8(abi.read32(0x0804D890));
            if (!proc.clearProcSlotCall(0x0804D889)) return;
        }
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep91Abi() callconv(.c) void {
    if (!abi.enter(0x0804D894)) return;
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804D89B)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        if (abi.read16(abi.read32(0x0804D8B8)) == 1) {
            abi.write16(abi.read32(0x0804D8BC), 1);
        }
        rt.r[0] = abi.read8(abi.read32(0x0804D8C0));
        if (!proc.clearProcSlotCall(0x0804D8B5)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep99Abi() callconv(.c) void {
    if (!abi.enter(0x0804E068)) return;
    const base = abi.read32(abi.read32(0x0804E09C));
    abi.write8(base +% 0x31, 0);
    if (abi.read8(base +% 0x79) != 0xFF) {
        abi.write8(base +% 0x46, 1);
        rt.r[0] = abi.read32(0x0804E0A0);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x0804E08F)) return;
        rt.r[0] = abi.read32(0x0804E0A4);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x0804E097)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep111Abi() callconv(.c) void {
    if (!abi.enter(0x0804ED98)) return;
    const base_ptr = abi.read32(0x0804EDB4);
    const base = abi.read32(base_ptr);
    const p49 = base +% 0x49;
    const inc: u8 = if (abi.read8(base +% 0x4A) == 0) 1 else 6;
    abi.write8(p49, @truncate(abi.read8(p49) +% inc));

    const p49b = abi.read32(base_ptr) +% 0x49;
    if (abi.read8(p49b) > 0x2D) {
        abi.write8(p49b, 0);
        rt.r[0] = abi.read8(abi.read32(0x0804EDE0));
        if (!proc.clearProcSlotCall(0x0804EDDB)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep115Abi() callconv(.c) void {
    if (!abi.enter(0x0804EFD8)) return;
    if (abi.read8(abi.read32(0x0804EFEC)) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x0804EFF0));
        if (!proc.clearProcSlotCall(0x0804EFEB)) return;
    } else {
        if (!abi.call(uiDlgResultMenuStep113Abi, 0x0804EFF9)) return;
        if (abi.read8(abi.read32(abi.read32(0x0804F010)) +% 0x33) > 0x96) {
            rt.r[0] = abi.read8(abi.read32(0x0804F014));
            if (!proc.clearProcSlotCall(0x0804F00D)) return;
        }
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep119Abi() callconv(.c) void {
    if (!abi.enter(0x0804F1F8)) return;
    const ptr_ptr = abi.read32(0x0804F218);
    abi.write8(abi.read32(ptr_ptr) +% 0x44, 0);
    abi.write8(abi.read32(ptr_ptr) +% 0x45, 0);
    const val: u8 = if (abi.read8(abi.read32(0x0804F21C)) == 0) 2 else 0;
    abi.write8(abi.read32(ptr_ptr) +% 0x46, val);
    abi.retLr();
}

pub fn uiDlgResultMenuStep124Abi() callconv(.c) void {
    if (!abi.enter(0x0804F6E8)) return;
    const base = abi.read32(abi.read32(0x0804F718));
    abi.write16(base +% 0x24, 0);
    if (abi.read8(base +% 0x79) != 0xFF) {
        abi.write16(base +% 0x24, 0xFF);
    } else {
        rt.r[0] = abi.read32(0x0804F71C);
        rt.r[1] = abi.read32(0x0804F720);
        if (!hw.syncDisplayRegCall(0x0804F705)) return;
        rt.r[0] = abi.read32(0x0804F724);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x0804F70D)) return;
        rt.r[0] = abi.read32(0x0804F728);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x0804F715)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep125Abi() callconv(.c) void {
    if (!abi.enter(0x0804F734)) return;
    if (abi.read16(abi.read32(abi.read32(0x0804F74C)) +% 0x24) == 0xFF) {
        rt.r[0] = abi.read8(abi.read32(0x0804F750));
        if (!proc.clearProcSlotCall(0x0804F749)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep129Abi() callconv(.c) void {
    if (!abi.enter(0x0804F8F4)) return;
    const proc_ptr = rt.r[0];
    const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x1E) +% 1))));
    abi.write16(proc_ptr +% 0x1E, @truncate(@as(u32, @bitCast(next))));
    if (next <= 0x20) {
        if (!abi.call(proc.shadowPaletteFlushAllAbi, 0x0804F91D)) return;
    } else {
        rt.r[0] = abi.read8(abi.read32(0x0804F914));
        if (!proc.clearProcSlotCall(0x0804F90F)) return;
        abi.write16(proc_ptr +% 0x1E, 0);
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep130Abi() callconv(.c) void {
    if (!abi.enter(0x0804F8FA)) return;
    const proc_ptr = rt.r[4];
    const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0] +% 1))));
    abi.write16(proc_ptr +% 0x1E, @truncate(@as(u32, @bitCast(next))));
    if (next <= 0x20) {
        if (!abi.call(proc.shadowPaletteFlushAllAbi, 0x0804F91D)) return;
    } else {
        rt.r[0] = abi.read8(abi.read32(0x0804F914));
        if (!proc.clearProcSlotCall(0x0804F90F)) return;
        abi.write16(proc_ptr +% 0x1E, 0);
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgResultMenuStep139Abi() callconv(.c) void {
    if (!abi.enter(0x0804FCF0)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, abi.read16(abi.read32(0x0804FD14)))));
    const addr = @as(u32, @bitCast(idx *% 96)) +% abi.read32(0x0804FD18);
    if (abi.read16(addr +% 0x1C) == 0) {
        if (!sound.playSfxCall(0x79, 0x0804FD0F)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep2Abi() callconv(.c) void {
    if (!abi.enter(0x08048084)) return;
    const dec = rt.r[0] & 0xFF;
    rt.r[0] = 0xB0;
    if (!unit.records.lookupUnitRecordCall(0x08048093)) return;

    const tile_base = abi.read32(0x08048104);
    const state_ptr_addr = abi.read32(0x08048108);
    const state = abi.read32(state_ptr_addr);
    const y: u32 = abi.read8(state +% 0x61);
    const x: u32 = abi.read8(state +% 0x5E) +% 1;

    rt.r[13] -%= 0x8;
    abi.write32(rt.r[13] +% 0x0, 0x2);
    abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
    rt.r[0] = tile_base;
    rt.r[1] = y;
    rt.r[2] = 0x2;
    rt.r[3] = x;
    const ok_fill = hw.fillTileRectCall(0x080480B7);
    if (!ok_fill) {
        rt.r[13] +%= 0x8;
        return;
    }

    const st2 = abi.read32(state_ptr_addr);
    abi.write32(rt.r[13] +% 0x0, 0x80 << 8);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = abi.read8(st2 +% 0x61);
    rt.r[1] = 0x2;
    rt.r[2] = tile_base;
    rt.r[3] = st2 +% 0x2C;
    const ok_anim = sprite_anim.spawnSpriteAnimCall(0x080480D3);
    rt.r[13] +%= 0x8;
    if (!ok_anim) return;

    rt.r[0] = abi.read32(state_ptr_addr) +% 0x2C;
    if (!abi.call(state_mod.init.stateCursorBracketCountQueryAbi, 0x080480DB)) return;

    const st3 = abi.read32(state_ptr_addr);
    const val: u8 = @truncate(abi.read8(st3 +% 0x5D) +% rt.r[0]);
    abi.write8(st3 +% 0x65, val);
    if (val != 0) {
        abi.write8(st3 +% 0x65, @truncate(val -% dec));
    }
    if (!hw.markDisplayDirtyCall(0x080480FD)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep9Abi() callconv(.c) void {
    if (!abi.enter(0x08048980)) return;
    const p1 = abi.read32(0x080489A8);
    abi.write16(p1, abi.read16(p1) -% 0xA);
    const p2 = abi.read32(0x080489AC);
    abi.write16(p2, abi.read16(p2) -% 0xA);

    const state = abi.read32(abi.read32(0x080489B0));
    const cur_val: i32 = @as(i16, @bitCast(@as(u16, abi.read16(state +% 0x2A))));
    const next_val: u16 = if (cur_val <= 0xA0) 0xA0 else @truncate(@as(u32, @bitCast(cur_val -% 4)));
    abi.write16(state +% 0x2A, next_val);

    const col_raw: i32 = @as(i32, @bitCast(@as(u32, abi.read16(p2)) +% abi.read32(0x08048A10)));
    const col: u32 = @as(u32, @bitCast((col_raw >> 3) +% 5)) & 0x1F;

    rt.r[13] -%= 0x8;
    abi.write32(rt.r[13] +% 0x0, 0x14);
    abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
    rt.r[0] = abi.read32(0x08048A14);
    rt.r[1] = col;
    rt.r[2] = 0;
    rt.r[3] = 0x3;
    if (!hw.fillTileRectCall(0x080489DD)) {
        rt.r[13] +%= 0x8;
        return;
    }

    abi.write32(rt.r[13] +% 0x0, 0x14);
    abi.write32(rt.r[13] +% 0x4, abi.read32(0x08048A1C));
    rt.r[0] = abi.read32(0x08048A18);
    rt.r[1] = col;
    rt.r[2] = 0;
    rt.r[3] = 0x3;
    const ok2 = hw.fillTileRectCall(0x080489EF);
    rt.r[13] +%= 0x8;
    if (!ok2) return;

    if (!hw.markDisplayDirtyCall(0x080489F3)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080489F7)) return;

    if (col == 0) {
        rt.r[0] = abi.read32(0x08048A20);
        if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08048A01)) return;
        rt.r[0] = abi.read8(abi.read32(0x08048A24));
        if (!proc.clearProcSlotCall(0x08048A09)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep13Abi() callconv(.c) void {
    if (!abi.enter(0x08048B7C)) return;
    const base = abi.read32(0x08048BCC);
    rt.r[0] = rt.sext16(abi.read16(base));
    if (!abi.call(proc.procAnimPosXSetAbi, 0x08048B89)) return;

    const cur_x: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const target: i32 = 0x80 << 1;
    var next_x: i32 = @as(i16, @truncate(cur_x + @divTrunc(target - cur_x, 2)));
    if (target - next_x <= 8) next_x = target;

    rt.r[0] = rt.sext16(abi.read16(base));
    rt.r[1] = @bitCast(next_x);
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08048BB7)) return;

    if (next_x == target) {
        if (!sound.playSfxCall(0x79, 0x08048BC1)) return;
        rt.r[0] = abi.read8(base);
        if (!proc.clearProcSlotCall(0x08048BC7)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep14Abi() callconv(.c) void {
    if (!abi.enter(0x08048BE0)) return;
    const proc_ptr = rt.r[0];
    const step: u32 = rt.sext16(abi.read16(proc_ptr +% 0x1E));
    if (step <= 0x28) {
        const target = abi.read32(abi.read32(0x08048BF8) +% (step << 2));
        switch (target & ~@as(u32, 1)) {
            0x08048CA0 => {
                const p21 = abi.read32(abi.read32(0x08048CCC)) +% 0x21;
                abi.write8(p21, @truncate(abi.read8(p21) +% 1));
                const idx: u32 = rt.sext16(abi.read16(proc_ptr +% 0x20));
                rt.r[0] = abi.read32(abi.read32(0x08048CD0) +% (idx << 2));
                rt.r[1] = 0x80 << 2;
                rt.r[2] = 0x20;
                if (!dma.copyPaletteCall(0x08048CC3)) return;
                abi.write16(proc_ptr +% 0x20, abi.read16(proc_ptr +% 0x20) +% 1);
            },
            0x08048CF6 => {},
            0x08048CD4 => {
                abi.write8(abi.read32(abi.read32(0x08048D04)) +% 0x22, 0);
                rt.r[0] = 0;
                if (!abi.call(uiDlgResultMenuStep55Abi, 0x08048CE5)) return;
                abi.write8(abi.read32(0x08048D08), @truncate(rt.r[0]));
                rt.r[0] = abi.read32(0x08048D0C);
                if (!proc.killProcByCallbackCall(0x08048CEF)) return;
                rt.r[0] = abi.read8(abi.read32(0x08048D10));
                if (!proc.clearProcSlotCall(0x08048CF7)) return;
            },
            else => {
                abi.pushRegs(&.{ 4, 14 });
                rt.r[4] = proc_ptr;
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }
    abi.write16(proc_ptr +% 0x1E, abi.read16(proc_ptr +% 0x1E) +% 1);
    abi.retLr();
}

fn stepEaseAnimCoordX(base_ptr_addr: u32, comptime target: i32, comptime pos_ret: u32, comptime set_ret: u32) ?struct { base: u32, done: bool } {
    const base = abi.read32(base_ptr_addr);
    rt.r[0] = rt.sext16(abi.read16(base));
    if (!abi.call(proc.procAnimPosXSetAbi, pos_ret)) return null;

    const cur_x: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    var next_x: i32 = if (target == 0)
        @as(i16, @truncate(cur_x - @divTrunc(cur_x, 2)))
    else
        @as(i16, @truncate(cur_x + @divTrunc(target - cur_x, 2)));

    if (target == 0) {
        if (@divTrunc(next_x, 2) == 0) next_x = 0;
    } else {
        if (target - next_x <= 8) next_x = target;
    }

    rt.r[0] = rt.sext16(abi.read16(base));
    rt.r[1] = @bitCast(next_x);
    if (!abi.call(sprite_anim.animSetCoordXAbi, set_ret)) return null;
    return .{ .base = base, .done = next_x == target };
}

pub fn uiDlgResultMenuStep19Abi() callconv(.c) void {
    if (!abi.enter(0x08048E94)) return;
    const res = stepEaseAnimCoordX(0x08048EF4, 0, 0x08048EA1, 0x08048ECF) orelse return;
    if (res.done) {
        rt.r[0] = 0;
        if (!abi.call(uiDlgResultMenuStep55Abi, 0x08048ED9)) return;
        rt.r[0] &= 0xFF;
        rt.r[1] = abi.read16(abi.read32(abi.read32(0x08048EF8)) +% 0x4);
        if (!abi.call(uiDlgDmaPaletteUpload16Abi, 0x08048EE7)) return;
        rt.r[0] = abi.read8(res.base);
        if (!proc.clearProcSlotCall(0x08048EED)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep20Abi() callconv(.c) void {
    if (!abi.enter(0x08048EFC)) return;
    const res = stepEaseAnimCoordX(0x08048F48, 0x100, 0x08048F09, 0x08048F37) orelse return;
    if (res.done) {
        rt.r[0] = abi.read8(res.base);
        if (!proc.clearProcSlotCall(0x08048F41)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep24Abi() callconv(.c) void {
    if (!abi.enter(0x0804912C)) return;
    const slot = rt.r[0] & 0xFFFF;
    rt.r[13] -%= 0x4;
    abi.write16(rt.r[13], 0);

    const ctx = abi.read32(0x08049190);
    abi.write32(ctx +% 0x0, rt.r[13]);
    abi.write32(ctx +% 0x4, (slot << 5) +% abi.read32(0x08049194));
    abi.write32(ctx +% 0x8, abi.read32(0x08049198));

    const str_base = abi.read32(0x0804919C);
    const tile_off_base = abi.read32(0x080491A0);
    var col: i32 = 0;
    var idx: u32 = 0;
    while (abi.read8(idx +% str_base) != 0) {
        rt.r[0] = abi.read8(idx +% str_base);
        const half_col = @as(u32, @bitCast(@as(i32, @bitCast(col)) >> 2)) & 0xFE;
        rt.r[1] = ((half_col +% 0xD0 +% slot) << 5) +% tile_off_base;
        rt.r[2] = @bitCast(col);
        rt.r[3] = 0;
        if (!abi.call(battle.scene_hud.sceneInitContextBuffersAbi, 0x08049175)) {
            rt.r[13] +%= 0x4;
            return;
        }
        col +%= @as(i32, @bitCast(rt.r[0])) +% 1;
        idx = (idx +% 1) & 0xFFFF;
    }

    rt.r[13] +%= 0x4;
    abi.retLr();
}

pub fn uiDlgResultMenuStep29Abi() callconv(.c) void {
    if (!abi.enter(0x08049500)) return;
    const idx = rt.sext16(abi.read16(abi.read32(0x08049544)));
    const entry = @as(u32, @bitCast(@as(i32, @bitCast(idx)) *% 96)) +% abi.read32(0x08049548);
    rt.r[13] -%= 0x4;
    rt.r[1] = rt.r[13];
    rt.r[2] = rt.r[13] +% 0x2;
    if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x08049521)) {
        rt.r[13] +%= 0x4;
        return;
    }
    abi.write16(entry +% 0x1E, abi.read16(rt.r[13] +% 0x0));
    abi.write16(entry +% 0x20, abi.read16(rt.r[13] +% 0x2));
    rt.r[13] +%= 0x4;

    if (abi.read16(abi.read32(abi.read32(0x0804954C)) +% 0x8) == 3) {
        rt.r[0] = abi.read32(0x08049550);
        rt.r[1] = 0;
        if (!abi.call(proc.procSpawnRootAbi, 0x0804953D)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep31Abi() callconv(.c) void {
    if (!abi.enter(0x080497B8)) return;
    const a = rt.r[0] & 0xFFFF;
    const b = rt.r[1] & 0xFFFF;
    const c = rt.r[2] & 0xFFFF;
    const bit0 = c & 1;

    rt.r[0] = abi.read32(abi.read32(0x08049824) +% (bit0 << 2));
    rt.r[1] = (a << 5) +% abi.read32(0x08049828);
    if (!hw.syncDisplayRegCall(0x080497E7)) return;

    if (bit0 == 0) {
        rt.r[0] = a;
        rt.r[1] = abi.read8(abi.read32(0x0804982C));
        if (!abi.call(uiDlgDmaPaletteUpload15Abi, 0x080497F5)) return;
    }
    if (c == 0) {
        const slot_ptr = abi.read32(0x0804982C);
        rt.r[0] = abi.read8(slot_ptr);
        rt.r[1] = a;
        if (!abi.call(uiDlgDmaPaletteUpload16Abi, 0x08049803)) return;
        rt.r[0] = abi.read8(slot_ptr);
        rt.r[1] = a;
        if (!abi.call(uiDlgLz77Decompress1Abi, 0x0804980B)) return;
    }

    rt.r[0] = abi.read32(0x08049830);
    rt.r[1] = ((b +% 0x10) << 21) >> 16;
    rt.r[2] = 0x60;
    if (!dma.copyPaletteCall(0x0804981B)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep34Abi() callconv(.c) void {
    if (!abi.enter(0x08049A50)) return;
    var res: u32 = 1;
    rt.r[0] = 0;
    if (!abi.call(map.overlay.mapLookupIndexAndPopulateMapsAbi, 0x08049A5B)) return;

    const count: i32 = @as(i32, @intCast(abi.read8(abi.read32(0x08049A8C) +% 0x37))) +% 1;
    const tbl = abi.read32(0x08049A90);
    var i: i32 = 0;
    while (i < count) : (i += 1) {
        const val = abi.read8(@as(u32, @bitCast(i)) +% tbl);
        if (val <= 3 or val == 0xFF) res = 0;
    }
    rt.r[0] = res;
    abi.retLr();
}

pub fn uiDlgResultMenuStep37Abi() callconv(.c) void {
    if (!abi.enter(0x08049B3C)) return;
    var res: u32 = 1;
    rt.r[0] = 2;
    if (!abi.call(map.overlay.mapLookupIndexAndPopulateMapsAbi, 0x08049B47)) return;

    const base = abi.read32(0x08049B5C);
    const count: i32 = @as(i32, @intCast(abi.read8(base +% 0x37))) +% 1;
    const tbl = abi.read32(0x08049B60);
    var i: i32 = 0;
    while (i < count) : (i += 1) {
        const entry = @as(u32, @bitCast(@as(i32, @intCast(abi.read8(base +% 0x4 +% @as(u32, @bitCast(i))))) -% 0x60));
        if (abi.read16(tbl +% (entry *% 40) +% 0x2) == 0) {
            res = 0;
            break;
        }
    }
    rt.r[0] = res;
    abi.retLr();
}

pub fn uiDlgResultMenuStep40Abi() callconv(.c) void {
    if (!abi.enter(0x08049E20)) return;
    const res = stepEaseAnimCoordX(0x08049E6C, 0, 0x08049E2D, 0x08049E5B) orelse return;
    if (res.done) {
        rt.r[0] = abi.read8(res.base);
        if (!proc.clearProcSlotCall(0x08049E65)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep41Abi() callconv(.c) void {
    if (!abi.enter(0x08049E70)) return;
    const res = stepEaseAnimCoordX(0x08049EBC, 0x100, 0x08049E7D, 0x08049EAB) orelse return;
    if (res.done) {
        rt.r[0] = abi.read8(res.base);
        if (!proc.clearProcSlotCall(0x08049EB5)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep46Abi() callconv(.c) void {
    if (!abi.enter(0x0804A400)) return;
    const idx = (rt.r[0] & 0xFFFF) << 2;
    const base = abi.read32(abi.read32(0x0804A440));
    const slot_38 = base +% 0x38 +% idx;
    const val_50 = abi.read32(base +% 0x50 +% idx);
    rt.r[0] = (0x40 -% val_50) << 1;
    rt.r[1] = 0x3;
    if (!math.divSigned32Call(0x0804A423)) return;

    const val = (rt.r[0] +% 0x14) & abi.read32(0x0804A444);
    const final_val = if (@as(i32, @bitCast(val_50)) <= 0xB0) val else val +% abi.read32(0x0804A448);
    abi.write32(slot_38, final_val);
    abi.retLr();
}

pub fn uiDlgResultMenuStep47Abi() callconv(.c) void {
    if (!abi.enter(0x0804A44C)) return;
    const idx = (rt.r[0] & 0xFFFF) << 2;
    const val_50 = abi.read32(abi.read32(abi.read32(0x0804A488)) +% 0x50 +% idx);
    rt.r[0] = (0x40 -% val_50) << 1;
    rt.r[1] = 0x3;
    if (!math.divSigned32Call(0x0804A469)) return;

    const val = (rt.r[0] +% 0x14) & abi.read32(0x0804A48C);
    if (@as(i32, @bitCast(val_50)) <= 0xB0) {
        rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(val))))));
    } else {
        rt.r[0] = (val +% abi.read32(0x0804A490)) & 0xFFFF;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep54Abi() callconv(.c) void {
    if (!abi.enter(0x0804B3C0)) return;
    for (0..8) |i| {
        const idx: u32 = @intCast(i);
        rt.r[0] = (abi.read32(abi.read32(0x0804B400)) +% idx) >> 1;
        rt.r[1] = 0xF;
        if (!math.modUnsigned32Call(0x0804B3D3)) return;

        rt.r[0] = (rt.r[0] << 1) +% abi.read32(0x0804B404);
        rt.r[1] = (((idx +% 1) << 17) +% (0xE8 << 18)) >> 16;
        rt.r[2] = 0x2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804B3EB)) return;
    }

    rt.r[0] = abi.read32(0x0804B408);
    rt.r[1] = 0x7F;
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x0804B3FB)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep55Abi() callconv(.c) void {
    if (!abi.enter(0x0804B460)) return;
    const flag = rt.r[0] & 0xFF;
    const dst = abi.read32(0x0804B484);
    const src = abi.read32(0x0804B488);

    rt.r[0] = abi.read32(src +% 0x14);
    rt.r[1] = 0x14;
    if (!bios.divSwiCall(0x0804B473)) return;

    var val: i32 = @as(i32, @bitCast(rt.r[0])) +% 1;
    if (val > 0x5F) {
        val = 0x60;
    } else {
        rt.r[0] = abi.read32(src +% 0x14);
        rt.r[1] = 0x14;
        if (!bios.divSwiCall(0x0804B481)) return;
        val = @as(i32, @bitCast(rt.r[0])) +% 1;
    }

    abi.write8(dst +% 0x8, @truncate(@as(u32, @bitCast(val))));
    var res: u32 = @as(u32, @bitCast(val)) & 0xFF;
    if (flag != 0) {
        const cmp_ptr = abi.read32(0x0804B4AC);
        if (abi.read8(cmp_ptr +% 0x8) != abi.read8(cmp_ptr +% 0x9)) {
            res = abi.read8(cmp_ptr +% 0x9);
        }
    }
    rt.r[0] = res;
    abi.retLr();
}

pub fn uiDlgResultMenuStep62Abi() callconv(.c) void {
    if (!abi.enter(0x0804BCAC)) return;
    const ptr_addr = abi.read32(0x0804BCD0);
    const st = abi.read32(ptr_addr);
    const cur20: i32 = @as(i16, @bitCast(@as(u16, abi.read16(st +% 0x20))));
    if (cur20 > 7) {
        abi.write16(st +% 0x20, 0);
        const next26: u16 = abi.read16(st +% 0x26) +% 1;
        abi.write16(st +% 0x26, next26);
        const max_v = abi.read16(abi.read32(0x0804BD1C) +% 0xA);
        if (next26 >= max_v) {
            if (!sound.playSfxCall(0x6C, 0x0804BCF1)) return;
            abi.write16(abi.read32(ptr_addr) +% 0x26, max_v);
        }
        const p3c = abi.read32(ptr_addr) +% 0x3C;
        abi.write8(p3c, @truncate(abi.read8(p3c) +% 1));
    } else {
        const next20: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cur20)) +% 1))));
        abi.write16(st +% 0x20, @truncate(@as(u32, @bitCast(next20))));
        if (next20 == 8) {
            if (!sound.playSfxCall(0x6B, 0x0804BCCF)) return;
        }
    }

    const cur26 = abi.read16(abi.read32(abi.read32(0x0804BD20)) +% 0x26);
    const max26 = abi.read16(abi.read32(0x0804BD1C) +% 0xA);
    rt.r[0] = if (cur26 >= max26) 0 else 1;
    abi.retLr();
}

pub fn uiDlgResultMenuStep63Abi() callconv(.c) void {
    if (!abi.enter(0x0804BD24)) return;
    const ptr_addr = abi.read32(0x0804BD48);
    const st = abi.read32(ptr_addr);
    const cur20: i32 = @as(i16, @bitCast(@as(u16, abi.read16(st +% 0x20))));
    if (cur20 > 5) {
        abi.write16(st +% 0x20, 0);
        abi.write16(st +% 0x26, abi.read16(st +% 0x26) -% 1);
        abi.write8(st +% 0x3C, @truncate(abi.read8(st +% 0x3C) +% 1));
        const tbl = abi.read32(0x0804BD88);
        const v_c = abi.read16(tbl +% 0xC);
        if (v_c <= abi.read32(0x0804BD8C)) {
            abi.write16(tbl +% 0xC, @truncate(v_c +% 1));
        }
        if (abi.read16(abi.read32(ptr_addr) +% 0x26) == 0) {
            if (!sound.playSfxCall(0x6C, 0x0804BD7B)) return;
        }
    } else {
        const next20: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cur20)) +% 1))));
        abi.write16(st +% 0x20, @truncate(@as(u32, @bitCast(next20))));
        if (next20 == 6) {
            if (!sound.playSfxCall(0x6B, 0x0804BD47)) return;
        }
    }

    rt.r[0] = abi.read16(abi.read32(abi.read32(0x0804BD90)) +% 0x26);
    abi.retLr();
}

pub fn uiDlgResultMenuStep87Abi() callconv(.c) void {
    if (!abi.enter(0x0804D1A8)) return;
    rt.r[0] = abi.read32(abi.read32(0x0804D1EC));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x0804D1B5)) return;

    const base_idx = (rt.r[0] >> 2) & 0xFF;
    for (0..4) |i| {
        const idx: u32 = @intCast(i);
        rt.r[0] = base_idx +% idx;
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x0804D1C5)) return;

        rt.r[0] = (rt.r[0] << 1) +% abi.read32(0x0804D1F0);
        rt.r[1] = ((idx << 17) +% (0x90 << 16)) >> 16;
        rt.r[2] = 0x2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804D1DB)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep93Abi() callconv(.c) void {
    if (!abi.enter(0x0804D998)) return;
    const tbl = abi.read32(0x0804D9D0);
    const idx = abi.read8(abi.read32(abi.read32(0x0804D9D4)) +% abi.read32(0x0804D9D8));
    rt.r[0] = abi.read32(tbl +% (idx << 2));
    if (!abi.call(state_mod.init.stateResolveAssetStringAbi, 0x0804D9B1)) return;

    rt.r[0] = abi.read32(0x0804D9DC);
    if (!proc.killProcByCallbackCall(0x0804D9B7)) return;
    rt.r[0] = abi.read32(0x0804D9E0);
    if (!proc.killProcByCallbackCall(0x0804D9BD)) return;

    const p = abi.read32(0x0804D9E4) +% 0x1C;
    const val = abi.read8(p);
    if (val != 0xFF) abi.write8(p, @truncate(val +% 1));
    abi.retLr();
}

pub fn uiDlgResultMenuStep96Abi() callconv(.c) void {
    if (!abi.enter(0x0804DAE0)) return;
    const p1 = abi.read32(0x0804DB54);
    const saved_b2 = abi.read8(p1 +% 0x2);
    const p2 = abi.read32(0x0804DB58);
    const fn_ptr = abi.read32(abi.read32(0x0804DB5C) +% ((saved_b2 *% 15) << 2));
    var i: u32 = 0;
    while (i < abi.read8(abi.read32(p2) +% 0x48)) : (i += 1) {
        const st = abi.read32(p2);
        abi.write8(st +% 0x79 +% i, 0xFF);
        abi.write8(p1 +% 0x3E, abi.read8(st +% 0x4D +% i));
        if (fn_ptr != 0) {
            rt.r[0] = fn_ptr;
            if (!abi.call(math.callViaR0, 0x0804DB2D)) return;
            abi.write8(abi.read32(p2) +% 0x79 +% i, @truncate(abi.read8(p1 +% 0x2) +% 0x7E));
            abi.write8(p1 +% 0x2, saved_b2);
        }
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep97Abi() callconv(.c) void {
    if (!abi.enter(0x0804DB60)) return;
    var idx = abi.read8(abi.read32(0x0804DBA4));
    if (idx != 0) idx -%= 1;

    const tbl = abi.read32(0x0804DBAC);
    const st = abi.read32(abi.read32(0x0804DBB0));
    const slot = abi.read8(st +% 0x5A +% idx);
    abi.write16(abi.read32(0x0804DBA8), abi.read16(tbl +% (slot << 2)) -% 0x7A);
    abi.write16(abi.read32(0x0804DBB4), abi.read16(tbl +% (slot << 2) +% 0x2) -% 0x47);
    rt.r[0] = 0x10;
    rt.r[1] = 0x0;
    if (!abi.call(uiDlgDmaPaletteUpload10Abi, 0x0804DB9F)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep101Abi() callconv(.c) void {
    if (!abi.enter(0x0804E23C)) return;
    const ptr_addr = abi.read32(0x0804E25C);
    const p31 = abi.read32(ptr_addr) +% 0x31;
    if (abi.read8(p31) == 0) {
        rt.r[0] = abi.read32(0x0804E260);
        if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x0804E251)) return;
        const p31b = abi.read32(ptr_addr) +% 0x31;
        abi.write8(p31b, @truncate(abi.read8(p31b) +% 1));
    } else {
        if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0804E269)) return;
        if ((rt.r[0] & 0xFF) == 0) {
            rt.r[0] = abi.read8(abi.read32(0x0804E284));
            if (!proc.clearProcSlotCall(0x0804E279)) return;
            abi.write8(abi.read32(ptr_addr) +% 0x31, 0);
        }
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep102Abi() callconv(.c) void {
    if (!abi.enter(0x0804E288)) return;
    const ptr_addr = abi.read32(0x0804E2C4);
    const st = abi.read32(ptr_addr);
    const v2c = abi.read16(st +% 0x2C);
    if (v2c != 0) abi.write16(st +% 0x2C, v2c >> 1);

    const st2 = abi.read32(ptr_addr);
    const v2e = abi.read16(st2 +% 0x2E);
    const idx = abi.read8(st2 +% 0x48) -% 1;
    const step1e = rt.sext16(abi.read16(st2 +% 0x1E));
    const cur2c = abi.read16(st2 +% 0x2C);
    const val: u32 = if (v2e == 0)
        ((abi.read16(abi.read32(0x0804E2C8) +% (idx << 1)) +% (step1e *% 3)) << 3) +% cur2c
    else
        ((abi.read16(abi.read32(0x0804E304) +% (idx << 1)) +% (step1e *% 3)) << 3) -% cur2c;

    rt.r[0] = 0;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(val))))));
    rt.r[2] = abi.read32(0x0804E308);
    rt.r[3] = abi.read32(0x0804E30C);
    if (!hw.drawDispatchCall(0x0804E2FF)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep103Abi() callconv(.c) void {
    if (!abi.enter(0x0804E310)) return;
    rt.r[0] = abi.read32(abi.read32(0x0804E358));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x0804E31D)) return;

    const base_idx = (rt.r[0] << 14) >> 16;
    for (0..8) |i| {
        const idx: u32 = @intCast(i);
        rt.r[0] = base_idx +% idx;
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x0804E32B)) return;

        rt.r[0] = (rt.r[0] << 1) +% abi.read32(0x0804E35C);
        rt.r[1] = ((idx << 17) +% (0xDC << 18)) >> 16;
        rt.r[2] = 0x2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804E341)) return;
    }

    rt.r[0] = abi.read32(0x0804E360);
    rt.r[1] = 0x0;
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x0804E353)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep105Abi() callconv(.c) void {
    if (!abi.enter(0x0804E520)) return;
    const proc_ptr = rt.r[0];
    const p50 = abi.read32(abi.read32(0x0804E574)) +% 0x50;
    const slot = p50 +% (rt.sext16(abi.read16(proc_ptr +% 0x1E)) << 1);
    const cur = abi.read16(slot);
    rt.r[0] = cur;
    rt.r[1] = 0x3;
    if (!math.divUnsigned32Call(0x0804E543)) return;
    abi.write16(slot, @truncate(cur -% rt.r[0]));

    const slot2 = p50 +% (rt.sext16(abi.read16(proc_ptr +% 0x1E)) << 1);
    rt.r[0] = abi.read16(slot2);
    rt.r[1] = 0x3;
    if (!math.divUnsigned32Call(0x0804E559)) return;
    if ((rt.r[0] & 0xFFFF) == 0) {
        abi.write16(slot2, @truncate(rt.r[0]));
        rt.r[0] = abi.read8(abi.read32(0x0804E578));
        if (!proc.clearProcSlotCall(0x0804E56B)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep108Abi() callconv(.c) void {
    if (!abi.enter(0x0804E820)) return;
    const tbl = abi.read32(0x0804E88C);
    const ptr_addr = abi.read32(0x0804E890);
    const count: i32 = @intCast(abi.read8(abi.read32(ptr_addr) +% 0x48));
    if (count > 0) {
        var y: u16 = abi.read16(tbl +% ((@as(u32, @bitCast(count)) -% 1) << 1));
        var i: i32 = 0;
        while (i < count) : (i += 1) {
            const v50: i32 = @intCast(abi.read16(abi.read32(ptr_addr) +% 0x50 +% (@as(u32, @bitCast(i)) << 1)));
            rt.r[0] = @as(u32, @bitCast(-%v50)) & abi.read32(0x0804E894);
            const y_s: i32 = @as(i16, @bitCast(y));
            rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate((y_s << 3) | (0x80 << 3)))));
            rt.r[2] = abi.read32(0x0804E898);
            rt.r[3] = abi.read32(0x0804E89C);
            if (!hw.drawDispatchCall(0x0804E86D)) return;
            y +%= 3;
        }
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep109Abi() callconv(.c) void {
    if (!abi.enter(0x0804E8A0)) return;
    const ptr_addr = abi.read32(0x0804E8E0);
    var i: u32 = 0;
    while (i < abi.read8(abi.read32(ptr_addr) +% 0x48)) : (i += 1) {
        const st = abi.read32(ptr_addr);
        abi.write16(st +% 0x50 +% (i << 1), 0x40);
        abi.write8(st +% 0x56 +% i, 0);
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep112Abi() callconv(.c) void {
    if (!abi.enter(0x0804EDE4)) return;
    const ptr_addr = abi.read32(0x0804EE18);
    const st = abi.read32(ptr_addr);
    abi.write8(st +% 0x32, 0);

    const val34 = abi.read16(abi.read32(0x0804EE1C));
    abi.write16(st +% 0x34, val34);
    const v34_s: i32 = @as(i16, @bitCast(val34));
    const v38_s: i32 = @as(i16, @bitCast(@as(u16, abi.read16(st +% 0x38))));
    if (v34_s <= v38_s) {
        abi.write8(st +% 0x32, @truncate(abi.read8(st +% 0x32) | 0x8));
        const st_a = abi.read32(ptr_addr);
        abi.write16(st_a +% 0x34, abi.read16(st_a +% 0x38) -% abi.read16(st_a +% 0x34));
    } else {
        abi.write8(st +% 0x32, @truncate(abi.read8(st +% 0x32) | 0x4));
        const st_b = abi.read32(ptr_addr);
        abi.write16(st_b +% 0x34, abi.read16(st_b +% 0x34) -% abi.read16(st_b +% 0x38));
    }

    const st2 = abi.read32(ptr_addr);
    const val36 = abi.read16(abi.read32(0x0804EE60));
    abi.write16(st2 +% 0x36, val36);
    const v36_s: i32 = @as(i16, @bitCast(val36));
    const v3a_s: i32 = @as(i16, @bitCast(@as(u16, abi.read16(st2 +% 0x3A))));
    if (v36_s <= v3a_s) {
        abi.write8(st2 +% 0x32, @truncate(abi.read8(st2 +% 0x32) | 0x2));
        const st_c = abi.read32(ptr_addr);
        abi.write16(st_c +% 0x36, abi.read16(st_c +% 0x3A) -% abi.read16(st_c +% 0x36));
    } else {
        abi.write8(st2 +% 0x32, @truncate(abi.read8(st2 +% 0x32) | 0x1));
        const st_d = abi.read32(ptr_addr);
        abi.write16(st_d +% 0x36, abi.read16(st_d +% 0x36) -% abi.read16(st_d +% 0x3A));
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep114Abi() callconv(.c) void {
    if (!abi.enter(0x0804EF58)) return;
    const idx_addr = abi.read32(0x0804EFC0);
    if (abi.read8(idx_addr) != 0) {
        const st = abi.read32(abi.read32(0x0804EFC4));
        const tbl = abi.read32(0x0804EFC8);
        const slot = abi.read8(st +% 0x5A +% abi.read8(idx_addr));
        abi.write16(st +% 0x38, abi.read16(tbl +% (slot << 2)) -% 0x7A);
        abi.write16(st +% 0x3A, abi.read16(tbl +% (slot << 2) +% 0x2) -% 0x47);
        abi.write16(st +% 0x40, abi.read16(abi.read32(0x0804EFCC)));
        abi.write16(st +% 0x42, abi.read16(abi.read32(0x0804EFD0)));
        abi.write8(st +% 0x33, 0);
        if (!abi.call(uiDlgResultMenuStep112Abi, 0x0804EFB1)) return;
        rt.r[0] = abi.read32(0x0804EFD4);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x0804EFB9)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep116Abi() callconv(.c) void {
    if (!abi.enter(0x0804F07C)) return;
    const ptr_addr = abi.read32(0x0804F0B8);
    const st = abi.read32(ptr_addr);
    if (abi.read16(st +% 0x26) != abi.read16(st +% 0x1E)) {
        if (!abi.call(uiDlgCoPortraitSetup8Abi, 0x0804F08F)) return;
    }
    if (abi.read8(abi.read32(ptr_addr) +% 0x47) != 0) {
        if (!abi.call(uiDlgResultMenuStep113Abi, 0x0804F09D)) return;
        const st2 = abi.read32(ptr_addr);
        if (abi.read8(st2 +% 0x33) > 0x96) {
            abi.write8(st2 +% 0x47, 0);
        }
    }
    abi.retLr();
}

fn runStep121Loop(start_at_check: bool) void {
    const ptr_addr = abi.read32(0x0804F454);
    if (!start_at_check) {
        if (rt.r[4] >= rt.r[5]) {
            const st = abi.read32(ptr_addr);
            if (rt.sext16(abi.read16(st +% 0x24)) > 0xE) {
                rt.r[0] = abi.read8(abi.read32(0x0804F450));
                if (!proc.clearProcSlotCall(0x0804F43B)) return;
            }
            rt.r[13] +%= 0x4;
            abi.popRegsSeq(&.{ 4, 5 });
            abi.popReturnTo(0);
            return;
        }
        rt.r[0] = abi.read32(ptr_addr);
        rt.r[1] = 0x24;
    }

    while (true) {
        const val = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
        if (val <= 0xD) {
            const target = abi.read32(abi.read32(0x0804F2FC) +% (val << 2));
            rt.r[0] = target;
            rt.r[3] = abi.read32(0x0804F300);
            dispatch.awre_cpu_bx(target | 1);
            return;
        }

        const st = abi.read32(ptr_addr);
        abi.write16(st +% 0x24, abi.read16(st +% 0x24) +% 1);
        rt.r[4] = (rt.r[4] +% 1) & 0xFF;
        if (rt.r[4] >= rt.r[5]) {
            const st2 = abi.read32(ptr_addr);
            if (rt.sext16(abi.read16(st2 +% 0x24)) > 0xE) {
                rt.r[0] = abi.read8(abi.read32(0x0804F450));
                if (!proc.clearProcSlotCall(0x0804F43B)) return;
            }
            rt.r[13] +%= 0x4;
            abi.popRegsSeq(&.{ 4, 5 });
            abi.popReturnTo(0);
            return;
        }
        rt.r[0] = abi.read32(ptr_addr);
        rt.r[1] = 0x24;
    }
}

pub fn uiDlgResultMenuStep121Abi() callconv(.c) void {
    if (!abi.enter(0x0804F2C4)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 0x4;
    const ptr_addr = abi.read32(0x0804F2F8);
    rt.r[5] = if (abi.read8(abi.read32(ptr_addr) +% 0x4A) == 0) 1 else 2;
    rt.r[4] = 0;
    runStep121Loop(false);
}

pub fn uiDlgResultMenuStep122Abi() callconv(.c) void {
    if (!abi.enter(0x0804F2E4)) return;
    runStep121Loop(true);
}

pub fn uiDlgResultMenuStep126Abi() callconv(.c) void {
    if (!abi.enter(0x0804F754)) return;
    rt.r[0] = abi.read32(abi.read32(0x0804F7A4));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x0804F761)) return;

    const base_idx = (rt.r[0] << 14) >> 16;
    for (0..8) |i| {
        const idx: u32 = @intCast(i);
        rt.r[0] = base_idx +% idx;
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x0804F76F)) return;

        var m: u32 = (rt.r[0] << 25) >> 24;
        if (m > 0xF) m = (m -% 0xF) & 0xFF;
        rt.r[0] = (m << 1) +% abi.read32(0x0804F7A8);
        rt.r[1] = (((idx +% 1) << 17) +% (0xC0 << 15)) >> 16;
        rt.r[2] = 0x2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804F795)) return;
    }
    abi.retLr();
}

pub fn uiDlgResultMenuStep128Abi() callconv(.c) void {
    if (!abi.enter(0x0804F8AC)) return;
    rt.r[13] -%= 0x18;
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x0804F8C4);
    rt.r[2] = 0x18;
    if (!abi.call(crt.cMemcpy, 0x0804F8BB)) {
        rt.r[13] +%= 0x18;
        return;
    }
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x0804F8C1)) {
        rt.r[13] +%= 0x18;
        return;
    }

    var i: u8 = 0;
    while (true) {
        const idx: i32 = @as(i8, @bitCast(i));
        const val = abi.read8(rt.r[13] +% @as(u32, @bitCast(idx)));
        if (val == 0xFF) break;
        rt.r[0] = val;
        rt.r[1] = 1;
        if (!abi.call(proc.bgLayerBlendSetupAbi, 0x0804F8D9)) {
            rt.r[13] +%= 0x18;
            return;
        }
        i +%= 1;
    }

    rt.r[13] +%= 0x18;
    abi.retLr();
}

pub fn uiDlgResultMenuStep136Abi() callconv(.c) void {
    if (!abi.enter(0x0804FB38)) return;
    const idx = rt.sext16(abi.read16(abi.read32(0x0804FB78)));
    const entry = @as(u32, @bitCast(@as(i32, @bitCast(idx)) *% 96)) +% abi.read32(0x0804FB7C);

    const v28: i32 = @bitCast(abi.read32(entry +% 0x28));
    const v28_adj: u32 = @bitCast(if (v28 < 0) v28 +% 0xFF else v28);
    const x = (rt.asrConst(v28_adj, 8) +% abi.read16(abi.read32(0x0804FB80))) & abi.read32(0x0804FB84);

    const v2c: i32 = @bitCast(abi.read32(entry +% 0x2C));
    const v2c_adj: u32 = @bitCast(if (v2c < 0) v2c +% 0xFF else v2c);
    const y = rt.asrConst(v2c_adj << 8, 16);

    rt.r[0] = idx;
    rt.r[1] = x;
    rt.r[2] = y;
    if (!sprite_anim.updateSpriteAnimCall(0x0804FB73)) return;
    abi.retLr();
}

pub fn uiDlgResultMenuStep138Abi() callconv(.c) void {
    if (!abi.enter(0x0804FBE4)) return;
    const r6 = rt.asrConst(rt.r[1], 1);
    const v28_u = rt.r[0] -% r6;
    abi.write32(rt.r[4] +% 0x28, v28_u);
    const v30 = abi.read32(rt.r[4] +% 0x30) +% 0x2;
    abi.write32(rt.r[4] +% 0x30, v30);

    const ptr = abi.read32(0x0804FC2C);
    const slot = rt.sext16(abi.read16(ptr));

    const v28: i32 = @bitCast(v28_u);
    const v28_adj: u32 = @bitCast(if (v28 < 0) v28 +% 0xFF else v28);
    const x = (rt.asrConst(v28_adj, 8) -% v30) & abi.read32(0x0804FC3C);

    const v2c: i32 = @bitCast(abi.read32(rt.r[4] +% 0x2C));
    const v2c_adj: u32 = @bitCast(if (v2c < 0) v2c +% 0xFF else v2c);
    const y = rt.asrConst(v2c_adj << 8, 16);

    rt.r[0] = slot;
    rt.r[1] = x;
    rt.r[2] = y;
    if (!sprite_anim.updateSpriteAnimCall(0x0804FC1B)) return;

    if (r6 == 0) {
        rt.r[0] = abi.read8(ptr);
        if (!proc.clearProcSlotCall(0x0804FC25)) return;
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgResultMenuStep140Abi() callconv(.c) void {
    if (!abi.enter(0x0804FDCC)) return;
    const proc_ptr = rt.r[0];
    const step = rt.sext16(abi.read16(proc_ptr +% 0x1E));
    if (step <= 0x10) {
        const target = abi.read32(abi.read32(0x0804FDE4) +% (step << 2));
        switch (target & ~@as(u32, 1)) {
            0x0804FE2C => {
                abi.write8(abi.read32(0x0804FE58), 0);
                rt.r[0] = rt.sext16(abi.read16(proc_ptr +% 0x1E));
                rt.r[1] = 0x5;
                if (!math.divSigned32Call(0x0804FE3D)) return;
                const d: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
                const d_u: u32 = @bitCast(d);
                rt.r[0] = ((d_u << 21) +% (0x90 << 15)) >> 16;
                rt.r[1] = 0x48;
                rt.r[2] = (d_u << 20) >> 16;
                if (!abi.call(uiDlgAnimSlotSpawn6Abi, 0x0804FE57)) return;
            },
            0x0804FE64 => {},
            0x0804FE5C => {
                rt.r[0] = abi.read8(abi.read32(0x0804FE70));
                if (!proc.clearProcSlotCall(0x0804FE65)) return;
            },
            else => {
                abi.pushRegs(&.{ 4, 14 });
                rt.r[4] = proc_ptr;
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }
    abi.write16(proc_ptr +% 0x1E, abi.read16(proc_ptr +% 0x1E) +% 1);
    abi.retLr();
}

pub fn uiDlgResultMenuStep133Abi() callconv(.c) void { abi.bxRegLegacy(0x0804FA04, 0); }

pub fn uiDlgResultMenuStep127Abi() callconv(.c) void {
    if (!abi.enter(0x0804F7FE)) return;
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], 0);
    uiDlgProcSpawn11Abi();
}


fn runDlgAnimatorStackSlotBody(start_block: u32) void {
    if (start_block == 6) {
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
    }
    if (start_block <= 7) {
        if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0804FEFB)) return;
        rt.r[0] = rt.r[4];
        rt.r[1] = rt.r[5];
        if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0804FF03)) return;
        rt.r[13] +%= 0x4;
    }
    if (start_block <= 10) {
        abi.popRegsSeq(&.{ 3, 4, 5 });
        rt.r[8] = rt.r[3];
        rt.r[9] = rt.r[4];
    }
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

