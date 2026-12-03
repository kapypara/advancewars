//! Lifted Advance Wars UI, menus, result screens, BG tilemaps & fade transitions (`0x0803D038..0x0807660C`).

const std = @import("std");
const rt = @import("runtime");
const save_flash = @import("../save_flash.zig");
const proc = @import("../proc.zig");
const legacy_wrap_1 = @import("legacy_wrap_1.zig");
const clusters_low = @import("../legacy/clusters_low.zig");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const clusters_low_2 = @import("../legacy/clusters_low_2.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("../legacy/low_peel_1.zig");
const low_peel_10 = @import("../legacy/low_peel_10.zig");
const low_peel_12 = @import("../legacy/low_peel_12.zig");
const low_peel_13 = @import("../legacy/low_peel_13.zig");
const low_peel_14 = @import("../legacy/low_peel_14.zig");
const low_peel_15 = @import("../legacy/low_peel_15.zig");
const low_peel_16 = @import("../legacy/low_peel_16.zig");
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
const proc_mod = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const tail_low = @import("../legacy/tail_low.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const unit = @import("../unit.zig");

const facade = @import("../ui.zig");
const shared = @import("shared.zig");


/// Load shifted offset `i16([0x0806BDBC][i16(r0+0x46)]) << 11` to `r0+0x2C`, zero `+0x44`, and signal `0x08013BD0` (`0x0806BD90`).
pub fn func_0806BD90() callconv(.c) void {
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


/// Return `1` if `i8(func_08013B70(0x0806C278)) != -1`, else `0` (`0x0806C25C`).
pub fn func_0806C25C() callconv(.c) void {
    if (!abi.enter(0x0806C25C)) return;
    shared.checkUIProc13B70Active(0x0806C278, 0x0806C265);
}


/// End `0x0806C374` UI proc (`0x0806C368`).
pub fn func_0806C368() callconv(.c) void {
    if (!abi.enter(0x0806C368)) return;
    shared.endProcPool(0x0806C374, 0x0806C371);
}


/// Spawn `0x0806C93C` UI proc at priority `1` (`0x0806C92C`).
pub fn func_0806C92C() callconv(.c) void {
    if (!abi.enter(0x0806C92C)) return;
    shared.callUIProc320C(0x0806C93C, 1, null, 0x0806C937);
}


/// Return `1` if `i8(func_08013B70(0x0806C95C)) != -1`, else `0` (`0x0806C940`).
pub fn func_0806C940() callconv(.c) void {
    if (!abi.enter(0x0806C940)) return;
    shared.checkUIProc13B70Active(0x0806C95C, 0x0806C949);
}


/// Look up `u16([0x0806C978]+0xAC + [0x0806C97C][2]*2)` and dispatch to `0x08075808` (`0x0806C960`).
pub fn func_0806C960() callconv(.c) void {
    if (!abi.enter(0x0806C960)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x0806C978) +% 0xAC;
    const idx: u32 = abi.read8(abi.read32(0x0806C97C) +% 2);
    rt.r[1] = tbl;
    rt.r[0] = abi.read16(tbl +% (idx << 1));
    if (!abi.call(func_08075808, 0x0806C975)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Look up `u16([0x0806C998]+0xAC + [0x0806C99C][2]*2)` into `r1` and dispatch to `0x0806C6D8` (`0x0806C980`).
pub fn func_0806C980() callconv(.c) void {
    if (!abi.enter(0x0806C980)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x0806C998) +% 0xAC;
    const idx: u32 = abi.read8(abi.read32(0x0806C99C) +% 2);
    rt.r[2] = tbl;
    rt.r[1] = abi.read16(tbl +% (idx << 1));
    rt.r[0] = idx;
    if (!abi.call(low_peel_13.func_0806C6D8, 0x0806C995)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Spawn `0x08042D98` UI proc (`0x08042D88`).
pub fn func_08042D88() callconv(.c) void {
    if (!abi.enter(0x08042D88)) return;
    shared.spawnProcZero(0x08042D98, 0x08042D93);
}


/// Spawn `0x08042DE4` UI proc (`0x08042DD4`).
pub fn func_08042DD4() callconv(.c) void {
    if (!abi.enter(0x08042DD4)) return;
    shared.spawnProcZero(0x08042DE4, 0x08042DDF);
}


/// Spawn `0x0806E2D0` UI proc and trigger `0x0806DE20` using parent `+0x28` and `+0x1C` (`0x0806E2B0`).
pub fn func_0806E2B0() callconv(.c) void {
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
    if (!abi.call(facade.legacy_wrap_1.func_0806DE20, 0x0806E2CB)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Spawn `0x0806E948` UI proc with signed offsets `(0x1E, -1, 0xE)` (`0x0806E92C`).
pub fn func_0806E92C() callconv(.c) void {
    if (!abi.enter(0x0806E92C)) return;
    shared.spawnProcOffsetSet1E(0x0806E948, 0x0806E937);
}


/// Dispatch `0x0806E958` via `0x0806CB50` (`0x0806E94C`).
pub fn func_0806E94C() callconv(.c) void {
    if (!abi.enter(0x0806E94C)) return;
    shared.callUI6CB50(0x0806E958, 0x0806E955);
}


/// Dispatch `0x0806F194` via `0x0806CF28` (`0x0806F188`).
pub fn func_0806F188() callconv(.c) void {
    if (!abi.enter(0x0806F188)) return;
    shared.callUI6CF28(0x0806F194, 0x0806F191);
}


/// Dispatch `0x0806F1A4` via `0x0806CF28` (`0x0806F198`).
pub fn func_0806F198() callconv(.c) void {
    if (!abi.enter(0x0806F198)) return;
    shared.callUI6CF28(0x0806F1A4, 0x0806F1A1);
}


/// Dispatch `0x0806F434` via `0x0806CF28` (`0x0806F428`).
pub fn func_0806F428() callconv(.c) void {
    if (!abi.enter(0x0806F428)) return;
    shared.callUI6CF28(0x0806F434, 0x0806F431);
}


/// Dispatch `0x0806F444` via `0x0806CF28` (`0x0806F438`).
pub fn func_0806F438() callconv(.c) void {
    if (!abi.enter(0x0806F438)) return;
    shared.callUI6CF28(0x0806F444, 0x0806F441);
}


/// Spawn `0x0806F7C8` slot `r0` UI proc at `(r1, r2)` and register pointer/tag in `[0x0806F7CC]` (`0x0806F794`).
pub fn func_0806F794() callconv(.c) void {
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
pub fn func_0807026C() callconv(.c) void {
    if (!abi.enter(0x0807026C)) return;
    shared.setByteFlagSpawnUI320C(0x08070280, 0, 0x08070284, 0x0807027D);
}


/// Set `[0x0807029C] = 1` and spawn `0x080702A0` UI proc (`0x08070288`).
pub fn func_08070288() callconv(.c) void {
    if (!abi.enter(0x08070288)) return;
    shared.setByteFlagSpawnUI320C(0x0807029C, 1, 0x080702A0, 0x08070299);
}


/// Return `1` if `i8(func_08013B70(0x080702C0)) != -1`, else `0` (`0x080702A4`).
pub fn func_080702A4() callconv(.c) void {
    if (!abi.enter(0x080702A4)) return;
    shared.checkUIProc13B70Active(0x080702C0, 0x080702AD);
}


/// Call `0x080114B0(-2)` and set `u16(r0+0x44) = 0x10` (`0x08070EB8`).
pub fn func_08070EB8() callconv(.c) void {
    if (!abi.enter(0x08070EB8)) return;
    shared.setUIWait114B0(2, 0x10, 0x08070EC5);
}


/// Spawn `0x0807117C` UI proc at `(r0, r1, r2)` (`0x08071158`).
pub fn func_08071158() callconv(.c) void {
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
pub fn func_08071350() callconv(.c) void {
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


/// Reset UI screens via `0x0806CDD0(0)` and `0x0806CD78(0)` (`0x08072130`).
pub fn func_08072130() callconv(.c) void {
    if (!abi.enter(0x08072130)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_5.func_0806CDD0, 0x08072139)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_5.func_0806CD78, 0x0807213F)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Signal UI proc `[0x08073000]` via `0x08013BD0` (`0x08072FF0`).
pub fn func_08072FF0() callconv(.c) void {
    if (!abi.enter(0x08072FF0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x08073000));
    if (!proc_mod.clearProcSlotCall(0x08072FFB)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Set `u16(r0+0x44) = 0x20` and clear `0x0801163C(1)` (`0x0807388C`).
pub fn func_0807388C() callconv(.c) void {
    if (!abi.enter(0x0807388C)) return;
    abi.fetches(9);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x44, 0x20);
    abi.setRegNz(&rt.r[1], 0x20);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(proc.func_0801163C, 0x0807389B)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Dispatch `0x08073B04` via `0x0806CB50` (`0x08073AF8`).
pub fn func_08073AF8() callconv(.c) void {
    if (!abi.enter(0x08073AF8)) return;
    shared.callUI6CB50(0x08073B04, 0x08073B01);
}


/// Dismiss UI menu via `0x08075A90` and signal `[0x08073C64]` via `0x08013BD0` (`0x08073C50`).
pub fn func_08073C50() callconv(.c) void {
    if (!abi.enter(0x08073C50)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_08075A90, 0x08073C57)) return;

    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08073C64));
    if (!proc_mod.clearProcSlotCall(0x08073C5F)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Initialize audio via `0x0803D920`, clear `[0x08073CC0]`, and spawn `0x08073CC4` (`0x08073CA8`).
pub fn func_08073CA8() callconv(.c) void {
    if (!abi.enter(0x08073CA8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sound.func_0803D920, 0x08073CAF)) return;

    abi.fetches(9);
    abi.write8(abi.read32(0x08073CC0), 0);
    rt.r[0] = abi.read32(0x08073CC4);
    abi.setRegNz(&rt.r[1], 2);
    if (!proc_mod.spawnProcCall(0x08073CBD)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Return `1` if `i8(func_08013B70(0x08073CE4)) != -1`, else `0` (`0x08073CC8`).
pub fn func_08073CC8() callconv(.c) void {
    if (!abi.enter(0x08073CC8)) return;
    shared.checkUIProc13B70Active(0x08073CE4, 0x08073CD1);
}


/// Reset UI via `0x0801163C(1)` and set `u16(r0+0x44) = 8` (`0x08073E6C`).
pub fn func_08073E6C() callconv(.c) void {
    if (!abi.enter(0x08073E6C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = rt.r[0];
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(proc.func_0801163C, 0x08073E77)) return;

    abi.fetches(8);
    rt.r[4] +%= 0x44;
    abi.setRegNz(&rt.r[0], 8);
    abi.write16(rt.r[4], 8);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Return `1` if `i8(func_08013B70(0x080742DC)) != -1`, else `0` (`0x080742C0`).
pub fn func_080742C0() callconv(.c) void {
    if (!abi.enter(0x080742C0)) return;
    shared.checkUIProc13B70Active(0x080742DC, 0x080742C9);
}


/// Call `0x080114B0(-1)` and set `u16(r0+0x44) = 0x80` (`0x08074C34`).
pub fn func_08074C34() callconv(.c) void {
    if (!abi.enter(0x08074C34)) return;
    shared.setUIWait114B0(1, 0x80, 0x08074C41);
}


/// Dispatch `0x08075190` via `0x0806CB50` (`0x08075184`).
pub fn func_08075184() callconv(.c) void {
    if (!abi.enter(0x08075184)) return;
    shared.callUI6CB50(0x08075190, 0x0807518D);
}


/// Return `1` if `i8(func_08013B70(0x080754F0)) != -1`, else `0` (`0x080754D4`).
pub fn func_080754D4() callconv(.c) void {
    if (!abi.enter(0x080754D4)) return;
    shared.checkUIProc13B70Active(0x080754F0, 0x080754DD);
}


/// Fade screen via `0x080113E8([0x08075570], 9, 1, 1)` and zero `r0+0x1C/+0x44` (`0x08075550`).
pub fn func_08075550() callconv(.c) void {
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
    if (!abi.call(proc.func_080113E8, 0x08075561)) return;

    abi.fetches(9);
    abi.setRegNz(&rt.r[0], 0);
    abi.write16(rt.r[4] +% 0x1C, 0);
    rt.r[4] +%= 0x44;
    abi.write16(rt.r[4], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Call `0x080114B0(-1)` and set `u16(r0+0x44) = 0x20` (`0x08075914`).
pub fn func_08075914() callconv(.c) void {
    if (!abi.enter(0x08075914)) return;
    shared.setUIWait114B0(1, 0x20, 0x08075921);
}


/// Clear `u16([0x08075AA4]) = 0` and spawn `0x08075AA8` UI proc (`0x08075A90`).
pub fn func_08075A90() callconv(.c) void {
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


/// Return `1` if `i8(func_08013B70(0x08075AC8)) != -1`, else `0` (`0x08075AAC`).
pub fn func_08075AAC() callconv(.c) void {
    if (!abi.enter(0x08075AAC)) return;
    shared.checkUIProc13B70Active(0x08075AC8, 0x08075AB5);
}


/// Spawn `0x08076930` UI proc with signed offsets `(0x1E, -1, 0xE)` (`0x08076914`).
pub fn func_08076914() callconv(.c) void {
    if (!abi.enter(0x08076914)) return;
    shared.spawnProcOffsetSet1E(0x08076930, 0x0807691F);
}


/// Dispatch `0x08076940` via `0x0806CB50` (`0x08076934`).
pub fn func_08076934() callconv(.c) void {
    if (!abi.enter(0x08076934)) return;
    shared.callUI6CB50(0x08076940, 0x0807693D);
}


/// Forward UI close via `0x0806A8E4` (`0x0807753C`).
pub fn func_0807753C() callconv(.c) void {
    if (!abi.enter(0x0807753C)) return;
    shared.callVoidForward(facade.legacy_wrap_1.func_0806A8E4, 0x08077543);
}


/// Clear `[0x0807755C] = 0` and spawn `0x08077560` UI proc (`0x08077548`).
pub fn func_08077548() callconv(.c) void {
    if (!abi.enter(0x08077548)) return;
    shared.setByteFlagSpawnUI320C(0x0807755C, 0, 0x08077560, 0x08077559);
}


/// Set `[0x08077578] = 1` and spawn `0x0807757C` UI proc (`0x08077564`).
pub fn func_08077564() callconv(.c) void {
    if (!abi.enter(0x08077564)) return;
    shared.setByteFlagSpawnUI320C(0x08077578, 1, 0x0807757C, 0x08077575);
}


/// Return `1` if `i8(func_08013B70(0x0807759C)) != -1`, else `0` (`0x08077580`).
pub fn func_08077580() callconv(.c) void {
    if (!abi.enter(0x08077580)) return;
    shared.checkUIProc13B70Active(0x0807759C, 0x08077589);
}


/// Clear 4 UI dialogue tilemap entries (`0x174`) and cursor tiles, then finish via `0x0807B44C` (`0x0801862C`).
pub fn func_0801862C() callconv(.c) void {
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
    if (!abi.call(math.func_0807B44C, 0x08018669)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Upload dialogue portrait tiles `0x08012A68` and redraw window via `func_0801862C` (`0x08018678`).
pub fn func_08018678() callconv(.c) void {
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
    if (!abi.call(func_0801862C, 0x0801869D)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Set cursor state `[0x08018C38] + 1..2 = (r1, r2)`, play transition `0x08035220`, bind `r0` after `0x08018400` (`0x08018C1C`).
pub fn func_08018C1C() callconv(.c) void {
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
    if (!abi.call(state_mod.legacy_wrap.func_08035220, 0x08018C2B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08018C3C);
    if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x08018C31)) return;

    abi.fetches(6);
    abi.write32(rt.r[0] +% 0x14, saved);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Store callback/state `r0` at `[0x08018CB0]` (`0x08018CA8`).
pub fn func_08018CA8() callconv(.c) void {
    if (!abi.enter(0x08018CA8)) return;
    abi.fetches(5);
    const dst = abi.read32(0x08018CB0);
    abi.write32(dst, rt.r[0]);
    rt.r[1] = dst;
    abi.retLr();
}


/// Initialize overlay via `0x08019168`, clear tilebox `0x08010C70`, and bind layer `2` (`0x08019194`).
pub fn func_08019194() callconv(.c) void {
    if (!abi.enter(0x08019194)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 8;
    if (!abi.call(map.legacy_wrap.func_08019168, 0x0801919D)) return;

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
    if (!abi.call(proc.func_080117EC, 0x080191B7)) return;

    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}


/// Interpolate dialogue cursor field `+0x1E` and reposition via `func_08020CDC` (`0x08019208`).
pub fn func_08019208() callconv(.c) void {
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
    if (!abi.call(func_08020CDC, 0x08019243)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Reset HUD sprites `0x08018E38` and configure BG priority order via `func_080220F8` (`0x080198FC`).
pub fn func_080198FC() callconv(.c) void {
    if (!abi.enter(0x080198FC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state_mod.legacy_wrap.func_08018E38, 0x08019903)) return;
    abi.fetches(4);
    if (!abi.call(func_080220F8, 0x08019907)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Scroll BG window `0x0802C11C` vertically and horizontally from pair `[0x0801F054]` (`0x0801F034`).
pub fn func_0801F034() callconv(.c) void {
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
pub fn func_0802035C() callconv(.c) void {
    if (!abi.enter(0x0802035C)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08020374);
    rt.r[1] = abi.read32(0x08020378);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.enqueueOrCopyAbiCall(0x08020369)) return;
    abi.fetches(6);
    rt.r[0] = abi.read16(abi.read32(0x0802037C));
    if (!abi.call(state_mod.legacy_wrap.func_0801990C, 0x08020371)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Project world/tile coords `(r0, r1, r2)` via `0x08020B7C` and apply via `0x08020B48` (`0x08020CDC`).
pub fn func_08020CDC() callconv(.c) void {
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
pub fn func_08021F78() callconv(.c) void {
    if (!abi.enter(0x08021F78)) return;
    shared.setBgPrioritiesAndSync(0x08021FB8, 0x08021FBC, 0x08021FC0, 0x08021FC4, 1, 2, 0x08021FB1, 0x08021FB5);
}


/// Set BG priorities `(0, 2, 1, 3)` and commit DISPCNT/WIN via `0x080104B0`/`0x080104D4` (`0x080220F8`).
pub fn func_080220F8() callconv(.c) void {
    if (!abi.enter(0x080220F8)) return;
    shared.setBgPrioritiesAndSync(0x08022138, 0x0802213C, 0x08022140, 0x08022144, 2, 1, 0x08022131, 0x08022135);
}


/// Set BG priorities `(0, 2, 1, 3)` (variant B) and commit DISPCNT/WIN via `0x080104B0`/`0x080104D4` (`0x080221D0`).
pub fn func_080221D0() callconv(.c) void {
    if (!abi.enter(0x080221D0)) return;
    shared.setBgPrioritiesAndSync(0x08022210, 0x08022214, 0x08022218, 0x0802221C, 2, 1, 0x08022209, 0x0802220D);
}


/// Clear/reset UI panel pair `[0x080238C8]` and `[0x080238CC]` via `0x080238B0` (`0x080238B4`).
pub fn func_080238B4() callconv(.c) void {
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
pub fn func_08026118() callconv(.c) void {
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
pub fn func_08026140() callconv(.c) void {
    if (!abi.enter(0x08026140)) return;
    shared.setActiveCursorModeAndNotify(1, 0x0802614D, 0x08026155);
}


/// Snap cursor and notify `0x0802CF04(u8(r0), 0)` (`0x0802615C`).
pub fn func_0802615C() callconv(.c) void {
    if (!abi.enter(0x0802615C)) return;
    shared.setActiveCursorModeAndNotify(0, 0x08026169, 0x08026171);
}


/// Play confirm cue `0x6D`, update flag `0x080136A4(i8(*(*[0x08027618])+0xA), 1)`, attach handler `[0x0802761C]` (`0x080275EC`).
pub fn func_080275EC() callconv(.c) void {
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
    if (!abi.call(proc.func_080136A4, 0x08027607)) return;

    abi.fetches(7);
    rt.r[1] = abi.read32(0x0802761C);
    abi.write32(saved +% 8, rt.r[1]);
    rt.r[0] = saved;
    if (!abi.call(math.func_0807B450, 0x08027611)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Tear down BG layers (`0x08011910`, `0x08011804`) and restore `(0, 2, 1, 3)` priority (`0x08027F30`).
pub fn func_08027F30() callconv(.c) void {
    if (!abi.enter(0x08027F30)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.func_08011910, 0x08027F37)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x08027F3B)) return;
    abi.fetches(4);
    if (!abi.call(func_080220F8, 0x08027F3F)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Sum `0x08029C1C(r0, 0) + 0x08029CEC(r0, 0)` (`0x0802A064`).
pub fn func_0802A064() callconv(.c) void {
    if (!abi.enter(0x0802A064)) return;
    shared.sumDualMapChecks(0x0802A06F, 0x0802A079);
}


/// Sum `0x08029C1C(r0, 0) + 0x08029CEC(r0, 0)` (duplicate callsite `0x0802A784`).
pub fn func_0802A784() callconv(.c) void {
    if (!abi.enter(0x0802A784)) return;
    shared.sumDualMapChecks(0x0802A78F, 0x0802A799);
}


/// Render tile block via `0x0801B888` and upload `0x80`-byte palette via `0x0800FFA8` (`0x0802BCA8`).
pub fn func_0802BCA8() callconv(.c) void {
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
pub fn func_0802C898() callconv(.c) void {
    if (!abi.enter(0x0802C898)) return;
    shared.syncUi25C70AndSpawn(0x0802C8AC, 0x0802C89F, 0x0802C8A7);
}


/// Sync cursor `0x08025C70` and spawn UI proc `[0x0802C8C4]` (`0x0802C8B0`).
pub fn func_0802C8B0() callconv(.c) void {
    if (!abi.enter(0x0802C8B0)) return;
    shared.syncUi25C70AndSpawn(0x0802C8C4, 0x0802C8B7, 0x0802C8BF);
}


/// Refresh tactical overlay `0x08020D6C` and clear UI state `0x080381C4` (`0x0802C8C8`).
pub fn func_0802C8C8() callconv(.c) void {
    if (!abi.enter(0x0802C8C8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(map.legacy_wrap.func_08020D6C, 0x0802C8CF)) return;
    abi.fetches(4);
    if (!abi.call(campaign.legacy_wrap.func_080381C4, 0x0802C8D3)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Finalize range display (`0x080237C0`, `0x08023EDC`), set flag `[0x0802C8F0] = 1`, sync via `0x08035230` (`0x0802C8D8`).
pub fn func_0802C8D8() callconv(.c) void {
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
    if (!abi.call(turn.legacy_wrap.func_08035230, 0x0802C8ED)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Clear War Room window region `(1, 11, 28, 8)` to `0x174` and commit `0x08041328` + `0x08011804` (`0x080416B8`).
pub fn func_080416B8() callconv(.c) void {
    if (!abi.enter(0x080416B8)) return;
    shared.fillBoxWith174ThenSync(legacy_wrap_1.func_08041328, 0x080416E0, 8, 1, 0xB, 0x1C, true, 0x080416D3, 0x080416D7, 0x080416DB);
}


/// Clear briefing window region `(1, 5, 15, 10)` to `0x174` after `0x080124D4` and commit `0x08011804` (`0x080420D0`).
pub fn func_080420D0() callconv(.c) void {
    if (!abi.enter(0x080420D0)) return;
    shared.fillBoxWith174ThenSync(sprite_anim.func_080124D4, 0x080420F8, 0xA, 1, 5, 0xF, false, 0x080420D9, 0x080420EF, 0x080420F3);
}


/// Render War Room CO emblem slot `i8([*p+0x22] + [0x08042144])` via `0x080122D8` (`0x080420FC`).
pub fn func_080420FC() callconv(.c) void {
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
    if (!abi.call(sprite_anim.func_080122D8, 0x08042133)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Draw CO badge `0x080402D4` and upload CO unit palette `0x0801BEE4` to slot `r2 + 0x10` (`0x080422EC`).
pub fn func_080422EC() callconv(.c) void {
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
    if (!abi.call(func_080402D4, 0x08042303)) return;

    abi.fetches(5);
    rt.r[0] = (raw_co << 16) >> 16;
    if (!abi.call(co.func_0801BEE4, 0x08042309)) return;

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
pub fn func_0804278C() callconv(.c) void {
    if (!abi.enter(0x0804278C)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st_slot = abi.read32(0x080427C4);
    rt.r[4] = st_slot;
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(st_slot) +% 0x22)));
    rt.r[0] = abi.read8(idx +% abi.read32(0x080427C0));
    if (!abi.call(campaign.save_flags.func_08040310, 0x080427A1)) return;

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
pub fn func_08042DE8() callconv(.c) void {
    if (!abi.enter(0x08042DE8)) return;
    shared.dmaPaletteAndResetPanel(0x08042E10, 0x08042E14, 0x08042E18, 0x08042E1C, 0x08042E20, 0x08042DF9, 0x08042E03, 0x08042E09);
}


/// Clear War Room BG layers (`0x0801193C`, `0x08011814`) around `0x0803942C` (`0x08043890`).
pub fn func_08043890() callconv(.c) void {
    if (!abi.enter(0x08043890)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.func_0801193C, 0x08043897)) return;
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
pub fn func_08043A3C() callconv(.c) void {
    if (!abi.enter(0x08043A3C)) return;
    shared.clearPalAndDraw1B888(0x08043A70, 0x08043A74, 0x08043A78, 0x08043A57, 0x08043A6B);
}


/// Clear status panel `0x08043C64(8, 0)` and flush `0x08011834` (`0x08043EF0`).
pub fn func_08043EF0() callconv(.c) void {
    if (!abi.enter(0x08043EF0)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 8);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(func_08043C64, 0x08043EFB)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08011834, 0x08043EFF)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Focus and spawn submenu proc `[0x08044350]` (`0x08044338`).
pub fn func_08044338() callconv(.c) void {
    if (!abi.enter(0x08044338)) return;
    shared.spawnUiProcAndZeroArg(0x08044350, 0x08044343, 0x0804434B);
}


/// Sync display regs `0x080104B0`, configure window blend masks, and tag byte in `0x08044398..0x080443A8` (`0x08044354`).
pub fn func_08044354() callconv(.c) void {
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
pub fn func_08046D98() callconv(.c) void {
    if (!abi.enter(0x08046D98)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.legacy_wrap.func_08021DF8, 0x08046D9F)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08011910, 0x08046DA3)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x08046DA7)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// DMA `0x100`-byte result palette `[0x08046E18] -> [0x08046E1C]` and reset `[0x08046E20]` (`0x08046E00`).
pub fn func_08046E00() callconv(.c) void {
    if (!abi.enter(0x08046E00)) return;
    shared.dmaPaletteAndResetPanel(0x08046E18, 0x08046E1C, null, null, 0x08046E20, 0x08046E0F, 0x08046E15, 0);
}


/// Upload UI palette slice `[0x08046FF0]` and draw `(x, y)` panel via `0x0801B888` (`0x08046FBC`).
pub fn func_08046FBC() callconv(.c) void {
    if (!abi.enter(0x08046FBC)) return;
    shared.clearPalAndDraw1B888(0x08046FF0, 0x08046FF4, 0x08046FF8, 0x08046FD7, 0x08046FEB);
}


/// Spawn campaign dialogue proc `[0x080471EC]` and play script indexed by `read16(*[0x080471F4] + 0x2A)` (`0x080471C8`).
pub fn func_080471C8() callconv(.c) void {
    if (!abi.enter(0x080471C8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080471EC);
    if (!proc_mod.killProcByCallbackCall(0x080471D1)) return;
    abi.fetches(11);
    const idx = abi.read16(abi.read32(abi.read32(0x080471F4)) +% 0x2A);
    rt.r[0] = abi.read32(abi.read32(0x080471F0) +% (@as(u32, idx) << 2));
    if (!abi.call(state_mod.legacy_wrap.func_080183C0, 0x080471E3)) return;
    abi.fetches(4);
    if (!abi.call(proc_mod.func_08016F30, 0x080471E7)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Spawn dialogue proc `[0x08047234]` and play script `u16(r0)` from `[0x08047238]` (`0x08047210`).
pub fn func_08047210() callconv(.c) void {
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
    if (!abi.call(state_mod.legacy_wrap.func_080183C0, 0x0804722B)) return;
    abi.fetches(4);
    if (!abi.call(proc_mod.func_08016F30, 0x0804722F)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Wrap scroll coords via `0x08013578`/`0x08013550` and save `x` into animator `+0x24` (`0x08047944`).
pub fn func_08047944() callconv(.c) void {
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
    if (!abi.call(sprite_anim.func_08013578, 0x08047965)) return;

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
pub fn func_08048AA4() callconv(.c) void {
    if (!abi.enter(0x08048AA4)) return;
    shared.spawn48WindowWithMode(0, 0x08048AE0, 0x08048AE4, 0x08048AB5);
}


/// Spawn UI manager `[0x08048B24]` with mode `1` (`0x08048AE8`).
pub fn func_08048AE8() callconv(.c) void {
    if (!abi.enter(0x08048AE8)) return;
    shared.spawn48WindowWithMode(1, 0x08048B24, 0x08048B28, 0x08048AF9);
}


/// Draw submenu cursor label relative to `*[0x080491FC]` via `0x0801B888` (`0x080491C0`).
pub fn func_080491C0() callconv(.c) void {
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
pub fn func_080492AC() callconv(.c) void {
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
    if (!abi.call(sprite_anim.func_08013578, 0x080492CD)) return;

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
pub fn func_08049870() callconv(.c) void {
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
    if (!abi.call(func_0804B460, 0x08049889)) return;

    abi.fetches(8);
    abi.write8(abi.read32(0x080498A8), @truncate(rt.r[0]));
    rt.r[6] = abi.read32(0x080498AC);
    abi.setRegNz(&rt.r[0], 0x28);
    if (!abi.call(proc.func_08012D8C, 0x08049895)) return;

    abi.fetches(8);
    abi.write32(rt.r[6], rt.r[0]);
    rt.r[0] = a0;
    rt.r[1] = a1;
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(func_080497B8, 0x080498A1)) return;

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
pub fn func_08049C9C() callconv(.c) void {
    if (!abi.enter(0x08049C9C)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08049CD8))));
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(proc.func_080136A4, 0x08049CAB)) return;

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
pub fn func_08049D68() callconv(.c) void {
    if (!abi.enter(0x08049D68)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08049D98))));
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.func_080136A4, 0x08049D77)) return;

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
pub fn func_08049DAC() callconv(.c) void {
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
    if (!abi.call(func_08049C8C, 0x08049DEF)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Query animator pos `0x08013578` for `[0x08049EFC]` and store Q8 coords `(x<<8, y<<8)` at `+0x28/+0x2C` (`0x08049EC0`).
pub fn func_08049EC0() callconv(.c) void {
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
    if (!abi.call(sprite_anim.func_08013578, 0x08049EE1)) return;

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
pub fn func_0804A17C() callconv(.c) void {
    if (!abi.enter(0x0804A17C)) return;
    shared.fillBoxWith174ThenSync(sprite_anim.func_080124D4, 0x0804A1A4, 4, 2, 0xE, 0x10, false, 0x0804A185, 0x0804A19B, 0x0804A19F);
}


/// Focus and spawn submenu proc `[0x0804A208]` (`0x0804A1F0`).
pub fn func_0804A1F0() callconv(.c) void {
    if (!abi.enter(0x0804A1F0)) return;
    shared.spawnUiProcAndZeroArg(0x0804A208, 0x0804A1FB, 0x0804A203);
}


/// Sync field scroll counters `[0x0804B538..0x0804B548]`, mask BG via `0x08010AF8`, and spawn `[0x0804B550]` (`0x0804B50C`).
pub fn func_0804B50C() callconv(.c) void {
    if (!abi.enter(0x0804B50C)) return;
    abi.fetches(17);
    abi.pushLr();
    abi.write16(abi.read32(0x0804B538), 0);
    abi.write16(abi.read32(0x0804B53C), abi.read16(abi.read32(0x0804B540)));
    abi.write16(abi.read32(0x0804B544), abi.read16(abi.read32(0x0804B548)));
    rt.r[0] = abi.read32(0x0804B54C);
    if (!abi.call(hw.func_08010AF8, 0x0804B52B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0804B550);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.func_080131E0, 0x0804B533)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Focus procs `[0x0804C5C4]` and `[0x0804C5C8]` via `0x0801329C` (`0x0804C5B0`).
pub fn func_0804C5B0() callconv(.c) void {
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
pub fn func_0804C6EC() callconv(.c) void {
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
pub fn func_0804D158() callconv(.c) void {
    if (!abi.enter(0x0804D158)) return;
    shared.openOverlayTilemap4C7C0(true, 0x0804D198, 0x0804D19C, 0x0804D1A0, 0x0804D1A4, 4, 0x0804D167, 0x0804D18D, 0x0804D191);
}


/// Activate proc `[0x0804D230]`, open tilemap row (`stack=3`) via `0x0804C7C0`, and flush BG `0x08011804` (`0x0804D1F4`).
pub fn func_0804D1F4() callconv(.c) void {
    if (!abi.enter(0x0804D1F4)) return;
    shared.openOverlayTilemap4C7C0(false, 0x0804D230, 0x0804D234, 0x0804D238, 0x0804D23C, 3, 0x0804D1FF, 0x0804D225, 0x0804D229);
}


/// DMA `0x100`-byte UI tileset `[0x0804DA00] -> [0x0804DA04]` and reset `[0x0804DA08]` (`0x0804D9E8`).
pub fn func_0804D9E8() callconv(.c) void {
    if (!abi.enter(0x0804D9E8)) return;
    shared.dmaPaletteAndResetPanel(0x0804DA00, 0x0804DA04, null, null, 0x0804DA08, 0x0804D9F7, 0x0804D9FD, 0);
}


/// Update dialogue CO index `+0x28 = +0x1E` and select portrait via `0x08018400` (`0x0804DBB8`).
pub fn func_0804DBB8() callconv(.c) void {
    if (!abi.enter(0x0804DBB8)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(state_mod.legacy_wrap.func_08018E04, 0x0804DBBF)) return;

    abi.fetches(30);
    const ctx = abi.read32(abi.read32(0x0804DBFC));
    abi.write16(ctx +% 0x28, abi.read16(ctx +% 0x1E));
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(ctx +% 0x1E)));
    const entry_id = abi.read8(ctx +% 0x4D +% idx);
    rt.r[0] = abi.read32(shared.dialoguePortraitWordAddr(entry_id, 0x0804DC00, 0x0804DC04, 0x0804DC08));
    if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x0804DBF7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Focus dialogue proc `[0x0804DC54]`, set portrait `0x080183C0`, and clear panel `0x08016F30` (`0x0804DC0C`).
pub fn func_0804DC0C() callconv(.c) void {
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
    if (!abi.call(state_mod.legacy_wrap.func_080183C0, 0x0804DC49)) return;

    abi.fetches(4);
    if (!abi.call(proc_mod.func_08016F30, 0x0804DC4D)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Initialize dialogue portrait window offsets from ROM table `[0x0804F070]` and run `0x0804EDE4` (`0x0804F018`).
pub fn func_0804F018() callconv(.c) void {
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
    if (!abi.call(func_0804EDE4, 0x0804F069)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Allocate `0x7C`-byte dialogue buffer into `[0x0804F81C]` and spawn proc `[0x0804F820]` (`0x0804F800`).
pub fn func_0804F800() callconv(.c) void {
    if (!abi.enter(0x0804F800)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const slot_ptr = abi.read32(0x0804F81C);
    rt.r[4] = slot_ptr;
    abi.setRegNz(&rt.r[0], 0x7C);
    if (!abi.call(proc.func_08012D8C, 0x0804F80B)) return;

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
pub fn func_0804FA10() callconv(.c) void {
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
    if (!abi.call(sprite_anim.func_08013578, 0x0804FA31)) return;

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


/// Focus proc `[0x080502DC]` twice via `0x0801329C` (`0x080502C4`).
pub fn func_080502C4() callconv(.c) void {
    if (!abi.enter(0x080502C4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const proc_desc = abi.read32(0x080502DC);
    rt.r[4] = proc_desc;
    abi.copyRegFlags(&rt.r[0], proc_desc);
    if (!proc_mod.killProcByCallbackCall(0x080502CF)) return;

    abi.fetches(5);
    abi.copyRegFlags(&rt.r[0], proc_desc);
    if (!proc_mod.killProcByCallbackCall(0x080502D5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Close overlay `0x08016F30` and restore portrait `[0x08050354]` via `0x08018400` (`0x08050344`).
pub fn func_08050344() callconv(.c) void {
    if (!abi.enter(0x08050344)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc_mod.func_08016F30, 0x0805034B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08050354);
    if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x08050351)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Draw dialogue frame `[0x0805044C]` (`0xD`, `0`), clear `[0x08050450]`, and render `[0x08050454]` (`0x38`) via `0x080495C0` (`0x0805041C`).
pub fn func_0805041C() callconv(.c) void {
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
    if (!abi.call(func_08049870, 0x0805042D)) return;

    abi.fetches(13);
    abi.write8(abi.read32(0x08050450), 0);
    abi.write32(rt.r[13], 0);
    rt.r[0] = abi.read32(0x08050454);
    abi.setRegNz(&rt.r[1], 0x38);
    abi.copyRegFlags(&rt.r[2], frame_ptr);
    abi.setRegNz(&rt.r[3], 0xD);
    if (!abi.call(func_080495C0, 0x08050443)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// DMA `0x180` UI tiles `[0x080508B4] -> [0x080508B8]` and upload `0x20`-byte palette `[0x080508BC]` at `0x3A0` (`0x08050894`).
pub fn func_08050894() callconv(.c) void {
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
pub fn func_08050A54() callconv(.c) void {
    if (!abi.enter(0x08050A54)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08050A6C);
    abi.setRegNz(&rt.r[1], @as(u32, 0x88) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08050A63)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08050A70);
    if (!abi.call(hw.func_0806CC78, 0x08050A69)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Sync window `0x080104D4`, reset palette `0x0801B8D4(0)`, update map focus `0x080199A0`, and clear scene flags (`0x08050DE4`).
pub fn func_08050DE4() callconv(.c) void {
    if (!abi.enter(0x08050DE4)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(proc.func_080104D4, 0x08050DEB)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.records.lookupUnitRecordCall(0x08050DF1)) return;

    abi.fetches(8);
    const ctx_ptr = abi.read32(0x08050E14);
    rt.r[4] = ctx_ptr;
    rt.r[0] = abi.read8(abi.read32(ctx_ptr) +% 0x2E);
    if (!abi.call(map.legacy_wrap.func_080199A0, 0x08050DFD)) return;

    abi.fetches(13);
    abi.write16(abi.read32(0x08050E18), 0);
    abi.write8(abi.read32(ctx_ptr) +% 0x46, 0);
    abi.write8(abi.read32(0x08050E1C), 0);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Clear `[0x08051B20]`, upload `0x20`-byte palette `[0x08051B24]` at `0x260`, and decompress `[0x08051B28] -> [0x08051B2C]` (`0x08051B00`).
pub fn func_08051B00() callconv(.c) void {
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


/// Run `0x0805266C` for indices `0` and `1` (`0x08052658`).
pub fn func_08052658() callconv(.c) void {
    if (!abi.enter(0x08052658)) return;
    shared.callFn0And1(low_peel_8.func_0805266C, 0x08052661, 0x08052667);
}


/// Copy `0x10` words via `0x080796C0` from table `[0x08052CCC][r0][r1]` to `r2` and call `0x08052CD0(*entry, r3)` (`0x08052C98`).
pub fn func_08052C98() callconv(.c) void {
    if (!abi.enter(0x08052C98)) return;
    abi.fetches(20);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const col = rt.r[0] & 0xFFFF;
    const row = rt.r[1] & 0xFFFF;
    const entry = (col << 2) +% (row *% 20) +% abi.read32(0x08052CCC);
    const aux = rt.r[3];
    rt.r[4] = entry;
    rt.r[5] = aux;
    rt.r[0] = abi.read32(entry);
    rt.r[1] = rt.r[2];
    abi.setRegNz(&rt.r[2], 0x10);
    if (!abi.call(bios.func_080796C0, 0x08052CBD)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(entry);
    rt.r[1] = aux;
    if (!abi.call(low_peel_8.func_08052CD0, 0x08052CC5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Run `0x08056ED8` for indices `0` and `1` (`0x08053054`).
pub fn func_08053054() callconv(.c) void {
    if (!abi.enter(0x08053054)) return;
    shared.callFn0And1(low_peel_12.func_08056ED8, 0x0805305D, 0x08053063);
}


/// DMA `0x400`-byte tile slice from `*(0x08054678 + 0x18 + u16(r0)*32) + ((r2<<26)>>16)` to VRAM (`0x08054644`).
pub fn func_08054644() callconv(.c) void {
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


/// Forward entry coords from `[0x08054BF0][r0][r1]` relative to `*[0x08054BEC][r0]` into `0x08013550` (`0x08054BA8`).
pub fn func_08054BA8() callconv(.c) void {
    if (!abi.enter(0x08054BA8)) return;
    abi.fetches(32);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const grp = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const val: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[2])));
    const ref_ptr = abi.read32(abi.read32(0x08054BEC) +% (grp << 2));
    const ent = (slot *% 36) +% (grp *% 0xB4) +% abi.read32(0x08054BF0);
    rt.r[4] = val;
    rt.r[5] = abi.read16(ref_ptr);
    rt.r[0] = val;
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(ent +% 8)));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(ent +% 0xA) -% abi.read16(ref_ptr)));
    if (!sprite_anim.updateSpriteAnimCall(0x08054BE5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Forward `(u16(r0), u16(r1), u16(r2))` to `0x080559B8` then `0x08055A50` (`0x08055988`).
pub fn func_08055988() callconv(.c) void {
    if (!abi.enter(0x08055988)) return;
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    rt.r[4] = a0;
    rt.r[5] = a1;
    rt.r[6] = a2;
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.updateNz(a2);
    if (!abi.call(unit.legacy_wrap.func_080559B8, 0x080559A7)) return;

    abi.fetches(7);
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    if (!abi.call(unit.legacy_wrap.func_08055A50, 0x080559B1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Compute delta `(x, y)` for slot `i16([0x080570B0])` in `[0x080570AC]` and forward to `0x08013550` (`0x08057060`).
pub fn func_08057060() callconv(.c) void {
    if (!abi.enter(0x08057060)) return;
    abi.fetches(37);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot_idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x080570B0))));
    const ent = ((slot_idx *% 3) << 5) +% (abi.read32(0x080570AC) +% 0x30);
    const id = abi.read16(ent);
    const ptr_x = abi.read32((@as(u32, id) << 2) +% abi.read32(0x080570B4));
    const ptr_y = abi.read32((@as(u32, id) << 2) +% abi.read32(0x080570B8));
    const target_x = abi.read16((@as(u32, id) << 1) +% abi.read32(0x080570BC));
    const target_y = abi.read16((@as(u32, id) << 1) +% abi.read32(0x080570C0));
    rt.r[4] = abi.read16(ptr_x);
    rt.r[5] = abi.read16(ptr_y);
    rt.r[0] = slot_idx;
    rt.r[1] = @bitCast(abi.signExtend16(target_x -% abi.read16(ptr_x)));
    rt.r[2] = @bitCast(abi.signExtend16(target_y -% abi.read16(ptr_y)));
    rt.updateNz(rt.r[2]);
    if (!sprite_anim.updateSpriteAnimCall(0x080570A7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Update overlay step `0x0805C284` then `0x0805BAC0` (`0x0805A008`).
pub fn func_0805A008() callconv(.c) void {
    if (!abi.enter(0x0805A008)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_18.func_0805C284, 0x0805A00F)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_12.func_0805BAC0, 0x0805A013)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Run overlay trio `0x0805DD64`, `0x0805E414`, `0x0805E808` (`0x0805DD50`).
pub fn func_0805DD50() callconv(.c) void {
    if (!abi.enter(0x0805DD50)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0805DD64, 0x0805DD57)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_16.func_0805E414, 0x0805DD5B)) return;
    abi.fetches(4);
    if (!abi.call(unit.legacy_wrap.func_0805E808, 0x0805DD5F)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Run `0x0805E7B4` for indices `0` and `1` (`0x0805E7A0`).
pub fn func_0805E7A0() callconv(.c) void {
    if (!abi.enter(0x0805E7A0)) return;
    shared.callFn0And1(low_peel_12.func_0805E7B4, 0x0805E7A9, 0x0805E7AF);
}


/// Run summary screen trio `0x080651AC`, `0x08065300`, `0x08066040` (`0x080648EC`).
pub fn func_080648EC() callconv(.c) void {
    if (!abi.enter(0x080648EC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(ai.actions.guardEmptyFriendlyProperty, 0x080648F3)) return;
    abi.fetches(4);
    if (!abi.call(ai.actions.selectAndCommitBestAiAttack, 0x080648F7)) return;
    abi.fetches(4);
    if (!abi.call(ai.actions.advanceAiUnitByState, 0x080648FB)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Spawn cursor proc `[0x0806C354]`, configure fields/flags, and DMA `[0x0806C360] -> [0x0806C364]` (`0x0806C328`).
pub fn func_0806C328() callconv(.c) void {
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


/// Reset BG2/BG3 affine transforms `[0x0806CE7C]` and `[0x0806CE80]` to identity centered at `(120, 80)` (`0x0806CE3C`).
pub fn func_0806CE3C() callconv(.c) void {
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
    if (!abi.call(bios.func_080796BC, 0x0806CE6D)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x0806CE80);
    abi.setRegNz(&rt.r[2], 1);
    if (!abi.call(bios.func_080796BC, 0x0806CE77)) return;

    abi.fetches(5);
    rt.r[13] +%= 0x14;
    abi.popReturn();
}


/// LZ77-decompress pair of ROM tile assets `[0x0806CEF0][r0]` and `[0x0806CEF4][r0]` to OBJ VRAM tiles `r1` and `r1 + 8` (`0x0806CEBC`).
pub fn func_0806CEBC() callconv(.c) void {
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
pub fn func_0806DA04() callconv(.c) void {
    if (!abi.enter(0x0806DA04)) return;
    shared.drawPanelCopy1B888(0x0806DA44, 0x0806DA48, 0x0806DA15, 0x0806DA3B);
}


/// Copy `[0x0806DCB4]` tile IDs to stack and draw text at `(x, y+12)` via `0x0801B888` (`0x0806DC74`).
pub fn func_0806DC74() callconv(.c) void {
    if (!abi.enter(0x0806DC74)) return;
    shared.drawPanelCopy1B888(0x0806DCB4, 0x0806DCB8, 0x0806DC85, 0x0806DCAB);
}


/// Compute tilemap char/OAM coords from `[0x0806DE90]` and render via `0x0801B888` (`0x0806DE4C`).
pub fn func_0806DE4C() callconv(.c) void {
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
pub fn func_080737D8() callconv(.c) void {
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
    if (!abi.call(bios.func_080796DC, 0x080737E9)) return;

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
pub fn func_0807383C() callconv(.c) void {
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
    if (!abi.call(bios.func_080796BC, 0x0807387B)) return;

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


/// Focus procs `[0x08074274]` and `[0x08074278]` via `0x0801329C` (`0x08074260`).
pub fn func_08074260() callconv(.c) void {
    if (!abi.enter(0x08074260)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08074274);
    if (!proc_mod.killProcByCallbackCall(0x08074269)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08074278);
    if (!proc_mod.killProcByCallbackCall(0x0807426F)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Play SFX `0xC5`, spawn cursor proc `[0x080742B8]`, and scroll to `(r0, r1)` via `0x08073F04` (`0x0807427C`).
pub fn func_0807427C() callconv(.c) void {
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
    if (!abi.call(low_peel_13.func_08073F04, 0x080742B1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Query unlocked count `0x0803A128`, pass `5 - val` to `0x080501DC(0xF0, ...)`, and store `[0x08075300]+4 = r4` (`0x080752E0`).
pub fn func_080752E0() callconv(.c) void {
    if (!abi.enter(0x080752E0)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(state_mod.legacy_wrap.func_0803A128, 0x080752E7)) return;

    abi.fetches(10);
    const cnt = rt.r[0];
    rt.r[4] = cnt;
    abi.setRegNz(&rt.r[0], 0xF0);
    rt.r[1] = (5 -% cnt) & 0xFFFF;
    rt.updateNz(rt.r[1]);
    if (!abi.call(func_080501DC, 0x080752F7)) return;

    abi.fetches(7);
    abi.write8(abi.read32(0x08075300) +% 4, @truncate(cnt));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Fade out BGM `0x080787CC(0xB00)`, zero UI bytes `[0x080754C4..0x080754CC]`, play `0xDF`, and spawn `[0x080754D0]` (`0x08075490`).
pub fn func_08075490() callconv(.c) void {
    if (!abi.enter(0x08075490)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], @as(u32, 0xB0) << 4);
    if (!abi.call(sound.func_080787CC, 0x0807549B)) return;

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
pub fn func_08075B2C() callconv(.c) void {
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
    if (!abi.call(low_peel_2.func_0806CCA4, 0x08075B3B)) return;

    abi.fetches(7);
    const sz = rt.r[0];
    rt.r[4] = sz;
    rt.r[0] = src;
    rt.r[1] = wram_buf;
    if (!abi.call(bios.func_080796DC, 0x08075B45)) return;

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
pub fn func_0802C604() callconv(.c) void {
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
    if (!abi.call(proc.func_080117EC, 0x0802C625)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 2);
    if (!abi.call(proc.func_080117EC, 0x0802C62B)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Tear down tactical HUD (`0x08021DF8`, `0x08011910`, `0x08011804`, `0x0803906C`) and set `r0+0x1E = 6` (`0x0802C808`).
pub fn func_0802C808() callconv(.c) void {
    if (!abi.enter(0x0802C808)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st = rt.r[0];
    rt.r[4] = st;
    if (!abi.call(unit.legacy_wrap.func_08021DF8, 0x0802C811)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08011910, 0x0802C815)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0802C819)) return;
    abi.fetches(4);
    if (!abi.call(state_mod.legacy_wrap.func_0803906C, 0x0802C81D)) return;

    abi.fetches(7);
    abi.write16(st +% 0x1E, 6);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Write shop item index `r0` to `[[0x0804076C]]+0x62`, clear dual menu boxes, and spawn proc `[0x08040774]` (`0x0804071C`).
pub fn func_0804071C() callconv(.c) void {
    if (!abi.enter(0x0804071C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    abi.write8(abi.read32(abi.read32(0x0804076C)) +% 0x62, @truncate(rt.r[0]));
    if (!abi.call(sprite_anim.func_080124D4, 0x0804072D)) return;

    if (!shared.fillDualBgBoxesAndFlush(0x08040770, 7, 2, 9, 0xF, 0xA, 0x08040745, 0x08040757, 0x0804075B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08040774);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.func_080131E0, 0x08040763)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Open CO/shop detail header via `0x080402D4`, `0x0801BEE4`, palette `0x3E0`, clear top box, and run `func_0804071C` (`0x08040778`).
pub fn func_08040778() callconv(.c) void {
    if (!abi.enter(0x08040778)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const item_u16 = rt.r[0] & 0xFFFF;
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(item_u16)));
    abi.setRegNz(&rt.r[1], 0x19C);
    if (!abi.call(func_080402D4, 0x0804078B)) return;

    abi.fetches(5);
    rt.r[0] = item_u16;
    if (!abi.call(co.func_0801BEE4, 0x08040791)) return;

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
    if (!abi.call(func_0804071C, 0x080407B7)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Clear shop/map overlay dual BG boxes via `0x080124D4` + `0x08010C70` and call `0x0801990C([0x08040AE8])` (`0x08040A9C`).
pub fn func_08040A9C() callconv(.c) void {
    if (!abi.enter(0x08040A9C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    if (!abi.call(sprite_anim.func_080124D4, 0x08040AA5)) return;

    if (!shared.fillDualBgBoxesAndFlush(0x08040AE4, 5, 4, 9, 0xF, 0xA, 0x08040ABD, 0x08040ACF, 0x08040AD3)) return;

    abi.fetches(6);
    rt.r[0] = abi.read16(abi.read32(0x08040AE8));
    if (!abi.call(state_mod.legacy_wrap.func_0801990C, 0x08040ADB)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Draw shop/War Room option strip rows (`0x08020414` + `0x0801B888`) indexed by `[[0x08041EEC]+0x57]` (`0x08041E94`).
pub fn func_08041E94() callconv(.c) void {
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
    if (!abi.call(map.legacy_wrap.func_08020414, 0x08041EAF)) return;

    abi.fetches(16);
    const val1 = abi.read8(abi.read32(state_ref) +% 0x57);
    const signed_x = rt.asrConst(((@as(u32, val1) *% 5) << 19) +% (@as(u32, 0xB0) << 14), 16);
    abi.setRegNz(&rt.r[0], signed_x);
    abi.setRegNz(&rt.r[1], 0x12);
    abi.setRegNz(&rt.r[2], 3);
    if (!abi.call(map.legacy_wrap.func_08020414, 0x08041ECB)) return;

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
pub fn func_08041F90() callconv(.c) void {
    if (!abi.enter(0x08041F90)) return;
    shared.drawAnimatedMenuIconPalette(true, 0x08041FE4, 0x08041FE8, 0x08041FEC, 0x08041FBB, 0x08041FC7, 0x08041FDF);
}


/// Draw fixed menu cursor icon (`0x0801B888`) and DMA blink palette `0x08011374` (`0x08041FF0`).
pub fn func_08041FF0() callconv(.c) void {
    if (!abi.enter(0x08041FF0)) return;
    shared.drawAnimatedMenuIconPalette(false, 0x0804203C, 0x08042040, 0x08042044, 0x08042011, 0x0804201D, 0x08042035);
}


/// Reposition menu cursor via `0x08013578`/`0x08013550`, spawn proc `[0x080420CC]`, and play cue `0x72` (`0x08042084`).
pub fn func_08042084() callconv(.c) void {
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
    if (!abi.call(sprite_anim.func_08013578, 0x0804209B)) return;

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
pub fn func_08042D9C() callconv(.c) void {
    if (!abi.enter(0x08042D9C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sprite_anim.func_080124D4, 0x08042DA3)) return;
    inline for ([_]u32{ 0x08042DB8, 0x08042DBC, 0x08042DC0 }, [_]u32{ 0x08042DA9, 0x08042DAF, 0x08042DB5 }) |ref, ret_addr| {
        abi.fetches(5);
        rt.r[0] = abi.read32(ref);
        if (!abi.call(proc.func_0801329C, ret_addr)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}


/// Clear `8x2` UI box and strip-draw `[0x08043000][[0x08043004]]` via `0x08012A68` (`0x08042FA8`).
pub fn func_08042FA8() callconv(.c) void {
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
pub fn func_08043C64() callconv(.c) void {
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
pub fn func_08044EB8() callconv(.c) void {
    if (!abi.enter(0x08044EB8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08044ED8);
    if (!proc_mod.killProcByCallbackCall(0x08044EC1)) return;
    inline for ([_]u32{ 0x08044EDC, 0x08044EE0, 0x08044EE4 }, [_]u32{ 0x08044EC7, 0x08044ECD, 0x08044ED3 }) |ref, ret_addr| {
        abi.fetches(5);
        rt.r[0] = abi.read32(ref);
        if (!abi.call(proc.func_0801329C, ret_addr)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}


/// Draw UI detail dialog for slot `r0` via `0x08045AC8`, clear BG regions, draw strip `0x08012B04`, and refresh (`0x08046564`).
pub fn func_08046564() callconv(.c) void {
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
    if (!abi.call(legacy_wrap_1.func_08045AC8, 0x08046571)) return;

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
    if (!abi.call(legacy_wrap_1.func_0804625C, 0x080465B9)) return;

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
pub fn func_08046E24() callconv(.c) void {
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
pub fn func_08048A44() callconv(.c) void {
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
        if (!abi.call(proc.func_0801329C, ret_addr)) return;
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
pub fn func_08049220() callconv(.c) void {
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
    if (!abi.call(sprite_anim.func_08013578, 0x08049237)) return;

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
    if (!abi.call(func_08048F5C, 0x08049263)) return;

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
    if (!abi.call(proc.func_080131E0, 0x08049283)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// DMA two-digit countdown glyphs (`0x61 - r1`) into BG VRAM row `r0` (`0x08049674`).
pub fn func_08049674() callconv(.c) void {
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
pub fn func_080496E4() callconv(.c) void {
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
pub fn func_08049758() callconv(.c) void {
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
pub fn func_08049834() callconv(.c) void {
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
        if (!abi.call(proc.func_0801329C, ret_addr)) return;
    }
    abi.fetches(4);
    if (!abi.call(facade.legacy_wrap_1.func_080498B0, 0x08049859)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Load active page background (`0x0800FE18`), palette `0x380`, and run `0x08049C8C` after `0x080136A4` (`0x08049CF0`).
pub fn func_08049CF0() callconv(.c) void {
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
    if (!abi.call(proc.func_080136A4, 0x08049CFF)) return;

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
    if (!abi.call(func_08049C8C, 0x08049D47)) return;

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
pub fn func_0804A20C() callconv(.c) void {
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
pub fn func_0804B72C() callconv(.c) void {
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
pub fn func_0804C69C() callconv(.c) void {
    if (!abi.enter(0x0804C69C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 8;

    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(state_mod.legacy_wrap.func_08018E10, 0x0804C6A7)) return;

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
    if (!abi.call(state_mod.legacy_wrap.func_080183C0, 0x0804C6D5)) return;

    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}


/// Enable UI overlay window + alpha blend registers (`[0x0804CC70..0x0804CC94]`) around `0x080104B0` (`0x0804CBE0`).
pub fn func_0804CBE0() callconv(.c) void {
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

    if (!abi.call(proc.func_080104D4, 0x0804CBEB)) return;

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
pub fn func_0804DA8C() callconv(.c) void {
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
pub fn func_0804F838() callconv(.c) void {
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
    if (!abi.call(hw.func_0800FC74, 0x0804F889)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Clear dialog overlay (`func_08046E24(0,0,0)`), hide BG3 (`0x08011834`), VBlank wait, and fade in (`0x0804F944`).
pub fn func_0804F944() callconv(.c) void {
    if (!abi.enter(0x0804F944)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(func_08046E24, 0x0804F951)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08011834, 0x0804F955)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x0804F959)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0);
    rt.cpuSub(&rt.r[1], 0, 1, true);
    if (!abi.call(proc.func_08011660, 0x0804F963)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Render battle preview header lines (`0x080501DC`, `0x0802FC70` ids `0x54..0x56`), palette `0x260`, and chars `0x0800FE18` (`0x08050568`).
pub fn func_08050568() callconv(.c) void {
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
    if (!abi.call(func_080501DC, 0x0805058F)) return;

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
pub fn func_08050E74() callconv(.c) void {
    if (!abi.enter(0x08050E74)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.write16(abi.read32(0x08050E98), 0);
    abi.write16(abi.read32(0x08050E9C), 3);
    if (!abi.call(proc.func_0801193C, 0x08050E87)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08011968, 0x08050E8B)) return;
    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08050E8F)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08011824, 0x08050E93)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Tear down primary `[0x08051CD0]` and four shared `[0x08051CD4]` overlay procs (`0x08051CA8`).
pub fn func_08051CA8() callconv(.c) void {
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
        if (!abi.call(proc.func_0801329C, ret_addr)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Setup tactical unit/CO action panel slot `u16(r0)` (`0x08053368`, `0x0800FE24`, `0x08013330`) (`0x0805390C`).
pub fn func_0805390C() callconv(.c) void {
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
    if (!abi.call(low_peel_8.func_08053368, 0x08053935)) return;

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
    if (!abi.call(proc.func_08013330, 0x0805397D)) return;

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
pub fn func_0806E0E4() callconv(.c) void {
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
    if (!abi.call(low_peel_9.func_0806E044, 0x0806E0F9)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[7] +% 0x28)))) +% 0x20;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[7] +% 0x2A)))) +% 0x10;
    rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
    if (!abi.call(hw.func_0806E098, 0x0806E10B)) return;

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
pub fn func_0806F298() callconv(.c) void {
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
    if (!abi.call(func_0806D714, 0x0806F2C9)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)))) +% 9;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x2A)))) +% (rt.r[5] -% 4);
    if (!abi.call(low_peel_9.func_0806D624, 0x0806F2DB)) return;

    abi.fetches(11);
    rt.r[0] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x28)))) +% 9;
    rt.r[1] = @as(u32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x2A)))) +% (rt.r[5] +% 0x1C);
    if (!abi.call(low_peel_9.func_0806D69C, 0x0806F2ED)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Configure dialog/results BG layers, scroll state, and effect timers on proc `r0` (`0x08071F68`).
pub fn func_08071F68() callconv(.c) void {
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
pub fn func_08072DB0() callconv(.c) void {
    if (!abi.enter(0x08072DB0)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x34;

    rt.r[4] = rt.r[0];
    rt.r[0] = 0;
    if (!abi.call(low_peel_5.func_0806CD78, 0x08072DBD)) return;

    abi.fetches(10);
    const step_ptr = abi.read32(0x08072E2C);
    const step_idx = abi.read8(step_ptr);
    abi.write8(step_ptr, step_idx +% 1);
    rt.r[0] = step_idx;
    if (!abi.call(low_peel_2.func_080702EC, 0x08072DCD)) return;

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
    if (!abi.call(campaign.legacy_wrap.func_08038A70, 0x08072E07)) return;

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
    if (!abi.call(facade.legacy_wrap_1.func_08072C6C, 0x08072E25)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x34;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Enable blend/window BG layers and clear transition countdown on proc `r0` (`0x080747F8`).
pub fn func_080747F8() callconv(.c) void {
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
pub fn func_08074C84() callconv(.c) void {
    if (!abi.enter(0x08074C84)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(campaign.legacy_wrap.func_08038C44, 0x08074C8B)) return;
    abi.fetches(4);
    if (!abi.call(hw.func_0800FC58, 0x08074C8F)) return;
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
pub fn func_080754F4() callconv(.c) void {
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
    if (!abi.call(low_peel_2.func_0806CD50, 0x08075507)) return;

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
        if (!abi.call(hw.func_08010C70, f[1])) return;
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
pub fn func_08075808() callconv(.c) void {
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
    if (!abi.call(func_080501DC, 0x0807582F)) return;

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
    if (!abi.call(func_0804FF1C, 0x08075859)) return;

    abi.fetches(10);
    abi.write32(rt.r[13] +% 0, abi.read32(0x08075888));
    rt.r[0] = 0x46;
    rt.r[1] = 0x8A;
    rt.r[2] = abi.read32(0x08075884);
    rt.r[3] = 2;
    if (!abi.call(func_0804FF1C, 0x08075869)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Set summary timer `(0xAD, 0x20)`, fade-in BGM track `0x79`, and reset OAM (`0x08075EB8`).
pub fn func_08075EB8() callconv(.c) void {
    if (!abi.enter(0x08075EB8)) return;
    abi.fetches(12);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x44, 0x20);
    abi.write16(rt.r[0] +% 0x42, 0xAD);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x08075ECD)) return;

    abi.fetches(7);
    rt.r[0] = 0x11;
    rt.r[1] = 0xFFFF_FFFF;
    if (!abi.call(proc.func_08011660, 0x08075ED7)) return;

    abi.fetches(4);
    if (!abi.call(save_flash.func_080796A4, 0x08075EDB)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, 0x08075EDF)) return;

    abi.fetches(5);
    rt.r[0] = 0x79;
    if (!abi.call(sound.func_0803D880, 0x08075EE5)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Spawn UI animator slot `(a0, a1, a2 + 0x160, a3)` with `slot+0x1C = a2 >> 2` (`0x08040218`).
pub fn func_08040218() callconv(.c) void {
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
pub fn func_08041A80() callconv(.c) void {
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
    if (!abi.call(legacy_wrap_1.func_080465C8, 0x08041ABD)) return;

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
        if (!abi.call(hw.func_0800FE24, p.ret)) return;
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
    if (!abi.call(legacy_wrap_1.func_08041428, 0x08041B5D)) return;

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
pub fn func_08041BB0() callconv(.c) void {
    if (!abi.enter(0x08041BB0)) return;
    abi.fetches(27);
    abi.pushLr();

    const ptr_ref = abi.read32(0x08041C30);
    for ([_]u32{ 0x57, 0x50, 0x53, 0x54 }) |off| {
        abi.write8(abi.read32(ptr_ref) +% off, 0);
    }
    abi.write8(abi.read32(ptr_ref) +% 0x5F, @truncate(abi.read16(abi.read32(0x08041C34))));
    abi.write8(abi.read32(ptr_ref) +% 0x5A, 0);

    if (!abi.call(proc.func_08011910, 0x08041BE3)) return;
    abi.fetches(4);
    if (!abi.call(proc.func_08011968, 0x08041BE7)) return;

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
        .{ .func = legacy_wrap_1.func_08040BDC, .ret = 0x08041C1F },
        .{ .func = facade.legacy_wrap_1.func_08040B00, .ret = 0x08041C23 },
        .{ .func = proc.func_08011804, .ret = 0x08041C27 },
        .{ .func = proc.func_08011824, .ret = 0x08041C2B },
    };
    inline for (tail_calls) |tc| {
        abi.fetches(4);
        if (!abi.call(tc.func, tc.ret)) return;
    }

    abi.fetches(4);
    abi.popReturn();
}


/// Spawn UI animator slot `(a0, a1, a2 + 0xD4, state[0x2F] + 2)` (`0x080421EC`).
pub fn func_080421EC() callconv(.c) void {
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
pub fn func_08047AB0() callconv(.c) void {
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
pub fn func_0804901C() callconv(.c) void {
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
pub fn func_0804A06C() callconv(.c) void {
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
pub fn func_0804A0F0() callconv(.c) void {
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
pub fn func_0804C7C0() callconv(.c) void {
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
pub fn func_0804FC40() callconv(.c) void {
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
pub fn func_0804FD1C() callconv(.c) void {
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
pub fn func_0804FF1C() callconv(.c) void {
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
pub fn func_08050134() callconv(.c) void {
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
pub fn func_08050EB4() callconv(.c) void {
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
        if (!abi.call(battle.legacy_wrap.func_0802FC70, g.ret)) return;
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
        if (!abi.call(battle.legacy_wrap.func_0802FC70, g.ret)) return;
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
pub fn func_080518B4() callconv(.c) void {
    if (!abi.enter(0x080518B4)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    if (!abi.call(func_08049834, 0x080518BB)) return;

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
        if (!abi.call(proc.func_0801329C, k.ret)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Spawn UI animator slot `(a0, a1, 0, 6)` with `0x0801490C` (`0x08051DE8`).
pub fn func_08051DE8() callconv(.c) void {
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
pub fn func_0805DD64() callconv(.c) void {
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
        if (!abi.call(bios.func_080796C0, d.ret)) return;
    }

    abi.fetches(12);
    const tbl_ptr = abi.read32(0x0805DE4C);
    const side_ptr = abi.read32(0x0805DE50);
    rt.r[0] = abi.read32(tbl_ptr +% (@as(u32, abi.read8(side_ptr)) << 2));
    rt.r[1] = abi.read32(0x0805DE54);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.func_080796C0, 0x0805DD99)) return;

    abi.fetches(10);
    rt.r[0] = abi.read32(tbl_ptr +% (@as(u32, abi.read8(side_ptr +% 1)) << 2));
    rt.r[1] = abi.read32(0x0805DE58);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.func_080796C0, 0x0805DDA9)) return;

    abi.fetches(6);
    const pair_ptr = abi.read32(0x0805DE5C);
    rt.r[0] = abi.read16(pair_ptr);
    if (!abi.call(unit.legacy_wrap.func_0805DE84, 0x0805DDB1)) return;

    abi.fetches(5);
    rt.r[0] = abi.read16(pair_ptr +% 2);
    if (!abi.call(unit.legacy_wrap.func_0805E0AC, 0x0805DDB7)) return;

    abi.fetches(7);
    const gauge_ptr = abi.read32(0x0805DE60);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[1] = abi.read16(gauge_ptr);
    if (!abi.call(func_0805E2DC, 0x0805DDC1)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 1);
    rt.r[1] = abi.read16(gauge_ptr +% 2);
    if (!abi.call(func_0805E2DC, 0x0805DDC9)) return;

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
    if (!abi.call(bios.func_080796C0, 0x0805DE05)) return;

    abi.fetches(10);
    rt.r[0] = src1_off +% abi.read32(0x0805DE74);
    rt.r[1] = abi.read32(0x0805DE78);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!abi.call(bios.func_080796C0, 0x0805DE15)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x0805DE7C);
    rt.r[1] = abi.read32(0x0805DE80);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(bios.func_080796C0, 0x0805DE1F)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0x30);
    if (!abi.call(unit.legacy_wrap.func_0805E3A8, 0x0805DE27)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 1);
    abi.setRegNz(&rt.r[1], 0x40);
    if (!abi.call(unit.legacy_wrap.func_0805E3A8, 0x0805DE2F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Apply compressed UI tile strip for entry `(index_u8, offset_s16)` using LUT `[0x08040308]` (`0x080402D4`).
pub fn func_080402D4() callconv(.c) void {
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
    if (!abi.call(co.func_0801BE04, 0x080402E7)) return;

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
pub fn func_0804FE74() callconv(.c) void {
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


/// Query two UI metric slots via `0x0802FC70` and chain total with slot `0x57` (`0x080501DC`).
pub fn func_080501DC() callconv(.c) void {
    if (!abi.enter(0x080501DC)) return;
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(4);
    const base_val = abi.arg(0) & 0xFFFF;
    const raw_b = abi.arg(1);
    rt.r[4] = base_val;
    rt.r[0] = base_val;
    rt.r[1] = ((raw_b << 16) +% (0x9C << 15)) >> 16;
    rt.updateNz(rt.r[1]);
    if (!battle.damage.resolveCombatStateCall(0x080501F5)) return;

    abi.fetches(3 + 6);
    const sum = (base_val +% rt.r[0]) & 0xFFFF;
    rt.r[4] = sum;
    rt.r[0] = sum;
    abi.setRegNz(&rt.r[1], 0x57);
    abi.fetches(3);
    if (!battle.damage.resolveCombatStateCall(0x08050203)) return;

    abi.fetches(3 + 3 + 4);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}


/// Draw unit/CO statistics summary two-column grid (`0x0805EC80`).
pub fn func_0805EC80() callconv(.c) void {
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


/// Emit two status glyphs/cards via `0x0805E5F0` and flag `[0x0805E3A4] = 1` (`0x0805E2DC`).
pub fn func_0805E2DC() callconv(.c) void {
    if (!abi.enter(0x0805E2DC)) return;
    abi.fetches(54);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 0x10;
    const idx = abi.arg(0) & 0xFFFF;
    const base_x = abi.arg(1) & 0xFFFF;

    const tbl_pal = abi.read32(0x0805E394);
    const tbl_grp = abi.read32(0x0805E398);
    const tbl_ent = abi.read32(0x0805E39C);
    const tbl_aux = abi.read32(0x0805E3A0);

    const ent_ptr = (idx << 4) +% tbl_ent +% 2;
    const ent_id: u32 = abi.read16(ent_ptr);
    const grp_id: u32 = abi.read16(tbl_grp +% (ent_id *% 20) +% 2);
    const tile0 = abi.read16(tbl_pal +% ((grp_id *% 2 +% idx) << 1));
    const aux_ptr = (idx << 1) +% tbl_aux;
    const aux_val = abi.read16(aux_ptr);

    abi.write16(rt.r[13] +% 0x0, @truncate(base_x));
    abi.write16(rt.r[13] +% 0x2, 8);
    abi.write16(rt.r[13] +% 0x4, 3);
    abi.write16(rt.r[13] +% 0x6, tile0);
    abi.write16(rt.r[13] +% 0x8, aux_val);
    abi.write16(rt.r[13] +% 0xA, 0);
    abi.write32(rt.r[13] +% 0xC, aux_ptr);
    if (!abi.call(low_peel_16.func_0805E5F0, 0x0805E345)) return;

    abi.fetches(32);
    const grp1: u32 = abi.read16(tbl_grp +% (@as(u32, abi.read16(ent_ptr)) *% 20) +% 2);
    const tile1 = abi.read16(tbl_pal +% ((grp1 *% 2 +% idx) << 1)) +% 0x44;
    abi.write16(rt.r[13] +% 0x0, @truncate(base_x +% 0x10));
    abi.write16(rt.r[13] +% 0x2, 4);
    abi.write16(rt.r[13] +% 0x4, 1);
    abi.write16(rt.r[13] +% 0x6, @truncate(tile1));
    abi.write16(rt.r[13] +% 0x8, abi.read16(abi.read32(rt.r[13] +% 0xC)));
    abi.write16(rt.r[13] +% 0xA, 0);
    if (!abi.call(low_peel_16.func_0805E5F0, 0x0805E381)) return;

    abi.fetches(12);
    abi.write16(abi.read32(0x0805E3A4), 1);
    rt.r[13] +%= 0x10;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


/// Initialize ending/map gallery menu state, palette fades, and 5 option buttons (`0x0806A484`).
pub fn func_0806A484() callconv(.c) void {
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
    if (!abi.call(legacy_wrap_1.func_08043008, 0x0806A4D9)) return;

    abi.fetches(9);
    const pal_base = abi.read32(0x0806A5C0);
    rt.r[0] = pal_base;
    rt.r[1] = pal_base +% 0x80;
    abi.setRegNz(&rt.r[2], 0xC0);
    if (!abi.call(math.func_0807A8A0, 0x0806A4E7)) return;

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
        if (!abi.call(math.func_0807A87C, d.ret)) return;
    }

    inline for ([_]struct { f: fn () callconv(.c) void, r: u32 }{
        .{ .f = battle.legacy_wrap.func_0806A2D0, .r = 0x0806A511 },
        .{ .f = proc.func_08011804, .r = 0x0806A515 },
        .{ .f = proc.func_08011814, .r = 0x0806A519 },
        .{ .f = proc.func_08011824, .r = 0x0806A51D },
        .{ .f = proc.func_08011834, .r = 0x0806A521 },
    }) |c| {
        abi.fetches(4);
        if (!abi.call(c.f, c.r)) return;
    }

    abi.fetches(7);
    rt.r[0] = 0xE;
    rt.r[1] = abi.read32(0x0806A5C8);
    rt.r[2] = 7;
    rt.updateNz(7);
    if (!abi.call(facade.legacy_wrap_1.func_0806A8C4, 0x0806A52B)) return;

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
        if (!abi.call(low_peel_9.func_0806A668, b.ret)) return;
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
pub fn func_0806AAA0() callconv(.c) void {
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
    if (!abi.call(math.func_0806D160, 0x0806AAC3)) return;

    abi.fetches(7);
    const m1 = rt.r[13] +% 0x30;
    rt.r[4] = m1;
    rt.r[0] = abi.read32(ang_ptr);
    rt.r[1] = scale_arg;
    if (!math.modUnsigned32Call(0x0806AACD)) return;

    abi.fetches(8);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[0] << 1)));
    rt.r[0] = m1;
    if (!abi.call(math.func_0806D1A8, 0x0806AAD9)) return;

    abi.fetches(8);
    const m2 = rt.r[13] +% 0x60;
    rt.r[8] = m2;
    rt.r[0] = abi.read32(ang_ptr);
    rt.r[1] = scale_arg;
    if (!math.modUnsigned32Call(0x0806AAE5)) return;

    abi.fetches(9);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate((rt.r[0] << 1) +% rt.r[0])));
    rt.r[0] = m2;
    if (!abi.call(math.func_0806D1F0, 0x0806AAF3)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13];
    rt.r[1] = m1;
    rt.r[2] = m1;
    if (!abi.call(low_peel_13.func_0806CF9C, 0x0806AAFD)) return;

    abi.fetches(7);
    rt.r[0] = m1;
    rt.r[1] = m2;
    rt.r[2] = abi.read32(0x0806AB18);
    if (!abi.call(low_peel_13.func_0806CF9C, 0x0806AB07)) return;

    abi.fetches(8);
    rt.r[13] +%= 0x90;
    rt.r[8] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


/// Reset BG layers, load dual palette banks, and allocate 5 gallery buttons (`0x0806BF30`).
pub fn func_0806BF30() callconv(.c) void {
    if (!abi.enter(0x0806BF30)) return;
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(4);
    inline for ([_]struct { f: fn () callconv(.c) void, r: u32 }{
        .{ .f = proc.func_08011910, .r = 0x0806BF37 },
        .{ .f = proc.func_0801193C, .r = 0x0806BF3B },
        .{ .f = proc.func_08011968, .r = 0x0806BF3F },
        .{ .f = proc.func_08011804, .r = 0x0806BF43 },
        .{ .f = proc.func_08011814, .r = 0x0806BF47 },
        .{ .f = proc.func_08011824, .r = 0x0806BF4B },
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
    if (!abi.call(battle.legacy_wrap.func_0806A2D0, 0x0806BF7D)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_5.func_0806A368, 0x0806BF81)) return;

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
        if (!abi.call(battle.legacy_wrap.func_0806BDC4, b.ret)) return;
        if (i < 4) abi.write32(btn_base +% b.off, rt.r[0]);
    }
    abi.fetches(6);
    abi.write32(btn_base +% 0xC, rt.r[0]);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}


/// Draw wrapped 4-corner OAM border sprites `(x, y, w, h)` using `[0x0806D79C..A8]` (`0x0806D714`).
pub fn func_0806D714() callconv(.c) void {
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
        if (!abi.call(hw.func_0801B888, c.ret)) return;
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
pub fn func_0806F10C() callconv(.c) void {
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
    if (!abi.call(low_peel_5.func_0806D80C, 0x0806F145)) return;

    abi.fetches(16);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x28)) +% abi.signExtend16(abi.read16(slot_base +% 0x8)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x2A)) +% abi.signExtend16(abi.read16(slot_base +% 0xA)));
    if (!abi.call(low_peel_9.func_0806D624, 0x0806F161)) return;

    abi.fetches(14);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x28)) +% abi.signExtend16(abi.read16(slot_base +% 0xC)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(entry +% 0x2A)) +% abi.signExtend16(abi.read16(slot_base +% 0xE)));
    if (!abi.call(low_peel_9.func_0806D69C, 0x0806F179)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x20;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}


/// Initialize 11-entry UI icon/sprite overlay bar via `0x08071350` (`0x0807138C`).
pub fn func_0807138C() callconv(.c) void {
    if (!abi.enter(0x0807138C)) return;
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const base_r5 = abi.read32(0x08071438);
    const items = [_]struct { x: i32, y: i32, pool: u32, flag: i32, f: u32, ret: u32 }{
        .{ .x = -0x68, .y = -0x14, .pool = 0, .flag = -0xA9, .f = 0, .ret = 0x080713A5 },
        .{ .x = -0x48, .y = -0x14, .pool = 0x0807143C, .flag = -0xA4, .f = 10, .ret = 0x080713B5 },
        .{ .x = -0x28, .y = -0x14, .pool = 0x08071440, .flag = -0x99, .f = 10, .ret = 0x080713C5 },
        .{ .x = -0x08, .y = -0x14, .pool = 0, .flag = -0x6F, .f = 10, .ret = 0x080713D5 },
        .{ .x = 0x18, .y = -0x14, .pool = 0x08071444, .flag = -0x27, .f = 9, .ret = 0x080713E3 },
        .{ .x = 0x38, .y = -0x14, .pool = 0x08071448, .flag = -0x13, .f = 9, .ret = 0x080713F1 },
        .{ .x = 0x58, .y = -0x14, .pool = 0x0807144C, .flag = -0x0C, .f = 9, .ret = 0x080713FF },
        .{ .x = -0x30, .y = 0x14, .pool = 0x08071450, .flag = 0x9D, .f = 9, .ret = 0x0807140D },
        .{ .x = -0x10, .y = 0x14, .pool = 0, .flag = 0x80, .f = 9, .ret = 0x0807141B },
        .{ .x = 0x10, .y = 0x14, .pool = 0x08071454, .flag = 0x33, .f = 8, .ret = 0x08071427 },
        .{ .x = 0x30, .y = 0x14, .pool = 0x08071458, .flag = 0x16, .f = 8, .ret = 0x08071433 },
    };
    inline for (items) |it| {
        if (it.f > 0) abi.fetches(it.f);
        rt.r[0] = @bitCast(it.x);
        rt.r[1] = @bitCast(it.y);
        rt.r[2] = if (it.pool == 0) base_r5 else abi.read32(it.pool);
        rt.r[3] = @bitCast(it.flag);
        rt.updateNz(rt.r[1]);
        if (!abi.call(func_08071350, it.ret)) return;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}


/// Initialize world-map/credits banner mode with two DMA/RL decompression buffers (`0x080715F4`).
pub fn func_080715F4() callconv(.c) void {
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
    if (!abi.call(low_peel_2.func_080702EC, 0x08071615)) return;

    abi.fetches(7);
    abi.write16(state +% 0x42, @truncate(rt.r[0]));
    if (!abi.call(proc.func_080104D4, 0x0807161F)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08071623)) return;
    abi.fetches(4);
    if (!abi.call(func_0806CE3C, 0x08071627)) return;

    abi.fetches(33);
    const disp_ptr = abi.read32(0x08071708);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) | 0x1C);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0x28) | 0x44);

    rt.r[0] = abi.read32(0x0807170C);
    rt.r[1] = abi.read32(0x08071710);
    if (!abi.call(bios.func_080796E8, 0x08071665)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08071714);
    rt.r[1] = 0x80 << 2;
    abi.setRegNz(&rt.r[2], 0xE0);
    if (!dma.copyPaletteCall(0x08071671)) return;

    abi.fetches(6);
    const work_buf: u32 = 0x80 << 18;
    rt.r[0] = abi.read32(0x08071718);
    rt.r[1] = work_buf;
    if (!abi.call(bios.func_080796DC, 0x08071679)) return;

    abi.fetches(14);
    const dma_blk = abi.read32(0x0807171C);
    const dma_ctrl = abi.read32(0x08071720);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, 0xC0 << 19);
    abi.write32(dma_blk +% 8, dma_ctrl);
    rt.r[0] = abi.read32(0x08071724);
    rt.r[1] = work_buf;
    if (!abi.call(bios.func_080796DC, 0x08071691)) return;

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
        if (!abi.call(proc.func_0801320C, s.ret)) return;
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
pub fn func_08072CE8() callconv(.c) void {
    if (!abi.enter(0x08072CE8)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 0x34;
    const state = rt.r[0];

    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_2.func_0806CD50, 0x08072CF5)) return;
    abi.fetches(6);
    rt.r[0] = 0x80 << 2;
    rt.updateNz(rt.r[0]);
    if (!abi.call(low_peel_2.func_0806CD50, 0x08072CFD)) return;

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
        if (!abi.call(hw.func_08010C70, m.r)) return;
    }

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(low_peel_5.func_0806CD78, 0x08072D27)) return;

    abi.fetches(10);
    const inc_ptr = abi.read32(0x08072DA0);
    const prev_cnt = abi.read8(inc_ptr);
    abi.write8(inc_ptr, prev_cnt +% 1);
    rt.r[0] = prev_cnt;
    rt.updateNz(prev_cnt);
    if (!abi.call(low_peel_2.func_080702EC, 0x08072D37)) return;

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
    if (!abi.call(campaign.legacy_wrap.func_08038A70, 0x08072D71)) return;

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
    if (!abi.call(facade.legacy_wrap_1.func_08072C6C, 0x08072D8F)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x34;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


/// Set up dual-layer scroll & DMA gradient showcase (`0x080738CC`).
pub fn func_080738CC() callconv(.c) void {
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
    if (!abi.call(low_peel_2.func_080702EC, 0x080738EB)) return;

    abi.fetches(19);
    abi.write16(state +% 0x42, @truncate(rt.r[0]));
    const disp_ptr = abi.read32(0x08073A10);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0xF8) | 0x02);
    if (!abi.call(proc.func_080104D4, 0x0807390D)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08073911)) return;
    abi.fetches(4);
    if (!abi.call(func_0806CE3C, 0x08073915)) return;

    const l0 = abi.read32(0x08073A14);
    const l1 = abi.read32(0x08073A18);
    abi.fetches(7);
    rt.r[0] = l0;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.func_08010CD8, 0x0807391F)) return;
    abi.fetches(7);
    rt.r[0] = l0;
    rt.r[1] = 0xF0 << 7;
    if (!abi.call(proc.func_08010CC4, 0x08073929)) return;
    abi.fetches(8);
    rt.r[0] = l1;
    rt.r[1] = 0x80 << 8;
    if (!abi.call(proc.func_08010CD8, 0x08073935)) return;
    abi.fetches(7);
    rt.r[0] = l1;
    rt.r[1] = 0xF8 << 8;
    if (!abi.call(proc.func_08010CC4, 0x0807393F)) return;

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
    if (!abi.call(proc.func_08010CF0, 0x08073993)) return;
    abi.fetches(6);
    rt.r[0] = l1;
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(proc.func_08010CF0, 0x0807399B)) return;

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


/// Initialize alternate credits/ending sequence state (`0x08075968`).
pub fn func_08075968() callconv(.c) void {
    if (!abi.enter(0x08075968)) return;
    abi.fetches(30);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const state = rt.r[0];

    const disp_ptr = abi.read32(0x08075A18);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) | 0x1C);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0x28) | 0x44);
    if (!abi.call(proc.func_080104D4, 0x080759A1)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x080759A5)) return;
    abi.fetches(4);
    if (!abi.call(func_0806CE3C, 0x080759A9)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(0x08075A1C);
    rt.r[1] = 0x80 << 2;
    abi.setRegNz(&rt.r[2], 0xC0);
    if (!dma.copyPaletteCall(0x080759B7)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08075A20);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = 0x80 << 2;
    rt.updateNz(rt.r[2]);
    if (!dma.copyPaletteCall(0x080759C1)) return;

    abi.fetches(6);
    rt.r[0] = 0 -% @as(u32, 1);
    rt.updateNz(rt.r[0]);
    if (!abi.call(proc.func_080116D8, 0x080759C9)) return;
    abi.fetches(4);
    if (!abi.call(save_flash.func_080796A4, 0x080759CD)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, 0x080759D1)) return;

    abi.fetches(9);
    abi.write16(state +% 0x44, 0x3F);
    const work_buf: u32 = 0x80 << 18;
    rt.r[0] = abi.read32(0x08075A24);
    rt.r[1] = work_buf;
    if (!abi.call(bios.func_080796DC, 0x080759DF)) return;

    abi.fetches(14);
    const dma_blk = abi.read32(0x08075A28);
    const dma_cnt = abi.read32(0x08075A2C);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, 0xC0 << 19);
    abi.write32(dma_blk +% 8, dma_cnt);
    rt.r[0] = abi.read32(0x08075A30);
    rt.r[1] = work_buf;
    if (!abi.call(bios.func_080796DC, 0x080759F7)) return;

    abi.fetches(9);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, abi.read32(0x08075A34));
    abi.write32(dma_blk +% 8, dma_cnt);
    if (!abi.call(func_08075B2C, 0x08075A05)) return;

    abi.fetches(4);
    if (!abi.call(sound.func_0803D968, 0x08075A09)) return;

    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08075A38));
    if (!proc_mod.clearProcSlotCall(0x08075A11)) return;

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


/// Draw 4 wrapped parallax OAM overlay sprites using camera phase table (`0x08076074`).
pub fn func_08076074() callconv(.c) void {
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
        if (!abi.call(hw.func_0801B888, c.ret)) return;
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
pub fn func_080764E8() callconv(.c) void {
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
    if (!abi.call(low_peel_9.func_0806E044, 0x080764FD)) return;

    abi.fetches(11);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(card +% 0x28)) +% 0x20);
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(card +% 0x2A)) +% 0x10);
    rt.r[2] = abi.read16(card +% 0x1C);
    if (!abi.call(hw.func_0806E098, 0x0807650F)) return;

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


fn bxRegLegacy(comptime addr: u32, comptime reg: u5) void {
    if (!abi.enter(addr)) return;
    abi.fetches(3);
    dispatch.awre_cpu_bx(rt.r[reg]);
}

fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |idx| {
        const r = regs[regs.len - 1 - idx];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[r]);
    }
}

fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

fn asrConst(v: u32, comptime shift: u5) u32 {
    return @bitCast(@as(i32, @bitCast(v)) >> shift);
}

fn popReturnTo(comptime reg: u5) void {
    const lr_val = rt.bus_read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[reg] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn tailCall0(comptime addr: u32, comptime target: fn () callconv(.c) void) void {
    if (!abi.enter(addr)) return;
    abi.fetches(3);
    target();
}

fn ldmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr = rt.r[base];
    inline for (regs) |r| {
        rt.r[r] = rt.bus_read32(addr);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

fn stmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr = rt.r[base];
    inline for (regs) |r| {
        abi.write32(addr, rt.r[r]);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

pub fn func_0804FEF2() callconv(.c) void {
    if (!abi.enter(0x0804FEF2)) return;
    clusters_low.run0804FE74(6);
}

pub fn func_0804FEF6() callconv(.c) void {
    if (!abi.enter(0x0804FEF6)) return;
    clusters_low.run0804FE74(7);
}

pub fn func_0804FF04() callconv(.c) void {
    if (!abi.enter(0x0804FF04)) return;
    clusters_low.run0804FE74(10);
}

pub fn func_0804FF0A() callconv(.c) void {
    if (!abi.enter(0x0804FF0A)) return;
    clusters_low.run0804FE74(11);
}

pub fn func_08048000() callconv(.c) void {
    if (!abi.enter(0x08048000)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(0x08048060);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2C, true);
            rt.r[0] = abi.read32(0x08048064);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x63, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08048068);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x08048059)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x63, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(legacy_wrap_1.func_080487B4, 0x08048079)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0804805F)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x0804807F)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(3);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_080484A0() callconv(.c) void {
    if (!abi.enter(0x080484A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x080484CC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x08048575)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x69, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(func_0804810C, 0x0804857F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(32);
            rt.r[0] = abi.read32(0x0804851C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x69, true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 11);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08048520);
            rt.r[5] = abi.read32(0x08048524);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!sprite_anim.spawnSpriteAnimCall(0x08048519)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 15;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x080484DD)) return;
            continue :blk 9;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804856C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x69, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!hw.markDisplayDirtyCall(0x08048563)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804853C);
            rt.r[1] = abi.read32(0x08048540);
            if (!dma.copyVramCheckedCall(0x0804853B)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048564);
            rt.r[1] = abi.read32(0x08048568);
            if (!dma.copyVramCheckedCall(0x0804854D)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            continue :blk 7;
        },
        19 => {
            abi.fetches(3);
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xB0);
            if (!unit.records.lookupUnitRecordCall(0x08048553)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0804883C() callconv(.c) void {
    if (!abi.enter(0x0804883C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[3] = abi.read32(0x080488BC);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080488C0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0xEC);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[12] = rt.r[1];
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080488C4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = rt.r[12];
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(14);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x080488C8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x3, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[7] = abi.read32(0x080488CC);
            abi.setRegNz(&rt.r[4], rt.r[1] << 5);
            rt.r[6] = abi.read32(0x080488D0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x13, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x080488A9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080488D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2A);
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0xEF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x3, true);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0xF0);
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08048900);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xEC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08048904);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2A);
            rt.cpuSub(null, rt.r[0], 0xF0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048908);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080488FB)) return;
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_08048D14() callconv(.c) void {
    if (!abi.enter(0x08048D14)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[4] = abi.read32(0x08048D48);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0804B460, 0x08048D21)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[5] = abi.read32(0x08048D4C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08048DF0);
            rt.r[2] = abi.read32(0x08048DF4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(proc.func_080133C0, 0x08048D89)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048E48);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.r[5] = abi.read32(0x08048DF8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xEC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(proc.func_0801381C, 0x08048DA3)) return;
            continue :blk 15;
        },
        10 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        11 => {
            abi.fetches(3);
            continue :blk 16;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08048DE4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x08048DE8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!hw.syncDisplayRegCall(0x08048D65)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(3);
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0804B460, 0x08048E03)) return;
            continue :blk 18;
        },
        15 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x14);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x61, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1A, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x08048DBB)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08048E48);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08048DEC);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08048D71)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_08049674, 0x08048E13)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(proc.func_080147B8, 0x08048DC1)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        21 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_08049758, 0x08048E1D)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_0801490C, 0x08048DC7)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 10;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(sprite_anim.func_08013744, 0x08048DCF)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(3);
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013794, 0x08048DD9)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_08048F5C() callconv(.c) void {
    if (!abi.enter(0x08048F5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 16);
            rt.r[0] = abi.read32(0x08048FC8);
            rt.r[2] = abi.read32(0x08048FCC);
            abi.setRegNz(&rt.r[1], 0x7E);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(proc.func_080133C0, 0x08048F87)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(proc.func_0801381C, 0x08048F9B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x08048FAD)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(proc.func_080147B8, 0x08048FB3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08048FD0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(sprite_anim.func_0801490C, 0x08048FDB)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(sprite_anim.func_080148DC, 0x08048FC3)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.func_08013744, 0x08048FED)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.func_08013794, 0x08048FF5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080495C0() callconv(.c) void {
    if (!abi.enter(0x080495C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[4] = abi.read32(rt.r[13] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x08049664);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0804966C);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(proc.func_080133C0, 0x080495FF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x08049668);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(proc.func_0801381C, 0x0804960D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0804961F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08049670);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x22, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[7]));
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[6]));
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(proc.func_080147B8, 0x08049637)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_0801490C, 0x0804963D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_080137E4, 0x08049655)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080498C4() callconv(.c) void {
    if (!abi.enter(0x080498C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            rt.r[0] = abi.read32(0x08049934);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x08049938);
            rt.r[1] = abi.read32(0x0804993C);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x8);
            rt.r[1] = abi.read32(0x08049940);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 5);
            rt.r[2] = abi.read32(0x08049944);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!hw.syncDisplayRegCall(0x0804991D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.r[1] = abi.read32(0x08049994);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08049981)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804998C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08049990);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 12;
        },
        15 => {
            abi.fetches(3);
            continue :blk 7;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804995C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn func_08049998() callconv(.c) void {
    if (!abi.enter(0x08049998)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x080499B8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080499F8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x5, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 14;
        },
        8 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08049A20);
            continue :blk 15;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xBE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x080499BC);
            continue :blk 4;
        },
        11 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080499E4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xBE, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08049A04);
            abi.setRegNz(&rt.r[0], 0xBE);
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        15 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08049A48);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[2] = abi.read32(0x08049A4C);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!hw.drawDispatchCall(0x08049A43)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xBE);
            continue :blk 14;
        },
        17 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x080499CC);
            continue :blk 4;
        },
        18 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x08049A1C);
            continue :blk 7;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08049A94() callconv(.c) void {
    if (!abi.enter(0x08049A94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.legacy_wrap.func_08038F9C, 0x08049AA5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08049AF4);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x08049AF8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x37, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08049B24);
            rt.r[1] = rt.r[9];
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08049AFC);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(turn.cycle.scoreToRankGrade, 0x08049AE7)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 2;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 6;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08049B9C() callconv(.c) void {
    if (!abi.enter(0x08049B9C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0xFF);
            rt.cpuSub(null, rt.r[6], 0x17, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.r[1] = abi.read32(0x08049BB0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08049C14 => continue :blk 4,
                0x08049C20 => continue :blk 5,
                0x08049C68 => continue :blk 3,
                0x08049C2C => continue :blk 6,
                0x08049C32 => continue :blk 7,
                0x08049C38 => continue :blk 8,
                0x08049C44 => continue :blk 9,
                0x08049C4A => continue :blk 10,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08049C88);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[6], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(campaign.legacy_wrap.func_0803EDE0, 0x08049C19)) return;
            continue :blk 12;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(func_08049B28, 0x08049C25)) return;
            continue :blk 13;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(func_08049A94, 0x08049C31)) return;
            continue :blk 14;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(func_08049A50, 0x08049C37)) return;
            continue :blk 15;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(func_08049B3C, 0x08049C3D)) return;
            continue :blk 16;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(func_08049B3C, 0x08049C49)) return;
            continue :blk 17;
        },
        10 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08049C84);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x08049C55)) return;
            continue :blk 18;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(3);
            continue :blk 13;
        },
        15 => {
            abi.fetches(3);
            continue :blk 13;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(3);
            continue :blk 13;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x5F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        19 => {
            abi.fetches(3);
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            continue :blk 23;
        },
        21 => {
            abi.fetches(3);
            continue :blk 10;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x08049C63)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0xD);
            continue :blk 3;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5F, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 23;
        },
        else => unreachable,
    }
}

pub fn func_08049F04() callconv(.c) void {
    if (!abi.enter(0x08049F04)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = abi.read32(0x08049FB4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[0] = abi.read32(0x08049FB8);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            rt.r[4] = abi.read32(0x08049FBC);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[3], 2));
            rt.r[1] = abi.read32(rt.r[2] +% 0x2C);
            rt.r[4] = abi.read32(0x08049FC4);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08049FC0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[3], 2));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0xFF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x84);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0xFF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[6] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[2] +% 0x2C);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.r[1] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x08049F77)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(0x08049FC8);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08049FCC);
            rt.r[2] = abi.read32(0x08049FD0);
            rt.r[0] = abi.read32(0x08049FD4);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[3], 0x81);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(func_080498C4, 0x08049FA9)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            if (!proc.clearProcSlotCall(0x08049FAF)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_08049FD8() callconv(.c) void {
    if (!abi.enter(0x08049FD8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[0] = abi.read32(0x0804A064);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[0] = abi.read32(0x0804A068);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x28);
            abi.setRegNz(&rt.r[7], 0xAA);
            abi.setRegNz(&rt.r[7], rt.r[7] << 7);
            rt.cpuSub(&rt.r[3], rt.r[7], rt.r[0], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[3], 2));
            rt.r[2] = abi.read32(rt.r[1] +% 0x2C);
            abi.setRegNz(&rt.r[6], 0xA0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 7);
            rt.cpuSub(&rt.r[3], rt.r[6], rt.r[2], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x3, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[3], 2));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[1] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.write32(rt.r[1] +% 0x2C, rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0xFF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            abi.write32(rt.r[1] +% 0x28, rt.r[7]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0xFF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            abi.write32(rt.r[1] +% 0x2C, rt.r[6]);
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[6] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x28);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[1] +% 0x2C);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.r[1] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0804A04B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804A05B)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0804A27C() callconv(.c) void {
    if (!abi.enter(0x0804A27C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(43);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = abi.read32(0x0804A3A0);
            rt.r[9] = rt.r[0];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[4] = abi.read32(0x0804A3A4);
            rt.r[10] = rt.r[4];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[10];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xC, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x7B);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0804A3A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read32(0x0804A3AC);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[5] = abi.read32(0x0804A3B0);
            rt.r[6] = abi.read32(0x0804A3B4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x0804A305)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            continue :blk 1;
        },
        3 => {
            abi.fetches(30);
            rt.r[0] = rt.r[9];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x0804A33D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[6] = rt.r[10];
            continue :blk 5;
        },
        5 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(0x0804A3A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[5], rt.r[0] << 5);
            rt.r[0] = abi.read32(0x0804A3A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x0804A36D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0804A3B8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804A389)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804B26C() callconv(.c) void {
    if (!abi.enter(0x0804B26C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[2] = abi.read32(0x0804B31C);
            rt.r[3] = abi.read32(0x0804B320);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!hw.drawDispatchCall(0x0804B27F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!abi.call(func_08049998, 0x0804B287)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x0804B324);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804B3B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804B389)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.r[8] = rt.r[1];
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x0804B393)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[5], rt.r[6] << 2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x0804B3B8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0804B3BC);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804B3A3)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[7], 0x42);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x18, true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[4], 0xE);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(15);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0x7F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(21);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(0x0804B328);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[4] << 12);
            rt.r[4] = abi.read32(0x0804B32C);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804B330);
            if (!hw.drawDispatchCall(0x0804B2FF)) return;
            continue :blk 9;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0xD);
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x6, true);
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 12;
        },
        16 => {
            abi.fetches(29);
            rt.r[3] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0804B3AC);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[6] << 6);
            abi.setRegNz(&rt.r[2], 0xBC);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[4] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[4], 0xC0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804B3B0);
            if (!hw.drawDispatchCall(0x0804B36D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0804C0F8() callconv(.c) void {
    if (!abi.enter(0x0804C0F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[6], 0xA);
            rt.r[0] = abi.read32(0x0804C18C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(18);
            rt.r[4] = abi.read32(0x0804C190);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(0x0804C198);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x0804C19C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.r[2] = abi.read32(0x0804C1A0);
            rt.r[3] = abi.read32(0x0804C1A4);
            if (!hw.drawDispatchCall(0x0804C16F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(20);
            rt.r[5] = abi.read32(0x0804C190);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x26);
            rt.r[3] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xDC);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(func_0804B77C, 0x0804C12B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0804C194);
            rt.r[2] = abi.read16(rt.r[0] +% 0xC);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xDC);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(func_0804B77C, 0x0804C14D)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!hw.markDisplayDirtyCall(0x0804C183)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x8);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804C240() callconv(.c) void {
    if (!abi.enter(0x0804C240)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x0804C2D8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x34);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x0804C2DC);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(legacy_wrap_1.func_08049000, 0x0804C2CB)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0xBF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x34);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            rt.r[3] = abi.read32(0x0804C2E8);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.write16(rt.r[2] +% 0x34, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804C300);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x36);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x36, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xC8);
            abi.setRegNz(&rt.r[7], 0x2);
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x0804C2DC);
            rt.r[5] = abi.read32(0x0804C2E0);
            rt.r[4] = abi.read32(0x0804C2E4);
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        13 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(0x0804C350);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x5F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0804C354);
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 3);
            abi.setRegNz(&rt.r[5], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[2], 0xBA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            if (!hw.fillTileRectCall(0x0804C329)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804C390);
            if (!proc.killProcByCallbackCall(0x0804C36B)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            continue :blk 12;
        },
        18 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804C358);
            rt.r[4] = abi.read32(0x0804C35C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 3);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[2] = abi.read32(0x0804C360);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            if (!hw.fillTileRectCall(0x0804C33F)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804C394);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804C398);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C37B)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.r[7] << 3);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804C37F)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804C383)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x0804C387)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804C714() callconv(.c) void {
    if (!abi.enter(0x0804C714)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0804C7A4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804C729)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x0804C737)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0804C7A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0xBC);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804C74D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804C7AC);
            rt.r[3] = abi.read32(0x0804C7B0);
            if (!hw.drawDispatchCall(0x0804C767)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804C7B4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804C7B8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x3C);
            abi.setRegNz(&rt.r[1], 0x2A);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x0804C785)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804C7BC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x3C);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x0804C79F)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0804C84C() callconv(.c) void {
    if (!abi.enter(0x0804C84C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0804C85F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0804C8C4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x11);
            if (!hw.fillTileRectCall(0x0804C879)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804C8C8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[4] << 25);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[0] = abi.read32(0x0804C8C4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x32, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0804C7C0, 0x0804C8A7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0804C8CC() callconv(.c) void {
    if (!abi.enter(0x0804C8CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x0804C8F8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0804C97C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(func_0804C84C, 0x0804C92B)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(5);
            rt.r[3] = rt.r[9];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 7;
        },
        10 => {
            abi.fetches(3);
            continue :blk 7;
        },
        11 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            continue :blk 4;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(0x0804C980);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x0804C97C);
            rt.r[12] = rt.r[1];
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x5, true);
            rt.r[3] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[6], rt.r[0] << 5);
            abi.setRegNz(&rt.r[5], rt.r[1] << 5);
            continue :blk 14;
        },
        14 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[2] +%= rt.r[8];
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuSub(null, rt.r[4], 0x10, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804C96F)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804CD1C() callconv(.c) void {
    if (!abi.enter(0x0804CD1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0804CD64);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x30, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(func_0804C8CC, 0x0804CDA1)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804CD68);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x0804CDA8);
            rt.r[1] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.r[1] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[2] +% 0x20);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0804CD9D)) return;
            continue :blk 1;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[3]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_0804CDAC() callconv(.c) void {
    if (!abi.enter(0x0804CDAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[6], 0x1);
            if (!abi.call(func_0804CCE0, 0x0804CDB5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(0x0804CE34);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read32(0x0804CE38);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1C);
            rt.r[4] = abi.read32(0x0804CE3C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read8(rt.r[2] +% 0x1C);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read32(0x0804CE40);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0804CE44);
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        8 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0804CE7C);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read32(0x0804CE80);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804CE6F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804CE84);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804CE77)) return;
            continue :blk 2;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(math.func_0807B44C, 0x0804CDED)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804CE34);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804CE48);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x13, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x0804CE34);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x0804CE4C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!math.modUnsigned32Call(0x0804CE1F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0804CE48);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            rt.r[1] = abi.read32(0x0804CE3C);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0804CE88() callconv(.c) void {
    if (!abi.enter(0x0804CE88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x0804CED0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804CED4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[5] = abi.read32(0x0804CEDC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(func_0804C69C, 0x0804CE9F)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0804CED8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804CEE0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804CECD)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804CED4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804CED8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804CEE9)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(func_0804CC98, 0x0804CEF3)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0804CF3C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804CF40);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[3], 0x17);
            if (!hw.fillTileRectCall(0x0804CF25)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0804CF2B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804CF44);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804CF33)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0804CF50() callconv(.c) void {
    if (!abi.enter(0x0804CF50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[9] = rt.r[0];
            rt.r[2] = abi.read32(0x0804CF80);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804CF84);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804CF8C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804CF7D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x0804CF88);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804CFB0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(func_0804C84C, 0x0804CFAD)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0804D05C);
            rt.r[1] = abi.read32(0x0804D060);
            abi.setRegNz(&rt.r[3], 0xD);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804D064);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!hw.copyTileRectCall(0x0804D02B)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804D02F)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(10);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804D033)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0804D058);
            rt.r[8] = rt.r[3];
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[12] = rt.r[2];
            continue :blk 17;
        },
        16 => {
            abi.fetches(10);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xD, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 5);
            abi.setRegNz(&rt.r[4], rt.r[1] << 5);
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D068);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804D04B)) return;
            continue :blk 5;
        },
        19 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[2] +%= rt.r[8];
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x10, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_0804D06C() callconv(.c) void {
    if (!abi.enter(0x0804D06C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = abi.read16(rt.r[5] +% 0x1E);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D148);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804D0FD)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[4] = abi.read32(0x0804D0EC);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x12);
            if (!hw.fillTileRectCall(0x0804D099)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0804D14C);
            rt.r[2] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x12);
            if (!hw.fillTileRectCall(0x0804D11B)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0804D150);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[0] = abi.read32(0x0804D154);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!hw.copyTileRectCall(0x0804D131)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[12] = rt.r[4];
            rt.r[7] = abi.read32(0x0804D0F0);
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804D135)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[2] << 5);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804D139)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x10, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0804D8C4() callconv(.c) void {
    if (!abi.enter(0x0804D8C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0xC;
            rt.r[2] = abi.read32(0x0804D95C);
            rt.r[3] = abi.read32(0x0804D960);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!hw.drawDispatchCall(0x0804D8D5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x5);
            if (!abi.call(func_08049998, 0x0804D8DD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xAC);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x53);
            if (!abi.call(hw.func_080422C4, 0x0804D8ED)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x0804D964);
            rt.r[3] = abi.read32(0x0804D968);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!hw.drawDispatchCall(0x0804D8F9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(20);
            rt.r[4] = abi.read32(0x0804D96C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0804D970);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.r[2] = abi.read32(0x0804D974);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = abi.read32(0x0804D978);
            rt.r[3] = abi.read32(0x0804D97C);
            abi.setRegNz(&rt.r[1], 0x70);
            if (!hw.drawDispatchCall(0x0804D91D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x28);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[5] = abi.read32(0x0804D980);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[3], 0x10);
            if (!abi.call(func_0804B77C, 0x0804D93D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(state_mod.loop.animateTitleBannerTiles, 0x0804D953)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!hw.markDisplayDirtyCall(0x0804D94F)) return;
            continue :blk 7;
        },
        9 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804E374() callconv(.c) void {
    if (!abi.enter(0x0804E374)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0804E41C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0804E420);
            rt.r[3] = abi.read32(0x0804E424);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!hw.drawDispatchCall(0x0804E38D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0804E428);
            rt.r[0] = abi.read32(0x0804E42C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 5);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0804E41C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC2, true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0804E438);
            rt.r[3] = abi.read32(0x0804E43C);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x0804E3DD)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x90, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0804E440);
            abi.setRegNz(&rt.r[1], 0x38);
            abi.setRegNz(&rt.r[3], 0x95);
            if (!hw.drawDispatchCall(0x0804E3F1)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xCB, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0804E430);
            rt.r[3] = abi.read32(0x0804E434);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x0804E3BF)) return;
            continue :blk 2;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x90, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x87);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x0804E444);
            abi.setRegNz(&rt.r[3], 0x90);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x0804E409)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 5);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(func_0804DA48, 0x0804E453)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(proc.func_080116F4, 0x0804E47F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0804E4A0);
            if (!hw.syncDisplayRegCall(0x0804E459)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0804E4A4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x78, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(hw.clearPaletteDirtyFlags, 0x0804E45D)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        17 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(co.func_0801BEE4, 0x0804E467)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x18);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(proc.func_080113E8, 0x0804E471)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0804E57C() callconv(.c) void {
    if (!abi.enter(0x0804E57C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x0804E5AC);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0804E5B0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[7], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[7]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xDE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804E635)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E61C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804E5CB)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E64C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804E63D)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2D, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(0x0804E618);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x48, true);
            rt.r[5] = abi.read32(0x0804E620);
            rt.r[0] = abi.read32(0x0804E624);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 30);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 4;
        },
        13 => {
            abi.fetches(3);
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E618);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 6;
        },
        15 => {
            abi.fetches(3);
            continue :blk 17;
        },
        16 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[4] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x22, @truncate(rt.r[0]));
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 30);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 8;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 17;
        },
        else => unreachable,
    }
}

pub fn func_0804EE80() callconv(.c) void {
    if (!abi.enter(0x0804EE80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[1] = abi.read32(0x0804EEA8);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x76, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x77);
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x34);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.divSigned32Call(0x0804EED3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804EF50);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[6] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x32, true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804EF50);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x36);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.divSigned32Call(0x0804EF1B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804EF54);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804EF54);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804F0BC() callconv(.c) void {
    if (!abi.enter(0x0804F0BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x0804F108);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0804F10C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x0804F110);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x0804F114);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x5A, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x79, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804F1D4);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[8] = rt.r[2];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804F14D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[1] = rt.r[9];
            rt.r[6] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804F15F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 16);
            rt.r[0] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804F177)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.r[0] = rt.r[9];
            rt.r[4] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804F189)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xA, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(0x0804F1D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[4] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0804F1DC);
            rt.r[3] = abi.read32(0x0804F1E0);
            if (!hw.drawDispatchCall(0x0804F1B7)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(0x0804F1E4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_0804F0D0() callconv(.c) void {
    if (!abi.enter(0x0804F0D0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0804F10C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x0804F110);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x0804F114);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x5A, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x79, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804F1D4);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[8] = rt.r[2];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804F14D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[1] = rt.r[9];
            rt.r[6] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804F15F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 16);
            rt.r[0] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804F177)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.r[0] = rt.r[9];
            rt.r[4] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804F189)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xA, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(0x0804F1D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[4] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0804F1DC);
            rt.r[3] = abi.read32(0x0804F1E0);
            if (!hw.drawDispatchCall(0x0804F1B7)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(0x0804F1E4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0804F22C() callconv(.c) void {
    if (!abi.enter(0x0804F22C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x0804F260);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x6);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xB4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804F2C0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804F2B5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x7C, 0x0804F27D)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F2BC);
            abi.setRegNz(&rt.r[1], 0x7F);
            if (!proc.spawnProcCall(0x0804F277)) return;
            continue :blk 9;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if (!rt.CPU_C) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        17 => {
            abi.fetches(3);
            continue :blk 16;
        },
        18 => {
            abi.fetches(3);
            continue :blk 16;
        },
        else => unreachable,
    }
}

pub fn func_0804F968() callconv(.c) void {
    if (!abi.enter(0x0804F968)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[5] = abi.read32(0x0804FA08);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.func_08013770, 0x0804F975)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[6] = abi.read32(0x0804FA0C);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(sprite_anim.func_08013744, 0x0804F9A7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.func_080137C0, 0x0804F9AF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013794, 0x0804F9E1)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(sprite_anim.func_0801490C, 0x0804F9F1)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            popRegsSeq(&.{ 4, 5, 6 });
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(proc.func_080136A4, 0x0804F9FB)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            popRegsSeq(&.{ 0 });
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804FA01)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(3);
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804FA60() callconv(.c) void {
    if (!abi.enter(0x0804FA60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = abi.read32(0x0804FAF0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0804FAF4);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x0804FAF8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[2] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[1], 2));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            abi.write32(rt.r[2] +% 0x28, rt.r[3]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804FAFC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x2C);
            rt.r[3] = abi.read32(0x0804FB00);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x3, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 2));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[0] = abi.read32(rt.r[2] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], rt.r[0] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0804FB27)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[0] = abi.read32(rt.r[2] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], rt.r[0] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0804FAE1)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804FB31)) return;
            continue :blk 1;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804FAEF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804FB88() callconv(.c) void {
    if (!abi.enter(0x0804FB88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[3] = abi.read32(0x0804FC2C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[0] = abi.read32(0x0804FC30);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            rt.r[2] = abi.read32(0x0804FC34);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x2C, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804FC38);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xFF, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0804FBD3)) return;
            continue :blk 4;
        },
        11 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 1));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write32(rt.r[4] +% 0x30, rt.r[1]);
            rt.r[7] = abi.read32(0x0804FC2C);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[5] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0804FC3C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.r[1] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0804FC1B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804FC25)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_08048588() callconv(.c) void {
    if (!abi.enter(0x08048588)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08048628);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x62, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(legacy_wrap_1.func_080478EC, 0x080485AF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08048778);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(0x0804877C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x08048780);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(0x08048798);
            rt.r[3] = abi.read32(0x0804879C);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!hw.drawDispatchCall(0x08048769)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x22, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(state_mod.loop.animateTitleBannerTiles, 0x0804876D)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.r[0] = abi.read32(0x0804862C);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x08048630);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080485E1)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08048634);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08048615)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 13;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08048628);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x24);
            abi.setRegNz(&rt.r[4], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 16;
        },
        21 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x22, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08048694);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08048698);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x0804869C);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08048693)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080486C0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x080486C4);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080486AD)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            continue :blk 32;
        },
        32 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080486C8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x28);
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x28, @truncate(rt.r[0]));
            continue :blk 35;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(26);
            rt.r[1] = abi.read32(0x08048774);
            rt.r[0] = abi.read32(0x08048778);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read32(0x0804877C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08048780);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(0x08048784);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[2] = abi.read32(0x08048788);
            rt.r[3] = abi.read32(0x0804878C);
            if (!hw.drawDispatchCall(0x0804870F)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 37;
        },
        39 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08048778);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x65, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x5, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 41;
        },
        41 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0804877C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08048780);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(0x08048790);
            rt.r[3] = abi.read32(0x08048794);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x08048747)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08049310() callconv(.c) void {
    if (!abi.enter(0x08049310)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x08049344);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08049348);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x0804934C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x8);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[3] = abi.read16(rt.r[2] +% 0x12);
            abi.setRegNz(&rt.r[4], 0x12);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x64);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x12);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x3, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(19);
            rt.r[8] = rt.r[9];
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0x12);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read32(0x080493D0);
            rt.r[7] = abi.read32(0x080493D4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[3], 0xC);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!sprite_anim.updateSpriteAnimCall(0x08049385)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x5, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.write16(rt.r[2] +% 0x12, @truncate(rt.r[0]));
            continue :blk 4;
        },
        7 => {
            abi.fetches(12);
            rt.r[0] = rt.r[8];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[4] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xE);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x28);
            if (!math.divSigned32Call(0x08049399)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], 0, rt.r[2], true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            if (!abi.call(proc.func_080137C0, 0x080493B5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[3] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(4);
            rt.r[4] = abi.read16(rt.r[6] +% 0x20);
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(3);
            continue :blk 23;
        },
        19 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.write16(rt.r[3] +% 0x10, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(func_080497B8, 0x080493FF)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(3);
            continue :blk 23;
        },
        26 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(func_080497B8, 0x0804943B)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[1]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x080494AC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(sprite_anim.func_08013794, 0x0804948F)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(4);
            rt.r[2] = rt.r[8];
            continue :blk 34;
        },
        31 => {
            abi.fetches(3);
            rt.r[4] = abi.read16(rt.r[6] +% 0x1E);
            continue :blk 17;
        },
        32 => {
            abi.fetches(3);
            rt.r[2] = rt.r[9];
            continue :blk 34;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080494B0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x28, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            continue :blk 23;
        },
        35 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804949F)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804A778() callconv(.c) void {
    if (!abi.enter(0x0804A778)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x0804A7F4);
            if (!abi.call(state_mod.legacy_wrap.func_08038260, 0x0804A783)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804A7F8);
            if (!abi.call(state_mod.loop.setVBlankCallback, 0x0804A789)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804A7FC);
            if (!abi.call(proc.func_08010D00, 0x0804A78F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0804A800);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(proc.func_08011910, 0x0804A7A3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(proc.func_0801193C, 0x0804A7A7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011968, 0x0804A7AB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804A7AF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0804A7B5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(func_08046E24, 0x0804A7BF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0804A4A0, 0x0804A7C5)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(func_08049B9C, 0x0804A7C9)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804A804);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(func_080498C4, 0x0804A81D)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x0804A808);
            rt.r[0] = abi.read32(0x0804A80C);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(func_080498C4, 0x0804A7F1)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!abi.call(func_080402D4, 0x0804A825)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            continue :blk 14;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(co.func_0801BEE4, 0x0804A82B)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A835)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x0804A904);
            rt.r[1] = abi.read32(0x0804A908);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0804A845)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804A90C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0804A84F)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804A910);
            rt.r[1] = abi.read32(0x0804A914);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x0804A859)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x0804A918);
            rt.r[1] = abi.read32(0x0804A91C);
            abi.setRegNz(&rt.r[0], 0x81);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804A86D)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804A920);
            rt.r[0] = abi.read32(0x0804A924);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0xD);
            if (!hw.copyTileRectCall(0x0804A87D)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804A928);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A887)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804A92C);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A895)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A8A1)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804A930);
            rt.r[1] = abi.read32(0x0804A934);
            if (!hw.syncDisplayRegCall(0x0804A8A9)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0804A938);
            abi.setRegNz(&rt.r[1], 0x94);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xE8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A8C1)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A8CD)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804A93C);
            rt.r[1] = abi.read32(0x0804A940);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804A8D7)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804A944);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A8E1)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804A948);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804A8E9)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804A8ED)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804A8F1)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x0804A8F5)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011834, 0x0804A8F9)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_1.func_0804A3BC, 0x0804A8FD)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804B554() callconv(.c) void {
    if (!abi.enter(0x0804B554)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x0804B578);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0804B57C);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x3D, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0804B69C);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x32);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[2], true);
            rt.r[12] = rt.r[5];
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3D, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(24);
            rt.r[5] = abi.read32(0x0804B6A0);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[7]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x0804B6F0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.r[7] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3E, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        7 => {
            abi.fetches(3);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(24);
            rt.r[3] = abi.read32(0x0804B6A4);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x2E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x2E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[7]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804B6F4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2E);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(3);
            continue :blk 19;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804B5E8);
            rt.r[3] = abi.read32(0x0804B5EC);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        13 => {
            abi.fetches(3);
            continue :blk 22;
        },
        14 => {
            abi.fetches(3);
            continue :blk 19;
        },
        15 => {
            abi.fetches(3);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x3D, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(3);
            continue :blk 28;
        },
        21 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804B708);
            if (!abi.call(hw.func_0800FBEC, 0x0804B6FF)) return;
            continue :blk 31;
        },
        23 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[1], 0x2C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x30);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x30, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x2E, @truncate(rt.r[0]));
            rt.r[5] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x2A);
            rt.r[3] = abi.read16(rt.r[0] +% 0x2E);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 32;
        },
        25 => {
            abi.fetches(6);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804B728);
            if (!abi.call(hw.func_0800FBEC, 0x0804B723)) return;
            continue :blk 27;
        },
        29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 30;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x7, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 27;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 28;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(3);
            continue :blk 28;
        },
        36 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0804B5F0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0804B5F4);
            abi.write16(rt.r[0] +% 0x2C, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2A, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x12);
            abi.write16(rt.r[0] +% 0x30, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2E, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            if (!sound.playSfxCall(0x78, 0x0804B5E5)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            continue :blk 32;
        },
        else => unreachable,
    }
}

pub fn func_0804B77C() callconv(.c) void {
    if (!abi.enter(0x0804B77C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(33);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x1C;
            rt.r[4] = abi.read32(rt.r[13] +% 0x3C);
            rt.r[5] = abi.read32(rt.r[13] +% 0x40);
            rt.r[6] = abi.read32(rt.r[13] +% 0x44);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[9] = rt.r[4];
            abi.setRegNz(&rt.r[5], rt.r[5] << 24);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 24);
            abi.write32(rt.r[13] +% 0xC, rt.r[5]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 16);
            abi.write32(rt.r[13] +% 0x10, rt.r[6]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0804B800);
            rt.r[1] = rt.r[8];
            rt.cpuSub(&rt.r[1], rt.r[1], 0x5, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xBA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x6);
            if (!hw.fillTileRectCall(0x0804B7D7)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 9;
        },
        6 => {
            abi.fetches(15);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804B800);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804B7FD)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[2] << 19);
            rt.r[0] = abi.read32(0x0804B910);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            abi.write32(rt.r[13] +% 0x14, rt.r[2]);
            rt.r[6] = rt.r[10];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuSub(null, rt.r[7], 0xA, true);
            if (!rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(10);
            rt.r[13] +%= 0x1C;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x3, true);
            rt.r[1] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[2] = abi.read32(0x0804B914);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0804B918);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 16));
            rt.r[3] = rt.r[10];
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = rt.r[12];
            if (!hw.drawDispatchCall(0x0804B8B9)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 12);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[10] = rt.r[0];
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[6], rt.r[3] << 19);
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        16 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[5] = abi.read32(0x0804B914);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804B91C);
            rt.r[3] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[3]);
            abi.setRegNz(&rt.r[3], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0804B8DF)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[5], true);
            rt.r[5] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(0x0804B850);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x0804B854);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(0x0804B858);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[3], rt.r[5] >> 16);
            if (!hw.drawDispatchCall(0x0804B845)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            rt.r[5] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[5], rt.r[4] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (!rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(16);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804B920);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804B901)) return;
            continue :blk 9;
        },
        21 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0804C3CC() callconv(.c) void {
    if (!abi.enter(0x0804C3CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x0804C57C);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[8], true);
            if (rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.r[2] = abi.read32(0x0804C57C);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[0], 0x1A);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[2] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0804C580);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1E, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0804C584);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x36);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x0804C57C);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            if (!abi.call(unit.records.findFirstHumanArmy, 0x0804C443)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[8], true);
            if (rt.CPU_C) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(29);
            abi.setRegNz(&rt.r[1], rt.r[7] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[0] = abi.read32(0x0804C594);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x88, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x45, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0804C584);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x38);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x0804C57C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            if (!abi.call(unit.records.findFirstHumanArmy, 0x0804C50B)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804C588);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0804C58C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x0804C590);
            if (!hw.drawDispatchCall(0x0804C497)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 7;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[3] = abi.read32(0x0804C58C);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xD0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(func_08041F90, 0x0804C473)) return;
            continue :blk 13;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[7], rt.r[8], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804C588);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(23);
            rt.r[3] = abi.read32(0x0804C58C);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[7] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x90, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x0804C598);
            if (!hw.drawDispatchCall(0x0804C565)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[2] = abi.read32(0x0804C58C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xD0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(func_08041FF0, 0x0804C53B)) return;
            continue :blk 19;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[7], rt.r[8], true);
            if (!rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0804C984() callconv(.c) void {
    if (!abi.enter(0x0804C984)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.r[7] = abi.read32(0x0804CB58);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(campaign.legacy_wrap.func_0803ED44, 0x0804C995)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(27);
            rt.r[5] = abi.read32(0x0804CB5C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x0804CB60);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x0804CB64);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read32(0x0804CB68);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0804CB6C);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804CB70);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.legacy_wrap.func_080199A0, 0x0804C9C7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0804CB74);
            rt.r[1] = abi.read32(0x0804CB78);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[2] = abi.read32(0x0804CB7C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!dma.copyVramCheckedCall(0x0804C9DB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804CB80);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804C9E7)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_080204B4, 0x0804C9EB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[4]));
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0804CB84);
            rt.r[0] = abi.read32(rt.r[0] +% 0x10);
            abi.write32(rt.r[1] +% 0x2C, rt.r[0]);
            abi.write32(rt.r[1] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0804C9FF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0804CB5C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[3] = abi.read32(0x0804CB8C);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(0x0804CB90);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(proc.func_08011910, 0x0804CA3D)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x0804CB88);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(proc.func_0801193C, 0x0804CA41)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(sprite_anim.func_0801253C, 0x0804CA1B)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011968, 0x0804CA45)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 7;
        },
        13 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[3] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[0], 0xA4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(func_0804C6EC, 0x0804CA5D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x4F);
            abi.setRegNz(&rt.r[1], 0x39);
            if (!battle.damage.resolveCombatStateCall(0x0804CA65)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0804CB94);
            abi.setRegNz(&rt.r[1], 0xE6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0804CB98);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804CA7F)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(func_08046E24, 0x0804CA89)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804CB9C);
            rt.r[8] = rt.r[2];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804CA97)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804CBA0);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804CAA1)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(11);
            rt.r[5] = abi.read32(0x0804CBA4);
            rt.r[1] = abi.read32(0x0804CBA8);
            rt.r[4] = abi.read32(0x0804CBAC);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804CAB3)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804CBB0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!hw.copyTileRectCall(0x0804CAC1)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804CBB4);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!hw.copyTileRectCall(0x0804CACF)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804CBB8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x13);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.copyTileRectCall(0x0804CADD)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804CBBC);
            rt.r[1] = abi.read32(0x0804CBC0);
            rt.r[2] = abi.read32(0x0804CBC4);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xE);
            if (!hw.copyTileRectCall(0x0804CAED)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(func_080498C4, 0x0804CAF9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804CBC8);
            rt.r[1] = abi.read32(0x0804CBCC);
            if (!hw.syncDisplayRegCall(0x0804CB01)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804CBD0);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804CB0D)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804CBD4);
            rt.r[1] = abi.read32(0x0804CBD8);
            if (!hw.syncDisplayRegCall(0x0804CB15)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x53);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(legacy_wrap_1.func_08042284, 0x0804CB1F)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804CB2B)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[3] = abi.read32(0x0804CBDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!abi.call(func_0804B72C, 0x0804CB3D)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804CB41)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804CB45)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x0804CB49)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011834, 0x0804CB4D)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804E0A8() callconv(.c) void {
    if (!abi.enter(0x0804E0A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x0804E0DC);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804E0F9)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804E0F0);
            if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x0804E0ED)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            continue :blk 9;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x48, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(3);
            continue :blk 9;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E124);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804E109)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(3);
            continue :blk 20;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 21;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804E1D7)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(func_0804DBB8, 0x0804E10D)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 9;
        },
        21 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804E15C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 20;
        },
        24 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804E1AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0804E1E5)) return;
            continue :blk 31;
        },
        27 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x18);
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x2E, @truncate(rt.r[5]));
            continue :blk 32;
        },
        28 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x30);
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2E, @truncate(rt.r[0]));
            continue :blk 32;
        },
        29 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0804E1B0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E1F8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x1);
            if (!sound.playSfxCall(0x67, 0x0804E179)) return;
            continue :blk 25;
        },
        33 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x18);
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2E, @truncate(rt.r[0]));
            continue :blk 38;
        },
        34 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x30);
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x2E, @truncate(rt.r[1]));
            continue :blk 38;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(func_0804DC0C, 0x0804E1CF)) return;
            continue :blk 39;
        },
        36 => {
            abi.fetches(4);
            if (!abi.call(func_0804DC0C, 0x0804E1F1)) return;
            continue :blk 40;
        },
        37 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804E22C);
            if (!proc.killProcByCallbackCall(0x0804E203)) return;
            continue :blk 41;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x1);
            if (!sound.playSfxCall(0x67, 0x0804E1C7)) return;
            continue :blk 30;
        },
        39 => {
            abi.fetches(4);
            if (!abi.call(func_0804DBB8, 0x0804E1D3)) return;
            continue :blk 18;
        },
        40 => {
            abi.fetches(4);
            if (!abi.call(func_0804DBB8, 0x0804E1F5)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0804E230);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(0x0804E234);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4D, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804E238);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804E225)) return;
            continue :blk 9;
        },
        42 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0804E67C() callconv(.c) void {
    if (!abi.enter(0x0804E67C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x0804E6A0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x2A);
            abi.setRegNz(&rt.r[4], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x6, true);
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x4, true);
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804E6DC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804E6F4 => continue :blk 11,
                0x0804E728 => continue :blk 12,
                0x0804E770 => continue :blk 13,
                0x0804E7D0 => continue :blk 14,
                0x0804E80C => continue :blk 15,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        10 => {
            abi.fetches(8);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0804E71C);
            rt.r[0] = abi.read32(0x0804E720);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 31);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        12 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0804E75C);
            rt.r[1] = abi.read32(0x0804E760);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x0804E73F)) return;
            continue :blk 20;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(state_mod.loop.animateTitleBannerTiles, 0x0804E775)) return;
            continue :blk 21;
        },
        14 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0804E7F4);
            rt.r[0] = abi.read32(0x0804E7F8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 31);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E81C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804E815)) return;
            continue :blk 7;
        },
        16 => {
            abi.fetches(3);
            continue :blk 7;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 1;
        },
        18 => {
            abi.fetches(3);
            continue :blk 23;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(func_0804E57C, 0x0804E70F)) return;
            continue :blk 24;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E764);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804E74B)) return;
            continue :blk 25;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804E779)) return;
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(func_0804E57C, 0x0804E7E9)) return;
            continue :blk 27;
        },
        23 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 28;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E768);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804E757)) return;
            continue :blk 31;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        29 => {
            abi.fetches(3);
            continue :blk 7;
        },
        30 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804E724);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 28;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804E76C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 28;
        },
        32 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804E7BC);
            if (!proc.killProcByCallbackCall(0x0804E785)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804E7FC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 28;
        },
        34 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0804E7C0);
            rt.r[1] = abi.read32(0x0804E7C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(state_mod.legacy_wrap.func_080183C0, 0x0804E79B)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804E7C8);
            abi.setRegNz(&rt.r[1], 0x6);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xE);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x0804E7B1)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804E7B5)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804E7CC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 28;
        },
        else => unreachable,
    }
}

pub fn func_0804F468() callconv(.c) void {
    if (!abi.enter(0x0804F468)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x0804F4A4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[9] = rt.r[1];
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804F4A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804F54C => continue :blk 9,
                0x0804F670 => continue :blk 8,
                0x0804F56C => continue :blk 10,
                0x0804F618 => continue :blk 11,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x28, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0804F6C8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[7], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804F568);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.fillTileRectCall(0x0804F563)) return;
            continue :blk 15;
        },
        10 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0804F610);
            rt.r[8] = rt.r[0];
            rt.r[6] = abi.read32(0x0804F614);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0804F581)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0804F6C4);
            rt.r[8] = rt.r[0];
            rt.r[6] = abi.read32(0x0804F6C8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0804F62D)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804F6C4);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x0804F6A9)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(9);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(3);
            continue :blk 3;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x0804F567)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0xD);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0xBA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x0804F59D)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0xD);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0xBA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x0804F649)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804F6AD)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(3);
            continue :blk 8;
        },
        20 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0804F5AB)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0804F657)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F6CC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804F6B5)) return;
            continue :blk 13;
        },
        23 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0xA);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x0804F5C1)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0xA);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x0804F66D)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0804F5CF)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804F671)) return;
            continue :blk 8;
        },
        27 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x7);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x0804F5E5)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0804F5F3)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x0804F609)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804F60D)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(3);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0804FFC4() callconv(.c) void {
    if (!abi.enter(0x0804FFC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0805011C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x2E);
            rt.r[0] +%= rt.r[9];
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x08050120);
            rt.r[7] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[10] = rt.r[1];
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[5] = abi.read16(rt.r[0] +% 0x32);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x7D);
            if (!math.divUnsigned32Call(0x0804FFF9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x20);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(15);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x32);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[5], 0xFA);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x08050051)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08050124);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x77, 0x08050043)) return;
            continue :blk 7;
        },
        12 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x33);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x08050073)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.modSigned32Call(0x0805007D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08050087)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[4]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x080500AD)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modSigned32Call(0x080500B7)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x080500C1)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x4D);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x080500E5)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x080500EF)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08050128);
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 14);
            rt.r[0] = abi.read32(0x0805012C);
            continue :blk 25;
        },
        25 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x5A);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x0805010D)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804FFEE() callconv(.c) void {
    if (!abi.enter(0x0804FFEE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[5] = abi.read16(rt.r[0] +% 0x32);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x7D);
            if (!math.divUnsigned32Call(0x0804FFF9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x20);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(15);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x32);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[5], 0xFA);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x08050051)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08050124);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x77, 0x08050043)) return;
            continue :blk 6;
        },
        11 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x33);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x08050073)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.modSigned32Call(0x0805007D)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08050087)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[4]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x080500AD)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modSigned32Call(0x080500B7)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x080500C1)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x4D);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x080500E5)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x080500EF)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08050128);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 14);
            rt.r[0] = abi.read32(0x0805012C);
            continue :blk 24;
        },
        24 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x5A);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x0805010D)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804FFF8() callconv(.c) void {
    if (!abi.enter(0x0804FFF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x20);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x32);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[5], 0xFA);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x08050051)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(8);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08050124);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x77, 0x08050043)) return;
            continue :blk 5;
        },
        10 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x33);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x08050073)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.modSigned32Call(0x0805007D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08050087)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[4]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x080500AD)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modSigned32Call(0x080500B7)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x080500C1)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08050128);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0805012C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x4D);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x080500E5)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x080500EF)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            continue :blk 21;
        },
        21 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08050128);
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 14);
            rt.r[0] = abi.read32(0x0805012C);
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08050130);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x5A);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!hw.drawDispatchCall(0x0805010D)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804810C() callconv(.c) void {
    if (!abi.enter(0x0804810C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[4] = abi.read32(0x08048144);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(legacy_wrap_1.func_080478EC, 0x08048129)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x63, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048164);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(rt.r[1] +% 0x58);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            if (!abi.call(proc.func_080110DC, 0x08048161)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[6]));
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 13;
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080481BC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(3);
            continue :blk 9;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048198);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(3);
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804819C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048197)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            continue :blk 13;
        },
        18 => {
            abi.fetches(3);
            continue :blk 16;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080482D0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(3);
            continue :blk 29;
        },
        23 => {
            abi.fetches(3);
            continue :blk 29;
        },
        24 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(legacy_wrap_1.func_08047FB4, 0x080482C1)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(3);
            continue :blk 31;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(3);
            continue :blk 31;
        },
        28 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080481D8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 34;
        },
        29 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(func_08048084, 0x080482C7)) return;
            continue :blk 35;
        },
        31 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 37;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        33 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08048273)) return;
            continue :blk 40;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(func_08048000, 0x080481D7)) return;
            continue :blk 41;
        },
        35 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x080482CD)) return;
            continue :blk 42;
        },
        36 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0804833C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        37 => {
            abi.fetches(3);
            continue :blk 29;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        40 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08048284);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x63, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08048288);
            if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x08048283)) return;
            continue :blk 48;
        },
        41 => {
            abi.fetches(3);
            continue :blk 29;
        },
        42 => {
            abi.fetches(3);
            continue :blk 29;
        },
        43 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08048340);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(legacy_wrap_1.func_080478EC, 0x0804830B)) return;
            continue :blk 49;
        },
        44 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[4] = abi.read32(0x08048400);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(3);
            continue :blk 52;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        47 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080482A4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 54;
        },
        48 => {
            abi.fetches(3);
            continue :blk 29;
        },
        49 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x23, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        50 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        51 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        52 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x08048240);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            rt.r[0] = abi.read32(0x08048244);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 54;
            }
            continue :blk 61;
        },
        53 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(0x08048268);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x69, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 29;
        },
        54 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x080482A1)) return;
            continue :blk 62;
        },
        55 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        56 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 64;
        },
        57 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        58 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        59 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(legacy_wrap_1.func_080478EC, 0x0804843F)) return;
            continue :blk 69;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 70;
        },
        61 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5D, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 54;
            }
            continue :blk 71;
        },
        62 => {
            abi.fetches(3);
            continue :blk 29;
        },
        63 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 56;
        },
        64 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804833C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        65 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 74;
        },
        66 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 74;
        },
        67 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 74;
        },
        68 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 74;
        },
        69 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 75;
        },
        70 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        71 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08048229)) return;
            continue :blk 78;
        },
        72 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08048340);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        73 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804835C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        74 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 51;
        },
        75 => {
            abi.fetches(3);
            continue :blk 36;
        },
        76 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 83;
        },
        77 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        78 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_1.func_08047F74, 0x0804822D)) return;
            continue :blk 86;
        },
        79 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 87;
        },
        80 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 87;
        },
        81 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xE);
            continue :blk 87;
        },
        82 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 87;
        },
        83 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 88;
        },
        84 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 89;
        },
        85 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08048498);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08048481)) return;
            continue :blk 90;
        },
        86 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_08048084, 0x08048233)) return;
            continue :blk 91;
        },
        87 => {
            abi.fetches(15);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x080483AC);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(legacy_wrap_1.func_080478EC, 0x0804837D)) return;
            continue :blk 92;
        },
        88 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if (!rt.CPU_Z) {
                continue :blk 90;
            }
            continue :blk 77;
        },
        89 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 93;
        },
        90 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804849C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write16(rt.r[1] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x67, 0x08048493)) return;
            continue :blk 29;
        },
        91 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        92 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 94;
        },
        93 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3);
            continue :blk 85;
        },
        94 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(legacy_wrap_1.func_080478EC, 0x0804839B)) return;
            continue :blk 95;
        },
        95 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 97;
            }
            continue :blk 96;
        },
        96 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 99;
            }
            continue :blk 98;
        },
        97 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 100;
        },
        98 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x23, true);
            if (rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        99 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 104;
            }
            continue :blk 103;
        },
        100 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 105;
        },
        101 => {
            abi.fetches(3);
            continue :blk 105;
        },
        102 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xD);
            continue :blk 100;
        },
        103 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 105;
            }
            continue :blk 106;
        },
        104 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            continue :blk 100;
        },
        105 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[1] = abi.read32(0x080483FC);
            continue :blk 44;
        },
        106 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 100;
        },
        else => unreachable,
    }
}

pub fn func_0804A4A0() callconv(.c) void {
    if (!abi.enter(0x0804A4A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[2] = abi.read32(0x0804A4F8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x0804A4FC);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804A4F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            abi.setRegNz(&rt.r[0], 0x6);
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0804A55C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0804A560);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x16, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x0804A564);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], 0x7F);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[7] = abi.read32(0x0804A568);
            rt.r[6] = abi.read32(0x0804A56C);
            rt.r[10] = rt.r[2];
            continue :blk 8;
        },
        7 => {
            abi.fetches(14);
            rt.r[3] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0804A70C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 1);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[7] = abi.read32(0x0804A710);
            continue :blk 13;
        },
        10 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x0804A70C);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2E, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 1);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[0] +%= rt.r[8];
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x0804A70C);
            rt.r[7] = abi.read32(0x0804A710);
            continue :blk 21;
        },
        15 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804A70C);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xD8);
            if (!math.divSigned32Call(0x0804A675)) return;
            continue :blk 22;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[12] = rt.r[3];
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[10], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 20;
        },
        20 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 10;
        },
        21 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(3);
            continue :blk 17;
        },
        24 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 25;
        },
        25 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 15;
        },
        26 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804A70C);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read32(0x0804A714);
            rt.r[10] = rt.r[2];
            continue :blk 28;
        },
        27 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x0804A774);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        28 => {
            abi.fetches(23);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 11);
            rt.r[2] = abi.read32(0x0804A718);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!hw.syncDisplayRegCall(0x0804A6B1)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(14);
            rt.r[4] +%= rt.r[10];
            rt.r[4] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.r[1] = abi.read32(0x0804A71C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x16, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A6C9)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(14);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x26);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xB7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xD8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 32;
        },
        32 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            abi.write32(rt.r[5] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 14));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            continue :blk 37;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(5);
            rt.r[3] = rt.r[9];
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        37 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        38 => {
            abi.fetches(3);
            continue :blk 37;
        },
        39 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 16);
            if (!abi.call(func_0804A400, 0x0804A72F)) return;
            continue :blk 42;
        },
        40 => {
            abi.fetches(3);
            continue :blk 37;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 34;
        },
        42 => {
            abi.fetches(3);
            continue :blk 37;
        },
        else => unreachable,
    }
}

pub fn func_0804A94C() callconv(.c) void {
    if (!abi.enter(0x0804A94C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[1] = abi.read32(0x0804A974);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804A978);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804A9A4 => continue :blk 3,
                0x0804AB2C => continue :blk 4,
                0x0804AB90 => continue :blk 5,
                0x0804AC74 => continue :blk 6,
                0x0804AC9E => continue :blk 7,
                0x0804AD54 => continue :blk 8,
                0x0804AD84 => continue :blk 9,
                0x0804ADBC => continue :blk 10,
                0x0804AE80 => continue :blk 11,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 12;
        },
        3 => {
            abi.fetches(12);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x28);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.write16(rt.r[0] +% 0x28, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        4 => {
            abi.fetches(26);
            rt.r[4] = abi.read32(0x0804ABFC);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.r[5] = abi.read32(0x0804AC00);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(func_0804A06C, 0x0804AB5D)) return;
            continue :blk 15;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x0804ABFC);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        6 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x0804AD44);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(campaign.legacy_wrap.func_0803E280, 0x0804AC89)) return;
            continue :blk 18;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0804AD44);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        8 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0804AD78);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0804AD7C);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(func_0804A0F0, 0x0804AD6D)) return;
            continue :blk 21;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x6);
            rt.r[1] = abi.read32(0x0804AE68);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        10 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x0804AE74);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        11 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        12 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804A9E4);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2C, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        14 => {
            abi.fetches(3);
            continue :blk 12;
        },
        15 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x0804AC04);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804AC08);
            if (!hw.syncDisplayRegCall(0x0804AB83)) return;
            continue :blk 30;
        },
        16 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x2F);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[5] = abi.read8(rt.r[3] +% rt.r[1]);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        17 => {
            abi.fetches(3);
            continue :blk 12;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(func_0804A4A0, 0x0804AC8F)) return;
            continue :blk 33;
        },
        19 => {
            abi.fetches(3);
            rt.r[8] = rt.r[1];
            continue :blk 34;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804AD80);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        22 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0804AE6C);
            rt.r[0] = abi.read32(0x0804AE70);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0xA);
            continue :blk 23;
        },
        23 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0xB2);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(func_080498C4, 0x0804ADB3)) return;
            continue :blk 37;
        },
        24 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[5], 0xC0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.r[12] = rt.r[5];
            rt.r[0] = abi.read32(0x0804AE78);
            rt.r[10] = rt.r[0];
            continue :blk 38;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        26 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[12] = rt.r[3];
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 43;
        },
        28 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 14));
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            continue :blk 44;
        },
        29 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.write32(rt.r[5] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xD8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 45;
        },
        30 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804AC0C);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        31 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        32 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x0804AC70);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 48;
        },
        33 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804AD48);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x6);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 16);
            if (!abi.call(func_0804A44C, 0x0804ACB9)) return;
            continue :blk 49;
        },
        35 => {
            abi.fetches(3);
            continue :blk 12;
        },
        36 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0804AD50);
            continue :blk 50;
        },
        37 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804AE74);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x9);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        38 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        39 => {
            abi.fetches(3);
            continue :blk 12;
        },
        40 => {
            abi.fetches(4);
            if (!abi.call(campaign.legacy_wrap.func_0803E2F0, 0x0804AE55)) return;
            continue :blk 53;
        },
        41 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        42 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        43 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0804AF98);
            continue :blk 50;
        },
        44 => {
            abi.fetches(13);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB8, true);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        45 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0804AA78);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 44;
        },
        46 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xBF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        47 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB8, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB8, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        48 => {
            abi.fetches(3);
            continue :blk 12;
        },
        49 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        50 => {
            abi.fetches(4);
            if (!proc.killProcByCallbackCall(0x0804AF7D)) return;
            continue :blk 66;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0804AE7C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        52 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[5], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 25;
        },
        53 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(func_0804A4A0, 0x0804AE5B)) return;
            continue :blk 69;
        },
        54 => {
            abi.fetches(3);
            continue :blk 70;
        },
        55 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 71;
        },
        56 => {
            abi.fetches(8);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xBF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 72;
        },
        57 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[6], 14));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[1], 1));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 70;
            }
            continue :blk 55;
        },
        58 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 59;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(func_0804A400, 0x0804AA33)) return;
            continue :blk 73;
        },
        60 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 61;
        },
        61 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xE0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        62 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xB8);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 76;
        },
        63 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 77;
        },
        64 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        65 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[5] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 20;
        },
        66 => {
            abi.fetches(4);
            if (!abi.call(func_0804A1F0, 0x0804AF81)) return;
            continue :blk 80;
        },
        67 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 68;
        },
        68 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], 0xA0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 12);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[12], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        69 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804AE74);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        70 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 71;
        },
        71 => {
            abi.fetches(14);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(func_0804A400, 0x0804AF5B)) return;
            continue :blk 83;
        },
        72 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 57;
        },
        73 => {
            abi.fetches(8);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 84;
            }
            continue :blk 85;
        },
        74 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 76;
        },
        75 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 77;
        },
        76 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(func_0804A400, 0x0804AC49)) return;
            continue :blk 86;
        },
        77 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 76;
        },
        78 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7F, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 79;
            }
            continue :blk 87;
        },
        79 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            rt.r[1] = abi.read32(0x0804AD4C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 89;
            }
            continue :blk 88;
        },
        80 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804AF9C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 12;
        },
        81 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            continue :blk 82;
        },
        82 => {
            abi.fetches(10);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 90;
        },
        83 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        84 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 92;
            }
            continue :blk 91;
        },
        85 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 94;
            }
            continue :blk 93;
        },
        86 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 95;
        },
        87 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 79;
        },
        88 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            continue :blk 89;
        },
        89 => {
            abi.fetches(12);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 14));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[5] << 23);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 23);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 96;
        },
        90 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 52;
        },
        91 => {
            abi.fetches(3);
            continue :blk 13;
        },
        92 => {
            abi.fetches(3);
            continue :blk 12;
        },
        93 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2C, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 98;
            }
            continue :blk 97;
        },
        94 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0804AB14);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        95 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804AC70);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 32;
        },
        96 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 65;
        },
        97 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        98 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            rt.r[2] = abi.read32(0x0804AB10);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 103;
        },
        99 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 104;
        },
        100 => {
            abi.fetches(4);
            if (!abi.call(func_0804A1F0, 0x0804AB05)) return;
            continue :blk 105;
        },
        101 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 102;
        },
        102 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(func_0804A400, 0x0804AAB5)) return;
            continue :blk 106;
        },
        103 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 102;
        },
        104 => {
            abi.fetches(23);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 104;
            }
            continue :blk 100;
        },
        105 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804AB14);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        106 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 93;
            }
            continue :blk 94;
        },
        else => unreachable,
    }
}

pub fn func_0804AFA0() callconv(.c) void {
    if (!abi.enter(0x0804AFA0)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[1] = abi.read32(0x0804B040);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804B044);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[5] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x0804B048);
            rt.r[4] = abi.read32(0x0804B04C);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x16, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804B24C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0804B050);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 14;
        },
        9 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 1);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            if (!math.modSigned32Call(0x0804B0B9)) return;
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(func_0804A94C, 0x0804B241)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(17);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0804B06D)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(func_0804A27C, 0x0804B231)) return;
            continue :blk 5;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804B054);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x18, @truncate(rt.r[1]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0804B01D)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        19 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 1);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            if (!math.modSigned32Call(0x0804B0E1)) return;
            continue :blk 24;
        },
        20 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 1);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            if (!math.modSigned32Call(0x0804B179)) return;
            continue :blk 25;
        },
        21 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(campaign.legacy_wrap.func_0803E244, 0x0804B02F)) return;
            continue :blk 26;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 27;
        },
        24 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804B12C);
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read32(0x0804B130);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.r[7] << 24);
            rt.r[12] = rt.r[7];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804B1C4);
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read32(0x0804B1C8);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.r[7] << 24);
            rt.r[12] = rt.r[7];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x0804B08B)) return;
            continue :blk 34;
        },
        28 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0804B134);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 35;
        },
        29 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        30 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0804B1CC);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 38;
        },
        31 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        32 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0804B058);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 27;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        34 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804B094);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804B093)) return;
            continue :blk 41;
        },
        35 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        36 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 44;
        },
        38 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 47;
        },
        40 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 47;
        },
        41 => {
            abi.fetches(3);
            continue :blk 11;
        },
        42 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 48;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 29;
        },
        44 => {
            abi.fetches(23);
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] +%= rt.r[9];
            rt.r[1] = abi.read32(0x0804B228);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            abi.write16(rt.r[1] +% 0x28, @truncate(rt.r[0]));
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[5] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            if (!abi.call(func_0804A20C, 0x0804B221)) return;
            continue :blk 49;
        },
        45 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 50;
        },
        46 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 31;
        },
        47 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 44;
        },
        48 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 29;
        },
        49 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0804B227)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 31;
        },
        51 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0804B924() callconv(.c) void {
    if (!abi.enter(0x0804B924)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            if (!unit.records.lookupUnitRecordCall(0x0804B939)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCD);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804B93F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0804BA44);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[10];
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x26, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0804BA48);
            rt.r[2] = abi.read32(0x0804BA4C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804BA50);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0804BA54);
            if (!abi.call(proc.func_08010D00, 0x0804B961)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.legacy_wrap.func_080199A0, 0x0804B967)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xE1);
            abi.setRegNz(&rt.r[1], 0xD);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(func_08049870, 0x0804B971)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE1);
            if (!abi.call(func_0804912C, 0x0804B977)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(25);
            rt.r[2] = abi.read32(0x0804BA58);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804BA5C);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804BA60);
            rt.r[2] = rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0804BA64);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0804BA68);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0804BA6C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804BA70);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            if (!abi.call(proc.func_08011910, 0x0804B9A5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(proc.func_0801193C, 0x0804B9A9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011968, 0x0804B9AD)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804B9B1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BA74);
            rt.r[1] = abi.read32(0x0804BA78);
            if (!dma.copyVramCheckedCall(0x0804B9B9)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xDC);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(func_0804B72C, 0x0804B9C1)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BA7C);
            rt.r[1] = abi.read32(0x0804BA80);
            if (!hw.syncDisplayRegCall(0x0804B9C9)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x0804BA84);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(0x0804BC44);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x0804BC48);
            continue :blk 16;
        },
        15 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0804BA88);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(0x0804BC4C);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0804BAC3)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[2] = rt.r[10];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804BC50);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BA8C);
            rt.r[1] = abi.read32(0x0804BA90);
            if (!hw.syncDisplayRegCall(0x0804BA39)) return;
            continue :blk 27;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BC3C);
            rt.r[1] = abi.read32(0x0804BC40);
            if (!hw.syncDisplayRegCall(0x0804BAA5)) return;
            continue :blk 14;
        },
        23 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(0x0804BC54);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x11);
            if (!hw.copyTileRectCall(0x0804BAE1)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[10] = rt.r[1];
            continue :blk 26;
        },
        26 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BA94);
            rt.r[1] = abi.read32(0x0804BA98);
            if (!hw.syncDisplayRegCall(0x0804BA41)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x0804BC44);
            rt.r[1] = abi.read32(0x0804BC58);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0804BAFB)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 18;
        },
        30 => {
            abi.fetches(3);
            continue :blk 14;
        },
        31 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804BC5C);
            rt.r[6] = abi.read32(0x0804BC48);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0804BB0B)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(9);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804BC60);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x11);
            if (!hw.copyTileRectCall(0x0804BB27)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804BC64);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804BB31)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.r[7] = abi.read32(0x0804BC68);
            rt.r[8] = rt.r[4];
            continue :blk 38;
        },
        37 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[3] = abi.read32(0x0804BC50);
            rt.r[0] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(6);
            rt.r[7] = abi.read32(0x0804BC68);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.r[8] = rt.r[3];
            continue :blk 43;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(legacy_wrap_1.func_08041F54, 0x0804BC0D)) return;
            continue :blk 44;
        },
        41 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 42;
        },
        42 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] *% rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(co.func_0801BEBC, 0x0804BB65)) return;
            continue :blk 45;
        },
        43 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[4], rt.r[6] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.setRegNz(&rt.r[1], rt.r[4] << 20);
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(co.func_0801BF00, 0x0804BBDD)) return;
            continue :blk 46;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(func_08043C64, 0x0804BC15)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[4], rt.r[6] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[2] = abi.read32(0x0804BC6C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!dma.copyVramCheckedCall(0x0804BB77)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(co.func_0801BF2C, 0x0804BBED)) return;
            continue :blk 49;
        },
        47 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BC70);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.func_080131E0, 0x0804BC1D)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(co.func_0801BF2C, 0x0804BB87)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 24));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 52;
        },
        50 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804BC21)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 54;
        },
        52 => {
            abi.fetches(8);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 24));
            rt.cpuSub(null, rt.r[0], rt.r[9], true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 40;
        },
        53 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804BC25)) return;
            continue :blk 55;
        },
        54 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804BC50);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        55 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x0804BC29)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011834, 0x0804BC2D)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804BD94() callconv(.c) void {
    if (!abi.enter(0x0804BD94)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x0804BDB8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804BDBC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804BDF8 => continue :blk 3,
                0x0804BE14 => continue :blk 4,
                0x0804BEFC => continue :blk 5,
                0x0804C066 => continue :blk 6,
                0x0804C084 => continue :blk 7,
                0x0804C090 => continue :blk 8,
                0x0804C09E => continue :blk 9,
                0x0804C0C8 => continue :blk 10,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 11;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BE08);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1E);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 24);
            rt.r[0] = abi.read32(0x0804BE34);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[0] = abi.read32(0x0804C000);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C078);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(func_0804BCAC, 0x0804C089)) return;
            continue :blk 20;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3C);
            if (!abi.call(func_0804BC8C, 0x0804C097)) return;
            continue :blk 21;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(func_0804BD24, 0x0804C0A3)) return;
            continue :blk 22;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804C0F0);
            if (!proc.allocProcSlotCall(0x0804C0CF)) return;
            continue :blk 23;
        },
        11 => {
            abi.fetches(9);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(6);
            rt.r[4] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            continue :blk 24;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 24;
        },
        14 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804BE38);
            rt.r[2] = abi.read32(0x0804BE3C);
            rt.r[8] = rt.r[2];
            rt.r[7] = abi.read32(0x0804BE40);
            continue :blk 25;
        },
        15 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804BEE8);
            rt.r[0] = abi.read32(0x0804BEEC);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x0804BEF0);
            continue :blk 25;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0xA);
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x0804BF0F)) return;
            continue :blk 26;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C07C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C077)) return;
            continue :blk 27;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(func_0804BC74, 0x0804C085)) return;
            continue :blk 7;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 29;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 30;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 31;
        },
        24 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            continue :blk 4;
        },
        25 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0804BEF4);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[6] = abi.read32(0x0804BEF8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x0804BE69)) return;
            continue :blk 32;
        },
        26 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[7] = abi.read32(0x0804C004);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0804C008);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804BF31)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(3);
            continue :blk 11;
        },
        28 => {
            abi.fetches(3);
            continue :blk 34;
        },
        29 => {
            abi.fetches(3);
            continue :blk 34;
        },
        30 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804C0C0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C0F4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C0E3)) return;
            continue :blk 11;
        },
        32 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x11, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x0804BE85)) return;
            continue :blk 37;
        },
        33 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0804C00C);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804BF4B)) return;
            continue :blk 38;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(func_0804BC74, 0x0804BEE7)) return;
            continue :blk 39;
        },
        35 => {
            abi.fetches(3);
            continue :blk 34;
        },
        36 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C0C4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.func_080131E0, 0x0804C0BF)) return;
            continue :blk 40;
        },
        37 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        39 => {
            abi.fetches(3);
            continue :blk 11;
        },
        40 => {
            abi.fetches(3);
            continue :blk 34;
        },
        41 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.r[5] = rt.r[9];
            continue :blk 45;
        },
        42 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x0804BEE3)) return;
            continue :blk 34;
        },
        43 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0804C010);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x0804BF71)) return;
            continue :blk 46;
        },
        44 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C01C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.func_080131E0, 0x0804BFCF)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x9, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x0804BEB3)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804BF89)) return;
            continue :blk 49;
        },
        47 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804BFD3)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x0804BECD)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0804C014);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x0804BFA7)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0804C004);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0804C020);
            rt.r[3] = abi.read32(0x0804C018);
            rt.r[1] = abi.read8(rt.r[1] +% 0x14);
            rt.r[4] = abi.read8(rt.r[3] +% 0xA);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        51 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 45;
            }
            continue :blk 42;
        },
        52 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804C018);
            rt.r[2] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 55;
        },
        53 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 56;
        },
        54 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804C058);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3D, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[9] = rt.r[0];
            continue :blk 57;
        },
        55 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804BFC7)) return;
            continue :blk 44;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[9] = rt.r[2];
            continue :blk 57;
        },
        57 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        58 => {
            abi.fetches(3);
            continue :blk 34;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(campaign.save_flags.func_0803F064, 0x0804C045)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        61 => {
            abi.fetches(8);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 34;
        },
        62 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(campaign.legacy_wrap.func_0803EFA0, 0x0804C065)) return;
            continue :blk 63;
        },
        63 => {
            abi.fetches(3);
            continue :blk 34;
        },
        else => unreachable,
    }
}

pub fn func_0804D240() callconv(.c) void {
    if (!abi.enter(0x0804D240)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0804D294);
            rt.r[0] = rt.r[13] +% 0x8;
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(math.func_0807A8A0, 0x0804D251)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804D298);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0804D29C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(0x0804D2A4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(func_0804CCE0, 0x0804D263)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804D2A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804D2DC => continue :blk 8,
                0x0804D398 => continue :blk 9,
                0x0804D3E8 => continue :blk 10,
                0x0804D4AC => continue :blk 11,
                0x0804D538 => continue :blk 12,
                0x0804D54C => continue :blk 13,
                0x0804D600 => continue :blk 14,
                0x0804D6F0 => continue :blk 15,
                0x0804D728 => continue :blk 16,
                0x0804D74C => continue :blk 17,
                0x0804D778 => continue :blk 18,
                0x0804D7E0 => continue :blk 19,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804D840);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804D844);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D300);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0804D304);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(func_0804CCE0, 0x0804D39D)) return;
            continue :blk 26;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D404);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804D4B1)) return;
            continue :blk 29;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6B, 0x0804D53F)) return;
            continue :blk 30;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804D5E8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(func_0804CC98, 0x0804D605)) return;
            continue :blk 33;
        },
        15 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D71C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(func_0804CC98, 0x0804D72D)) return;
            continue :blk 36;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(func_0804CCE0, 0x0804D751)) return;
            continue :blk 37;
        },
        18 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x0804D7C4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(0x0804D7C8);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[5] = abi.read32(0x0804D7CC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D800);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804D804);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        20 => {
            abi.fetches(3);
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D2A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804D273)) return;
            continue :blk 42;
        },
        22 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[4] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[5], 0xA4);
            abi.setRegNz(&rt.r[5], rt.r[5] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(func_0804C714, 0x0804D839)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(func_0804CD1C, 0x0804D2EF)) return;
            continue :blk 43;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D34C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(func_0804C69C, 0x0804D3FB)) return;
            continue :blk 48;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804D415)) return;
            continue :blk 49;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D5E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804D5E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        31 => {
            abi.fetches(3);
            continue :blk 7;
        },
        32 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804D5E0);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x0804D5EC);
            rt.r[6] = abi.read32(0x0804D5F0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0804D5F4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        33 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(func_0804C69C, 0x0804D703)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804D707)) return;
            continue :blk 56;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 57;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 58;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(func_0804CCE0, 0x0804D791)) return;
            continue :blk 59;
        },
        39 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[6] = abi.read32(0x0804D7DC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0xB);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        40 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D808);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.func_080131E0, 0x0804D7F7)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D80C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804D7FF)) return;
            continue :blk 60;
        },
        42 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D2A4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0xB);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        43 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D308);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        44 => {
            abi.fetches(4);
            if (!abi.call(func_0804C69C, 0x0804D31F)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804D323)) return;
            continue :blk 63;
        },
        46 => {
            abi.fetches(3);
            continue :blk 7;
        },
        47 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0804D3D4);
            rt.r[1] = abi.read32(0x0804D3D8);
            rt.r[4] = abi.read32(0x0804D3DC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804D3C3)) return;
            continue :blk 64;
        },
        48 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804D408);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804D40C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 65;
        },
        49 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        50 => {
            abi.fetches(3);
            continue :blk 7;
        },
        51 => {
            abi.fetches(28);
            rt.r[5] = abi.read32(0x0804D520);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read32(0x0804D524);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x2D);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x0804D528);
            rt.r[4] = abi.read32(0x0804D52C);
            rt.r[6] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[4], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x2C, rt.r[1]);
            rt.r[3] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(legacy_wrap_1.func_0803EE30, 0x0804D4ED)) return;
            continue :blk 68;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 53;
        },
        53 => {
            abi.fetches(12);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x28);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[3] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x2C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 70;
            }
            continue :blk 69;
        },
        54 => {
            abi.fetches(3);
            continue :blk 7;
        },
        55 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804D624);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0804D628);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[3], true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 72;
            }
            continue :blk 71;
        },
        56 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(func_0804D1F4, 0x0804D739)) return;
            continue :blk 75;
        },
        58 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D76C);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804D75F)) return;
            continue :blk 76;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 77;
        },
        60 => {
            abi.fetches(3);
            continue :blk 23;
        },
        61 => {
            abi.fetches(3);
            continue :blk 78;
        },
        62 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        63 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 78;
            }
            continue :blk 81;
        },
        64 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D3E0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.func_080131E0, 0x0804D3CB)) return;
            continue :blk 82;
        },
        65 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        66 => {
            abi.fetches(3);
            continue :blk 7;
        },
        67 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x0804D440);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D444);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804D448);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 84;
            }
            continue :blk 83;
        },
        68 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[2] = abi.read32(0x0804D530);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(func_0804C7C0, 0x0804D50F)) return;
            continue :blk 85;
        },
        69 => {
            abi.fetches(13);
            abi.write32(rt.r[3] +% 0x28, rt.r[1]);
            rt.r[3] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(proc.func_08016990, 0x0804D5A9)) return;
            continue :blk 86;
        },
        70 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x0804D5FC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            if (!hw.markDisplayDirtyCall(0x0804D5DD)) return;
            continue :blk 87;
        },
        71 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        72 => {
            abi.fetches(8);
            rt.r[3] = abi.read16(rt.r[2] +% 0x1E);
            rt.r[4] = abi.read32(0x0804D6AC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 89;
            }
            continue :blk 88;
        },
        73 => {
            abi.fetches(3);
            continue :blk 7;
        },
        74 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D720);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x0804D724);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            continue :blk 65;
        },
        75 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804D744);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804D748);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        76 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804D770);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804D774);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        77 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D7D0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[2] = abi.read32(0x0804D7D4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0804D7D8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804D7B9)) return;
            continue :blk 39;
        },
        78 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 62;
        },
        79 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x0804D350);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804D354);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x0804D358);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        80 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D388);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804D38C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        81 => {
            abi.fetches(3);
            continue :blk 7;
        },
        82 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[6] = abi.read32(0x0804D3E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            continue :blk 92;
        },
        83 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D44C);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804D437)) return;
            continue :blk 93;
        },
        84 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D484);
            rt.r[1] = abi.read32(0x0804D488);
            rt.r[5] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 95;
            }
            continue :blk 94;
        },
        85 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804D513)) return;
            continue :blk 96;
        },
        86 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804D5F8);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[3], 0x17);
            if (!hw.fillTileRectCall(0x0804D5BF)) return;
            continue :blk 97;
        },
        87 => {
            abi.fetches(3);
            continue :blk 7;
        },
        88 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            continue :blk 98;
        },
        89 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804D6E8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0804D6E4);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        90 => {
            abi.fetches(3);
            continue :blk 23;
        },
        91 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D390);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        92 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        93 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(0x0804D450);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 103;
        },
        94 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D48C);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804D479)) return;
            continue :blk 104;
        },
        95 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D4A4);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804D49B)) return;
            continue :blk 105;
        },
        96 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x0804D534);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 92;
        },
        97 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6C, 0x0804D5C5)) return;
            continue :blk 106;
        },
        98 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0804D6B0);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 107;
            }
            continue :blk 108;
        },
        99 => {
            abi.fetches(3);
            continue :blk 22;
        },
        100 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x0804D6EC);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        101 => {
            abi.fetches(3);
            continue :blk 7;
        },
        102 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x0804D394);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        103 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        104 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0804D490);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 103;
        },
        105 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D4A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 92;
        },
        106 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x0804D5E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 70;
        },
        107 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read32(0x0804D6E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 98;
            }
            continue :blk 89;
        },
        108 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 110;
            }
            continue :blk 109;
        },
        109 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 110;
            }
            continue :blk 111;
        },
        110 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read32(0x0804D6AC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x1E);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 113;
            }
            continue :blk 112;
        },
        111 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 112;
            }
            continue :blk 114;
        },
        112 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 113;
        },
        113 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(func_0804C8CC, 0x0804D69D)) return;
            continue :blk 115;
        },
        114 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 110;
        },
        115 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read32(0x0804D6B4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 89;
        },
        else => unreachable,
    }
}

pub fn func_0804DCA8() callconv(.c) void {
    if (!abi.enter(0x0804DCA8)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0x44);
            if (!abi.call(sprite_anim.func_08012A14, 0x0804DCB3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804DD1C);
            if (!abi.call(proc.func_08010D00, 0x0804DCB9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0804DCBF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804DD20);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x2C, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x2E, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(proc.func_08011910, 0x0804DCE1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(proc.func_0801193C, 0x0804DCE5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011968, 0x0804DCE9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804DCED)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804DD24);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(0x0804DD28);
            continue :blk 8;
        },
        8 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(func_0804F1F8, 0x0804DD31)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(func_0804DB60, 0x0804DD35)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(0x0804DDE4);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            if (!abi.call(func_0804DAE0, 0x0804DD95)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(func_0804DA58, 0x0804DD99)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(func_0804DA48, 0x0804DDA9)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804DDE8);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DDB1)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(func_0804DA48, 0x0804DDBB)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804DDEC);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DDC3)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(func_0804DA48, 0x0804DDCD)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804DDF0);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DDD5)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x3);
            abi.setRegNz(&rt.r[4], 0x5);
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x28);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(func_080498C4, 0x0804DE03)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804DEE0);
            rt.r[1] = abi.read32(0x0804DEE4);
            rt.r[2] = abi.read32(0x0804DEE8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804DE13)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804DEEC);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DE1D)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x0804DEF0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[6] = abi.read32(0x0804DEF4);
            continue :blk 33;
        },
        32 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0804DF00);
            rt.r[1] = abi.read8(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[5] = abi.read32(0x0804DF04);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804DF08);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.copyAutoAbiCall(0x0804DE93)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4D, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(co.func_0801BEE4, 0x0804DE3B)) return;
            continue :blk 35;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804DF0C);
            abi.setRegNz(&rt.r[1], 0xD8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DE9F)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            abi.setRegNz(&rt.r[2], 0xA8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DE49)) return;
            continue :blk 37;
        },
        36 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804DEF0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7D);
            if (!abi.call(co.func_0801BF00, 0x0804DEAD)) return;
            continue :blk 38;
        },
        37 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4D, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xB);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read32(0x0804DEF8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 8);
            rt.r[2] = abi.read32(0x0804DEFC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x0804DE6F)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0804DF10);
            rt.r[0] = abi.read32(0x0804DF14);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 5);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        39 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        40 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(func_0804DA48, 0x0804DECB)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E010);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DF2B)) return;
            continue :blk 43;
        },
        42 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804DF18);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DED3)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E014);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DF37)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!abi.call(co.func_0801BF2C, 0x0804DEDF)) return;
            continue :blk 46;
        },
        45 => {
            abi.fetches(10);
            rt.r[6] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E018);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x0804DF47)) return;
            continue :blk 47;
        },
        46 => {
            abi.fetches(3);
            continue :blk 48;
        },
        47 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E01C);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DF53)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E020);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DF5F)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0804E024);
            rt.r[1] = abi.read8(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[5] = abi.read32(0x0804E028);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E02C);
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x0804DF73)) return;
            continue :blk 50;
        },
        50 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E030);
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DF7F)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[6] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E034);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DF8D)) return;
            continue :blk 52;
        },
        52 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[6] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E038);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DF9B)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E03C);
            rt.r[1] = abi.read32(0x0804E040);
            if (!hw.syncDisplayRegCall(0x0804DFA3)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804E044);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DFB1)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DFBD)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(9);
            rt.r[6] = abi.read8(rt.r[6] +% 0xB);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E048);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x0804DFCB)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xA3);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xD);
            if (!abi.call(legacy_wrap_1.func_08043CC4, 0x0804DFD5)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E04C);
            abi.setRegNz(&rt.r[1], 0xE8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DFE1)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804DFE5)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804DFE9)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x0804DFED)) return;
            continue :blk 62;
        },
        62 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011834, 0x0804DFF1)) return;
            continue :blk 63;
        },
        63 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_1.func_0804DC68, 0x0804DFF5)) return;
            continue :blk 64;
        },
        64 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804E050);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804E054);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (!rt.CPU_Z) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        65 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xDC);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804E00D)) return;
            continue :blk 67;
        },
        66 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804E05F)) return;
            continue :blk 68;
        },
        67 => {
            abi.fetches(3);
            continue :blk 68;
        },
        68 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804E8E4() callconv(.c) void {
    if (!abi.enter(0x0804E8E4)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!abi.call(func_08049998, 0x0804E8F9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0804E9A4);
            rt.r[1] = abi.read32(0x0804E9A8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[8], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0804E9A8);
            rt.r[10] = rt.r[3];
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(40);
            rt.r[4] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[5], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read32(0x0804E9AC);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[4] = abi.read32(0x0804E9A4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x48, true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x6D, true);
            rt.r[4] = abi.read32(0x0804E9B0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804E9B4);
            if (!hw.drawDispatchCall(0x0804E96D)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804EBEC);
            abi.setRegNz(&rt.r[1], 0x7F);
            if (!abi.call(sprite_anim.func_08015824, 0x0804EB13)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x0804EBE8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x17, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(33);
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[7], 16));
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x0804EA2C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x5, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804EA30);
            if (!hw.drawDispatchCall(0x0804EA15)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x30, true);
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804EB33)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x56, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x79, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[5]));
            rt.r[6] = abi.read32(0x0804EBF0);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[5] = abi.read32(0x0804EBF4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804EBF8);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804EB53)) return;
            continue :blk 20;
        },
        16 => {
            abi.fetches(9);
            rt.r[3] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x24);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 9;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 9;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0804EA34);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            continue :blk 21;
        },
        20 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x7, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804EBFC);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804EB65)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[7], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x0804EC00);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x0804EC04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0804EC08);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[2] = abi.read32(0x0804EA74);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 29;
        },
        25 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x60);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 38;
        },
        30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x68);
            continue :blk 31;
        },
        31 => {
            abi.fetches(29);
            rt.r[2] = abi.read32(0x0804EC0C);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.r[3] = abi.read32(0x0804EBE0);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0804EC10);
            abi.setRegNz(&rt.r[5], 0xE0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 6);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x0804EBD3)) return;
            continue :blk 39;
        },
        32 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x3);
            abi.setRegNz(&rt.r[6], 0x60);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[8], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804ED7C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804EC97)) return;
            continue :blk 42;
        },
        34 => {
            abi.fetches(3);
            continue :blk 38;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[1] = abi.read32(0x0804EA60);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 29;
        },
        36 => {
            abi.fetches(3);
            continue :blk 38;
        },
        37 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[3] = abi.read32(0x0804EBD8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 29;
        },
        38 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804EBDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[9];
            if (!abi.call(sprite_anim.func_08015AB0, 0x0804EA99)) return;
            continue :blk 43;
        },
        39 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            continue :blk 44;
        },
        40 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 45;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x68);
            continue :blk 46;
        },
        42 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x0804EC9F)) return;
            continue :blk 47;
        },
        43 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x4);
            continue :blk 46;
        },
        46 => {
            abi.fetches(32);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[3] = abi.read32(0x0804ED70);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.r[3] = abi.read32(0x0804ED74);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.r[5] << 12);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804ED78);
            if (!hw.drawDispatchCall(0x0804EC79)) return;
            continue :blk 52;
        },
        47 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x0804ED80);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xA7);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804ECB1)) return;
            continue :blk 53;
        },
        48 => {
            abi.fetches(35);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[7], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1D, true);
            rt.r[2] = abi.read32(0x0804EBE0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0804EBE4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x5);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], 0xA3);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0xD);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(legacy_wrap_1.func_08043D2C, 0x0804EAE3)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[5], 0xC0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x0804EBE8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 54;
        },
        50 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804ED84);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 51;
            }
            continue :blk 55;
        },
        51 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804ED7C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804ED03)) return;
            continue :blk 56;
        },
        52 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 33;
        },
        53 => {
            abi.fetches(4);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[7], rt.r[1] << 16);
            continue :blk 44;
        },
        54 => {
            abi.fetches(3);
            continue :blk 4;
        },
        55 => {
            abi.fetches(3);
            rt.r[5] = abi.read32(0x0804ED70);
            continue :blk 57;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[4];
            continue :blk 58;
        },
        57 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x0804ED88);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.r[3] = abi.read32(0x0804ED74);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0804ED78);
            rt.r[3] = abi.read32(0x0804ED8C);
            if (!hw.drawDispatchCall(0x0804ECF1)) return;
            continue :blk 59;
        },
        58 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x0804ED19)) return;
            continue :blk 60;
        },
        59 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 51;
        },
        60 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0804ED90);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0xD0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804ED31)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 16);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 62;
        },
        62 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0804ED88);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804ED94);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        63 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 64;
        },
        64 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08049B28() callconv(.c) void {
    if (!abi.enter(0x08049B28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read32(0x08049B38);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_08049C8C() callconv(.c) void {
    if (!abi.enter(0x08049C8C)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08049C98);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn func_0804B250() callconv(.c) void {
    if (!abi.enter(0x0804B250)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804B264);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0804B268);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804BC74() callconv(.c) void {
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

pub fn func_0804BC8C() callconv(.c) void {
    if (!abi.enter(0x0804BC8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0804BCA8);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x28, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804C61C() callconv(.c) void {
    if (!abi.enter(0x0804C61C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804C634);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0804C638);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804DA48() callconv(.c) void {
    if (!abi.enter(0x0804DA48)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 17);
    rt.r[1] = abi.read32(0x0804DA54);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.recompReturn(rt.r[14]); return;
}

pub fn func_0804DA58() callconv(.c) void {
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

pub fn func_0804FA02() callconv(.c) void {
    if (!abi.enter(0x0804FA02)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            popRegsSeq(&.{ 0 });
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080487D8() callconv(.c) void {
    if (!abi.enter(0x080487D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x080487DF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x080487FC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x62, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08048800);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080487F9)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08048814() callconv(.c) void {
    if (!abi.enter(0x08048814)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804881B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048834);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.func_080131E0, 0x08048829)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048838);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048831)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08048A28() callconv(.c) void {
    if (!abi.enter(0x08048A28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x08048A2F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048A40);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048A3D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08048DCC() callconv(.c) void {
    if (!abi.enter(0x08048DCC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013794, 0x08048DD9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08048E48);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_08048E4C() callconv(.c) void {
    if (!abi.enter(0x08048E4C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08048E64);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x79, 0x08048E5F)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08048E68() callconv(.c) void {
    if (!abi.enter(0x08048E68)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08048E84);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_08049554, 0x08048E91)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048E88);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048E83)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0804910C() callconv(.c) void {
    if (!abi.enter(0x0804910C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08049128);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1A);
            abi.write16(rt.r[0] +% 0x1C, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x22, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(func_0804901C, 0x08049123)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_080491A4() callconv(.c) void {
    if (!abi.enter(0x080491A4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x080491BC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            if (!abi.call(func_0804912C, 0x080491B7)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_080494C4() callconv(.c) void {
    if (!abi.enter(0x080494C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.r[0] = abi.read32(0x080494F0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[3] = abi.read32(0x080494F4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write16(rt.r[2] +% 0x1A, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080494F8);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0xCE);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x1A, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080494FC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080494EB)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804B4B0() callconv(.c) void {
    if (!abi.enter(0x0804B4B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804B4C8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0804B4E0);
            rt.r[1] = abi.read32(0x0804B4E4);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE2, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804B4CC);
            rt.r[1] = abi.read32(0x0804B4D0);
            continue :blk 3;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804C1B8() callconv(.c) void {
    if (!abi.enter(0x0804C1B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804C1BF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C1D0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C1CD)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804C1D4() callconv(.c) void {
    if (!abi.enter(0x0804C1D4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(func_08048D14, 0x0804C1DB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C1EC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C1E9)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804C1F0() callconv(.c) void {
    if (!abi.enter(0x0804C1F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0804C214);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804C218);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C21C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C211)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804C39C() callconv(.c) void {
    if (!abi.enter(0x0804C39C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(func_0806C25C, 0x0804C3A3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C3B4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C3B1)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804C5CC() callconv(.c) void {
    if (!abi.enter(0x0804C5CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[13] -%= 0x4;
            rt.r[1] = abi.read32(0x0804C5E4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804C5E8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0xC4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x58);
            abi.setRegNz(&rt.r[2], 0xE1);
            abi.setRegNz(&rt.r[3], 0xD);
            if (!abi.call(func_080495C0, 0x0804C5FF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804C668() callconv(.c) void {
    if (!abi.enter(0x0804C668)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(campaign.save_flags.func_0803F064, 0x0804C671)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804CC98() callconv(.c) void {
    if (!abi.enter(0x0804CC98)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x0804CCB8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0804CCBC);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x38);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0804CCD8);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0804CCDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804CCE0() callconv(.c) void {
    if (!abi.enter(0x0804CCE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0804CCFC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0804CD00);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[3], true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0804CD18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804D848() callconv(.c) void {
    if (!abi.enter(0x0804D848)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804D84F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D860);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804D85D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804D864() callconv(.c) void {
    if (!abi.enter(0x0804D864)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804D86B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(func_0804CCE0, 0x0804D875)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D88C);
            if (!abi.call(legacy_wrap_1.func_0804C680, 0x0804D881)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D890);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804D889)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804D894() callconv(.c) void {
    if (!abi.enter(0x0804D894)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804D89B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D8B8);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0804D8BC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D8C0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804D8B5)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804E068() callconv(.c) void {
    if (!abi.enter(0x0804E068)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.r[2] = abi.read32(0x0804E09C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804E0A0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804E08F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E0A4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804E097)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804ED98() callconv(.c) void {
    if (!abi.enter(0x0804ED98)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0804EDB4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2D, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804EDE0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804EDDB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804EFD8() callconv(.c) void {
    if (!abi.enter(0x0804EFD8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0804EFEC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(func_0804EE80, 0x0804EFF9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804EFF0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804EFEB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804F010);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x96, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F014);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804F00D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804F1F8() callconv(.c) void {
    if (!abi.enter(0x0804F1F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0804F218);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0804F21C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804F6E8() callconv(.c) void {
    if (!abi.enter(0x0804F6E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0804F718);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F71C);
            rt.r[1] = abi.read32(0x0804F720);
            if (!hw.syncDisplayRegCall(0x0804F705)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F724);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804F70D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F728);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804F715)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0804F734() callconv(.c) void {
    if (!abi.enter(0x0804F734)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0804F74C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F750);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804F749)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804F8F4() callconv(.c) void {
    if (!abi.enter(0x0804F8F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F914);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804F90F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.func_080116F4, 0x0804F91D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804F8FA() callconv(.c) void {
    if (!abi.enter(0x0804F8FA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F914);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804F90F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(proc.func_080116F4, 0x0804F91D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804FCF0() callconv(.c) void {
    if (!abi.enter(0x0804FCF0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0804FD14);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0804FD18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x79, 0x0804FD0F)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08048084() callconv(.c) void {
    if (!abi.enter(0x08048084)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0xB0);
            if (!unit.records.lookupUnitRecordCall(0x08048093)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(20);
            rt.r[4] = abi.read32(0x08048104);
            rt.r[5] = abi.read32(0x08048108);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x61, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!hw.fillTileRectCall(0x080480B7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(16);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x080480D3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            if (!abi.call(state_mod.legacy_wrap.func_08019288, 0x080480DB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5D, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080480FD)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x65, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08048980() callconv(.c) void {
    if (!abi.enter(0x08048980)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x080489A8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080489AC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080489B0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x2A);
            abi.setRegNz(&rt.r[4], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0xA0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0xA0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x4, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(21);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(0x08048A10);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 3));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x5, true);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[0] = abi.read32(0x08048A14);
            abi.setRegNz(&rt.r[5], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!hw.fillTileRectCall(0x080489DD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08048A18);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[1] = abi.read32(0x08048A1C);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!hw.fillTileRectCall(0x080489EF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080489F3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x080489F7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08048A20);
            if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x08048A01)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048A24);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048A09)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_08048B7C() callconv(.c) void {
    if (!abi.enter(0x08048B7C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = abi.read32(0x08048BCC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            if (!abi.call(proc.func_08013770, 0x08048B89)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013744, 0x08048BB7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x79, 0x08048BC1)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048BC7)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_08048BE0() callconv(.c) void {
    if (!abi.enter(0x08048BE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x28, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08048BF8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08048CA0 => continue :blk 4,
                0x08048CF6 => { continue :blk 3; },
                0x08048CD4 => continue :blk 5,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08048CCC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08048CD0);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08048CC3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08048D04);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x22, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0804B460, 0x08048CE5)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            continue :blk 3;
        },
        7 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08048D08);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08048D0C);
            if (!proc.killProcByCallbackCall(0x08048CEF)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048D10);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048CF7)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_08048E94() callconv(.c) void {
    if (!abi.enter(0x08048E94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08048EF4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.func_08013770, 0x08048EA1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013744, 0x08048ECF)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0804B460, 0x08048ED9)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08048EF8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            if (!abi.call(func_080496E4, 0x08048EE7)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048EED)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_08048EFC() callconv(.c) void {
    if (!abi.enter(0x08048EFC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = abi.read32(0x08048F48);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            if (!abi.call(proc.func_08013770, 0x08048F09)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013744, 0x08048F37)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048F41)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804912C() callconv(.c) void {
    if (!abi.enter(0x0804912C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.r[13];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x08049190);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[7] << 5);
            rt.r[2] = abi.read32(0x08049194);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08049198);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.r[1] = abi.read32(0x0804919C);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 2));
            abi.setRegNz(&rt.r[2], 0xFE);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xD0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x080491A0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_12.func_08052230, 0x08049175)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08049500() callconv(.c) void {
    if (!abi.enter(0x08049500)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x08049544);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.r[1] = abi.read32(0x08049548);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.func_08013578, 0x08049521)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804954C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08049550);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.func_080131E0, 0x0804953D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_080497B8() callconv(.c) void {
    if (!abi.enter(0x080497B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[1] = abi.read32(0x08049824);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 5);
            rt.r[2] = abi.read32(0x08049828);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!hw.syncDisplayRegCall(0x080497E7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804982C);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_08049674, 0x080497F5)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x0804982C);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_080496E4, 0x08049803)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08049830);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyPaletteCall(0x0804981B)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_08049758, 0x0804980B)) return;
            continue :blk 5;
        },
        7 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08049A50() callconv(.c) void {
    if (!abi.enter(0x08049A50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.legacy_wrap.func_08038F9C, 0x08049A5B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x08049A8C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        3 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x08049A90);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08049B3C() callconv(.c) void {
    if (!abi.enter(0x08049B3C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.legacy_wrap.func_08038F9C, 0x08049B47)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x08049B5C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        3 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x08049B60);
            rt.r[1] = abi.read8(rt.r[1] +% 0x4);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08049B98);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08049E20() callconv(.c) void {
    if (!abi.enter(0x08049E20)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08049E6C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.func_08013770, 0x08049E2D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013744, 0x08049E5B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc.clearProcSlotCall(0x08049E65)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08049E70() callconv(.c) void {
    if (!abi.enter(0x08049E70)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = abi.read32(0x08049EBC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            if (!abi.call(proc.func_08013770, 0x08049E7D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013744, 0x08049EAB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc.clearProcSlotCall(0x08049EB5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804A400() callconv(.c) void {
    if (!abi.enter(0x0804A400)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0804A440);
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 14);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0804A423)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.r[0] = abi.read32(0x0804A444);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write32(rt.r[5] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xB0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0804A448);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804A44C() callconv(.c) void {
    if (!abi.enter(0x0804A44C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0804A488);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0804A469)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.r[2] = abi.read32(0x0804A48C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0xB0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0804A490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804B3C0() callconv(.c) void {
    if (!abi.enter(0x0804B3C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804B400);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x0804B3D3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0804B404);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0xE8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804B3EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804B408);
            abi.setRegNz(&rt.r[1], 0x7F);
            if (!abi.call(sprite_anim.func_08015824, 0x0804B3FB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804B460() callconv(.c) void {
    if (!abi.enter(0x0804B460)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x0804B484);
            rt.r[4] = abi.read32(0x0804B488);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x0804B473)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x5F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x60);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x0804B481)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            abi.write8(rt.r[6] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804B4AC);
            rt.r[2] = abi.read8(rt.r[1] +% 0x8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x9);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        8 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0804BCAC() callconv(.c) void {
    if (!abi.enter(0x0804BCAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0804BCD0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            rt.r[5] = abi.read32(0x0804BD1C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[1] = abi.read16(rt.r[5] +% 0xA);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6C, 0x0804BCF1)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3C, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6B, 0x0804BCCF)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(0x0804BD20);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0804BD1C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x26);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[5] +% 0xA);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            continue :blk 4;
        },
        8 => {
            abi.fetches(3);
            continue :blk 6;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804BD24() callconv(.c) void {
    if (!abi.enter(0x0804BD24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.r[3] = abi.read32(0x0804BD48);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0804BD88);
            rt.r[1] = abi.read16(rt.r[2] +% 0xC);
            rt.r[0] = abi.read32(0x0804BD8C);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0xC, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x26);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6B, 0x0804BD47)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804BD90);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x26);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6C, 0x0804BD7B)) return;
            continue :blk 6;
        },
        8 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_0804D1A8() callconv(.c) void {
    if (!abi.enter(0x0804D1A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0804D1EC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804D1B5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x0804D1C5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0804D1F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804D1DB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804D998() callconv(.c) void {
    if (!abi.enter(0x0804D998)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0804D9D0);
            rt.r[0] = abi.read32(0x0804D9D4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804D9D8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(state_mod.legacy_wrap.func_080183C0, 0x0804D9B1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D9DC);
            if (!proc.killProcByCallbackCall(0x0804D9B7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D9E0);
            if (!proc.killProcByCallbackCall(0x0804D9BD)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0804D9E4);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0804DAE0() callconv(.c) void {
    if (!abi.enter(0x0804DAE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[1] = abi.read32(0x0804DB54);
            rt.r[7] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0804DB58);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(0x0804DB5C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[0];
            continue :blk 3;
        },
        3 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4D, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(math.func_0807B44C, 0x0804DB2D)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write8(rt.r[5] +% 0x2, @truncate(rt.r[7]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0804DB60() callconv(.c) void {
    if (!abi.enter(0x0804DB60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0804DBA4);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(25);
            rt.r[2] = abi.read32(0x0804DBA8);
            rt.r[3] = abi.read32(0x0804DBAC);
            rt.r[0] = abi.read32(0x0804DBB0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x7A, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0804DBB4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x47, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(func_08043C64, 0x0804DB9F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804E23C() callconv(.c) void {
    if (!abi.enter(0x0804E23C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0804E25C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(state_mod.legacy_wrap.func_0801833C, 0x0804E269)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804E260);
            if (!abi.call(state_mod.legacy_wrap.func_08018400, 0x0804E251)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E284);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804E279)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_0804E288() callconv(.c) void {
    if (!abi.enter(0x0804E288)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[2] = abi.read32(0x0804E2C4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 1);
            abi.write16(rt.r[1] +% 0x2C, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0804E2C8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[3] = abi.read16(rt.r[3] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x0804E304);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[3] = abi.read16(rt.r[3] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804E308);
            rt.r[3] = abi.read32(0x0804E30C);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!hw.drawDispatchCall(0x0804E2FF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804E310() callconv(.c) void {
    if (!abi.enter(0x0804E310)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0804E358);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804E31D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x0804E32B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0804E35C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0xDC);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804E341)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E360);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(sprite_anim.func_08015824, 0x0804E353)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804E520() callconv(.c) void {
    if (!abi.enter(0x0804E520)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6 });
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0804E574);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x50, true);
            rt.cpuAdd(&rt.r[5], rt.r[6], rt.r[5], true);
            rt.r[4] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divUnsigned32Call(0x0804E543)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divUnsigned32Call(0x0804E559)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(7);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804E578);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804E56B)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0804E820() callconv(.c) void {
    if (!abi.enter(0x0804E820)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = abi.read32(0x0804E88C);
            rt.r[3] = abi.read32(0x0804E890);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(26);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x0804E894);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804E898);
            rt.r[3] = abi.read32(0x0804E89C);
            if (!hw.drawDispatchCall(0x0804E86D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804E8A0() callconv(.c) void {
    if (!abi.enter(0x0804E8A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x0804E8E0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x40);
            continue :blk 3;
        },
        3 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x56, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804EDE4() callconv(.c) void {
    if (!abi.enter(0x0804EDE4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x0804EE18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x0804EE1C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[3] +% 0x34, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[5] = abi.read16(rt.r[3] +% 0x38);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = abi.read16(rt.r[0] +% 0x38);
            rt.r[5] = abi.read16(rt.r[0] +% 0x34);
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = abi.read16(rt.r[0] +% 0x34);
            rt.r[5] = abi.read16(rt.r[0] +% 0x38);
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x34, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x0804EE60);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[3] +% 0x36, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[4] = abi.read16(rt.r[3] +% 0x3A);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x36);
            rt.r[3] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[3], true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[5] = abi.read16(rt.r[0] +% 0x3A);
            rt.r[2] = abi.read16(rt.r[0] +% 0x36);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[2], true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x36, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804EF58() callconv(.c) void {
    if (!abi.enter(0x0804EF58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0804EFC0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(41);
            rt.r[0] = abi.read32(0x0804EFC4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(0x0804EFC8);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x7A, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = rt.r[12];
            abi.write16(rt.r[5] +% 0x38, @truncate(rt.r[0]));
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x47, true);
            abi.write16(rt.r[5] +% 0x3A, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804EFCC);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804EFD0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            if (!abi.call(func_0804EDE4, 0x0804EFB1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804EFD4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804EFB9)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804F07C() callconv(.c) void {
    if (!abi.enter(0x0804F07C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0804F0B8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x26);
            rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(func_0804F018, 0x0804F08F)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(func_0804EE80, 0x0804F09D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x33, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x96, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x47, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0804F2C4() callconv(.c) void {
    if (!abi.enter(0x0804F2C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x0804F2F8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x2);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x24);
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F450);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804F43B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804F2FC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0804F300);
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0804F454);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 5;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0804F2E4() callconv(.c) void {
    if (!abi.enter(0x0804F2E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804F2FC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0804F300);
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0804F454);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804F450);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804F43B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x24);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn func_0804F754() callconv(.c) void {
    if (!abi.enter(0x0804F754)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0804F7A4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804F761)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x0804F76F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xF, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0804F7A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 15);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804F795)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804F8AC() callconv(.c) void {
    if (!abi.enter(0x0804F8AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x18;
            rt.r[1] = abi.read32(0x0804F8C4);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x18);
            if (!abi.call(math.func_0807A8A0, 0x0804F8BB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            if (!abi.call(hw.clearPaletteDirtyFlags, 0x0804F8C1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = rt.r[13];
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(proc.func_080115C4, 0x0804F8D9)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x18;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[5], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0804FB38() callconv(.c) void {
    if (!abi.enter(0x0804FB38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0804FB78);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0804FB7C);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0804FB80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(0x0804FB84);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], rt.r[0] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0804FB73)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804FBE4() callconv(.c) void {
    if (!abi.enter(0x0804FBE4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 1));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write32(rt.r[4] +% 0x30, rt.r[1]);
            rt.r[7] = abi.read32(0x0804FC2C);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[5] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0804FC3C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.r[1] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0804FC1B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804FC25)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_0804FDCC() callconv(.c) void {
    if (!abi.enter(0x0804FDCC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804FDE4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804FE2C => continue :blk 3,
                0x0804FE64 => continue :blk 1,
                0x0804FE5C => continue :blk 4,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        3 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804FE58);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x5);
            if (!math.divSigned32Call(0x0804FE3D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804FE70);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804FE65)) return;
            continue :blk 1;
        },
        5 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 15);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 20);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[1], 0x48);
            if (!abi.call(func_0804FC40, 0x0804FE57)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0804FA04() callconv(.c) void { bxRegLegacy(0x0804FA04, 0); }

pub fn func_0804F7FE() callconv(.c) void {
    if (!abi.enter(0x0804F7FE)) return;
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], 0);
    func_0804F800();
}

