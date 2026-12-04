//! Shared low-ROM cluster helpers migrated out of legacy/.

const std = @import("std");
const rt = @import("runtime");
const lz77 = @import("lz77.zig");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const battle = @import("battle.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const co = @import("co.zig");
const crt = @import("crt.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const link = @import("link.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const menu = @import("menu.zig");
const proc = @import("proc.zig");
const cutscene = @import("cutscene.zig");
const save_flash = @import("save_flash.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const state = @import("state.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const unit = @import("unit.zig");

pub fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}

pub fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

pub fn popReturnTo(comptime reg: u5) void {
    rt.r[reg] = abi.popReg();
    rt.r[15] = rt.r[reg];
    rt.recompReturn(rt.r[reg]);
}

pub fn stmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs) |r| {
        abi.write32(addr, rt.r[r]);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

pub fn ldmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(addr) else rt.bus_read32s(addr);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

pub fn zeroExt16(comptime reg: u5) void {
    abi.setRegNz(&rt.r[reg], rt.r[reg] << 16);
    abi.setRegNz(&rt.r[reg], rt.r[reg] >> 16);
}

pub fn signExt16(comptime reg: u5) void {
    abi.setRegNz(&rt.r[reg], rt.r[reg] << 16);
    abi.setRegNz(&rt.r[reg], rt.asrConst(rt.r[reg], 16));
}

pub fn negNzcv(comptime reg: u5, val: u32) void {
    rt.cpuSub(&rt.r[reg], 0, val, true);
}

pub fn clusterBattleSceneAudioStep(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(8);
        abi.pushLr();
        rt.r[1] = abi.read32(0x08052378);
        abi.setRegNz(&rt.r[0], 0x0);
        abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
        if (!abi.call(ui.legacy_wrap_2.func_08073CA8, 0x08052375)) return;
        abi.fetches(4);
        popReturnTo(0);
        return;
    }
    if (start_block == 2) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[6], 0xB2);
        abi.setRegNz(&rt.r[7], 0xFF);
        abi.setRegNz(&rt.r[7], rt.r[7] << 24);
    }
    // block 3..5
    abi.fetches(30);
    rt.r[3] = abi.read32(0x08078210);
    rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
    rt.r[5] = abi.read8(rt.r[0] +% 0x0);
    rt.r[4] = abi.read32(0x08078214);
    abi.setRegNz(&rt.r[2], 0xF);
    abi.copyRegFlags(&rt.r[0], rt.r[5]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 2);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
    abi.setRegNz(&rt.r[1], rt.r[5] >> 4);
    rt.r[5] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[5], rt.armLsr(rt.r[5], rt.r[1] & 0xFF));
    rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    rt.r[1] = abi.read8(rt.r[0] +% 0x0);
    abi.copyRegFlags(&rt.r[0], rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 2);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 4);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.armLsr(rt.r[0], rt.r[1] & 0xFF));
    rt.r[1] = rt.r[12];
    rt.r[4] = abi.read32(rt.r[1] +% 0x4);
    rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
    abi.copyRegFlags(&rt.r[1], rt.r[7]);
    if (!abi.call(lz77.clearUnpackBufferAbi, 0x08078201)) return;
    abi.fetches(7);
    abi.copyRegFlags(&rt.r[1], rt.r[0]);
    rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
    abi.copyRegFlags(&rt.r[0], rt.r[4]);
    if (!abi.call(lz77.clearUnpackBufferAbi, 0x0807820B)) return;
    abi.fetches(5);
    popRegsSeq(&.{ 4, 5, 6, 7 });
    popReturnTo(1);
}

pub fn clusterProcTreeStep(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(14);
        pushRegs(&.{ 4, 5, 6, 14 });
        abi.copyRegFlags(&rt.r[4], rt.r[1]);
        zeroExt8(4);
        zeroExt8(2);
        rt.r[5] = abi.read32(0x080131D8);
        rt.r[6] = abi.read16(rt.r[5] +% 0x0);
        abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
        abi.copyRegFlags(&rt.r[1], rt.r[4]);
        if (!abi.call(proc.procAnimEntryInitAbi, 0x080131B5)) return;
        abi.fetches(12);
        rt.r[1] = abi.read32(0x080131DC);
        abi.setRegNz(&rt.r[0], rt.r[4] << 1);
        rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
        abi.setRegNz(&rt.r[0], rt.r[0] << 5);
        rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
        abi.setRegNz(&rt.r[1], 0x4);
        abi.write16(rt.r[0] +% 0x12, @truncate(rt.r[1]));
        abi.copyRegFlags(&rt.r[0], rt.r[4]);
        if (!abi.call(proc.procOverlayStepClusterAbi, 0x080131C9)) return;
        abi.fetches(9);
        abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[6]));
        signExt8(4);
        abi.copyRegFlags(&rt.r[0], rt.r[4]);
        popRegsSeq(&.{ 4, 5, 6 });
        popReturnTo(1);
        return;
    }
    if (start_block == 3) {
        abi.fetches(3);
        rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
    }
    abi.fetches(10);
    abi.setRegNz(&rt.r[2], rt.r[0] << 9);
    abi.setRegNz(&rt.r[2], rt.r[2] >> 11);
    abi.setRegNz(&rt.r[0], 0x80);
    abi.setRegNz(&rt.r[0], rt.r[0] << 19);
    abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
    abi.copyRegFlags(&rt.r[0], rt.r[3]);
    if (!abi.call(bios.cpuSetAbi, 0x0801B841)) return;
    abi.fetches(4);
    popReturnTo(0);
}

pub fn clusterHwBgSync(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0800FBE4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(0x0800FBE8);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        3 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x08013A3C);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.callViaR1, 0x08013A2B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            clusterProcOverlayStep(2);
            return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            clusterStateMainInit(4);
            return;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coFlashCallbackInvokeR1Abi, 0x0801B73B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.r[4] << 12);
            rt.r[0] = abi.read32(0x0801B754);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.coFlashBankValidateAbi, 0x0801B74B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            clusterStateMainInit(4);
            return;
        },
        10 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                clusterStateMainInit(6);
                return;
            }
            clusterStateMainInit(5);
            return;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterProcFadeStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state.init.stateSetAnimatorFlagWordAbi, 0x080134DB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                clusterProcOverlayStep(2);
                return;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                clusterProcOverlayStep(2);
                return;
            }
            clusterHwOamDmaFlush(3);
            return;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x4, rt.r[0]);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            clusterCoPortraitStep(1);
            return;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08034C60);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[6] +% 0x4, rt.r[0]);
            rt.r[4] = abi.read8(rt.r[6] +% 0x8);
            rt.r[5] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                clusterHwOamDmaFlush(9);
                return;
            }
            clusterHwOamDmaFlush(7);
            return;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterProcOverlayStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[3] = abi.read32(0x08013A38);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                clusterProcFadeStep(3);
                return;
            }
            clusterProcFadeStep(2);
            return;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x0807844C);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(sound.m4aMPlayTrackStartAbi, 0x0807843B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xC, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn callViaR4Call(comptime ret_addr: u32) bool {
    return abi.call(math.callViaR4, ret_addr);
}

pub fn zeroExt8(comptime reg: u5) void {
    abi.setRegNz(&rt.r[reg], rt.r[reg] << 24);
    abi.setRegNz(&rt.r[reg], rt.r[reg] >> 24);
}

pub fn clusterHwDisplaySetup(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0800F16C);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]);
            return;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(cutscene.cutsceneFlagClearAbi, 0x080182E7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateTriggerTileRectTransitionAbi, 0x080182EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneCursorShadowFillAbi, 0x080182EF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08018328);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[4]));
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0801832C);
            rt.r[1] = abi.read32(0x08018330);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x08018307)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08018334);
            rt.r[1] = abi.read32(0x08018338);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x08018311)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xB3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                clusterProcSlotAlloc(4);
                return;
            }
            clusterProcSlotAlloc(3);
            return;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] << 28);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_C) {
                clusterProcSlotAlloc(6);
                return;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                clusterProcSlotAlloc(6);
                return;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            abi.setRegNz(&rt.r[3], rt.r[3] << 4);
            continue :blk 10;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[4] = rt.r[12];
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_N) {
                clusterProcSlotAlloc(8);
                return;
            }
            clusterProcSlotAlloc(7);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterHwPaletteFlush(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(0x0800FC70);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                clusterProcOverlayStep(2);
                return;
            }
            clusterHwBgSync(3);
            return;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801B728);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(math.callViaR2, 0x0801B71F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            clusterStateMainInit(4);
            return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                clusterHwBgSync(7);
                return;
            }
            clusterHwBgSync(6);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterHwOamDmaFlush(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x0800FD8C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x0800FD90);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x4, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            rt.r[0] = abi.read16(rt.r[1] +% 0x8);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[3]));
            rt.r[0] = abi.read8(rt.r[1] +% 0xA);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x2F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                clusterProcOverlayStep(2);
                return;
            }
            clusterHwPaletteFlush(3);
            return;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.oamPoolClearAllAbi, 0x08014A1B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.oamBufferFastZeroAbi, 0x08014A1F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(sound.m4aSoundClearAbi, 0x08078AC7)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x50, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08078AD8);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            clusterProcFadeStep(9);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterProcSlotAlloc(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x08011198);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x0801119C);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = abi.read32(0x080111A0);
            rt.r[4] = abi.read32(0x080111A4);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x50, true);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0xC, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x0, rt.r[4]);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            clusterProcVramSync(1);
            return;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            popRegsSeq(&.{4});
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterStateMainInit(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(state.init.stateSetScriptModeAndMaskAbi, 0x08018299)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateClearLockAndDecrementRefAbi, 0x0801829D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(0x08018318);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            clusterProcCallbackStep(3);
            return;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            clusterProcCallbackStep(5);
            return;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[5] +% 0x20, rt.r[4]);
            clusterHwBgSync(11);
            return;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807AF18);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                clusterProcCallbackStep(12);
                return;
            }
            clusterProcCallbackStep(10);
            return;
        },
        10 => {
            abi.fetches(10);
            pushRegs(&.{4});
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] ^ rt.r[1]);
            rt.r[12] = rt.r[4];
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_N) {
                clusterProcCallbackStep(14);
                return;
            }
            clusterProcCallbackStep(13);
            return;
        },
        11 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(hw.runtimeLibNoopAbi, 0x0807B517)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            popRegsSeq(&.{15});
            rt.recompReturn(rt.r[15]);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterTurnPhaseStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x080306F8);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x080306FC);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x08030700);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x16, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080306F8);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[9] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[3] = rt.r[12];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[7], 0x36);
            rt.r[7] +%= rt.r[12];
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[1], 0xB);
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[6]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = rt.r[9];
            abi.write8(rt.r[3] +% 0x15, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1C, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1B, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x10);
            rt.r[4] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[6] = abi.read32(0x08030704);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0xD);
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0xC);
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        17 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080782DC);
            rt.r[8] = rt.r[1];
            rt.r[5] = rt.r[8];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 18;
        },
        18 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.m4aSongNumContinueAbi, 0x080782A7)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080782E0);
            abi.write32(rt.r[4] +% 0x18, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xC, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0xC, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        21 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080786EC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080786F0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                clusterM4aPitchStep(5);
                return;
            }
            clusterM4aPitchStep(4);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterM4aTempoStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x080786E8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                clusterTurnPhaseStep(22);
                return;
            }
            clusterTurnPhaseStep(21);
            return;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 8);
            abi.write8(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0xF0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                clusterM4aPitchStep(10);
                return;
            }
            clusterM4aPitchStep(9);
            return;
        },
        else => unreachable,
    }
}

pub fn signExt8(comptime reg: u5) void {
    abi.setRegNz(&rt.r[reg], rt.r[reg] << 24);
    abi.setRegNz(&rt.r[reg], rt.asrConst(rt.r[reg], 24));
}

pub fn clusterProcVramSync(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08010A0C);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]);
            return;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 1;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 1);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 1);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 2);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 3);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 3);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                clusterHwDisplaySetup(13);
                return;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 4);
            if (rt.CPU_Z) {
                clusterHwDisplaySetup(13);
                return;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 4);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn clusterProcCallbackStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(0x080130C8);
            rt.r[3] = abi.read32(0x080130CC);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = abi.read32(0x0801831C);
            rt.r[6] = abi.read32(0x08018320);
            rt.r[3] = abi.read32(0x08018324);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            clusterHwDisplaySetup(1);
            return;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[3], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x08077EF0);
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = abi.read32(rt.r[3] +% 0x2C);
            if (!abi.call(sound.m4aSoundClearStepAbi, 0x08077EDD)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[6]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.write32(rt.r[4] +% 0x2C, rt.r[6]);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            clusterStateMainInit(6);
            return;
        },
        10 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x0807AF1C);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xB3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                clusterCampaignSetupStep(3);
                return;
            }
            clusterCampaignSetupStep(2);
            return;
        },
        13 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_N) {
                clusterCampaignSetupStep(5);
                return;
            }
            clusterCampaignSetupStep(4);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterCoPortraitStep(start_block: u32) void {
    switch (start_block) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0801B724);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                clusterHwPaletteFlush(6);
                return;
            }
            clusterHwPaletteFlush(4);
            return;
        },
        1 => {
            abi.fetches(4);
            abi.write8(rt.r[6] +% 0x7, @truncate(rt.r[7]));
            clusterProcFadeStep(7);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterM4aPitchStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(37);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x080785AC);
            abi.setRegNz(&rt.r[0], 0x8F);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x080785B0);
            abi.setRegNz(&rt.r[0], 0x77);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080785B4);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x14, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x080785B8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080785BC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080785C0);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(0x080785C4);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(42);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x080785C8);
            rt.r[0] = abi.read32(0x080785CC);
            abi.write32(rt.r[1] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read32(0x080785D0);
            abi.write32(rt.r[1] +% 0x44, rt.r[0]);
            rt.r[0] = abi.read32(0x080785D4);
            abi.write32(rt.r[1] +% 0x4C, rt.r[0]);
            rt.r[0] = abi.read32(0x080785D8);
            abi.write32(rt.r[1] +% 0x70, rt.r[0]);
            rt.r[0] = abi.read32(0x080785DC);
            abi.write32(rt.r[1] +% 0x74, rt.r[0]);
            rt.r[0] = abi.read32(0x080785E0);
            abi.write32(rt.r[1] +% 0x78, rt.r[0]);
            rt.r[0] = abi.read32(0x080785E4);
            abi.write32(rt.r[1] +% 0x7C, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x80, true);
            rt.r[0] = abi.read32(0x080785E8);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x84, true);
            rt.r[0] = abi.read32(0x080785EC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.write32(rt.r[4] +% 0x1C, rt.r[5]);
            rt.r[0] = abi.read32(0x080785F0);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[0] = abi.read32(0x080785F4);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read32(0x080785F8);
            abi.write32(rt.r[4] +% 0x30, rt.r[0]);
            rt.r[0] = abi.read32(0x080785FC);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[2] = abi.read32(0x08078600);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(bios.cpuSetAbi, 0x08078577)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x11);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1B, true);
            abi.setRegNz(&rt.r[0], 0x22);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x25, true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1B, true);
            abi.setRegNz(&rt.r[0], 0x44);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x88);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x0, rt.r[6]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080786EC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(47);
            rt.r[0] = abi.read32(0x080786F4);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x080786F8);
            abi.setRegNz(&rt.r[0], 0x8F);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[2] = abi.read32(0x080786FC);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08078700);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08078704);
            abi.setRegNz(&rt.r[2], 0xD4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08078708);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[2], 0x98);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x0807870C);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08078710);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[2] = abi.read32(0x08078714);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(bios.cpuSetAbi, 0x080786B5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08078718);
            abi.write32(rt.r[5] +% 0x38, rt.r[0]);
            rt.r[0] = abi.read32(0x0807871C);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            abi.write32(rt.r[5] +% 0x30, rt.r[0]);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[4] = abi.read32(0x08078720);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(lz77.readUnpackChannelByteAbi, 0x080786D3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.write32(rt.r[5] +% 0x34, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 11);
            if (!abi.call(sound.m4aSongNumStartAbi, 0x080786DD)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08078724);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 12);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0xB0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 14);
            rt.r[2] = abi.read32(0x08078860);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0xF0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 12);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(sound.m4aSoundMainLoopAbi, 0x08078849)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.m4aSongNumStartAbi, 0x0807884F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807885C);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            clusterM4aMPlayStartStep(6);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterCampaignSetupStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(0x08036490);
            rt.r[3] = abi.read32(0x08036494);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            clusterStateBattleStep(1);
            return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xB4, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x5A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                clusterHwDisplaySetup(8);
                return;
            }
            clusterHwDisplaySetup(7);
            return;
        },
        4 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                clusterHwDisplaySetup(13);
                return;
            }
            clusterHwDisplaySetup(9);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterUiMenuStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x08042E58);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[5] = abi.read32(0x08042E5C);
            rt.r[6] = abi.read32(0x08042E60);
            rt.r[4] = abi.read32(0x08042E64);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x08042E68);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.write8(rt.r[5] +% 0x5, @truncate(rt.r[4]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0xF0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                clusterM4aTempoStep(3);
                return;
            }
            clusterM4aTempoStep(1);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterM4aMPlayStartStep(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{7});
            rt.r[0] = abi.read32(0x080782C0);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x080782C4);
            rt.r[2] = abi.read32(0x080782C8);
            if (!abi.call(bios.cpuSetAbi, 0x0807826F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080782CC);
            if (!abi.call(sound.m4aMPlayTempoControlAbi, 0x08078275)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080782D0);
            if (!abi.call(sound.m4aMPlayPitchControlAbi, 0x0807827B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080782D4);
            if (!abi.call(sound.m4aSongNumStartOrChangeAbi, 0x08078281)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080782D8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                clusterTurnPhaseStep(20);
                return;
            }
            clusterTurnPhaseStep(17);
            return;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[4], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                clusterUiMenuStep(3);
                return;
            }
            clusterUiMenuStep(2);
            return;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn clusterStateBattleStep(start_block: u32) void {
    blk: switch (start_block) {
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08036498);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!dma.enqueueOrCopyAbiCall(0x0803648B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn bxRegLegacy(comptime addr: u32, comptime reg: u5) void {
    if (!abi.enter(addr)) return;
    abi.fetches(3);
    dispatch.awre_cpu_bx(rt.r[reg]);
}

pub fn asrConst(v: u32, comptime shift: u5) u32 {
    return @bitCast(@as(i32, @bitCast(v)) >> shift);
}

pub fn tailCall0(comptime addr: u32, comptime target: fn () callconv(.c) void) void {
    if (!abi.enter(addr)) return;
    abi.fetches(3);
    target();
}

pub fn popReturnFetches4Legacy(comptime addr: u32) void {
    if (!abi.enter(addr)) return;
    abi.fetches(4);
    abi.popReturn();
}
