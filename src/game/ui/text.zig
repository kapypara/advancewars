//! Lifted text/font renderer (`0x0806E000..0x08071FFF`).

const std = @import("../std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const crt = @import("../crt.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const link = @import("../link.zig");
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
const hud = @import("hud.zig");
const screens = @import("screens.zig");
const legacy_wrap_2 = @import("legacy_wrap_2.zig");
const menus = @import("menus.zig");
const shared = @import("shared.zig");
const legacy_clusters = @import("../legacy_clusters.zig");











pub fn textCreditsScrollStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08070500)) return;
    abi.fetches(3);
    abi.setRegNz(&rt.r[7], rt.r[7] << 7);
    runCreditsScrollTailBody(0);
}

pub fn textCreditsScrollStepBAbi() callconv(.c) void {
    if (!abi.enter(0x08070502)) return;
    runCreditsScrollTailBody(0);
}

pub fn textCreditsScrollStepCAbi() callconv(.c) void {
    if (!abi.enter(0x08070504)) return;
    runCreditsScrollTailBody(1);
}

pub fn textCreditsScrollStepDAbi() callconv(.c) void {
    if (!abi.enter(0x08070506)) return;
    runCreditsScrollStepBody();
}

pub fn textWinOverlayStepAAbi() callconv(.c) void {
    if (!abi.enter(0x080700EE)) return;
    runWinOverlayStepBody(0);
}

pub fn textWinOverlayStepBAbi() callconv(.c) void {
    if (!abi.enter(0x080700FA)) return;
    runWinOverlayStepBody(1);
}

pub fn textNegateStateFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x08070B0C)) return;
    abi.fetches(36);
    abi.setRegNz(&rt.r[1], 0x8);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], 0x2);
    legacy_clusters.negNzcv(0, rt.r[0]);
    rt.r[1] = abi.read8(rt.r[2] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x3);
    legacy_clusters.negNzcv(1, rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
    rt.r[2] = abi.read32(0x08070B54);
    abi.setRegNz(&rt.r[0], 0x20);
    rt.r[1] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
    rt.r[1] = abi.read32(0x08070B58);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
    rt.r[4] = abi.popReg();
    legacy_clusters.popReturnTo(0);
}

pub fn textScrollNoopAAbi() callconv(.c) void {
    if (!abi.enter(0x080703FE)) return;
    runScrollBoundsTailBody(1);
}

pub fn textScrollNoopBAbi() callconv(.c) void {
    if (!abi.enter(0x08070400)) return;
    runScrollBoundsTailBody(2);
}

pub fn textScrollNoopCAbi() callconv(.c) void {
    if (!abi.enter(0x08070402)) return;
    runScrollBoundsTailBody(3);
}

pub fn textScrollNoopDAbi() callconv(.c) void {
    if (!abi.enter(0x08070404)) return;
    runScrollBoundsTailBody(4);
}

pub fn textScrollStepResetAAbi() callconv(.c) void {
    if (!abi.enter(0x08070300)) return;
    runWindowShadowClearBody(1);
}

pub fn textScrollStepResetBAbi() callconv(.c) void {
    if (!abi.enter(0x08070302)) return;
    runWindowShadowClearBody(2);
}

pub fn textScrollStepNoopAbi() callconv(.c) void {
    if (!abi.enter(0x0806EE0A)) return;
    enterCreditsRollSetupBody(34);
}

pub fn textUploadCoPortraitTagsAAbi() callconv(.c) void {
    if (!abi.enter(0x0806E4B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0806E4CF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x0806E57C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[7], 0xE8);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E580);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806E4F3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[6]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(textDivHelperAbi, 0x0806E511)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(32);
            abi.write16(rt.r[4] +% 0x28, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.write16(rt.r[4] +% 0x38, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0806E584);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x3E, @truncate(rt.r[5]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(link.linkFxPushOamAffineAndDmaAbi, 0x0806E54D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[9];
            if (!abi.call(co.coTagTilesMaskedUploadAbi, 0x0806E555)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(co.coObjPaletteBankUploadAbi, 0x0806E55D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[9] +%= rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textUploadCoPortraitTagsBAbi() callconv(.c) void {
    if (!abi.enter(0x0806E588)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0806E59F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = abi.read32(0x0806E668);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[9] = rt.r[1];
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E66C);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806E5B9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[7]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(textDivHelperAbi, 0x0806E5D7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(36);
            abi.write16(rt.r[4] +% 0x28, @truncate(rt.r[0]));
            rt.r[0] = rt.r[10];
            abi.write16(rt.r[4] +% 0x38, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], rt.r[7] << 1);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[7] << 4);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0806E670);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x3E, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(link.linkFxPushOamAffineAndDmaAbi, 0x0806E61B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coTagTilesMaskedUploadAbi, 0x0806E627)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(co.coObjPaletteBankUploadAbi, 0x0806E62F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E674);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806E637)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(textDivHelperAbi, 0x0806E63F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(ui.screens.uiBindActivePanelSlot4EAbi, 0x0806E64D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textUploadCoPortraitTagsCAbi() callconv(.c) void {
    if (!abi.enter(0x0806E678)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0806E68F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x0806E73C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(9);
            rt.r[10] = rt.r[6];
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[7], 0xE8);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E740);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806E6B1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[6]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(textDivHelperAbi, 0x0806E6CF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(32);
            abi.write16(rt.r[4] +% 0x28, @truncate(rt.r[0]));
            rt.r[0] = rt.r[10];
            abi.write16(rt.r[4] +% 0x38, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0806E744);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x3E, @truncate(rt.r[5]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(link.linkFxPushOamAffineAndDmaAbi, 0x0806E70B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[9];
            if (!abi.call(co.coTagTilesMaskedUploadAbi, 0x0806E713)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(co.coObjPaletteBankUploadAbi, 0x0806E71B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[9] +%= rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textDrawDispatchPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0806E7F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0806E814);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0806E84C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 7;
        },
        4 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0806E8A8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0806E818);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0806E848);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x24, rt.r[3]);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            abi.write32(rt.r[4] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806E88B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0806E8AC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textResolveCoMetaLinkSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806E994)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x0806E9C8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0806E9CC);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x0806E9D0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(state.link.getLocalLinkPlayerSlot, 0x0806E9C7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(0x0806E9F0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(campaign.scoring.campaignResolveCoAndMapMetaAbi, 0x0806E9E9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(textDivModCoordsCalcAbi, 0x0806E9ED)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0806EA5C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn textDivModCoordsCalcAbi() callconv(.c) void {
    if (!abi.enter(0x0806EA60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0806EA70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 2;
        },
        3 => {
            abi.fetches(3);
            continue :blk 3;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 5;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 7;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x0806EAA1)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            continue :blk 10;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x15);
            rt.r[3] = abi.read8(rt.r[0] +% 0x16);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            continue :blk 12;
        },
        13 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x16, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x88, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x89, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.divSigned32Call(0x0806EAE5)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8A, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8B, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x15);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[3], true);
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 24;
        },
        24 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textWindowStateHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806EB34)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0806EB98);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x88, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(25);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x89, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[2]));
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x15);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[4] = abi.read32(0x0806EBE4);
            continue :blk 11;
        },
        11 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textModUploadCoTagsAbi() callconv(.c) void {
    if (!abi.enter(0x0806EFC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[10] = rt.r[2];
            rt.r[0] = abi.read32(0x0806F070);
            rt.r[9] = rt.r[0];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[8] = rt.r[0];
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x17);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            if (!math.modSigned32Call(0x0806EFFF)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x17);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            if (!math.modSigned32Call(0x0806F013)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 4;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806F029)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(14);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            abi.setRegNz(&rt.r[0], 0xE8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxPushOamAffineAndDmaAbi, 0x0806F041)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coTagTilesMaskedUploadAbi, 0x0806F04F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(co.coObjPaletteBankUploadAbi, 0x0806F057)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn textDrawTrigBadgeAAbi() callconv(.c) void {
    if (!abi.enter(0x0806F598)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x26);
            rt.r[5] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            abi.setRegNz(&rt.r[5], rt.r[5] << 6);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[9] = rt.r[1];
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F5B9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F5C3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[8] = rt.r[0];
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F5D3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F5DF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F5EB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F5F5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F601)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F60B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806F61F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(24);
            rt.r[3] = abi.read16(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[2] = abi.read32(0x0806F680);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read16(rt.r[7] +% 0x2A);
            rt.r[9] +%= rt.r[3];
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[9] = rt.r[2];
            rt.r[2] = abi.read32(0x0806F684);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806F64B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[7] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806F688);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806F663)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806F68C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn textDrawTrigBadgeBAbi() callconv(.c) void {
    if (!abi.enter(0x0806F690)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[0] << 6);
            abi.setRegNz(&rt.r[5], 0x3);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 6);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[9] = rt.r[2];
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F6B7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806F6C1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[8] = rt.r[0];
            rt.r[3] = rt.r[8];
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F6D1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F6DD)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F6E9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806F6F3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F6FF)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F709)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806F71D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(24);
            rt.r[1] = abi.read16(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(0x0806F784);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[7] +% 0x2A);
            rt.r[9] +%= rt.r[1];
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[9] = rt.r[2];
            rt.r[2] = abi.read32(0x0806F788);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806F749)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x0806F78C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[7] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806F790);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806F777)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textDrawTrigBadgeCAbi() callconv(.c) void {
    if (!abi.enter(0x0806F6C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F6D1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F6DD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F6E9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806F6F3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F6FF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F709)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806F71D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(24);
            rt.r[1] = abi.read16(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(0x0806F784);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[7] +% 0x2A);
            rt.r[9] +%= rt.r[1];
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[9] = rt.r[2];
            rt.r[2] = abi.read32(0x0806F788);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806F749)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x0806F78C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[7] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806F790);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806F777)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxQueueAAbi() callconv(.c) void {
    if (!abi.enter(0x0806F7E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x0806F83C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0806F840);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[6] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x2A);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806F794, 0x0806F833)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[6] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0806F839)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(textAudioCueHelperAbi, 0x0806F861)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            continue :blk 1;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F867)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxQueueBAbi() callconv(.c) void {
    if (!abi.enter(0x0806F880)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x0806F8E0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0806F8E4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x2A);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806F794, 0x0806F8D7)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0806F8DD)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            continue :blk 1;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(textAudioCueHelperAbi, 0x0806F905)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F90B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn textClearPanelAndResetInputAbi() callconv(.c) void {
    if (!abi.enter(0x0806F96C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806F9B4);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806F985)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x0806F9B8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0806F9BC);
            rt.r[1] = abi.read32(0x0806F9C0);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806F9A9)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806FA04);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806F9D1)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FA10);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806F9ED)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(textAllocProcAndClearPanelAbi, 0x0806F9AD)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FA08);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806F9D7)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806FA14);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 14;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(link.linkInputSyncResetAndSpawnAbi, 0x0806F9B1)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FA0C);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806F9DD)) return;
            continue :blk 4;
        },
        14 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            continue :blk 8;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806F9FD)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn textUpdateWindowFlagsAndQueueAbi() callconv(.c) void {
    if (!abi.enter(0x0806FC1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0806FC9C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x25, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.cpuSub(&rt.r[6], 0, rt.r[6], true);
            rt.r[4] = abi.read32(0x0806FCA0);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(link.linkFxWindowFlagSetAbi, 0x0806FC75)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(textUploadCoTagsWrapAbi, 0x0806FCC1)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0806FCA4);
            if (!abi.call(link.linkFxWindowFlagGetAbi, 0x0806FC7B)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(textPlaySfxQueueAAbi, 0x0806FCC5)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806FCA8);
            rt.r[4] = abi.read32(0x0806FCAC);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FC85)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0806FD24);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x25, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x14, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FCB0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FC8D)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0806F10C, 0x0806FCE5)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[4] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FCB4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FC95)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x74, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FCB8);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806FC9B)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            continue :blk 24;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FD28);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0806FD1F)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(3);
            continue :blk 22;
        },
        24 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxCueEAbi() callconv(.c) void {
    if (!abi.enter(0x0806FE58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x48, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0806FEF0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0806FEAC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        9 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x49, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 18;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806FF0B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        17 => {
            abi.fetches(3);
            continue :blk 14;
        },
        18 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn textDialogSfxAllocAndUploadAbi() callconv(.c) void {
    if (!abi.enter(0x08070002)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0807000D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807001F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0807003C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070040);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x08070035)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x08070057)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(link.linkDialogAllocAndClearAbi, 0x0807005D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!sound.playSfxCall(0x66, 0x08070069)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(textUploadCoPortraitTagsCAbi, 0x0807007B)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(textUploadCoPortraitTagsBAbi, 0x08070081)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 7;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn textWinOverlayFillAndKillAAbi() callconv(.c) void {
    if (!abi.enter(0x080700FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070120);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08070124);
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x70);
            rt.r[1] = abi.read32(0x08070134);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807015C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x080701B0);
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0807016F)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080701B4);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x08070187)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x0807019F)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x30, rt.r[6]);
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn textWinOverlayFillAndKillBAbi() callconv(.c) void {
    if (!abi.enter(0x08070100)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070120);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08070124);
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x70);
            rt.r[1] = abi.read32(0x08070134);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 9;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807015C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x080701B0);
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0807016F)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080701B4);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x08070187)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x0807019F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x30, rt.r[6]);
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn textWinOverlayFillAndKillCAbi() callconv(.c) void {
    if (!abi.enter(0x08070106)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08070124);
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x70);
            rt.r[1] = abi.read32(0x08070134);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807015C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x080701B0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0807016F)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080701B4);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x08070187)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x0807019F)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x30, rt.r[6]);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn textCreditsTrigDrawAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x08070508)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.cpuSub(null, rt.r[4], 0x5A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.cosDegCall(0x08070525)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x5A);
            continue :blk 1;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.sinDegCall(0x08070535)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xD);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xF, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 18));
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            rt.cpuAdd(&rt.r[7], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[5] +% 0x3C);
            abi.setRegNz(&rt.r[3], 0x40);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.r[8] = rt.r[3];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[12] = rt.r[3];
            if (!hw.drawDispatchCall(0x08070569)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x5, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080705C0);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0807057D)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(30);
            abi.write32(rt.r[0] +% 0x20, rt.r[5]);
            rt.r[1] = abi.read32(rt.r[5] +% 0x3C);
            abi.write32(rt.r[0] +% 0x3C, rt.r[1]);
            rt.r[1] = abi.read32(0x080705C4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write32(rt.r[5] +% 0x24, rt.r[7]);
            abi.write32(rt.r[5] +% 0x28, rt.r[4]);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080705C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080705B5)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn textStepTrigSpriteAnimAbi() callconv(.c) void {
    if (!abi.enter(0x0807063C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08070649)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0807065B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0807066F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08070681)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807069B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x1B);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x28, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x25);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textModDrawAndClearProcAAbi() callconv(.c) void {
    if (!abi.enter(0x080706B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x080706FC);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], 0xA8);
            rt.cpuSub(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x08070700);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[3];
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080707A0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 11;
        },
        10 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 6;
        },
        12 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn textModDrawAndClearProcBAbi() callconv(.c) void {
    if (!abi.enter(0x08070704)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080707A0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 4;
        },
        4 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn textModDrawAndClearProcCAbi() callconv(.c) void {
    if (!abi.enter(0x08070706)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 3;
        },
        3 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn textModDrawAndClearProcDAbi() callconv(.c) void {
    if (!abi.enter(0x08070708)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 2;
        },
        2 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn textCreditsTrigModDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08070960)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08070989)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x44);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            if (!math.divSigned32Call(0x0807099D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080709A7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080709BB)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            if (!math.divSigned32Call(0x080709CB)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080709D5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x080709EF)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x080709F7)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            rt.r[5] = abi.read32(rt.r[7] +% 0x24);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[3], true);
            rt.r[0] = abi.read32(0x08070A60);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xFF);
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x08070A64);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070A1F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070A37)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[2] = rt.r[9];
            abi.write32(rt.r[7] +% 0x34, rt.r[2]);
            rt.r[0] = abi.read32(0x08070A68);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070A53)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textCreditsTrigDivDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x08071070)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0807107D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            if (!math.divSigned32Call(0x08071087)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08071093)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            if (!math.divSigned32Call(0x0807109F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080710AB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            if (!math.divSigned32Call(0x080710B5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080710C1)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            if (!math.divSigned32Call(0x080710CB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x080710DD)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(rt.r[7] +% 0x24);
            rt.r[2] = abi.read32(rt.r[7] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            abi.setRegNz(&rt.r[2], 0x9E);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(0x08071148);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xA8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(rt.r[7] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!hw.drawDispatchCall(0x0807110D)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0807114C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08071150);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[7] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xE, true);
            abi.write32(rt.r[7] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071154);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071141)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textCreditsTrigDivDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0807118C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0807119D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[6], 0x8);
            rt.cpuSub(&rt.r[1], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x080711B3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080711BF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080711D3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x080711E3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080711ED)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08071207)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x08071223)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08071248);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807123B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textCreditsTrigClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x0807124C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080712E8);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            rt.r[0] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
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
            abi.fetches(17);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x08071297)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 8);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[5] << 8);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!math.cosDegCall(0x080712B7)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.write32(rt.r[4] +% 0x30, rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!math.sinDegCall(0x080712CB)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.write32(rt.r[4] +% 0x34, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080712EC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080712E3)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn textDrawCreditsBadgeBAbi() callconv(.c) void {
    if (!abi.enter(0x08071524)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[1], 18));
            rt.cpuSub(null, rt.r[7], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(34);
            abi.setRegNz(&rt.r[0], 0x96);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read32(0x080715E8);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x49, true);
            rt.r[2] = abi.read32(0x080715EC);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[0] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[0] +% 0x30);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(0x080715F0);
            if (!hw.drawDispatchCall(0x08071583)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x6);
            continue :blk 1;
        },
        3 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[3], 0x97);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[2] +% 0x34);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x080715F0);
            if (!hw.drawDispatchCall(0x080715B1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(22);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[2] +% 0x38);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(0x080715F0);
            if (!hw.drawDispatchCall(0x080715D9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textCreditsPanelTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x08071744)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x89, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x080717B4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x0807178D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x89, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x080717B8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x08071799)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6E, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA5, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080717BC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x080717A3)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 12;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x08071778);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x08071773)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x080717F8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x080717D5)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080717C0);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x080717AD)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08071864);
            rt.cpuSub(null, rt.r[0], 0xD7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807177C);
            abi.setRegNz(&rt.r[0], 0x10);
            continue :blk 20;
        },
        14 => {
            abi.fetches(3);
            continue :blk 12;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0807138C, 0x0807180D)) return;
            continue :blk 12;
        },
        16 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x080717FC);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x080717E1)) return;
            continue :blk 21;
        },
        17 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x080717C4);
            abi.setRegNz(&rt.r[0], 0x40);
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x080717F5)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08071800);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08071158, 0x080717EB)) return;
            continue :blk 25;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08071868);
            if (!proc.killProcByCallbackCall(0x08071841)) return;
            continue :blk 26;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(3);
            continue :blk 12;
        },
        25 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08071804);
            abi.setRegNz(&rt.r[0], 0x30);
            continue :blk 20;
        },
        26 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807186C);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x08071847)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071874);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807185D)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        29 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08071870);
            if (!proc.killProcByCallbackCall(0x0807184D)) return;
            continue :blk 23;
        },
        else => unreachable,
    }
}

pub fn textClearWindowShadowsAbi() callconv(.c) void {
    if (!abi.enter(0x08071878)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x08071897)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(107);
            rt.r[4] = abi.read32(0x08071968);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[10] = rt.r[1];
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[9] = rt.r[1];
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[8] = rt.r[1];
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[7], 0x5);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[5], 0x11);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0807196C);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08071970);
            abi.setRegNz(&rt.r[6], 0x20);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08071974);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x21);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[4]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08071978);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[7]);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[4]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0807197C);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08071980);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08071984);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08071988);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textSpawnAndClearCreditsProcAbi() callconv(.c) void {
    if (!abi.enter(0x08071CE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[4], 0x1B, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071D34);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08071D21)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1B, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x68, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x36, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[2] +% 0x34, rt.r[0]);
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071D14);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08071D07)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071DAC);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08071D41)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08071DB0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            abi.write32(rt.r[2] +% 0x24, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x18);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            continue :blk 6;
        },
        13 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            abi.write32(rt.r[2] +% 0x24, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x18);
            continue :blk 6;
        },
        14 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08071DB4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DB8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DBC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DC0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DC4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DC8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DCC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DD0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071DD4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071DA5)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textDivClearCreditsProcAbi() callconv(.c) void {
    if (!abi.enter(0x08071E80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(42);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x08071F58);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[8] = rt.r[7];
            rt.r[2] = abi.read32(0x08071F5C);
            rt.r[0] = abi.read32(0x08071F60);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & ~rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x19);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x1A);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[7], 0x1E);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[0], 0x56);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xE0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x70, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x32, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[7] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.write16(rt.r[1] +% 0x32, @truncate(rt.r[0]));
            rt.r[7] = rt.r[10];
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[4], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x17, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.cpuSub(&rt.r[4], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x44);
            rt.r[1] +%= rt.r[12];
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            abi.setRegNz(&rt.r[2], 0x89);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA2, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!math.divSigned32Call(0x08071F1B)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071F64);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071F49)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(14);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[6] +% 0x32, @truncate(rt.r[0]));
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x18, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textClearAiOverlayAndFillBgAbi() callconv(.c) void {
    if (!abi.enter(0x08071FEC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x15);
            abi.write32(rt.r[4] +% 0x30, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x4D);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x85);
            abi.write32(rt.r[4] +% 0x38, rt.r[0]);
            rt.r[5] = abi.read32(0x08072090);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x4D);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0807200F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0807201F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0807202F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08072094);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x08072098);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x0807209C);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080720A0);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            if (!hw.fillTileRectCall(0x08072071)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08072075)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08072079)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0807207D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x18);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080720A4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08072089)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textAllocProcAndClearPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0806E748)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x0806E74F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E0);
            if (!proc.allocProcSlotCall(0x0806E755)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x0806E7EC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0806E7E0);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E4);
            if (!proc.allocProcSlotCall(0x0806E767)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x5);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806E7C1)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[7]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E4);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806E7C7)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E8);
            rt.r[14] = 0x0806E775;
            rt.g_ret = 0; proc.procFindSlotByScriptDefAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E775)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1F, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 5));
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            abi.write32(rt.r[1] +% 0x34, rt.r[4]);
            abi.write32(rt.r[1] +% 0x30, rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E8);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806E7CD)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            rt.r[14] = 0x0806E7C1;
            rt.g_ret = 0; link.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7C1)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7F0);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806E7D3)) return;
            continue :blk 23;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x0806E7EC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0806E7E0);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E4);
            rt.r[14] = 0x0806E7C7;
            rt.g_ret = 0; link.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7C7)) return;
            continue :blk 29;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7F4);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806E7D9)) return;
            continue :blk 30;
        },
        24 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; math.callViaR0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 19;
        },
        26 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 33;
        },
        28 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x5);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            continue :blk 8;
        },
        29 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E8);
            rt.r[14] = 0x0806E7CD;
            rt.g_ret = 0; link.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7CD)) return;
            continue :blk 34;
        },
        30 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        31 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 32;
        },
        32 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 35;
        },
        33 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 35;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7F0);
            rt.r[14] = 0x0806E7D3;
            rt.g_ret = 0; link.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7D3)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7F4);
            rt.r[14] = 0x0806E7D9;
            rt.g_ret = 0; link.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7D9)) return;
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxCallbackAAbi() callconv(.c) void {
    if (!abi.enter(0x0806EEBC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0806EEEC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[1] = abi.read32(0x0806EEF0);
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 1;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 4;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806EF2D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            continue :blk 1;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[14] = 0x0806EF2D;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x0806EF2D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; math.callViaR0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 20;
        },
        23 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 27;
        },
        25 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 28;
        },
        27 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxCallbackBAbi() callconv(.c) void {
    if (!abi.enter(0x0806EF38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x0806EF70);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 1));
            rt.r[0] = abi.read32(0x0806EF74);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x9, true);
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806EFBD)) return;
            continue :blk 1;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[14] = 0x0806EFBD;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x0806EFBD)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; math.callViaR0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 21;
        },
        24 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 28;
        },
        26 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 27;
        },
        27 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textRunPanelFlagFlowAAbi() callconv(.c) void {
    if (!abi.enter(0x0806F1A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0806F1FC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!abi.call(textPlaySfxCallbackAAbi, 0x0806F1B7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(textPlaySfxAndUploadTagsAbi, 0x0806F1BB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0806F10C, 0x0806F1BF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0806F200);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(link.linkFxWindowFlagSetAbi, 0x0806F1D5)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x71);
            rt.r[14] = 0x0806F227;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F227)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0806F204);
            if (!abi.call(link.linkFxWindowFlagGetAbi, 0x0806F1DB)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806F208);
            rt.r[4] = abi.read32(0x0806F20C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806F1E5)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806F24C);
            rt.r[1] = abi.read32(0x0806F250);
            rt.r[14] = 0x0806F243;
            rt.g_ret = 0; link.linkFxInvokeViaR6Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F243)) return;
            continue :blk 21;
        },
        15 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x36, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806F28C);
            rt.r[14] = 0x0806F279;
            rt.g_ret = 0; link.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F279)) return;
            continue :blk 22;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F210);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806F1ED)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; math.callViaR0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 13;
        },
        19 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 26;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x0806F247;
            rt.g_ret = 0; textAllocProcAndClearPanelAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F247)) return;
            continue :blk 27;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806F290);
            rt.r[14] = 0x0806F27F;
            rt.g_ret = 0; link.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F27F)) return;
            continue :blk 28;
        },
        23 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F214);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806F1F5)) return;
            continue :blk 29;
        },
        24 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 25;
        },
        25 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 30;
        },
        26 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 30;
        },
        27 => {
            abi.fetches(4);
            rt.r[14] = 0x0806F24B;
            rt.g_ret = 0; link.linkInputSyncResetAndSpawnAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F24B)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806F294);
            rt.r[14] = 0x0806F285;
            rt.g_ret = 0; link.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F285)) return;
            continue :blk 7;
        },
        29 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F1FB)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        31 => {
            abi.fetches(3);
            continue :blk 7;
        },
        32 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn textModDispatchCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0806F2F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[8] = rt.r[1];
            rt.r[1] = abi.read32(0x0806F390);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.modSigned32Call(0x0806F33B)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0806F40C);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[4] +%= rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.modSigned32Call(0x0806F3B9)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(8);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[4] +%= rt.r[8];
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.modSigned32Call(0x0806F373)) return;
            continue :blk 19;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[4] +%= rt.r[8];
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806F3EF;
            rt.g_ret = 0; math.modsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F3EF)) return;
            continue :blk 24;
        },
        16 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 8;
        },
        19 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[9], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        21 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        24 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[9], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[14] = 0x0806F38D;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F38D)) return;
            continue :blk 34;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[14] = 0x0806F39B;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F39B)) return;
            continue :blk 35;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        32 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[14] = 0x0806F409;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F409)) return;
            continue :blk 40;
        },
        33 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[14] = 0x0806F417;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F417)) return;
            continue :blk 26;
        },
        34 => {
            abi.fetches(3);
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 41;
        },
        36 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; math.callViaR0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 31;
        },
        38 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        39 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 44;
        },
        40 => {
            abi.fetches(3);
            continue :blk 26;
        },
        41 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0806F40C);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[4] +%= rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806F3B9;
            rt.g_ret = 0; math.modsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F3B9)) return;
            continue :blk 45;
        },
        42 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 43;
        },
        43 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 46;
        },
        44 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 46;
        },
        45 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 47;
        },
        46 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        47 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 14;
        },
        else => unreachable,
    }
}

pub fn textRunPanelFlagFlowBAbi() callconv(.c) void {
    if (!abi.enter(0x0806F448)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0806F484);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            if (!abi.call(textPlaySfxCallbackAAbi, 0x0806F455)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x0806F488);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(textModDispatchCoreAbi, 0x0806F46B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0806F298, 0x0806F46F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0806F4EC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0806F4F0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806F4F4);
            rt.r[4] = abi.read32(0x0806F4F8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4C3;
            rt.g_ret = 0; link.linkFxInvokeViaR6Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4C3)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            continue :blk 14;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F4FC);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4CB;
            rt.g_ret = 0; link.linkFxInvokeViaR6Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4CB)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x0806F51D;
            rt.g_ret = 0; textAllocProcAndClearPanelAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F51D)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0806F4EC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F500);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4D3;
            rt.g_ret = 0; link.linkFxInvokeViaR6Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4D3)) return;
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.r[14] = 0x0806F521;
            rt.g_ret = 0; link.linkInputSyncResetAndSpawnAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F521)) return;
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; math.callViaR0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 16;
        },
        21 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 27;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806F504);
            rt.r[4] = abi.read32(0x0806F508);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4DD;
            rt.g_ret = 0; link.linkFxInvokeViaR6Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4DD)) return;
            continue :blk 28;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806F534);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x71);
            rt.r[14] = 0x0806F52F;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F52F)) return;
            continue :blk 13;
        },
        25 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 29;
        },
        27 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F50C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4E5;
            rt.g_ret = 0; link.linkFxInvokeViaR6Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4E5)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x66);
            rt.r[14] = 0x0806F4EB;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4EB)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(3);
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn textSpawnPanelWithModAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806FA80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0806FAE0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x25, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[3] = abi.read32(0x0806FAE4);
            abi.setRegNz(&rt.r[6], 0x2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FAF8);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0806FAF5)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FB40);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806FB07)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            continue :blk 18;
        },
        13 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0806FB44);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806FB48);
            rt.r[4] = abi.read32(0x0806FB4C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB1B)) return;
            continue :blk 19;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            rt.r[5] = abi.read32(0x0806FC10);
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(textPlaySfxQueueBAbi, 0x0806FBAF)) return;
            continue :blk 21;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        18 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB50);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB23)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0806FC14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x25, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB54);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB2B)) return;
            continue :blk 27;
        },
        23 => {
            abi.fetches(11);
            rt.r[3] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 15;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0806F298, 0x0806FBCF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806FB58);
            rt.r[4] = abi.read32(0x0806FB5C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB35)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(textModDispatchCoreAbi, 0x0806FB9F)) return;
            continue :blk 24;
        },
        30 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x74, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB60);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB3D)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FC18);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0806FC09)) return;
            continue :blk 18;
        },
        35 => {
            abi.fetches(3);
            continue :blk 18;
        },
        36 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 31;
        },
        else => unreachable,
    }
}

pub fn textDialogTrigAllocAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806FF54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.r[7] = abi.read32(0x08070038);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!abi.call(textPlaySfxCueAAbi, 0x0806FF6B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(textPlaySfxCueEAbi, 0x0806FF83)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(textDrawDualObjAttrAbi, 0x0806FF91)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(textDialogTailStateAbi, 0x0806FF95)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x0806FFA5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!math.sinDegCall(0x0806FFA9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 25));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806FFBB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806FFC5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[8] = rt.r[0];
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806FFD5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806FFE1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806FFED)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806FFF7)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08070003)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0807000D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807001F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0807003C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070040);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x08070035)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x08070057)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(link.linkDialogAllocAndClearAbi, 0x0807005D)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!sound.playSfxCall(0x66, 0x08070069)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(textUploadCoPortraitTagsCAbi, 0x0807007B)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(textUploadCoPortraitTagsBAbi, 0x08070081)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(3);
            continue :blk 20;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryAAbi() callconv(.c) void {
    if (!abi.enter(0x080707B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080707E0);
            rt.r[2] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[5] +% 0x38, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x70);
            rt.r[7] = abi.read32(0x080708C8);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080708CC);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x08070875)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(42);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(0x080708D0);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x080708D4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x080708D8);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 12;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x60);
            rt.r[7] = abi.read32(0x08070850);
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x7C);
            rt.r[7] = abi.read32(0x0807094C);
            continue :blk 14;
        },
        11 => {
            abi.fetches(3);
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070854);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080707FB)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070950);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080708ED)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x1C);
            continue :blk 17;
        },
        16 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 18;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08070954);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 25;
        },
        24 => {
            abi.fetches(29);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x08070958);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807095C);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 12;
        },
        25 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08070858);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x0807085C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08070860);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn textCursorBoundsQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0806EBE8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806EC08);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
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
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0806EC0C);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806EC10);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxConfirmAbi() callconv(.c) void {
    if (!abi.enter(0x0806F1F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F1FB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textAudioCueHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806F7D0)) return;
    abi.fetches(11);
    rt.r[1] = abi.read32(0x0806F7E4);
    rt.r[1] = abi.read32(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] << 2);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x78, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    rt.r[1] = abi.read32(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write32(rt.r[1] +% 0x8, rt.r[0]);
    rt.recompReturn(rt.r[14]); return;
}

pub fn textPlaySfxAudioWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0806F900)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!abi.call(textAudioCueHelperAbi, 0x0806F905)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F90B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textResetLinkInputAAbi() callconv(.c) void {
    if (!abi.enter(0x0806F9F6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806F9FD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textResetLinkInputBAbi() callconv(.c) void {
    if (!abi.enter(0x0806F9F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806F9FD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textOverlayResetTailAbi() callconv(.c) void {
    if (!abi.enter(0x080700E2)) return;
    abi.fetches(4);
    legacy_clusters.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
}

pub fn textClearAiOverlayBufferAbi() callconv(.c) void {
    if (!abi.enter(0x080702EC)) return;
    abi.fetches(8);
    rt.r[1] = abi.read32(0x080702F8);
    abi.setRegNz(&rt.r[0], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.setRegNz(&rt.r[1], 0x0);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn textClearProcNoopStubAbi() callconv(.c) void {
    if (!abi.enter(0x08070600)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textRegisterIrqSpriteSlotDAbi() callconv(.c) void {
    if (!abi.enter(0x08071B24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA0);
            if (!abi.call(link.linkFxSpriteSlotWriteAbi, 0x08071B37)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08071B50);
            if (!abi.call(link.linkFxRegisterIrqHandlerAAbi, 0x08071B3D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x0806E2E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[1] = abi.read16(rt.r[4] +% 0x3A);
            rt.r[2] = abi.read16(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[4] +% 0x3A, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x28);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E318);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E30B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806E0E4, 0x0806E311)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x0806E2E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            rt.r[1] = abi.read16(rt.r[4] +% 0x3A);
            rt.r[2] = abi.read16(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[4] +% 0x3A, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x28);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E318);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E30B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806E0E4, 0x0806E311)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textDivHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806E480)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0806E4B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x32);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xF0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            if (!math.divSigned32Call(0x0806E49B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textStateFlagHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806E8B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0806E8C8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x34, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.write32(rt.r[1] +% 0x34, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            abi.write32(rt.r[1] +% 0x38, rt.r[0]);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn textAllocProcAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806E95C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[2] = abi.read32(0x0806E988);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806E96B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E98C);
            if (!proc.allocProcSlotCall(0x0806E971)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E990);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E985)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxAndUploadTagsAbi() callconv(.c) void {
    if (!abi.enter(0x0806F0CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0806F0E8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[1] = abi.read32(0x0806F108);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(textModUploadCoTagsAbi, 0x0806F103)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(textPlaySfxCallbackBAbi, 0x0806F0E5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn textRunPanelFlowChainAbi() callconv(.c) void {
    if (!abi.enter(0x0806F538)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0806F550);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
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
            if (!abi.call(textRunPanelFlagFlowAAbi, 0x0806F559)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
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
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(textRunPanelFlagFlowBAbi, 0x0806F55F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806FD00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FD28);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0806FD1F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textUpdatePanelAndSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806FD2C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0806FD44);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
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
            if (!abi.call(textUpdateWindowFlagsAndQueueAbi, 0x0806FD4D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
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
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(textSpawnPanelWithModAndSfxAbi, 0x0806FD53)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textCommitPanelFlowAbi() callconv(.c) void {
    if (!abi.enter(0x0806FD58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0806FD6C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(textUpdatePanelAndSpawnAbi, 0x0806FD75)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(textRunPanelFlowChainAbi, 0x0806FD6B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn textKillOverlayAndResetWinAbi() callconv(.c) void {
    if (!abi.enter(0x08070248)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x0807024F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070264);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(textWindowStateHelperAbi, 0x0807025B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070268);
            if (!proc.killProcByCallbackCall(0x08070261)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotEAbi() callconv(.c) void {
    if (!abi.enter(0x08070604)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[7] << 7);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x34);
            rt.r[1] = abi.read32(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[1]);
            rt.cpuSub(null, rt.r[1], 0xF0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070623)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070631)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotFAbi() callconv(.c) void {
    if (!abi.enter(0x08070606)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x34);
            rt.r[1] = abi.read32(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[1]);
            rt.cpuSub(null, rt.r[1], 0xF0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070623)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070631)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotGAbi() callconv(.c) void {
    if (!abi.enter(0x08070608)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x34);
            rt.r[1] = abi.read32(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[1]);
            rt.cpuSub(null, rt.r[1], 0xF0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070623)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070631)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotHAbi() callconv(.c) void {
    if (!abi.enter(0x08070B5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            abi.pushLr();
            rt.r[2] = abi.read32(0x08070B80);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x10, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070B84);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070B7B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn textFadePaletteClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070ED0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(hw.fadePaletteChannels, 0x08070ED9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x08070EDD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070EF8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070EF3)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotIAbi() callconv(.c) void {
    if (!abi.enter(0x08070F98)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.r[1] = abi.read32(0x08070FC8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08070FCC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070FD0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070FC5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textSwitchBgmClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070FD8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xC8);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08070FF5)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071000);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070FFD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotKAbi() callconv(.c) void {
    if (!abi.enter(0x08071A24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08071A60);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08071A64);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08071A68);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08071A6C);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08071A70);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08071A74);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071A5B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn textRegisterIrqSpriteSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x08071A78)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[1] = abi.read32(0x08071AAC);
            rt.r[0] = abi.read32(0x08071AB0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08071AB4);
            rt.r[0] = abi.read32(0x08071AB8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x34);
            if (!abi.call(link.linkFxSpriteSlotWriteAbi, 0x08071AA3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08071ABC);
            if (!abi.call(link.linkFxRegisterIrqHandlerAAbi, 0x08071AA9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textRegisterIrqSpriteSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x08071AC0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08071AF8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], 0x70);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08071AFC);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08071B00);
            rt.r[0] = abi.read32(0x08071B04);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x6C);
            if (!abi.call(link.linkFxSpriteSlotWriteAbi, 0x08071AED)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08071B08);
            if (!abi.call(link.linkFxRegisterIrqHandlerAAbi, 0x08071AF3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textRegisterIrqSpriteSlotCAbi() callconv(.c) void {
    if (!abi.enter(0x08071B0C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08071B40);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            rt.r[0] = abi.read32(0x08071B44);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x08071B48);
            rt.r[0] = abi.read32(0x08071B4C);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA0);
            if (!abi.call(link.linkFxSpriteSlotWriteAbi, 0x08071B37)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08071B50);
            if (!abi.call(link.linkFxRegisterIrqHandlerAAbi, 0x08071B3D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textDrawEntryDirectAbi() callconv(.c) void {
    if (!abi.enter(0x0806E044)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0806E05C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.r[1] = abi.read32(0x0806E090);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x0806E060);
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[2], 0xFD);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[2], rt.r[2], 0xFF, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0806E094);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0806E089)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textSyncInputClearAAbi() callconv(.c) void {
    if (!abi.enter(0x0806E180)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806E1CC);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806E0E4, 0x0806E1A1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806E1D0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E1B9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E1D4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E1C1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x24);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textSyncInputClearBAbi() callconv(.c) void {
    if (!abi.enter(0x0806E1D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0806E228);
            abi.setRegNz(&rt.r[0], 0x26);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xB);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806E0E4, 0x0806E1FD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806E22C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E215)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E230);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E21D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textSyncInputClearCAbi() callconv(.c) void {
    if (!abi.enter(0x0806E24C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0806E2A4);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x38);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806E0E4, 0x0806E279)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806E2A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E295)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E2AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E29D)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textSyncInputClearDAbi() callconv(.c) void {
    if (!abi.enter(0x0806E338)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x3A);
            rt.r[2] = abi.read16(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[4] +% 0x3A, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xA0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806E0E4, 0x0806E371)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806E378);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E363)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E37C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E36B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn textSyncInputClearEAbi() callconv(.c) void {
    if (!abi.enter(0x0806E39C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0806E3F4);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x38);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806E0E4, 0x0806E3C9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806E3F8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E3E5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E3FC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E3ED)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textSyncInputClearFAbi() callconv(.c) void {
    if (!abi.enter(0x0806E41C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0806E474);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x38);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806E0E4, 0x0806E449)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806E478);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E465)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E47C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E46D)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textDrawAndClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x0806E8D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x34);
            rt.r[0] = abi.read32(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x0806E924);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuSub(&rt.r[2], rt.r[2], 0xFF, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806E909)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E928);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E91D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textUploadCoTagsWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0806F074)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x0806F0C4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(3);
            rt.r[5] = abi.read32(0x0806F0C8);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = abi.read32(0x0806F0C4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(textModUploadCoTagsAbi, 0x0806F0B1)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxQueueCAbi() callconv(.c) void {
    if (!abi.enter(0x0806F8FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(textAudioCueHelperAbi, 0x0806F905)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F90B)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x2A);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806F794, 0x0806F8D7)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            continue :blk 0;
        },
        11 => {
            abi.fetches(3);
            continue :blk 4;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0806F8DD)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textPanelStateNoopAbi() callconv(.c) void {
    if (!abi.enter(0x0806F924)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(0x0806F968);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x24);
            abi.write16(rt.r[5] +% 0x26, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn textAllocPanelAndPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806FA18)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FA74);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806FA31)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0806FA3D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(textAllocProcAndClearPanelAbi, 0x0806FA41)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FA7C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806FA5F)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(link.linkInputSyncResetAndSpawnAbi, 0x0806FA45)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806FA78);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806FA6F)) return;
            continue :blk 7;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806FA78);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textInvokeR6ClearPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0806FB00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FB40);
            if (!abi.call(link.linkFxPanelClearSlotAbi, 0x0806FB07)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0806FB44);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806FB48);
            rt.r[4] = abi.read32(0x0806FB4C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB1B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB50);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB23)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB54);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB2B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806FB58);
            rt.r[4] = abi.read32(0x0806FB5C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB35)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB60);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxInvokeViaR6Abi, 0x0806FB3D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textDrawDualObjAttrAbi() callconv(.c) void {
    if (!abi.enter(0x0806FD78)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x0806FDDC);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x10, true);
            if (!abi.call(link.linkObjAttrDrawDispatchAAbi, 0x0806FDAB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1F, true);
            if (!abi.call(link.linkObjAttrDrawDispatchBAbi, 0x0806FDD7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxCueAAbi() callconv(.c) void {
    if (!abi.enter(0x0806FDE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = abi.read32(0x0806FE0C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[1] = abi.read32(0x0806FE10);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[5] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[5], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 3;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x6);
            continue :blk 13;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 7;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x64, 0x0806FE4D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(3);
            continue :blk 3;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxCueBAbi() callconv(.c) void {
    if (!abi.enter(0x0806FDE6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[1] = abi.read32(0x0806FE10);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[5] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[5], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 2;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x6);
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 6;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x64, 0x0806FE4D)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(3);
            continue :blk 2;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxCueCAbi() callconv(.c) void {
    if (!abi.enter(0x0806FE08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 3;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x64, 0x0806FE4D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn textPlaySfxCueDAbi() callconv(.c) void {
    if (!abi.enter(0x0806FE12)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 4;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x64, 0x0806FE4D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn textDialogTailStateAbi() callconv(.c) void {
    if (!abi.enter(0x0806FF10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[5] = abi.read32(0x0806FF50);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textFlushShadowPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x08070094)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x080700E8);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(31);
            rt.r[3] = abi.read32(0x080700EC);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 10);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xA4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x080700F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x080700F4);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080700F8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(hw.flushShadowPalette, 0x080700E1)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[2], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4 });
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textCommitPanelAndFlushPalAbi() callconv(.c) void {
    if (!abi.enter(0x080701B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(textFlushShadowPaletteAbi, 0x080701BF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080701E4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080701E8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(textCommitPanelFlowAbi, 0x080701E3)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(textDialogTrigAllocAndDrawAbi, 0x080701F1)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(textWinOverlayFillAndKillAAbi, 0x080701F5)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textClearDialogOverlayAndKillAbi() callconv(.c) void {
    if (!abi.enter(0x080701F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x0807020C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x08070217)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0807020B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            if (!abi.call(link.linkDialogAllocAndClearAbi, 0x0807021F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0806E94C, 0x08070223)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08070227)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08070244);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x0807023D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textDivAndClearProcSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08070370)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x08070385)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], 0x10, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080703A8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x10);
            continue :blk 2;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080703AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080703A1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotCAbi() callconv(.c) void {
    if (!abi.enter(0x0807042C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x08070478);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(0x0807047C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08070480);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08070484);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08070488);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x30, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x34, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807048C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807046B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn textDivDrawAndClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070490)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x080704A7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08070500);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x080704CD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.r[0] = abi.read32(rt.r[0] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0xF0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070504);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080704EB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.r[0] = abi.read32(rt.r[0] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070504);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080704FB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textDrawDispatchClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x080705CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08070604);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x080705EF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x34);
            rt.r[1] = abi.read32(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[1]);
            rt.cpuSub(null, rt.r[1], 0xF0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070623)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070631)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotDAbi() callconv(.c) void {
    if (!abi.enter(0x08070602)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[7] << 7);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x34);
            rt.r[1] = abi.read32(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[1]);
            rt.cpuSub(null, rt.r[1], 0xF0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070623)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070631)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn textModDrawAndClearProcEAbi() callconv(.c) void {
    if (!abi.enter(0x0807070E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryBAbi() callconv(.c) void {
    if (!abi.enter(0x08070804)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08070858);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x0807085C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08070860);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070854);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080707FB)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x1C);
            continue :blk 0;
        },
        8 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryCAbi() callconv(.c) void {
    if (!abi.enter(0x08070806)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08070858);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x0807085C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08070860);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070854);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080707FB)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x1C);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryDAbi() callconv(.c) void {
    if (!abi.enter(0x08070808)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08070858);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x0807085C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08070860);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070854);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080707FB)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x1C);
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryEAbi() callconv(.c) void {
    if (!abi.enter(0x0807080A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08070858);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x0807085C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08070860);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070854);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080707FB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x1C);
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryFAbi() callconv(.c) void {
    if (!abi.enter(0x0807080E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08070858);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x0807085C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08070860);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070854);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080707FB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x1C);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryGAbi() callconv(.c) void {
    if (!abi.enter(0x08070900)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08070954);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(29);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x08070958);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807095C);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070950);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080708ED)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryHAbi() callconv(.c) void {
    if (!abi.enter(0x08070906)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(29);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x08070958);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807095C);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070950);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080708ED)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08070954);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryIAbi() callconv(.c) void {
    if (!abi.enter(0x08070908)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(29);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x08070958);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807095C);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070950);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080708ED)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08070954);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textSpawnProcEntryJAbi() callconv(.c) void {
    if (!abi.enter(0x0807090A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x08070958);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807095C);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070950);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080708ED)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08070954);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn textDrawBadgeClearProcAAbi() callconv(.c) void {
    if (!abi.enter(0x08070A0A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x08070A64);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070A1F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070A37)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(8);
            rt.r[2] = rt.r[9];
            abi.write32(rt.r[7] +% 0x34, rt.r[2]);
            rt.r[0] = abi.read32(0x08070A68);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070A53)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn textModDrawBadgeClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070A6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070A79)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(28);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x34);
            rt.r[2] = abi.read32(rt.r[7] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            rt.r[4] = abi.read32(rt.r[7] +% 0x24);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x24, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x08070AE8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070AAD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070AC5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0xF0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070AEC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070AD3)) return;
            continue :blk 4;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070AEC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070AE1)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textSpawnAndClearProcSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08070B88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x08070BD8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x34);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08070BDC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08070BE0);
            rt.r[1] = abi.read32(rt.r[3] +% 0x38);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070BE4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08070BBF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070BE8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070BD3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textBgAffineSpawnProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070F0C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(32);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x14;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x30);
            rt.r[0] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x30, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[2] = rt.r[13];
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0x78);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            abi.write16(rt.r[2] +% 0xC, @truncate(rt.r[1]));
            rt.r[0] = rt.r[13];
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08070F70);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(bios.bgAffineSetAbi, 0x08070F49)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070F74);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08070F61)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textDrawBadgeClearProcBAbi() callconv(.c) void {
    if (!abi.enter(0x08071108)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!hw.drawDispatchCall(0x0807110D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0807114C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08071150);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[7] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xE, true);
            abi.write32(rt.r[7] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071154);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071141)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textDrawBadgeClearProcCAbi() callconv(.c) void {
    if (!abi.enter(0x080712F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(31);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x30);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.r[2] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write32(rt.r[4] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            abi.setRegNz(&rt.r[2], 0x9E);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(0x08071348);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xA8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0807132B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807134C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071341)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn textDrawCreditsBadgeAAbi() callconv(.c) void {
    if (!abi.enter(0x0807145C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(rt.r[3] +% 0x30);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x080714B8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            rt.r[2] = abi.read32(0x080714BC);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x080714C0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x080714B1)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(14);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x34);
            rt.r[0] = abi.read32(rt.r[3] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x34, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[3] +% 0x30);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[3] +% 0x30, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[3] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x28, rt.r[0]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textClearProcSlotJAbi() callconv(.c) void {
    if (!abi.enter(0x0807198C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08071A10);
            rt.r[4] = abi.read32(rt.r[5] +% 0x24);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = abi.read32(0x08071A14);
            rt.r[1] = abi.read32(rt.r[5] +% 0x28);
            rt.r[3] = abi.read32(rt.r[5] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08071A18);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08071A1C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(0x080719B4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x080719B8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x28);
            rt.r[2] = abi.read32(rt.r[5] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080719BC);
            rt.r[3] = abi.read32(rt.r[5] +% 0x24);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x080719C0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x34);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08071A20);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071A0B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textRegisterIrqHandlerBAbi() callconv(.c) void {
    if (!abi.enter(0x08071E14)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08071E64);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.r[1] = abi.read32(0x08071E68);
            abi.write32(rt.r[0] +% 0x4, rt.r[1]);
            rt.r[4] = abi.read32(0x08071E6C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[3], 0x9F);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(link.linkFxRegisterIrqHandlerBAbi, 0x08071E3F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x08071E70);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08071E74);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08071E78);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08071E7C);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x1B);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn textForwardActionHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806F426)) return;
    abi.fetches(3);
    rt.updateNz(rt.r[0]);
    ui.legacy_wrap_2.func_0806F428();
}

pub fn textEnableDisplayMode42Abi() callconv(.c) void {
    if (!abi.enter(0x080702FA)) return;
    abi.fetches(3);
    abi.setRegNz(&rt.r[3], 0);
    hw.enableDisplayModePhase42Abi();
}

pub fn textModDispatchEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0806F2F4)) return;
    abi.fetches(4);
    abi.write32(rt.r[13] +% 0x230, rt.r[1]);
    abi.setRegNz(&rt.r[3], 0);
    textModDispatchCoreAbi();
}



fn runCreditsScrollStepBody() void {
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    textCreditsTrigDrawAndClearAbi();
}

fn runCreditsScrollTailBody(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], rt.r[0]);
    }
    abi.fetches(3);
    rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
    runCreditsScrollStepBody();
}

fn runWinOverlayStepBody(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(8);
        abi.setRegNz(&rt.r[0], rt.r[0] << 12);
        legacy_clusters.stmRegs(0, &.{ 2, 5, 7 });
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[2], rt.r[6] << 14);
        abi.setRegNz(&rt.r[0], rt.r[0]);
        abi.setRegNz(&rt.r[6], rt.r[7] << 14);
    }
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], rt.r[0]);
    textWinOverlayFillAndKillAAbi();
}

fn runScrollBoundsTailBody(start_block: u32) void {
    blk: switch (start_block) {
        1 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x4, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x10);
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.retLr();
        },
        else => unreachable,
    }
}

fn runWindowShadowClearBody(start_block: u32) void {
    if (start_block == 1) {
        abi.fetches(3);
        if (!abi.call(hw.clearWindowShadows, 0x08070305)) return;
    }
    abi.fetches(3);
    abi.fetches(50);
    rt.r[2] = abi.read32(0x08070364);
    abi.setRegNz(&rt.r[0], 0x3F);
    rt.r[1] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x80);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x2);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x4);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x8);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], 0x2);
    legacy_clusters.negNzcv(0, rt.r[0]);
    rt.r[1] = abi.read8(rt.r[2] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x3);
    legacy_clusters.negNzcv(1, rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08070368);
    abi.setRegNz(&rt.r[0], 0x20);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x0807036C);
    abi.setRegNz(&rt.r[0], 0x21);
    legacy_clusters.negNzcv(0, rt.r[0]);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
    abi.setRegNz(&rt.r[0], 0x42);
    abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
    rt.r[4] = abi.popReg();
    legacy_clusters.popReturnTo(0);
}

fn enterCreditsRollSetupBody(start_block: u32) void {
    blk: switch (start_block) {
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyPaletteCall(0x0806EE11)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            rt.r[6] = abi.read8(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0806EE21)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[5] = abi.read32(0x0806EEB8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            if (!abi.call(textUploadCoPortraitTagsAAbi, 0x0806EE37)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

