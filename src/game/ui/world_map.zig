//! Lifted Advance Wars World Map & campaign dispatch UI helpers (`0x0806BD90..0x0806F428`).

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


const dialogs = @import("dialogs.zig");
const credits = @import("credits.zig");
/// Load shifted offset `i16([0x0806BDBC][i16(r0+0x46)]) << 11` to `r0+0x2C`, zero `+0x44`, and signal `0x08013BD0` (`0x0806BD90`).
pub fn uiDlgWorldMapStep1Abi() callconv(.c) void {
    if (!abi.enter(0x0806BD90)) return;
    abi.fetches(21);
    abi.pushLr();
    const key: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[0] +% 0x46)));
    const val: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x0806BDBC) +% (key << 1))));
    rt.r[2] = 0;
    rt.r[1] = val << 11;
    abi.write32(rt.r[0] +% 0x2C, rt.r[1]);
    abi.write16(rt.r[0] +% 0x44, 0);
    rt.r[0] = abi.read8(abi.read32(0x0806BDC0));
    if (!proc_mod.clearProcSlotCall(0x0806BDB7)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x0806C278)) != -1`, else `0` (`0x0806C25C`).
pub fn uiDlgCheckProcActive1Abi() callconv(.c) void {
    if (!abi.enter(0x0806C25C)) return;
    shared.checkUIProc13B70Active(0x0806C278, 0x0806C265);
}


/// Spawn `0x0806C93C` UI proc at priority `1` (`0x0806C92C`).
pub fn uiDlgProcSpawn13Abi() callconv(.c) void {
    if (!abi.enter(0x0806C92C)) return;
    shared.callUIProc320C(0x0806C93C, 1, null, 0x0806C937);
}


/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x0806C95C)) != -1`, else `0` (`0x0806C940`).
pub fn uiDlgCheckProcActive2Abi() callconv(.c) void {
    if (!abi.enter(0x0806C940)) return;
    shared.checkUIProc13B70Active(0x0806C95C, 0x0806C949);
}


/// Look up `u16([0x0806C978]+0xAC + [0x0806C97C][2]*2)` and dispatch to `0x08075808` (`0x0806C960`).
pub fn uiDlgDispatchStep1Abi() callconv(.c) void {
    if (!abi.enter(0x0806C960)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x0806C978) +% 0xAC;
    const idx: u32 = abi.read8(abi.read32(0x0806C97C) +% 2);
    rt.r[1] = tbl;
    rt.r[0] = abi.read16(tbl +% (idx << 1));
    if (!abi.call(dialogs.uiDlgTextPanelDraw9Abi, 0x0806C975)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Look up `u16([0x0806C998]+0xAC + [0x0806C99C][2]*2)` into `r1` and dispatch to `0x0806C6D8` (`0x0806C980`).
pub fn uiDlgDispatchStep2Abi() callconv(.c) void {
    if (!abi.enter(0x0806C980)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x0806C998) +% 0xAC;
    const idx: u32 = abi.read8(abi.read32(0x0806C99C) +% 2);
    rt.r[2] = tbl;
    rt.r[1] = abi.read16(tbl +% (idx << 1));
    rt.r[0] = idx;
    if (!abi.call(battle.fx.linkFxDrawOverlayAndSpawnAbi, 0x0806C995)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Spawn `0x0806E2D0` UI proc and trigger `0x0806DE20` using parent `+0x28` and `+0x1C` (`0x0806E2B0`).
pub fn uiDlgProcSpawn14Abi() callconv(.c) void {
    if (!abi.enter(0x0806E2B0)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0806E2D0);
    abi.setRegNz(&rt.r[1], 3);
    if (!proc_mod.spawnProcCall(0x0806E2BD)) return;

    abi.fetches(9);
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)))) +% 8;
    rt.r[2] = abi.read16(rt.r[4] +% 0x1C);
    rt.r[3] = rt.r[2] << 1;
    if (!abi.call(facade.screens.uiBindActivePanelSlotOnlyAbi, 0x0806E2CB)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Spawn `0x0806E948` UI proc with signed offsets `(0x1E, -1, 0xE)` (`0x0806E92C`).
pub fn uiDlgProcSpawn15Abi() callconv(.c) void {
    if (!abi.enter(0x0806E92C)) return;
    shared.spawnProcOffsetSet1E(0x0806E948, 0x0806E937);
}


/// Dispatch `0x0806E958` via `0x0806CB50` (`0x0806E94C`).
pub fn uiDlgDispatchStep3Abi() callconv(.c) void {
    if (!abi.enter(0x0806E94C)) return;
    shared.callUI6CB50(0x0806E958, 0x0806E955);
}


/// Dispatch `0x0806F194` via `0x0806CF28` (`0x0806F188`).
pub fn uiDlgDispatchStep4Abi() callconv(.c) void {
    if (!abi.enter(0x0806F188)) return;
    shared.callUI6CF28(0x0806F194, 0x0806F191);
}


/// Dispatch `0x0806F1A4` via `0x0806CF28` (`0x0806F198`).
pub fn uiDlgDispatchStep5Abi() callconv(.c) void {
    if (!abi.enter(0x0806F198)) return;
    shared.callUI6CF28(0x0806F1A4, 0x0806F1A1);
}


/// Dispatch `0x0806F434` via `0x0806CF28` (`0x0806F428`).
pub fn uiDlgDispatchStep6Abi() callconv(.c) void {
    if (!abi.enter(0x0806F428)) return;
    shared.callUI6CF28(0x0806F434, 0x0806F431);
}


/// Dispatch `0x0806F444` via `0x0806CF28` (`0x0806F438`).
pub fn uiDlgDispatchStep7Abi() callconv(.c) void {
    if (!abi.enter(0x0806F438)) return;
    shared.callUI6CF28(0x0806F444, 0x0806F441);
}


/// Spawn `0x0806F7C8` slot `r0` UI proc at `(r1, r2)` and register pointer/tag in `[0x0806F7CC]` (`0x0806F794`).
pub fn uiDlgProcSpawn16Abi() callconv(.c) void {
    if (!abi.enter(0x0806F794)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[6] = rt.r[2];
    rt.r[0] = abi.read32(0x0806F7C8);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x0806F7A5)) return;

    abi.fetches(19);
    abi.write16(rt.r[0] +% 0x28, @truncate(rt.r[5]));
    abi.write16(rt.r[0] +% 0x2A, @truncate(rt.r[6]));
    abi.write16(rt.r[0] +% 0x1C, @truncate(rt.r[4]));
    const st = abi.read32(abi.read32(0x0806F7CC));
    rt.r[1] = st +% 0x78 +% (rt.r[4] << 2);
    abi.write32(rt.r[1], rt.r[0]);
    rt.r[2] = st +% 0x74 +% rt.r[4];
    abi.setRegNz(&rt.r[0], 0xFF);
    abi.write8(rt.r[2], 0xFF);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Clear `[0x08070280] = 0` and spawn `0x08070284` UI proc (`0x0807026C`).
pub fn uiDlgProcSpawn17Abi() callconv(.c) void {
    if (!abi.enter(0x0807026C)) return;
    shared.setByteFlagSpawnUI320C(0x08070280, 0, 0x08070284, 0x0807027D);
}


/// Set `[0x0807029C] = 1` and spawn `0x080702A0` UI proc (`0x08070288`).
pub fn uiDlgProcSpawn18Abi() callconv(.c) void {
    if (!abi.enter(0x08070288)) return;
    shared.setByteFlagSpawnUI320C(0x0807029C, 1, 0x080702A0, 0x08070299);
}


/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x080702C0)) != -1`, else `0` (`0x080702A4`).
pub fn uiDlgCheckProcActive3Abi() callconv(.c) void {
    if (!abi.enter(0x080702A4)) return;
    shared.checkUIProc13B70Active(0x080702C0, 0x080702AD);
}


/// Spawn `0x0807117C` UI proc at `(r0, r1, r2)` (`0x08071158`).
pub fn uiDlgProcSpawn19Abi() callconv(.c) void {
    if (!abi.enter(0x08071158)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[6] = rt.r[2];
    rt.r[0] = abi.read32(0x0807117C);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x08071169)) return;

    abi.fetches(11);
    abi.write32(rt.r[0] +% 0x24, rt.r[4]);
    abi.write32(rt.r[0] +% 0x28, rt.r[5]);
    rt.r[1] = abi.read32(0x08071180);
    abi.write32(rt.r[0] +% 0x3C, rt.r[1]);
    rt.r[0] +%= 0x40;
    abi.write16(rt.r[0], @truncate(rt.r[6]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Spawn `0x08071384` UI proc at `(r0, r1, r2, r3)` (`0x08071350`).
pub fn uiDlgProcSpawn20Abi() callconv(.c) void {
    if (!abi.enter(0x08071350)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[6] = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);

    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[6] = rt.r[2];
    rt.r[8] = rt.r[3];
    rt.r[0] = abi.read32(0x08071384);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x08071367)) return;

    abi.fetches(17);
    abi.write32(rt.r[0] +% 0x24, rt.r[4]);
    abi.write32(rt.r[0] +% 0x28, rt.r[5]);
    rt.r[1] = abi.read32(0x08071388);
    abi.write32(rt.r[0] +% 0x3C, rt.r[1]);
    abi.write16(rt.r[0] +% 0x40, @truncate(rt.r[6]));
    rt.r[0] +%= 0x46;
    rt.r[1] = rt.r[8];
    abi.write16(rt.r[0], @truncate(rt.r[1]));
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


/// Dispatch `0x08073B04` via `0x0806CB50` (`0x08073AF8`).
pub fn uiDlgDispatchStep8Abi() callconv(.c) void {
    if (!abi.enter(0x08073AF8)) return;
    shared.callUI6CB50(0x08073B04, 0x08073B01);
}


/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x08073CE4)) != -1`, else `0` (`0x08073CC8`).
pub fn uiDlgCheckProcActive4Abi() callconv(.c) void {
    if (!abi.enter(0x08073CC8)) return;
    shared.checkUIProc13B70Active(0x08073CE4, 0x08073CD1);
}


/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x080742DC)) != -1`, else `0` (`0x080742C0`).
pub fn uiDlgCheckProcActive5Abi() callconv(.c) void {
    if (!abi.enter(0x080742C0)) return;
    shared.checkUIProc13B70Active(0x080742DC, 0x080742C9);
}


/// Dispatch `0x08075190` via `0x0806CB50` (`0x08075184`).
pub fn uiDlgDispatchStep9Abi() callconv(.c) void {
    if (!abi.enter(0x08075184)) return;
    shared.callUI6CB50(0x08075190, 0x0807518D);
}


/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x080754F0)) != -1`, else `0` (`0x080754D4`).
pub fn uiDlgCheckProcActive6Abi() callconv(.c) void {
    if (!abi.enter(0x080754D4)) return;
    shared.checkUIProc13B70Active(0x080754F0, 0x080754DD);
}


/// Clear `u16([0x08075AA4]) = 0` and spawn `0x08075AA8` UI proc (`0x08075A90`).
pub fn uiDlgProcSpawn22Abi() callconv(.c) void {
    if (!abi.enter(0x08075A90)) return;
    abi.fetches(10);
    abi.pushLr();
    abi.write16(abi.read32(0x08075AA4), 0);
    rt.r[0] = abi.read32(0x08075AA8);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x08075AA1)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x08075AC8)) != -1`, else `0` (`0x08075AAC`).
pub fn uiDlgCheckProcActive7Abi() callconv(.c) void {
    if (!abi.enter(0x08075AAC)) return;
    shared.checkUIProc13B70Active(0x08075AC8, 0x08075AB5);
}


/// Spawn `0x08076930` UI proc with signed offsets `(0x1E, -1, 0xE)` (`0x08076914`).
pub fn uiDlgProcSpawn23Abi() callconv(.c) void {
    if (!abi.enter(0x08076914)) return;
    shared.spawnProcOffsetSet1E(0x08076930, 0x0807691F);
}


/// Dispatch `0x08076940` via `0x0806CB50` (`0x08076934`).
pub fn uiDlgDispatchStep10Abi() callconv(.c) void {
    if (!abi.enter(0x08076934)) return;
    shared.callUI6CB50(0x08076940, 0x0807693D);
}


/// Clear `[0x0807755C] = 0` and spawn `0x08077560` UI proc (`0x08077548`).
pub fn uiDlgProcSpawn24Abi() callconv(.c) void {
    if (!abi.enter(0x08077548)) return;
    shared.setByteFlagSpawnUI320C(0x0807755C, 0, 0x08077560, 0x08077559);
}


/// Set `[0x08077578] = 1` and spawn `0x0807757C` UI proc (`0x08077564`).
pub fn uiDlgProcSpawn25Abi() callconv(.c) void {
    if (!abi.enter(0x08077564)) return;
    shared.setByteFlagSpawnUI320C(0x08077578, 1, 0x0807757C, 0x08077575);
}


/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x0807759C)) != -1`, else `0` (`0x08077580`).
pub fn uiDlgCheckProcActive8Abi() callconv(.c) void {
    if (!abi.enter(0x08077580)) return;
    shared.checkUIProc13B70Active(0x0807759C, 0x08077589);
}


/// Spawn cursor proc `[0x0806C354]`, configure fields/flags, and DMA `[0x0806C360] -> [0x0806C364]` (`0x0806C328`).
pub fn uiDlgProcSpawn12Abi() callconv(.c) void {
    if (!abi.enter(0x0806C328)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0806C354);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0806C333)) return;

    abi.fetches(17);
    const p = rt.r[0];
    abi.write32(p +% 0x24, 0x66);
    abi.write32(p +% 0x28, 6);
    abi.write32(p +% 0x3C, abi.read32(0x0806C358));
    abi.write16(p +% 0x40, @truncate(abi.read32(0x0806C35C)));
    rt.r[0] = abi.read32(0x0806C360);
    rt.r[1] = abi.read32(0x0806C364);
    abi.setRegNz(&rt.r[2], @as(u32, 0xE0) << 1);
    if (!dma.enqueueOrCopyAbiCall(0x0806C351)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Play SFX `0xC5`, spawn cursor proc `[0x080742B8]`, and scroll to `(r0, r1)` via `0x08073F04` (`0x0807427C`).
pub fn uiDlgProcSpawn21Abi() callconv(.c) void {
    if (!abi.enter(0x0807427C)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tx = rt.r[0];
    const ty = rt.r[1];
    rt.r[4] = tx;
    rt.r[5] = ty;
    if (!sound.playSfxCall(0xC5, 0x08074289)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x080742B8);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x08074291)) return;

    abi.fetches(18);
    const cam = abi.read32(abi.read32(0x080742BC));
    const cam_x: u32 = @bitCast(abi.signExtend16(abi.read16(cam +% 4)));
    const cam_y: u32 = @bitCast(abi.signExtend16(abi.read16(cam +% 6)));
    const dx = (tx << 4) -% (cam_x -% 8);
    const dy = (ty << 4) -% (cam_y -% 8);
    rt.r[4] = dx;
    rt.r[5] = dy;
    rt.r[1] = dx;
    rt.r[2] = dy;
    if (!abi.call(credits.uiDlgCreditsGalleryStep42Abi, 0x080742B1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Draw wrapped 4-corner OAM border sprites `(x, y, w, h)` using `[0x0806D79C..A8]` (`0x0806D714`).
pub fn uiDlgWorldMapStep2Abi() callconv(.c) void {
    if (!abi.enter(0x0806D714)) return;
    abi.fetches(33);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 4;

    const x = rt.r[0];
    const y = rt.r[1];
    const w = rt.r[2];
    abi.write32(rt.r[13], rt.r[3]);
    const mask_x: u32 = (0x80 << 2) -% 1; // 0x1FF
    const x0 = (x +% 0x200) & mask_x;
    const x1 = (x +% w +% 0x200) & mask_x;
    const y0 = (y +% 0x100) & 0xFF;
    const y1 = (y +% abi.read32(rt.r[13]) +% 0x100) & 0xFF;

    const corners = [_]struct { cx: u32, cy: u32, pool: u32, f: u32, ret: u32 }{
        .{ .cx = x0, .cy = y0, .pool = 0x0806D79C, .f = 0, .ret = 0x0806D753 },
        .{ .cx = x1, .cy = y0, .pool = 0x0806D7A0, .f = 12, .ret = 0x0806D767 },
        .{ .cx = x0, .cy = y1, .pool = 0x0806D7A4, .f = 15, .ret = 0x0806D781 },
        .{ .cx = x1, .cy = y1, .pool = 0x0806D7A8, .f = 8, .ret = 0x0806D78D },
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
    rt.r[13] +%= 4;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}


/// Copy 8-word HUD layout table onto stack and update dual status indicators (`0x0806F10C`).
pub fn uiDlgWorldMapStep3Abi() callconv(.c) void {
    if (!abi.enter(0x0806F10C)) return;
    abi.fetches(30);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 0x20;
    const src = abi.read32(0x0806F180);
    inline for (0..8) |i| {
        abi.write32(rt.r[13] +% @as(u32, i * 4), abi.read32(src +% @as(u32, i * 4)));
    }
    const st = abi.read32(abi.read32(0x0806F184));
    const raw_idx = abi.signExtend8(@truncate(abi.read8(st +% 0x36)));
    const half = @divTrunc(raw_idx, 2);
    const entry = abi.read32(st +% 0x38 +% (@as(u32, @bitCast(half)) << 2));
    const bit0: u32 = abi.read8(st +% 0x36) & 1;
    const slot_base = rt.r[13] +% (bit0 << 4);
    rt.r[5] = entry;
    rt.r[4] = slot_base;
    rt.r[2] = st +% 0x38 +% (@as(u32, @bitCast(half)) << 2);
    rt.r[3] = abi.read8(st +% 0x36);
    rt.r[0] = @as(u32, @bitCast(raw_idx));
    rt.r[1] = @as(u32, @bitCast(half)) << 2;
    if (!abi.call(facade.fx.linkWrappedObjAttrDrawAbi, 0x0806F145)) return;

    abi.fetches(16);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x28)) +% abi.signExtend16(abi.read16(slot_base +% 0x8)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x2A)) +% abi.signExtend16(abi.read16(slot_base +% 0xA)));
    if (!abi.call(facade.fx.linkObjAttrDrawDispatchAAbi, 0x0806F161)) return;

    abi.fetches(14);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x28)) +% abi.signExtend16(abi.read16(slot_base +% 0xC)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x2A)) +% abi.signExtend16(abi.read16(slot_base +% 0xE)));
    if (!abi.call(facade.fx.linkObjAttrDrawDispatchBAbi, 0x0806F179)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x20;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}
