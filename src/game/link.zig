//! Lifted Link Cable, CO Cutscenes & Post-AI UI (`0x08069749..0x0806DFFF`).

const rt = @import("runtime");
const legacy_clusters = @import("legacy_clusters.zig");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const battle = @import("battle.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const co = @import("co.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hw = @import("hw.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const menu = @import("menu.zig");
const proc = @import("proc.zig");
const save_flash = @import("save_flash.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const state = @import("state.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const unit = @import("unit.zig");










pub fn linkSioIndirectDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x08069FB4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[0] = abi.read8(rt.r[5] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(hw.resetSioRegistersAbi, 0x08069FF5)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(12);
            abi.write32(rt.r[5] +% 0x20, rt.r[6]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xF, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xF0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x08069FF8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[7] << 24);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0806A01C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0806A044 => continue :blk 10,
                0x0806A04E => continue :blk 11,
                0x0806A054 => continue :blk 12,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        9 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            abi.setRegNz(&rt.r[2], 0x7F);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.write8(rt.r[5] +% 0x18, @truncate(rt.r[0]));
            continue :blk 13;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], rt.r[3] << 3);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 24));
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[3] << 3);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn linkFxCursorOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x0806A7EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x0806A85C);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0806A819)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7D, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0806A860);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806A835)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x28);
            if (!abi.call(linkFxSpriteDrawDispatchAbi, 0x0806A847)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x42, true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x0806A871;
            rt.g_ret = 0; proc.bg2OffsetShadowSetAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806A871)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806A88C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806A887;
            rt.g_ret = 0; proc.procSlotFlagsClearBit1Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806A887)) return;
            continue :blk 8;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 14;
        },
        14 => {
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
            continue :blk 12;
        },
        15 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
        },
        17 => {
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
            continue :blk 18;
        },
        18 => {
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
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxOrbitProcSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806ABA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806AC38);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x0806ABBD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!math.cosDegCall(0x0806ABD3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0806AC3C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!math.sinDegCall(0x0806ABF3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0806AC3C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x0806AC11)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x2D);
            rt.r[8] +%= rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806AC40);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x0806AC2F)) return;
            continue :blk 13;
        },
        13 => {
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

pub fn linkFxKillAndAllocSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806AC44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x0806AC8C);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[5] = abi.read32(0x0806AC90);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!proc.allocProcSlotCall(0x0806AC57)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806AC94);
            if (!proc.allocProcSlotCall(0x0806AC69)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806AC98);
            rt.r[14] = 0x0806AC77;
            rt.g_ret = 0; proc.procKillByScriptDefAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AC77)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AC7D;
            rt.g_ret = 0; proc.procKillByScriptDefAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AC7D)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[14] = 0x0806AC85;
            rt.g_ret = 0; proc.procSpawnChildAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AC85)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxTriggerCosTransformAbi() callconv(.c) void {
    if (!abi.enter(0x0806B0AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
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
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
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
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.r[2] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x48, true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            if (!abi.call(linkFxCosTransformDrawAbi, 0x0806B10B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0806B114);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.r[2] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x48, true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[14] = 0x0806B10B;
            rt.g_ret = 0; linkFxCosTransformDrawAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806B10B)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 15;
        },
        15 => {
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
            continue :blk 13;
        },
        16 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        18 => {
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
            continue :blk 19;
        },
        19 => {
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
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxPanelAdvanceStepAbi() callconv(.c) void {
    if (!abi.enter(0x0806B13C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0806B15C);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x44, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B175)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B160);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806B159)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B189)) return;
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
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x0806B199)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B1A3)) return;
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B1B5)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x0806B1C3)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806B1D5)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[6] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[6] +% 0x28);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x58, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B210);
            rt.r[6] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[3], rt.r[6] << 18);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0806B1F5)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B214);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806B205)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn linkFxPanelProcSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806B2EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x10;
            rt.r[5] = abi.read32(0x0806B398);
            rt.r[4] = abi.read32(0x0806B39C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806B311)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0xC);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            rt.r[2] = rt.r[13] +% 0x4;
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5, true);
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806B32D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(16);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x14);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x7, true);
            rt.r[3] = rt.r[13] +% 0x8;
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806B349)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9, true);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xA, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xB, true);
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806B367)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x24);
            rt.r[1] = rt.r[13] +% 0xC;
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xD, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xE, true);
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806B383)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[13];
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0806B3A4);
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0806B400);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0806B3B1)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xE, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(34);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0806B404);
            abi.setRegNz(&rt.r[2], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.write32(rt.r[3] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.write32(rt.r[3] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            abi.write16(rt.r[3] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806B408);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 12;
        },
        14 => {
            abi.fetches(6);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxPlaySignedSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806BC6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x7E);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x7F);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(sound.playSignedSfxAbi, 0x0806BCA1)) return;
            continue :blk 4;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0806BCD8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0x30);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0806BCDC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 11;
        },
        10 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0806BD14);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0806BD18);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxDivAndPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806BE2C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[4] +% 0x34);
            rt.r[0] = abi.read32(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x30, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x30, rt.r[2]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divSigned32Call(0x0806BE6D)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            continue :blk 4;
        },
        7 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x48, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x79);
            rt.r[14] = 0x0806BE7F;
            rt.g_ret = 0; sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806BE7F)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 15;
        },
        15 => {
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
            continue :blk 12;
        },
        16 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 21;
        },
        18 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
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
            continue :blk 20;
        },
        20 => {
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
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxSpawnChildAndCheckTeamAbi() callconv(.c) void {
    if (!abi.enter(0x0806C21C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x0806C250);
            rt.r[4] = abi.read32(0x0806C254);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(linkFxSlotStateCheckAbi, 0x0806C22B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuSub(null, rt.r[4], 0x2, true);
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
            abi.fetches(4);
            if (!abi.call(campaign.flow.isPlayerTeamAlive, 0x0806C235)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.r[14] = 0x0806C23D;
            rt.g_ret = 0; linkFxActiveMaskQueryAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806C23D)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C258);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[14] = 0x0806C249;
            rt.g_ret = 0; proc.procSpawnChildAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806C249)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxSpawnDamageBurstDivAbi() callconv(.c) void {
    if (!abi.enter(0x0806C430)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[4] = abi.read32(0x0806C45C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x0806C441)) return;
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
            abi.setRegNz(&rt.r[5], 0x10);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x0806C44F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divSigned32Call(0x0806C457)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 4;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x3, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x0806C487;
            rt.g_ret = 0; battle.scene_ui.battleAnimSpawnDamageBurstProcAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x0806C487)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 17;
        },
        17 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 14;
        },
        18 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxDrawOverlayAndSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806C6D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0806C6E8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0806C778);
            rt.r[3] = abi.read32(0x0806C77C);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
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
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x66);
            if (!hw.drawDispatchCall(0x0806C6FF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806C70F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0806C780);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 18);
            rt.r[0] = abi.read32(0x0806C784);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x7E);
            rt.r[14] = 0x0806C72D;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806C72D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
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
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0806C780);
            rt.r[0] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[3], rt.r[3] << 18);
            rt.r[0] = abi.read32(0x0806C784);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[1], 0x7E);
            rt.r[14] = 0x0806C74B;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806C74B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x0806C780);
            rt.r[0] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[3], rt.r[3] << 18);
            rt.r[0] = abi.read32(0x0806C784);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x1B);
            abi.setRegNz(&rt.r[1], 0x7E);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806C763;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806C763)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x0806C788);
            abi.setRegNz(&rt.r[0], 0x2A);
            abi.setRegNz(&rt.r[1], 0x7E);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806C76F;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806C76F)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkRot3dTransformProjAbi() callconv(.c) void {
    if (!abi.enter(0x0806CF9C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x30;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[5] = rt.r[13];
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(166);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x10);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x10, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x14, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x20);
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x18, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x20);
            rt.r[1] = abi.read32(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x1C, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x20);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0xC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x18);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            rt.r[1] = abi.read32(rt.r[3] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x20);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            rt.r[1] = abi.read32(rt.r[3] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[13], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(linkRot3dProjectVertexAbi, 0x0806D105)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[13] +%= 0x30;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkRot3dMatrixMulAbi() callconv(.c) void {
    if (!abi.enter(0x0806D2A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(46);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.r[4] = abi.read32(rt.r[13] +% 0x34);
            rt.r[5] = abi.read32(rt.r[13] +% 0x38);
            rt.r[6] = abi.read32(rt.r[13] +% 0x3C);
            rt.r[7] = abi.read32(rt.r[13] +% 0x40);
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.write32(rt.r[13] +% 0x10, rt.r[4]);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.r[10] = rt.r[5];
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[8] = rt.r[0];
            rt.r[4] = abi.read32(0x0806D37C);
            rt.r[7] = abi.read32(0x0806D380);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0806D384);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[6], rt.r[6] >> 4);
            rt.r[9] = rt.r[6];
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[6], rt.r[6] >> 4);
            rt.r[8] = rt.r[6];
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806D388);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x2);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            legacy_clusters.stmRegs(3, &.{ 0 });
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x18, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0806D384);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x2, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x3);
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(35);
            rt.r[7] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.r[7] = rt.r[12];
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.write16(rt.r[7] +% 0x8, @truncate(rt.r[1]));
            rt.r[6] = rt.r[13];
            rt.r[6] = abi.read16(rt.r[6] +% 0x8);
            abi.write16(rt.r[7] +% 0x10, @truncate(rt.r[6]));
            rt.r[7] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[7] +% 0xC);
            rt.r[7] = rt.r[12];
            abi.write16(rt.r[7] +% 0x18, @truncate(rt.r[0]));
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.write16(rt.r[7] +% 0x20, @truncate(rt.r[1]));
            rt.r[6] = rt.r[10];
            abi.write16(rt.r[7] +% 0x28, @truncate(rt.r[6]));
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read32(0x0806D38C);
            abi.write32(rt.r[0] +% 0x0, rt.r[7]);
            rt.r[1] = rt.r[8];
            rt.r[6] = abi.read32(0x0806D390);
            abi.write32(rt.r[6] +% 0x0, rt.r[1]);
            rt.r[13] +%= 0x14;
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

pub fn linkRot3dBuildXyzAndProjAbi() callconv(.c) void {
    if (!abi.enter(0x0806D394)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x90;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(math.buildRotXMat3Q12Abi, 0x0806D3AB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[6] = rt.r[13] +% 0x30;
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(math.buildRotYMat3Q12Abi, 0x0806D3B9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[4] = rt.r[13] +% 0x60;
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(math.buildRotZMat3Q12Abi, 0x0806D3C7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(linkRot3dTransformProjAbi, 0x0806D3D1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(linkRot3dTransformProjAbi, 0x0806D3DB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(0x0806D404);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x7);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(math.mulMat3Vec3Q12Abi, 0x0806D3F1)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x18, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x18, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[13] +%= 0x90;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkRot3dBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0806D5C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[3] = abi.read32(0x0806D61C);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0806D620);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            legacy_clusters.ldmRegs(0, &.{ 2, 4, 5 });
            legacy_clusters.stmRegs(1, &.{ 2, 4, 5 });
            legacy_clusters.ldmRegs(0, &.{ 2, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 4 });
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0806D620);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            legacy_clusters.ldmRegs(0, &.{ 2, 4, 5 });
            legacy_clusters.stmRegs(1, &.{ 2, 4, 5 });
            legacy_clusters.ldmRegs(0, &.{ 2, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 4 });
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0806D620);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            legacy_clusters.ldmRegs(0, &.{ 2, 5 });
            legacy_clusters.stmRegs(1, &.{ 2, 5 });
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkInputSyncResetAndSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806DCBC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[5], 0x54);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0806DDA8);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806DDAC);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806DCE9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(63);
            rt.r[12] = rt.r[0];
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x28, @truncate(rt.r[6]));
            abi.write16(rt.r[2] +% 0x38, @truncate(rt.r[5]));
            rt.r[6] +%= rt.r[10];
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806DDB0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = rt.r[12];
            abi.write16(rt.r[1] +% 0x3E, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806DDB4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806DDB8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x88, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806DDBC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = rt.r[12];
            abi.write32(rt.r[3] +% 0x4C, rt.r[0]);
            rt.r[0] = abi.read32(0x0806DDC0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0806DDA8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[1] +% 0x70);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x68);
            rt.r[2] = abi.read8(rt.r[0] +% 0x16);
            rt.r[3] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0806DD97)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806DD9B)) return;
            continue :blk 7;
        },
        7 => {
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

pub fn linkCameraStepAndPreviewAbi() callconv(.c) void {
    if (!abi.enter(0x08069938)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[6], 0x0);
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x08069943)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.stepPlayerDpadCursor, 0x08069947)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x0806994B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x08069951)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08069994);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[3] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08069998);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0806999C);
            rt.r[0] = abi.read32(0x080699A0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[14] = 0x08069977;
            rt.g_ret = 0; ui.legacy_wrap_2.func_080220F8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069977)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[14] = 0x08069AE3;
            rt.g_ret = 0; ui.menus.enableBattleInfoOverlay();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AE3)) return;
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
            abi.fetches(4);
            rt.r[14] = 0x0806997B;
            rt.g_ret = 0; proc.winBoxStyleInitAAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806997B)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(3);
            continue :blk 9;
        },
        13 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x08069AF0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x08069AF4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x08069AE9;
            rt.g_ret = 0; battle.damage.attachBattlePreviewModeProc();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AE9)) return;
            continue :blk 20;
        },
        15 => {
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
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.r[14] = 0x0806997F;
            rt.g_ret = 0; proc.bg0OffsetShadowSetAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806997F)) return;
            continue :blk 25;
        },
        18 => {
            abi.fetches(3);
            continue :blk 9;
        },
        19 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08069AF8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08069AFC);
            rt.r[2] = abi.read32(0x08069B00);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 16;
        },
        23 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 30;
        },
        25 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080699A4);
            rt.r[0] = abi.read32(0x080699A8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x080699AC);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            continue :blk 20;
        },
        26 => {
            abi.fetches(7);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[2], rt.r[0], true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        28 => {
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
            continue :blk 29;
        },
        29 => {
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
            continue :blk 33;
        },
        30 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 33;
        },
        31 => {
            abi.fetches(7);
            rt.r[3] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[2], rt.r[0], true);
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08069B04);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[14] = 0x08069A1D;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A1D)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        34 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08069B08);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] << 29);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.r[14] = 0x08069A2F;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A2F)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08069B0C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] << 26);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[14] = 0x08069A41;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A41)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08069B10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[14] = 0x08069A51;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A51)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08069B14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0xB);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[14] = 0x08069A5F;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A5F)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x08069B18);
            rt.r[0] = abi.read8(rt.r[5] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] << 29);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069A75;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A75)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[5] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[1] << 26);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069A85;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A85)) return;
            continue :blk 43;
        },
        42 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x08069B18);
            rt.r[1] = abi.read8(rt.r[6] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[1] << 29);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069AB5;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AB5)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 6);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069A93;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A93)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[6] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] << 26);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069AC5;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AC5)) return;
            continue :blk 46;
        },
        45 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[5] +% 0xB);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069A9F;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A9F)) return;
            continue :blk 40;
        },
        46 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[6] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 6);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069AD3;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AD3)) return;
            continue :blk 47;
        },
        47 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[6] +% 0xB);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069ADF;
            rt.g_ret = 0; proc.fadeStubNoopAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069ADF)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn linkSioHandshakeResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A088)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0xE0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0xE1);
            abi.write8(rt.r[3] +% 0x18, @truncate(rt.r[0]));
            abi.write32(rt.r[3] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 13);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(linkSioRegsResetPrimaryAbi, 0x0806A10D)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE8, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[5] = abi.read8(rt.r[3] +% 0x1E);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[1] = abi.read32(0x0806A110);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE7, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[5] = abi.read8(rt.r[3] +% 0x1E);
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[1] = abi.read32(0x0806A15C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[3] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x18, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[3] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xAC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAD, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 5);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[14] = 0x0806A167;
            rt.g_ret = 0; hw.resetSioRegistersAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 22; }
            if (!rt.recompCalled(0x0806A167)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[3] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xE9, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(3);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x71);
            continue :blk 9;
        },
        24 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[3] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xAE, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAF, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            continue :blk 21;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[14] = 0x0806A10D;
            rt.g_ret = 0; linkSioRegsResetPrimaryAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 22; }
            if (!rt.recompCalled(0x0806A10D)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(3);
            continue :blk 9;
        },
        30 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 22; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 31;
        },
        31 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 22; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 28;
        },
        32 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 36;
        },
        34 => {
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
            continue :blk 35;
        },
        35 => {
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
            continue :blk 37;
        },
        36 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxDrawBoxAndBgShadowAbi() callconv(.c) void {
    if (!abi.enter(0x0806A6BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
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
            abi.fetches(23);
            rt.r[0] = abi.read32(0x0806A788);
            rt.r[9] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[9];
            rt.r[0] = abi.read32(rt.r[7] +% 0x24);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            rt.r[2] = abi.read32(rt.r[7] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0806A707)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7D, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0806A78C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806A723)) return;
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0806A790);
            rt.r[0] = abi.read32(0x0806A794);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[3], rt.r[3] << 13);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x11);
            rt.r[14] = 0x0806A747;
            rt.g_ret = 0; proc.fadeWindowRangeConfigAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A747)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[3], rt.r[3] << 13);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0xC);
            rt.r[14] = 0x0806A759;
            rt.g_ret = 0; proc.fadeWindowRangeConfigAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A759)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x28);
            rt.r[14] = 0x0806A773;
            rt.g_ret = 0; linkFxSpriteDrawDispatchAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A773)) return;
            continue :blk 15;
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
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.r[14] = 0x0806A75D;
            rt.g_ret = 0; proc.bg2OffsetShadowSetAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A75D)) return;
            continue :blk 7;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 11;
        },
        16 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 17;
        },
        17 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 13;
        },
        18 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxCosTransformDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806A988)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[10] = rt.r[3];
            rt.r[6] = abi.read32(rt.r[13] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuSub(&rt.r[4], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806A9AB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            rt.r[8] = rt.r[0];
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806A9B9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[7], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806A9DC);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 20);
            continue :blk 7;
        },
        5 => {
            abi.fetches(13);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806A9FC);
            abi.setRegNz(&rt.r[3], rt.r[6] << 18);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806A9FB;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A9FB)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806AA9C);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 18);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AA19;
            rt.g_ret = 0; math.cosDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA19)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 13;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806AA23;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA23)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AA2F;
            rt.g_ret = 0; math.sinDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA2F)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 12;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806AA3B;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA3B)) return;
            continue :blk 23;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AA47;
            rt.g_ret = 0; math.sinDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA47)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806AA51;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA51)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AA5D;
            rt.g_ret = 0; math.cosDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA5D)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806AA67;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA67)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806AA79;
            rt.g_ret = 0; sprite_anim.oamAffineMatrixWriteAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA79)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(12);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[14] = 0x0806AA8D;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA8D)) return;
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn linkFxTrigStepPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0806ACB8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[7], 0xB);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            if (!math.cosDegCall(0x0806ACD9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            abi.setRegNz(&rt.r[5], 0x8);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x0806ACEB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            if (!math.sinDegCall(0x0806ACF9)) return;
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
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[14] = 0x0806AD13;
            rt.g_ret = 0; math.sinDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD13)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[14] = 0x0806AD23;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD23)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[14] = 0x0806AD2F;
            rt.g_ret = 0; math.cosDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD2F)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 21;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AD49;
            rt.g_ret = 0; sprite_anim.oamAffineMatrixWriteAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD49)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(0x0806ADA4);
            rt.r[8] = rt.r[3];
            continue :blk 23;
        },
        23 => {
            abi.fetches(22);
            rt.r[4] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 18);
            abi.setRegNz(&rt.r[1], 0x94);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0806ADA8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 17));
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[2] +%= rt.r[8];
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[5] << 18);
            rt.r[4] = abi.read32(0x0806ADAC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806AD79;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD79)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806ADB0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AD89;
            rt.g_ret = 0; linkFxTransformPrepAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD89)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806ADFC);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806ADC3;
            rt.g_ret = 0; linkFxTransformPrepAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806ADC3)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x94);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806ADB4);
            rt.r[14] = 0x0806ADA1;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806ADA1)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x84);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806AE00);
            rt.r[14] = 0x0806ADD9;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806ADD9)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806AE04);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806ADEF;
            rt.g_ret = 0; proc.procSlotFlagsClearBit1Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806ADEF)) return;
            continue :blk 33;
        },
        33 => {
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

pub fn linkFxTrigStepSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0806AEB0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[3], 0xB);
            rt.r[8] = rt.r[3];
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[7], 0xB4);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            if (!math.cosDegCall(0x0806AEDF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[5], 0x8);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x0806AEF1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            if (!math.sinDegCall(0x0806AF01)) return;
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
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[14] = 0x0806AF21;
            rt.g_ret = 0; math.sinDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF21)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[14] = 0x0806AF31;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF31)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[14] = 0x0806AF3F;
            rt.g_ret = 0; math.cosDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF3F)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 21;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = rt.r[10];
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AF59;
            rt.g_ret = 0; sprite_anim.oamAffineMatrixWriteAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF59)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(0x0806AFB8);
            rt.r[8] = rt.r[3];
            continue :blk 23;
        },
        23 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[0], 0x94);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0806AFBC);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 17));
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[2] +%= rt.r[8];
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[5] << 18);
            rt.r[4] = abi.read32(0x0806AFC0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806AF8D;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF8D)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806AFC4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AF9D;
            rt.g_ret = 0; linkFxTransformPrepAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF9D)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806B010);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AFD7;
            rt.g_ret = 0; linkFxTransformPrepAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AFD7)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x94);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806AFC8);
            rt.r[14] = 0x0806AFB5;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AFB5)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x84);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806B014);
            rt.r[14] = 0x0806AFED;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AFED)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B018);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806B001;
            rt.g_ret = 0; proc.procSlotFlagsClearBit1Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806B001)) return;
            continue :blk 33;
        },
        33 => {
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
        else => unreachable,
    }
}

pub fn linkFxTrigHandlerStepAbi() callconv(.c) void {
    if (!abi.enter(0x0806B218)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B23B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x10);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            if (!math.divSigned32Call(0x0806B24D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B259)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B26D;
            rt.g_ret = 0; math.sinDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B26D)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[14] = 0x0806B27D;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B27D)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B287;
            rt.g_ret = 0; math.cosDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B287)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 14;
        },
        14 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 11;
        },
        15 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        18 => {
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
            continue :blk 19;
        },
        19 => {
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
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        21 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806B2A1;
            rt.g_ret = 0; sprite_anim.oamAffineMatrixWriteAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B2A1)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(rt.r[6] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x78, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B2E4);
            rt.r[6] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[3], rt.r[6] << 18);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806B2C9;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B2C9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0806B2E8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 27;
        },
        27 => {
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

pub fn linkFxMaskedSpriteDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0806B48C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0806B51C);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(linkFxUploadPaletteAndSetAbi, 0x0806B4BB)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[1] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B520);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x46, true);
            rt.r[6] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[6] << 18);
            rt.r[6] = abi.read32(0x0806B524);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0806B4ED)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(rt.r[5] +% 0x20);
            rt.r[1] = abi.read32(0x0806B528);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[5] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806B537;
            rt.g_ret = 0; hw.drawMaskedSpriteDescAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806B537)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            continue :blk 12;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B554);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806B54F;
            rt.g_ret = 0; proc.procSlotFlagsClearBit1Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806B54F)) return;
            continue :blk 14;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxTrigMaskedCompositeAbi() callconv(.c) void {
    if (!abi.enter(0x0806B558)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B57B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[5], 0x8);
            rt.r[8] = rt.r[5];
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.divSigned32Call(0x0806B597)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B59F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B5AD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.divSigned32Call(0x0806B5C5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B5CD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B5D9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.divSigned32Call(0x0806B5F3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B5FB)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B607)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.r[2] = rt.r[8];
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = rt.r[8];
            if (!math.divSigned32Call(0x0806B623)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B62B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806B63D)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[7] +% 0x20);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[1] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B694);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x46, true);
            rt.r[5] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[5] << 18);
            rt.r[5] = abi.read32(0x0806B698);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0806B663)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(rt.r[7] +% 0x20);
            rt.r[1] = abi.read32(0x0806B69C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[7] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[7] +% 0x28, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x46, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            continue :blk 17;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 17;
        },
        17 => {
            abi.fetches(13);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0806B700);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            if (!hw.drawDispatchCall(0x0806B6B9)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(linkFxTransformPrepAbi, 0x0806B6D1)) return;
            continue :blk 21;
        },
        20 => {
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
        21 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], 0xF0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806B704);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(linkFxUploadPaletteAndSetAbi, 0x0806B6E7)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B708);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806B6EF)) return;
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn linkFxTrigHandlerMaskedAbi() callconv(.c) void {
    if (!abi.enter(0x0806B70C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B721)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[9] = rt.r[3];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.r[8] = rt.r[7];
            rt.r[0] = rt.r[8];
            if (!math.divSigned32Call(0x0806B741)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B749)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B755)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B769;
            rt.g_ret = 0; math.sinDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B769)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.r[3] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[0] = rt.r[8];
            rt.r[14] = 0x0806B77D;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B77D)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806B785;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B785)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B78F;
            rt.g_ret = 0; math.cosDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B78F)) return;
            continue :blk 20;
        },
        17 => {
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
            continue :blk 18;
        },
        18 => {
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
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806B7A9;
            rt.g_ret = 0; sprite_anim.oamAffineMatrixWriteAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B7A9)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[1] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B828);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x46, true);
            rt.r[7] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[7] << 18);
            rt.r[7] = abi.read32(0x0806B82C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806B7CF;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B7CF)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(rt.r[5] +% 0x20);
            rt.r[1] = abi.read32(0x0806B830);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[5] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B834);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[14] = 0x0806B7FF;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B7FF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806B838);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[0] = abi.read32(0x0806B83C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806B819;
            rt.g_ret = 0; proc.procSlotFlagsClearBit1Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B819)) return;
            continue :blk 28;
        },
        28 => {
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
        else => unreachable,
    }
}

pub fn linkFxMaskedSpriteDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0806B8E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B8FF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[9] = rt.r[2];
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            if (!math.divSigned32Call(0x0806B919)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B921)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B92D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B941;
            rt.g_ret = 0; math.sinDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B941)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[8];
            rt.r[14] = 0x0806B955;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B955)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806B95D;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B95D)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B967;
            rt.g_ret = 0; math.cosDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B967)) return;
            continue :blk 20;
        },
        17 => {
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
            continue :blk 18;
        },
        18 => {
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
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 6));
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806B989;
            rt.g_ret = 0; sprite_anim.oamAffineMatrixWriteAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B989)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x0806B9D4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read32(0x0806B9D8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806B9AF;
            rt.g_ret = 0; hw.drawMaskedSpriteDescAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B9AF)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read32(0x0806B9DC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806B9C5;
            rt.g_ret = 0; proc.procSlotFlagsClearBit1Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B9C5)) return;
            continue :blk 27;
        },
        27 => {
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
        else => unreachable,
    }
}

pub fn linkFxMaskedSpriteDrawCAbi() callconv(.c) void {
    if (!abi.enter(0x0806B9E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B9F5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[9] = rt.r[2];
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            if (!math.divSigned32Call(0x0806BA13)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806BA1B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806BA27)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806BA3B;
            rt.g_ret = 0; math.sinDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA3B)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[8];
            rt.r[14] = 0x0806BA4F;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA4F)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806BA57;
            rt.g_ret = 0; math.divsi3Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA57)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806BA61;
            rt.g_ret = 0; math.cosDegQ12Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA61)) return;
            continue :blk 20;
        },
        17 => {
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
            continue :blk 18;
        },
        18 => {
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
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 6));
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806BA83;
            rt.g_ret = 0; sprite_anim.oamAffineMatrixWriteAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA83)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x0806BAD0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read32(0x0806BAD4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806BAA9;
            rt.g_ret = 0; hw.drawMaskedSpriteDescAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BAA9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806BAD8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806BABF;
            rt.g_ret = 0; proc.procSlotFlagsClearBit1Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BABF)) return;
            continue :blk 27;
        },
        27 => {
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
        else => unreachable,
    }
}

pub fn linkFxFlushAndMaskedDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806BB60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[1] +% 0x28);
            abi.write32(rt.r[4] +% 0x28, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806BC10);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806BB8D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x49, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806BC14);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            if (!hw.drawDispatchCall(0x0806BBB1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4A, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8D, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806BC14);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[14] = 0x0806BBD5;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806BBD5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806BC14);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[14] = 0x0806BBF9;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806BBF9)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x3C);
            rt.r[0] = abi.read32(0x0806BC18);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x0806BC05;
            rt.g_ret = 0; linkFxFlushShadowPaletteAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806BC05)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806BC0B;
            rt.g_ret = 0; hw.drawMaskedSpriteDescAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806BC0B)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 12;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxLoadCoCutsceneAssetsAbi() callconv(.c) void {
    if (!abi.enter(0x0806C4B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 18);
            if (!abi.call(proc.fadeChannelInitAbi, 0x0806C4BD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(53);
            rt.r[2] = abi.read32(0x0806C670);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806C674);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806C678);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806C67C);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806C680);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x0806C523)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x0806C527)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitCAbi, 0x0806C52B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0806C531)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x0806C684);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[5] +% 0x2, @truncate(rt.r[1]));
            abi.write8(rt.r[5] +% 0x3, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0806C688);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAC, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAE, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x3, @truncate(rt.r[0]));
            continue :blk 6;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x3, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C68C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(bios.lz77UnCompWramAbi, 0x0806C56B)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C698);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(bios.lz77UnCompWramAbi, 0x0806C583)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806C690);
            rt.r[1] = abi.read32(0x0806C694);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xD);
            if (!hw.copyTileRectCall(0x0806C57B)) return;
            continue :blk 11;
        },
        13 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806C690);
            rt.r[1] = abi.read32(0x0806C694);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0806C593)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806C69C);
            rt.r[1] = abi.read32(0x0806C6A0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x0806C59F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08046E24, 0x0806C5A9)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0806C5AD)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0806C5B1)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0806C5B5)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0806C5B9)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0806C6A4);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0806C5C7)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0806C6A8);
            abi.setRegNz(&rt.r[1], 0xD3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x80, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xCC, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0806C5DF)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806C6AC);
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0806C5EB)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806C6B0);
            abi.setRegNz(&rt.r[1], 0xE8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyPaletteCall(0x0806C5F7)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0806C6B4);
            rt.r[1] = abi.read32(0x0806C6B8);
            abi.setRegNz(&rt.r[2], 0x86);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0806C609)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C6BC);
            if (!abi.call(hw.uploadObjTiles580Abi, 0x0806C60F)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C6C0);
            rt.r[1] = abi.read32(0x0806C6C4);
            if (!hw.syncDisplayRegCall(0x0806C617)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C6C8);
            abi.setRegNz(&rt.r[1], 0x45);
            if (!battle.damage.resolveCombatStateCall(0x0806C61F)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0806C328, 0x0806C623)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(linkFxSpawnDamageBurstDivAbi, 0x0806C62B)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0806C6CC);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0806C635)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0806C6D0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08049870, 0x0806C641)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[1], 0x44);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(ui.legacy_wrap_2.func_080495C0, 0x0806C651)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[1], 0x44);
            if (!abi.call(ui.screens.uiDialogStateWrite1A1EAbi, 0x0806C659)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C6D4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0806C667)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkRot3dStepAnimAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806D408)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(74);
            rt.r[0] = abi.read32(0x0806D5B0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[9] = rt.r[1];
            rt.r[9] +%= rt.r[0];
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[4], rt.r[2] << 1);
            rt.r[5] = rt.r[9];
            rt.r[5] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[0] = abi.read32(0x0806D5B4);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[1] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            rt.r[5] = rt.r[9];
            rt.r[5] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[0] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.r[1] = abi.read32(0x0806D5B4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            rt.r[5] = rt.r[9];
            rt.r[5] = abi.read8(rt.r[5] +% 0x5);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[0] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[5] = abi.read32(0x0806D5B4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            rt.r[5] = abi.read32(rt.r[4] +% 0xC);
            rt.r[0] = abi.read32(rt.r[3] +% 0xC);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0xC);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 9));
            rt.r[4] = abi.read32(rt.r[4] +% 0x10);
            rt.r[0] = abi.read32(rt.r[3] +% 0x10);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x10);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x10);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 9));
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806D5B8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806D4AD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(13);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            rt.r[7] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            abi.write32(rt.r[13] +% 0x20, rt.r[2]);
            if (!math.divSigned32Call(0x0806D4C3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[6] +% 0x10);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.r[2] = abi.read32(rt.r[2] +% 0x10);
            rt.r[10] = rt.r[2];
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            if (!math.divSigned32Call(0x0806D4D9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.r[1] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            abi.write32(rt.r[13] +% 0x20, rt.r[2]);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            if (!math.divSigned32Call(0x0806D4EF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[2] +% 0x10);
            rt.r[0] = rt.r[10];
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            if (!math.divSigned32Call(0x0806D503)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            rt.r[3] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806D529)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(23);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x20, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x20, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read32(0x0806D5BC);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[9];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0806D553)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 1;
        },
        10 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0806D5B4);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x10, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[2], 0x7);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            continue :blk 11;
        },
        11 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 7));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 7));
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806D5B8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806D591)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x18, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x18, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            rt.r[13] +%= 0x28;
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

pub fn linkHudGridPanelDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806DA4C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806DA71)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(18);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DB30);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[4] = abi.read32(0x0806DB34);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            if (!hw.drawDispatchCall(0x0806DA9F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(18);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DB30);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x1);
            rt.r[4] = abi.read32(0x0806DB34);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            if (!hw.drawDispatchCall(0x0806DAC7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(18);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DB30);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[4] = abi.read32(0x0806DB34);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[14] = 0x0806DAEF;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806DAEF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(17);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x0806DB30);
            rt.r[5] = abi.read32(0x0806DB34);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806DB0D;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806DB0D)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(15);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806DB27;
            rt.g_ret = 0; hw.callIwramHandler6725Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806DB27)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            continue :blk 13;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 21;
        },
        19 => {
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
            continue :blk 20;
        },
        20 => {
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
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkMultiBootTransferRunAbi() callconv(.c) void {
    if (!abi.enter(0x08069B58)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            if (!abi.call(linkSioStateClearAbi, 0x08069B69)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08069BA8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xFC);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuSub(null, rt.r[2], 0xDF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[14] = 0x08069BA3;
            rt.g_ret = 0; hw.resetSioRegistersAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x08069BA3)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(linkSioHandshakeResetAbi, 0x08069BB9)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[4]);
            continue :blk 20;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(3);
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        20 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 31;
        },
        22 => {
            abi.fetches(3);
            continue :blk 9;
        },
        23 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x49, true);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read32(0x08069D80);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x08069D84);
            rt.r[8] = rt.r[1];
            continue :blk 32;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 34;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        26 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 27;
        },
        27 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 19;
        },
        28 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        29 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 39;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(linkSioStateClearAbi, 0x08069BE3)) return;
            continue :blk 40;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0xE1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 30;
            }
            continue :blk 41;
        },
        32 => {
            abi.fetches(10);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        33 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0xE);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[0] = abi.read32(0x08069C68);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08069C6C);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        35 => {
            abi.fetches(3);
            continue :blk 48;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD1, true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 50;
        },
        37 => {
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
            continue :blk 38;
        },
        38 => {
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
            continue :blk 51;
        },
        39 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 51;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        41 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(linkSioStateClearAbi, 0x08069BD7)) return;
            continue :blk 54;
        },
        42 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 55;
        },
        43 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 56;
        },
        44 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(0x08069C70);
            continue :blk 57;
        },
        45 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.write8(rt.r[6] +% 0x1D, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[0] = abi.read32(0x08069C68);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 3));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        46 => {
            abi.fetches(3);
            continue :blk 60;
        },
        47 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[5] = abi.read32(0x08069D34);
            continue :blk 61;
        },
        48 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x49, true);
            abi.setRegNz(&rt.r[0], 0x19);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x08069DEC);
            rt.r[8] = rt.r[1];
            continue :blk 62;
        },
        49 => {
            abi.fetches(3);
            continue :blk 60;
        },
        50 => {
            abi.fetches(3);
            continue :blk 63;
        },
        51 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        52 => {
            abi.fetches(3);
            continue :blk 6;
        },
        53 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[6] +% 0x16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        54 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 66;
        },
        55 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[3], rt.r[3] ^ rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[3]));
            continue :blk 43;
        },
        56 => {
            abi.fetches(3);
            continue :blk 67;
        },
        57 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 68;
        },
        58 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08069C74);
            continue :blk 69;
        },
        59 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        60 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x49, true);
            rt.r[12] = rt.r[7];
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[8] = rt.r[2];
            continue :blk 72;
        },
        61 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[2] = abi.read32(0x08069D38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 8));
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x72, true);
            if (!rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        62 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[2] = abi.read32(0x08069DF0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.armAsr(rt.r[1], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        63 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x49, true);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x08069E64);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 77;
        },
        64 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(hw.resetSioRegistersAbi, 0x08069BF5)) return;
            continue :blk 78;
        },
        65 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x16, @truncate(rt.r[0]));
            continue :blk 6;
        },
        66 => {
            abi.fetches(3);
            continue :blk 79;
        },
        67 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 81;
            }
            continue :blk 80;
        },
        68 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 45;
        },
        69 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 82;
        },
        70 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[1] = abi.read32(0x08069CCC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 83;
        },
        71 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        72 => {
            abi.fetches(10);
            rt.r[0] = rt.r[12];
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        73 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[4] & 0xFF));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 88;
        },
        74 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 89;
        },
        75 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 8));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x72, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        76 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 92;
        },
        77 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 94;
            }
            continue :blk 93;
        },
        78 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x71);
            continue :blk 9;
        },
        79 => {
            abi.fetches(4);
            if (!abi.call(linkSessionInitAndResetAbi, 0x08069F29)) return;
            continue :blk 95;
        },
        80 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(hw.resetSioRegistersAbi, 0x08069EE9)) return;
            continue :blk 96;
        },
        81 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xC4, true);
            if (!rt.CPU_Z) {
                continue :blk 98;
            }
            continue :blk 97;
        },
        82 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 71;
        },
        83 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[1], 0xE4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            continue :blk 69;
        },
        84 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 85;
        },
        85 => {
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        86 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[2] = abi.read32(0x08069ED8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 8));
            rt.r[0] = abi.read8(rt.r[6] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], 0x62);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.armLsl(rt.r[1], rt.r[4] & 0xFF));
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        87 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 72;
            }
            continue :blk 103;
        },
        88 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 74;
        },
        89 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1D);
            rt.r[2] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 104;
            }
            continue :blk 105;
        },
        90 => {
            abi.fetches(3);
            continue :blk 106;
        },
        91 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 107;
        },
        92 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 109;
            }
            continue :blk 108;
        },
        93 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 8));
            rt.cpuSub(null, rt.r[0], 0x73, true);
            if (!rt.CPU_Z) {
                continue :blk 106;
            }
            continue :blk 94;
        },
        94 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 110;
        },
        95 => {
            abi.fetches(3);
            continue :blk 4;
        },
        96 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x50);
            continue :blk 9;
        },
        97 => {
            abi.fetches(3);
            continue :blk 104;
        },
        98 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[6] +% 0x28);
            rt.r[1] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x3, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(linkSioRegsResetPrimaryAbi, 0x08069F15)) return;
            continue :blk 111;
        },
        99 => {
            abi.fetches(6);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1D);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 104;
            }
            continue :blk 112;
        },
        100 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 104;
        },
        101 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 102;
        },
        102 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], rt.r[5] ^ rt.r[1]);
            rt.r[1] = rt.r[12];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 87;
        },
        103 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuSub(null, rt.r[2], 0xC4, true);
            if (!rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 113;
        },
        104 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0xC4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1E);
            continue :blk 114;
        },
        105 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xC2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            continue :blk 114;
        },
        106 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(hw.resetSioRegistersAbi, 0x08069F31)) return;
            continue :blk 115;
        },
        107 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 76;
        },
        108 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0xC6);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1C);
            continue :blk 114;
        },
        109 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD1);
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x11);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 116;
        },
        110 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(bios.multiBootSwiAbi, 0x08069E53)) return;
            continue :blk 117;
        },
        111 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 118;
        },
        112 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(linkSioRegsResetSecondaryAbi, 0x08069CCB)) return;
            continue :blk 119;
        },
        113 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[7] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[4]));
            continue :blk 104;
        },
        114 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(linkSioRegsResetPrimaryAbi, 0x08069DE9)) return;
            continue :blk 120;
        },
        115 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x60);
            continue :blk 9;
        },
        116 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[5], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 116;
            }
            continue :blk 121;
        },
        117 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 123;
            }
            continue :blk 122;
        },
        118 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 79;
        },
        119 => {
            abi.fetches(3);
            continue :blk 47;
        },
        120 => {
            abi.fetches(3);
            continue :blk 9;
        },
        121 => {
            abi.fetches(13);
            abi.write8(rt.r[6] +% 0x14, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0xC8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(linkSioRegsResetPrimaryAbi, 0x08069E23)) return;
            continue :blk 124;
        },
        122 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB0, true);
            abi.write16(rt.r[6] +% 0x16, @truncate(rt.r[0]));
            continue :blk 6;
        },
        123 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(hw.resetSioRegistersAbi, 0x08069E6F)) return;
            continue :blk 125;
        },
        124 => {
            abi.fetches(3);
            continue :blk 9;
        },
        125 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x70);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn linkSioStateClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806A078)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0xE9, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxTransformPrepAbi() callconv(.c) void {
    if (!abi.enter(0x0806A260)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            rt.r[1] = abi.read32(0x0806A270);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0806A278);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxPanelMaskClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806CBDC)) return;
    abi.fetches(8);
    abi.write32(rt.r[0] +% 0x0, rt.r[1]);
    abi.write32(rt.r[0] +% 0x4, rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write32(rt.r[0] +% 0x8, rt.r[1]);
    abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn linkFxIrqHookStateResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806CCA4)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 8);
    rt.recompReturn(rt.r[14]); return;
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
    rt.recompReturn(rt.r[14]); return;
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
    rt.recompReturn(rt.r[14]); return;
}

pub fn linkFxWindowFlagGetAbi() callconv(.c) void {
    if (!abi.enter(0x0806CF28)) return;
    abi.fetches(7);
    abi.write32(rt.r[0] +% 0x4, rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write32(rt.r[0] +% 0x8, rt.r[1]);
    abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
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
    rt.recompReturn(rt.r[14]); return;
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
    rt.recompReturn(rt.r[14]); return;
}

pub fn linkSioRegsResetPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x08069F44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[3] = abi.read32(0x08069F70);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x8C);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(hw.resetSioRegistersAbi, 0x08069F83)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08069F74);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08069F78);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[4], rt.r[4] ^ rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn linkSioRegsResetSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x08069F90)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x18, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(hw.resetSioRegistersAbi, 0x08069FA1)) return;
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

pub fn linkSessionFlagResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A174)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[2] = rt.r[15];
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[1], 0xC);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xD);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x4);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn linkFxBindPaletteSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806A300)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0806A320);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(linkFxUploadPaletteAndSetAbi, 0x0806A313)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxTimerMaskResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A368)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0806A384);
            rt.r[2] = abi.read32(0x0806A388);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            abi.setRegNz(&rt.r[4], 0xFF);
            abi.setRegNz(&rt.r[3], 0x4);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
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

pub fn linkFxAllocAndClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806A45C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0806A47C);
            if (!proc.allocProcSlotCall(0x0806A465)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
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
            rt.r[0] = abi.read32(0x0806A480);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806A479)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn linkFxSpawnAndClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806B01C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0806B03C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            rt.r[0] = abi.read32(0x0806B040);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806B02F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B044);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!proc.spawnProcCall(0x0806B037)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn linkFxFlushShadowPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x0806C02C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x0806C060);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read32(0x0806C064);
            rt.r[5] = abi.read32(0x0806C068);
            abi.setRegNz(&rt.r[4], 0xF);
            rt.r[6] = abi.read32(0x0806C06C);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[6], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x0806C059)) return;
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

pub fn linkFxClearAndCheckActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0806C0F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(linkFxPanelClearFlagsAbi, 0x0806C10D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(linkFxActiveMaskQueryAbi, 0x0806C111)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(linkFxSpawnProjectileAndSfxAbi, 0x0806C115)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C128);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806C11D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x32);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn linkFxClearActiveSlotOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x0806C12C)) return;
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
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806C15C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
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
            rt.r[0] = abi.read32(0x0806C160);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806C159)) return;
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

pub fn linkFxCounterUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x0806C27C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x48, true);
            rt.r[4] = abi.read32(0x0806C2AC);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[2]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxKillSecondaryProcAbi() callconv(.c) void {
    if (!abi.enter(0x0806C494)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C4AC);
            if (!proc.killProcByCallbackCall(0x0806C49F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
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

pub fn linkFxPlaySfxAndDrawPanelsAbi() callconv(.c) void {
    if (!abi.enter(0x0806C8D0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0806C900);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806C904);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(linkFxDrawDualPanelsAndSfxAbi, 0x0806C8DF)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806C8F3)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C908);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806C8FB)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn linkFxPushOamAffineAndDmaAbi() callconv(.c) void {
    if (!abi.enter(0x0806CAF0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[2] = abi.read32(0x0806CB08);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read32(0x0806CB30);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 5);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x0806CB2B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            rt.r[1] = abi.read32(0x0806CB0C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x80);
            if (!abi.call(hw.pushOamSpriteAffineAbi, 0x0806CB07)) return;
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

pub fn linkFxPanelClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806CB50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x27);
            rt.r[0] = abi.read32(0x0806CB7C);
            abi.setRegNz(&rt.r[1], 0xEA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!proc.clearProcSlotCall(0x0806CB6D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x60, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxPanelStateReadAbi() callconv(.c) void {
    if (!abi.enter(0x0806CB80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x27);
            rt.r[0] = abi.read32(0x0806CB98);
            abi.setRegNz(&rt.r[4], 0xEA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn linkFxPanelOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x0806CBAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x27);
            rt.r[0] = abi.read32(0x0806CBD8);
            abi.setRegNz(&rt.r[1], 0xEA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(proc.procOverlayStepClusterAbi, 0x0806CBC9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x60, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxPanelReleaseSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806CBE8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x27);
            rt.r[0] = abi.read32(0x0806CC14);
            abi.setRegNz(&rt.r[1], 0xEA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            if (!abi.call(proc.procSlotReleaseAbi, 0x0806CC05)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x60, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxRegisterIrqHandlerAAbi() callconv(.c) void {
    if (!abi.enter(0x0806CD78)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0806CDC4);
            rt.r[0] = abi.read32(0x0806CDC8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806CDCC);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0806CDA0);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806CDA4);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(hw.registerIrqHandler, 0x0806CD9D)) return;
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

pub fn linkFxRegisterIrqHandlerBAbi() callconv(.c) void {
    if (!abi.enter(0x0806CDD0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0806CE1C);
            rt.r[0] = abi.read32(0x0806CE20);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806CE24);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0806CDF8);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806CDFC);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(hw.registerIrqHandler, 0x0806CDF5)) return;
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

pub fn linkFxInvokeViaR6Abi() callconv(.c) void {
    if (!abi.enter(0x0806CEF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x27);
            rt.r[0] = abi.read32(0x0806CF24);
            abi.setRegNz(&rt.r[1], 0xEA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR6, 0x0806CF15)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x60, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkWrappedObjAttrDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806D80C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            abi.pushLr();
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.r[2] = abi.read32(0x0806D838);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x38, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!abi.call(hw.drawWrappedObjD000Abi, 0x0806D849)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!abi.call(hw.drawWrappedObjAttrAbi, 0x0806D837)) return;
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

pub fn linkHudPanelDrawDirectAbi() callconv(.c) void {
    if (!abi.enter(0x0806D9C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read16(rt.r[0] +% 0x28);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.r[4] = abi.read32(0x0806D9FC);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2A);
            rt.cpuSub(&rt.r[4], rt.r[4], 0xF3, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[5] = abi.read32(0x0806DA00);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xC1);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0806D9F7)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkInputSyncClearVariantBAbi() callconv(.c) void {
    if (!abi.enter(0x0806DF10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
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
            abi.setRegNz(&rt.r[1], 0x20);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806DE4C, 0x0806DF3D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806DF44);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806DF37)) return;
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

pub fn linkSessionInitAndResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A18C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x0806A1C0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x96);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            if (!abi.call(linkSessionFlagResetAbi, 0x0806A1B9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x0806A1C4);
            abi.setRegNz(&rt.r[4], 0x80);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn linkFxSlotStateCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0806A1C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0806A204);
            rt.r[12] = rt.r[0];
            rt.r[6] = abi.read32(0x0806A208);
            rt.r[7] = abi.read32(0x0806A20C);
            rt.r[4] = abi.read32(0x0806A210);
            rt.r[5] = abi.read32(0x0806A214);
            continue :blk 1;
        },
        1 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[2], rt.r[3] << 3);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            legacy_clusters.stmRegs(7, &.{ 0, 1 });
            rt.r[2] +%= rt.r[12];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            legacy_clusters.stmRegs(5, &.{ 0, 1 });
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxSpriteDrawDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0806A218)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0806A240);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806A25C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806A259)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806A244);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806A23D)) return;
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

pub fn linkFxUploadPaletteAndSetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A27C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.coObjPaletteBankUploadAbi, 0x0806A28D)) return;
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
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(linkFxTransformPrepAbi, 0x0806A2AD)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(linkFxTransformPrepAbi, 0x0806A297)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(linkFxUploadLargeCoPortraitAbi, 0x0806A2B9)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(linkFxUploadCoSubtableGfxAbi, 0x0806A2A5)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.r[0] = abi.read32(0x0806A2CC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(linkFxPushOamAffineAndDmaAbi, 0x0806A2C5)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 6;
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

pub fn linkFxPanelClearFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x0806A324)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0806A34C);
            rt.r[5] = abi.read32(0x0806A350);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x60, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFF);
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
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

pub fn linkFxPanelSpawnAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806A3E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0806A43C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806A3FF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806A440);
            if (!proc.killProcByCallbackCall(0x0806A405)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0806A444);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(linkFxPanelClearSlotAbi, 0x0806A40D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(linkFxPanelOverlayStepAbi, 0x0806A413)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806A448);
            if (!proc.killProcByCallbackCall(0x0806A419)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806A44C);
            if (!proc.killProcByCallbackCall(0x0806A41F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806A450);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x0806A427)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806A454);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x0806A42F)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806A458);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806A437)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn linkFxSpawnOverlayProcAbi() callconv(.c) void {
    if (!abi.enter(0x0806A668)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x0806A6A8);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806A679)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[3] +% 0x28, rt.r[6]);
            rt.r[1] = abi.read32(0x0806A6AC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[3] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxPanelAudioResetAbi() callconv(.c) void {
    if (!abi.enter(0x0806A8F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[4] = abi.read32(0x0806A974);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(25);
            rt.r[1] = abi.read32(0x0806A978);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.r[0] = abi.read32(0x0806A97C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806A974);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            abi.write32(rt.r[0] +% 0x4, rt.r[2]);
            rt.r[1] = abi.read32(0x0806A980);
            abi.write32(rt.r[0] +% 0x8, rt.r[1]);
            rt.r[1] = abi.read32(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0806A974);
            rt.r[5] = abi.read32(0x0806A984);
            abi.setRegNz(&rt.r[4], 0xA);
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xA0, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[3]);
            abi.write32(rt.r[1] +% 0x4, rt.r[2]);
            abi.write32(rt.r[1] +% 0x8, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x80, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[3]);
            abi.write32(rt.r[1] +% 0x4, rt.r[2]);
            abi.write32(rt.r[1] +% 0x8, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xE0, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxTrigDrawDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0806AE08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read32(0x0806AE4C);
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0806AE50);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[5] << 18);
            rt.r[0] = abi.read32(0x0806AE54);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x94);
            rt.r[2] = abi.read32(0x0806AE58);
            if (!hw.drawDispatchCall(0x0806AE25)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(linkFxTransformPrepAbi, 0x0806AE33)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[4] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(linkFxTransformPrepAbi, 0x0806AE69)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x94);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806AE5C);
            if (!hw.drawDispatchCall(0x0806AE4B)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x84);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806AE8C);
            if (!hw.drawDispatchCall(0x0806AE7F)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxDivModGridCalcAbi() callconv(.c) void {
    if (!abi.enter(0x0806B048)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x0806B067)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x0806B071)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x0806B079)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(7);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x0806B083)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x0806B08B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn linkFxActiveMaskQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0806B438)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0806B46C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0806B470);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(0x0806B474);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.r[4] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            rt.r[4] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 3;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxParticleSpawnHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806B840)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0806B868);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0806B84F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.write32(rt.r[5] +% 0x20, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0806B890);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0806B86C);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(linkFxTransformPrepAbi, 0x0806B87B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxMaskedSpriteClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806B894)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x0806B8D8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(hw.drawMaskedSpriteDescAbi, 0x0806B8C1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B8DC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806B8D1)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn linkFxProjectileSpawnHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806BC1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[2] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.r[0] = abi.read32(0x0806BC44);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!proc.spawnProcCall(0x0806BC2F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.write32(rt.r[3] +% 0x20, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0806BC68);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0806BC48);
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            abi.write32(rt.r[3] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4B, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806BC61)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxDivClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806BD38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0806BD88);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 11);
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divSigned32Call(0x0806BD5D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write32(rt.r[5] +% 0x2C, rt.r[4]);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 8));
            abi.write32(rt.r[5] +% 0x28, rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806BD8C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806BD7D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn linkFxSpawnProjectileAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806BFF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x7A, 0x0806C019)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0806C028);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.scene_ui.battleAnimSpawnProjectileProcAbi, 0x0806C021)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            legacy_clusters.ldmRegs(1, &.{ 0 });
            abi.write32(rt.r[0] +% 0x8, rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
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

pub fn linkFxInvokeCallbackR6ClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806C080)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0806C0DC);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806C0E4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806C0E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C0E8);
            rt.r[1] = abi.read32(0x0806C0EC);
            if (!abi.call(linkFxInvokeViaR6Abi, 0x0806C0B5)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0806C0DC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0806C0DC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        7 => {
            abi.fetches(11);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.setRegNz(&rt.r[0], 0x3C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806C0F0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806C0D5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxClearAndResetMaskAbi() callconv(.c) void {
    if (!abi.enter(0x0806C164)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C1A0);
            if (!abi.call(linkFxPanelStateReadAbi, 0x0806C171)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0806C1A4);
            if (!abi.call(linkFxPanelMaskClearAbi, 0x0806C177)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C1A8);
            if (!abi.call(linkFxPanelStateReadAbi, 0x0806C183)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0806C1A4);
            if (!abi.call(linkFxPanelMaskClearAbi, 0x0806C189)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.setRegNz(&rt.r[0], 0x18);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806C1AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806C199)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxKillProcAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806C1B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x5);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C200);
            if (!proc.killProcByCallbackCall(0x0806C1CF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C204);
            if (!proc.killProcByCallbackCall(0x0806C1D5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C208);
            if (!proc.killProcByCallbackCall(0x0806C1DB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C20C);
            if (!proc.killProcByCallbackCall(0x0806C1E1)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C210);
            if (!proc.killProcByCallbackCall(0x0806C1E7)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C214);
            if (!proc.killProcByCallbackCall(0x0806C1ED)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C218);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806C1FB)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn linkFxClearSlotFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x0806C2B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x42, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(0x0806C2D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806C2D5)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806C2FC);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            continue :blk 6;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0806C320);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x30);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0806C324);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxDrawDispatchPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0806C78C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[7] = abi.read32(0x0806C7EC);
            rt.r[6] = abi.read32(0x0806C7F0);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0806C7FC);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 3);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806C800);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806C7DB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0806C7F4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 1));
            rt.r[0] = abi.read32(0x0806C7F8);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 1));
            continue :blk 1;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0806C7F4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0806C7F8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxDrawDispatchSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0806C804)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[7] = abi.read32(0x0806C864);
            rt.r[6] = abi.read32(0x0806C868);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0806C874);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 3);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806C878);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806C853)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0806C86C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 1));
            rt.r[0] = abi.read32(0x0806C870);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 1));
            continue :blk 1;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0806C86C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0806C870);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkFxDrawDualPanelsAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806C87C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x5F);
            if (!abi.call(linkFxDrawDispatchPrimaryAbi, 0x0806C887)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x97);
            if (!abi.call(linkFxDrawDispatchSecondaryAbi, 0x0806C88F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806C8C4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            rt.r[4] = abi.read32(0x0806C8C8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(linkFxPanelClearSlotAbi, 0x0806C8A5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0806C8CC);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0806C8B9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806C8BF)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn linkFxUploadLargeCoPortraitAbi() callconv(.c) void {
    if (!abi.enter(0x0806C9C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0806C9DC);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(co.coPortraitLargePtrAbi, 0x0806C9ED)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.r[1] = abi.read32(0x0806C9E0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!abi.call(hw.pushOamSpriteAffineAbi, 0x0806C9D9)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x0806CA03)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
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

pub fn linkFxUploadCoSubtableGfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806CA64)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[5] = abi.read32(0x0806CAD8);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[2]);
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0806CADC);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[5] << 5);
            rt.r[1] = abi.read32(0x0806CAE0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x0806CAE4);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[4] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            if (!abi.call(co.coSubtableEntryReadAbi, 0x0806CA99)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0806CAE8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!dma.copyVramCheckedCall(0x0806CAA1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x5);
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0806CAEC);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x0806CAC3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xC0, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn linkFxIrqHookQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0806CCAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[8] = rt.r[1];
            rt.r[6] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 15);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 10);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[12], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 6);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[12], true);
            if (!rt.CPU_C) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn linkObjAttrDrawDispatchAAbi() callconv(.c) void {
    if (!abi.enter(0x0806D624)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[7] = abi.read32(0x0806D684);
            rt.r[6] = abi.read32(0x0806D688);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0806D694);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 3);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806D698);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806D673)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0806D68C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 1));
            rt.r[0] = abi.read32(0x0806D690);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 1));
            continue :blk 1;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0806D68C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0806D690);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkObjAttrDrawDispatchBAbi() callconv(.c) void {
    if (!abi.enter(0x0806D69C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[7] = abi.read32(0x0806D6FC);
            rt.r[6] = abi.read32(0x0806D700);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0806D70C);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 3);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806D710);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806D6EB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0806D704);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 1));
            rt.r[0] = abi.read32(0x0806D708);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 1));
            continue :blk 1;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0806D704);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0806D708);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkHudPanelDrawViaR1Abi() callconv(.c) void {
    if (!abi.enter(0x0806D84C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x4C);
            if (!abi.call(math.callViaR1, 0x0806D857)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read32(0x0806D8A0);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xF8, true);
            abi.setRegNz(&rt.r[7], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            rt.r[2] = abi.read32(0x0806D8A4);
            rt.r[3] = abi.read16(rt.r[4] +% 0x3E);
            if (!hw.drawDispatchCall(0x0806D877)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(16);
            rt.r[1] = abi.read16(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x2A);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            rt.r[2] = abi.read32(0x0806D8D0);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0806D8C9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(16);
            rt.r[3] = abi.read16(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x2A);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            rt.r[2] = abi.read32(0x0806D8A8);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0806D89D)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn linkHudPanelResetAndDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0806D8E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[4] +% 0x3A);
            rt.r[2] = abi.read16(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[4] +% 0x3A, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(linkHudPanelDrawViaR1Abi, 0x0806D911)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0xC0, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806D93C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806D92D)) return;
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
            rt.r[0] = abi.read32(0x0806D940);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806D935)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn linkHudPanelResetAndDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0806D95C)) return;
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
            rt.r[1] = abi.read32(0x0806D9B4);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x38);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(linkHudPanelDrawViaR1Abi, 0x0806D989)) return;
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
            rt.r[0] = abi.read32(0x0806D9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806D9A5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806D9BC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806D9AD)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn linkHudGridDivDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0806DB38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806DB7B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DB60);
            rt.r[3] = abi.read32(0x0806DB64);
            if (!hw.drawDispatchCall(0x0806DB5D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(17);
            rt.r[0] = abi.read16(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DBC8);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x1);
            rt.r[5] = abi.read32(0x0806DBCC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            if (!hw.drawDispatchCall(0x0806DBA1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(17);
            rt.r[0] = abi.read16(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DBC8);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[4] = abi.read32(0x0806DBCC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            if (!hw.drawDispatchCall(0x0806DBBF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkHudGridDivDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0806DBD0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0806DC68);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(linkFxDivModGridCalcAbi, 0x0806DC1B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DBF8);
            rt.r[3] = abi.read32(0x0806DBFC);
            if (!hw.drawDispatchCall(0x0806DBF5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(17);
            rt.r[0] = abi.read16(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DC6C);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x1);
            rt.r[5] = abi.read32(0x0806DC70);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            if (!hw.drawDispatchCall(0x0806DC41)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(17);
            rt.r[0] = abi.read16(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DC6C);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[4] = abi.read32(0x0806DC70);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            if (!hw.drawDispatchCall(0x0806DC5F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn linkDialogAllocAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x0806DDC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x0806DE18);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.allocProcSlotCall(0x0806DDD1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[12] = rt.r[4];
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[7] = abi.read32(0x0806DE1C);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], 0x6);
            continue :blk 4;
        },
        4 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x88, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[3], true);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x3C, @truncate(rt.r[5]));
            abi.write16(rt.r[2] +% 0x3A, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            if (!abi.call(linkFxPanelClearSlotAbi, 0x0806DE13)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn linkInputSyncClearVariantAAbi() callconv(.c) void {
    if (!abi.enter(0x0806DE9C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x0806DEB4);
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
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0806DEDC);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806DE4C, 0x0806DECD)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x26);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            continue :blk 4;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806DEEF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806DEFC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806DEF7)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn linkInputSyncClearVariantCAbi() callconv(.c) void {
    if (!abi.enter(0x0806DF64)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x3A);
            rt.r[2] = abi.read16(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[4] +% 0x3A, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806DE4C, 0x0806DF7D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0xA0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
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
            rt.r[0] = abi.read32(0x0806DFA4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806DF95)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806DFA8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806DF9D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn linkInputSyncClearVariantDAbi() callconv(.c) void {
    if (!abi.enter(0x0806DFDC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x0806DFF4);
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
            rt.r[1] = abi.read32(0x0806E020);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x38);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0806DE4C, 0x0806E011)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x26);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            continue :blk 4;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E033)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E040);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806E03B)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

