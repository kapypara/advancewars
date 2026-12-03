//! Lifted Advance Wars UI, menus, result screens, BG tilemaps & fade transitions (`0x0803D038..0x0807660C`).

const std = @import("std");
const rt = @import("runtime");
const ai_actions = @import("../ai_actions.zig");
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


pub fn writeTilemapScreenEntry(comptime base_pool_ref: u32) void {
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tile: u16 = @truncate(rt.r[0]);
    const cell_idx: u16 = @truncate(rt.r[1]);
    const pal: u16 = @truncate(rt.r[2]);
    const extra: u16 = @truncate(rt.r[3]);
    const base = abi.read32(base_pool_ref);
    const dst = base +% (@as(u32, cell_idx) << 1);
    const entry = facade.hud.encodeScreenEntry(tile, pal, extra);
    abi.write16(dst, entry);

    rt.r[1] = dst;
    rt.r[2] = @as(u32, pal) << 12;
    rt.r[3] = @as(u32, extra) << 10;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(entry);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn bumpUiDirtyCounter(comptime ptr_pool_ref: u32) u32 {
    const base = abi.read32(abi.read32(ptr_pool_ref));
    const ctr_addr = base +% 0x2D;
    const next: u32 = @as(u32, abi.read8(ctr_addr)) +% 1;
    abi.write8(ctr_addr, @truncate(next));
    return ctr_addr;
}


pub fn uiResetCursorDirty(comptime ptr_pool_ref: u32) void {
    abi.fetches(9);
    const ctr = bumpUiDirtyCounter(ptr_pool_ref);
    rt.r[1] = abi.read8(ctr);
    rt.r[0] = ctr;
    abi.retLr();
}


pub fn uiSetMode16AndBump(comptime ptr_pool_ref: u32) void {
    abi.fetches(11);
    const panel = rt.r[0];
    const ctr = bumpUiDirtyCounter(ptr_pool_ref);
    const val = abi.read8(ctr);
    abi.write16(panel +% 0x26, 0x10);
    rt.r[2] = val;
    rt.r[1] = 0x10;
    abi.retLr();
}


pub fn uiSetActiveItem(comptime ptr_pool_ref: u32, comptime has_field_38: bool) void {
    abi.fetches(if (has_field_38) 24 else 22);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const panel = rt.r[0];
    const arg1 = rt.r[1];
    const slot_idx = rt.r[2];
    const arg3 = rt.r[3];
    abi.write16(panel +% 0x26, 0xB);
    abi.write16(panel +% 0x1C, @truncate(slot_idx));
    abi.write16(panel +% 0x28, @truncate(arg1));
    if (has_field_38) {
        abi.write16(panel +% 0x38, 0x4E);
    }
    abi.write16(panel +% 0x24, @truncate(arg3));

    const mgr_base = abi.read32(abi.read32(ptr_pool_ref));
    const slot_off = slot_idx << 2;
    abi.write32(mgr_base +% 0x48 +% slot_off, panel);
    const ctr = mgr_base +% 0x2D;
    const next: u32 = @as(u32, abi.read8(ctr)) +% 1;
    abi.write8(ctr, @truncate(next));

    rt.r[1] = mgr_base +% 0x48 +% slot_off;
    rt.r[2] = slot_off;
    rt.r[3] = ctr;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(next);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn uiSetFadeMaskFFFE(comptime mask_pool_ref: u32) void {
    abi.fetches(7);
    const mask = abi.read32(mask_pool_ref);
    abi.write16(rt.r[0] +% 0x3C, @truncate(mask));
    abi.write16(rt.r[0] +% 0x3A, 0);
    rt.r[2] = 0;
    rt.r[1] = mask;
    abi.retLr();
}


pub fn uiBumpAndSetFade2(comptime ptr_pool_ref: u32) void {
    abi.fetches(13);
    const ctr = bumpUiDirtyCounter(ptr_pool_ref);
    const next = abi.read8(ctr);
    abi.write16(rt.r[0] +% 0x3C, 2);
    abi.write16(rt.r[0] +% 0x3A, 0);
    rt.r[3] = 0;
    rt.r[2] = next;
    rt.r[1] = 2;
    abi.retLr();
}


pub fn uiApplyBlendReset(comptime ctrl_ref: u32, comptime val_a_ref: u32, comptime val_b_ref: u32, comptime val_a: u16, comptime val_b: u16, comptime tail_kind: u8) void {
    abi.fetches(switch (tail_kind) {
        0 => 49,
        1 => 44,
        2 => 39,
        3 => 50,
        else => unreachable,
    });
    if (tail_kind != 2) {
        abi.pushLr();
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[4]);
    }
    const ctrl = abi.read32(ctrl_ref);
    const b0: u32 = ((abi.read8(ctrl) & 0x3F) | 0x40) & 0xE0;
    abi.write8(ctrl, @truncate(b0));
    const b1: u32 = (abi.read8(ctrl +% 1) | 0x0F) & @as(u32, @bitCast(-@as(i32, 0x11)));
    abi.write8(ctrl +% 1, @truncate(b1));

    const addr_a = abi.read32(val_a_ref);
    abi.write16(addr_a, val_a);
    const addr_b = abi.read32(val_b_ref);
    abi.write16(addr_b, val_b);

    switch (tail_kind) {
        0 => {
            abi.write16(rt.r[0] +% 0x44, 0x19);
            abi.write32(rt.r[0] +% 0x2C, 0x200);
            rt.r[1] = 0x200;
            rt.r[2] = rt.r[0] +% 0x44;
            rt.r[3] = ctrl;
            rt.updateNz(0x200);
        },
        1 => {
            abi.write16(rt.r[0] +% 0x44, 0);
            rt.r[0] +%= 0x44;
            rt.r[1] = 0;
            rt.r[2] = val_b;
            rt.r[3] = ctrl;
            rt.updateNz(0);
        },
        2 => {
            rt.r[2] = ctrl;
            rt.r[1] = addr_b;
            abi.setRegNz(&rt.r[0], val_b);
            abi.retLr();
            return;
        },
        3 => {
            const base_obj = rt.r[0];
            abi.write16(base_obj +% 0x1C, 1);
            abi.write16(base_obj +% 0x42, 0);
            abi.write16(base_obj +% 0x44, 0);
            rt.r[0] = base_obj +% 0x44;
            rt.r[1] = base_obj +% 0x42;
            rt.r[2] = 0;
            rt.r[3] = ctrl;
        },
        else => unreachable,
    }

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn callUiPanelMode16(comptime mode: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = mode;
    abi.setRegNz(&rt.r[1], 0x10);
    if (!abi.call(low_peel_6.func_08018D84, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn sendPacket4(
    comptime tag: u8,
    comptime pkt_ref: u32,
    comptime state_ref: u32,
    comptime extra_ref: ?u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(if (extra_ref != null) 21 else 15);
    abi.pushLr();
    const pkt = abi.read32(pkt_ref);
    const state = abi.read32(abi.read32(state_ref));
    abi.write8(pkt, tag);
    abi.write8(pkt +% 1, abi.read8(state +% 6));
    if (extra_ref) |tbl_ref| {
        const slot_signed: u32 = @bitCast(abi.signExtend8(abi.read8(state +% 6)));
        const tbl_addr = abi.read32(tbl_ref) +% slot_signed +% 0x3E;
        abi.write16(pkt +% 2, abi.read8(tbl_addr));
    } else {
        abi.write16(pkt +% 2, 0);
    }
    rt.r[0] = pkt;
    abi.setRegNz(&rt.r[1], 4);
    if (!abi.call(state_mod.enqueueLinkSendPacket, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn spawnProcZero(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn endProcPool(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    if (!abi.call(low_peel_6.func_0801329C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn spawnBannerProc3291C(comptime id: u32, comptime x_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(8);
    abi.pushLr();
    rt.r[1] = abi.read32(x_ref);
    abi.setRegNz(&rt.r[0], id);
    abi.setRegNz(&rt.r[2], 0xE);
    if (!abi.call(facade.legacy_wrap_1.func_0803291C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn checkProcActive(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    if (!abi.call(proc_mod.func_08013B70, ret_addr)) return;
    abi.fetches(11);
    const active = abi.signExtend8(@truncate(rt.r[0])) != -1;
    abi.setRegNz(&rt.r[0], @intFromBool(active));
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn callUI18400Pool(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(ptr_ref);
    if (!abi.call(low_peel_6.func_08018400, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callMenuAction353A8(comptime mode: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], mode);
    if (!abi.call(turn.legacy_wrap.func_080353A8, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callUIProc31E0(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callUIWindow11060(
    comptime mode_val: ?u8,
    comptime mode_ref: ?u32,
    comptime a0_ref: u32,
    comptime a1_ref: u32,
    comptime a2_ref: u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(if (mode_val != null) 11 else 8);
    abi.pushLr();
    if (mode_val) |m| {
        abi.write8(abi.read32(mode_ref.?) +% 1, m);
    }
    rt.r[0] = abi.read32(a0_ref);
    rt.r[1] = abi.read32(a1_ref);
    rt.r[2] = abi.read32(a2_ref);
    if (!abi.call(proc_mod.func_08011060, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn queryUI13BA0(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    if (!abi.call(proc_mod.func_08013BA0, ret_addr)) return;
    abi.fetches(6);
    rt.r[0] &= 0xFF;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn callUIStep3DD24(comptime step: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], step);
    if (!abi.call(low_peel_8.func_0803DD24, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callUIProc320C(comptime def_ref: u32, comptime mode: u32, comptime clear_flag_ref: ?u32, comptime ret_addr: u32) void {
    abi.fetches(if (clear_flag_ref != null) 9 else 7);
    abi.pushLr();
    if (clear_flag_ref) |flag_ref| {
        abi.write8(abi.read32(flag_ref) +% 1, 0);
    }
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], mode);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn allocProcWorkBuf(comptime slot_ref: u32, comptime byte_size: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(slot_ref);
    abi.setRegNz(&rt.r[0], byte_size);
    if (!abi.call(low_peel_3.func_08012D8C, ret_addr)) return;

    abi.fetches(6);
    abi.write32(rt.r[4], rt.r[0]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn freeProcWorkBuf(comptime slot_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(abi.read32(slot_ref));
    if (!abi.call(low_peel_3.func_08012E14, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn applyBlendSceneSetup(
    comptime reg_ref: u32,
    comptime bldcnt_ref: u32,
    comptime bldy_ref: u32,
    comptime mode_bits: u8,
    comptime fetches_after: u32,
) void {
    abi.fetches(fetches_after);
    const dispcnt = abi.read32(reg_ref);
    abi.write8(dispcnt, (abi.read8(dispcnt) & 0x3F) | mode_bits);
    abi.write8(dispcnt +% 1, abi.read8(dispcnt +% 1) | 0x18);
    rt.r[1] = abi.read32(bldcnt_ref);
    abi.write16(rt.r[1], 0xF);
    rt.r[2] = dispcnt;
    rt.r[1] = abi.read32(bldy_ref);
    abi.setRegNz(&rt.r[0], 6);
    abi.write16(rt.r[1], 6);
}


pub fn callUI18400Direct(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(ptr_ref);
    if (!abi.call(low_peel_6.func_08018400, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callVoidForward(comptime target: fn () callconv(.c) void, comptime ret_addr: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(target, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callUISet2ESpawn320C(comptime ptr_ref: u32, comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(11);
    abi.pushLr();
    rt.r[1] = abi.read32(abi.read32(ptr_ref)) +% 0x2E;
    abi.write8(rt.r[1], @truncate(rt.r[0]));
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callUIMaskU16Step53368(comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFFFF;
    if (!abi.call(low_peel_8.func_08053368, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callMenuMetric54BA8(comptime tbl_ref: u32, comptime idx_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(19);
    abi.pushLr();
    rt.r[3] = abi.read32(tbl_ref);
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(idx_ref))));
    const off = ((idx << 1) +% idx) << 5;
    rt.r[0] = abi.read16(off +% rt.r[3] +% 0x30);
    rt.r[1] = abi.read16(off +% (rt.r[3] +% 0x34));
    if (!abi.call(facade.legacy_wrap_2.func_08054BA8, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn checkUIProc13B70Active(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    if (!abi.call(proc_mod.func_08013B70, ret_addr)) return;

    abi.fetches(11);
    const inverted: u32 = @bitCast(~abi.signExtend8(@truncate(rt.r[0])));
    var neg_inv: u32 = undefined;
    rt.cpuSub(&neg_inv, 0, inverted, true);
    const res = (neg_inv | inverted) >> 31;
    rt.cpuAdd(&rt.r[0], res, 0, true);
    rt.r[1] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}


pub fn callUI6CB50(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(ptr_ref);
    if (!abi.call(low_peel_5.func_0806CB50, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn callUI6CF28(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[1] = abi.read32(ptr_ref);
    if (!abi.call(low_peel_2.func_0806CF28, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn spawnProcOffsetSet1E(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 3);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;

    abi.fetches(11);
    abi.write32(rt.r[0] +% 0x28, 0x1E);
    abi.write32(rt.r[0] +% 0x2C, @bitCast(@as(i32, -1)));
    abi.write16(rt.r[0] +% 0x44, 0xE);
    rt.r[0] +%= 0x44;
    abi.setRegNz(&rt.r[1], 0xE);
    abi.popReturn();
}


pub fn setByteFlagSpawnUI320C(comptime flag_ref: u32, comptime flag_val: u8, comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(10);
    abi.pushLr();
    abi.write8(abi.read32(flag_ref), flag_val);
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 2);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn setUIWait114B0(comptime wait_neg: u32, comptime status_val: u16, comptime ret_addr: u32) void {
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = @as(u32, 0) -% wait_neg;
    if (!abi.call(low_peel_6.func_080114B0, ret_addr)) return;

    abi.fetches(8);
    rt.r[4] +%= 0x44;
    abi.setRegNz(&rt.r[0], status_val);
    abi.write16(rt.r[4], status_val);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn popReturnR1Ui() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn setBgPrioritiesAndSync(
    comptime r0_ref: u32,
    comptime r1_ref: u32,
    comptime r2_ref: u32,
    comptime r3_ref: u32,
    comptime bg1_prio: u8,
    comptime bg2_prio: u8,
    comptime ret1: u32,
    comptime ret2: u32,
) void {
    abi.fetches(30);
    abi.pushLr();
    const mask: u8 = ~@as(u8, 3);
    const p0 = abi.read32(r0_ref);
    abi.write8(p0, abi.read8(p0) & mask);
    const p1 = abi.read32(r1_ref);
    abi.write8(p1, (abi.read8(p1) & mask) | bg1_prio);
    const p2 = abi.read32(r2_ref);
    const old_b2 = abi.read8(p2);
    abi.write8(p2, (old_b2 & mask) | bg2_prio);
    const p3 = abi.read32(r3_ref);
    const old_b3 = abi.read8(p3);
    abi.write8(p3, old_b3 | 3);
    rt.r[1] = p3;
    rt.r[2] = old_b3;
    rt.r[3] = old_b2;
    abi.setRegNz(&rt.r[0], old_b3 | 3);
    if (!abi.call(hw.clearWindowShadows, ret1)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_3.func_080104D4, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn setActiveCursorModeAndNotify(comptime flag: u32, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const id = rt.r[0] & 0xFF;
    rt.updateNz(id);
    rt.r[4] = id;
    rt.r[0] = id;
    if (!abi.call(facade.legacy_wrap_2.func_08026118, ret1)) return;
    abi.fetches(6);
    rt.r[0] = id;
    abi.setRegNz(&rt.r[1], flag);
    if (!abi.call(battle.combat_flow.launchCombatResolution, ret2)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn sumDualMapChecks(comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_arg = rt.r[0];
    rt.r[5] = saved_arg;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(unit.records.resupplyUnitAmmo, ret1)) return;

    abi.fetches(7);
    const first_res = rt.r[0];
    rt.r[4] = first_res;
    rt.r[0] = saved_arg;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(unit.records.resupplyUnitFuel, ret2)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], first_res +% rt.r[0]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnR1Ui();
}


pub fn syncUi25C70AndSpawn(comptime proc_ref: u32, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.records.collectAttackTargetsInRange, ret1)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn fillBoxWith174ThenSync(
    comptime call_first: fn () callconv(.c) void,
    comptime box_ref: u32,
    comptime sp0: u32,
    comptime a1: u32,
    comptime a2: u32,
    comptime a3: u32,
    comptime sync_41328: bool,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(if (sync_41328) 15 else 6);
    abi.pushLr();
    rt.r[13] -%= 8;
    if (!sync_41328) {
        if (!abi.call(call_first, r0)) return;
        abi.fetches(13);
    }
    abi.write32(rt.r[13], sp0);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = abi.read32(box_ref);
    abi.setRegNz(&rt.r[1], a1);
    abi.setRegNz(&rt.r[2], a2);
    abi.setRegNz(&rt.r[3], a3);
    if (!abi.call(hw.func_08010C70, if (sync_41328) r0 else r1)) return;
    if (sync_41328) {
        abi.fetches(4);
        if (!abi.call(call_first, r1)) return;
    }
    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011804, r2)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}


pub fn dmaPaletteAndResetPanel(
    comptime src1_ref: u32,
    comptime dst1_ref: u32,
    comptime src2_ref: ?u32,
    comptime dst2_ref: ?u32,
    comptime reset_ref: u32,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(if (src2_ref != null) 10 else 9);
    abi.pushLr();
    if (src2_ref != null) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[4]);
        rt.r[4] = @as(u32, 0x80) << 1;
    }
    rt.r[0] = abi.read32(src1_ref);
    rt.r[1] = abi.read32(dst1_ref);
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << 1);
    if (!abi.call(dma.copyAutoAbi, r0)) return;
    if (src2_ref) |s2| {
        abi.fetches(7);
        rt.r[0] = abi.read32(s2);
        rt.r[1] = abi.read32(dst2_ref.?);
        rt.r[2] = @as(u32, 0x80) << 1;
        if (!abi.call(dma.copyAutoAbi, r1)) return;
    }
    abi.fetches(5);
    rt.r[0] = abi.read32(reset_ref);
    if (!abi.call(low_peel_3.func_0800FC74, if (src2_ref != null) r2 else r1)) return;
    abi.fetches(if (src2_ref != null) 5 else 4);
    if (src2_ref != null) {
        rt.r[4] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    abi.popReturn();
}


pub fn clearPalAndDraw1B888(
    comptime clear_ref: u32,
    comptime tbl2_ref: u32,
    comptime tbl3_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
) void {
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const x_u16 = rt.r[0] & 0xFFFF;
    const y_u16 = rt.r[1] & 0xFFFF;
    rt.r[4] = x_u16;
    rt.r[5] = y_u16;
    rt.r[0] = abi.read32(clear_ref);
    abi.setRegNz(&rt.r[1], @as(u32, 0x9C) << 2);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, ret1)) return;

    abi.fetches(12);
    rt.r[4] = @bitCast(abi.signExtend16(@truncate(x_u16)));
    rt.r[5] = @bitCast(abi.signExtend16(@truncate(y_u16)));
    rt.r[0] = rt.r[4];
    rt.r[1] = rt.r[5];
    rt.r[2] = abi.read32(tbl2_ref);
    rt.r[3] = abi.read32(tbl3_ref);
    if (!abi.call(hw.func_0801B888, ret2)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn spawnUiProcAndZeroArg(comptime proc_ref: u32, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const proc = abi.read32(proc_ref);
    rt.r[4] = proc;
    rt.r[0] = proc;
    if (!abi.call(low_peel_6.func_0801329C, ret1)) return;
    abi.fetches(6);
    rt.r[0] = proc;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret2)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn spawn48WindowWithMode(
    comptime flag_5c: u8,
    comptime proc_ref: u32,
    comptime mgr_ref: u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved = rt.r[0];
    const mode = rt.r[1] & 0xFF;
    rt.r[5] = saved;
    rt.r[4] = mode;
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return;

    abi.fetches(23);
    const mgr = abi.read32(abi.read32(mgr_ref));
    abi.write8(mgr +% 0x5C, flag_5c);
    abi.write8(mgr +% 0x5E, @truncate(mode));
    abi.write8(mgr +% 0x5F, @truncate(mode << 1));
    abi.write8(mgr +% 0x60, @truncate(mode << 3));
    abi.write32(mgr +% 0x58, saved);
    rt.r[0] = mgr;
    rt.r[1] = mode << 1;
    rt.r[2] = abi.read32(mgr_ref);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn openOverlayTilemap4C7C0(
    comptime init_first_pal: bool,
    comptime pal_or_proc_ref: u32,
    comptime state_ref: u32,
    comptime tbl2_ref: u32,
    comptime off_ref: u32,
    comptime stack_flag: u32,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(if (init_first_pal) 9 else 7);
    abi.pushLr();
    rt.r[13] -%= 4;
    if (init_first_pal) {
        rt.r[0] = abi.read32(pal_or_proc_ref);
        abi.setRegNz(&rt.r[1], 0x80);
        abi.setRegNz(&rt.r[2], 0x20);
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, r0)) return;
    } else {
        rt.r[0] = abi.read32(pal_or_proc_ref);
        if (!abi.call(low_peel_6.func_0801329C, r0)) return;
    }

    abi.fetches(21);
    const st = abi.read32(abi.read32(state_ref));
    const sx = abi.read16(st +% 0x1E);
    const sy = abi.read16(st +% 0x20);
    const row_byte = ((@as(u32, sx -% sy) << 25) +% (@as(u32, 0xA0) << 19)) >> 24;
    abi.write32(rt.r[13], stack_flag);
    abi.setRegNz(&rt.r[0], 1);
    rt.r[1] = row_byte;
    rt.r[2] = abi.read32(tbl2_ref);
    rt.r[3] = abi.read8(sx +% abi.read32(off_ref));
    if (!abi.call(facade.legacy_wrap_2.func_0804C7C0, r1)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011804, r2)) return;

    abi.fetches(5);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn callFn0And1(comptime step_fn: fn () callconv(.c) void, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(step_fn, ret1)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(step_fn, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn drawPanelCopy1B888(comptime tbl_copy: u32, comptime tbl_pal: u32, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const panel_ptr = rt.r[0];
    rt.r[4] = panel_ptr;
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(tbl_copy);
    abi.setRegNz(&rt.r[2], 8);
    if (!abi.call(low_peel_5.func_0807A8A0, ret1)) return;

    abi.fetches(21);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(panel_ptr +% 0x28)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(panel_ptr +% 0x2A) +% 0xC));
    rt.r[2] = abi.read32(tbl_pal);
    const idx = abi.read8(panel_ptr +% 0x48);
    rt.r[4] = idx;
    rt.r[3] = (abi.read16(rt.r[13] +% (@as(u32, idx) << 1)) +% (@as(u32, 0xC0) << 7)) & 0xFFFF;
    if (!abi.call(hw.func_0801B888, ret2)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn dialoguePortraitWordAddr(idx: u32, comptime tbl_ptr: u32, comptime state_ptr: u32, comptime aux_ptr: u32) u32 {
    const tbl = abi.read32(tbl_ptr);
    const state = abi.read32(state_ptr);
    const aux = abi.read32(aux_ptr);
    const slot_base = (idx *% 36) +% state;
    const sub_idx = abi.read8(aux +% 0x20);
    const row = abi.read8(slot_base +% 0xB);
    return (row +% (sub_idx *% 7)) *% 4 +% (tbl +% 4);
}


pub fn fillDualBgBoxesAndFlush(
    comptime buf_ref: u32,
    comptime y1: u32,
    comptime h1: u32,
    comptime y2: u32,
    comptime w2: u32,
    comptime h2: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) bool {
    abi.fetches(14);
    const bg_buf = abi.read32(buf_ref);
    const fill_tile: u32 = 0x174;
    abi.write32(rt.r[13], h1);
    abi.write32(rt.r[13] +% 4, fill_tile);
    rt.r[0] = bg_buf;
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], y1);
    abi.setRegNz(&rt.r[3], 0x10);
    if (!abi.call(hw.func_08010C70, ret1)) return false;

    abi.fetches(11);
    abi.write32(rt.r[13], h2);
    abi.write32(rt.r[13] +% 4, fill_tile);
    rt.r[0] = bg_buf;
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], y2);
    abi.setRegNz(&rt.r[3], w2);
    if (!abi.call(hw.func_08010C70, ret2)) return false;

    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011804, ret3)) return false;
    return true;
}


pub fn drawAnimatedMenuIconPalette(
    comptime has_stack_idx: bool,
    comptime tbl_ref: u32,
    comptime cnt_ref: u32,
    comptime spr_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) void {
    abi.fetches(if (has_stack_idx) 23 else 18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const sx: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const sy: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    const tile_lo = rt.r[2] & 0xFFFF;
    const pal_bank = rt.r[3] & 0xFFFF;
    const gfx = if (has_stack_idx)
        abi.read32(abi.read32(tbl_ref) +% ((abi.read32(rt.r[13] +% 0xC) & 0xFFFF) << 2))
    else
        abi.read32(tbl_ref);

    rt.r[0] = sx;
    rt.r[1] = sy;
    rt.r[2] = gfx;
    abi.setRegNz(&rt.r[3], tile_lo | ((pal_bank & 0xF) << 12));
    if (!abi.call(hw.func_0801B888, ret1)) return;

    abi.fetches(8);
    abi.setRegNz(&rt.r[0], abi.read32(abi.read32(cnt_ref)) >> 2);
    abi.setRegNz(&rt.r[1], 0xF);
    if (!abi.call(math.func_0807B6AC, ret2)) return;

    abi.fetches(14);
    rt.r[0] = abi.read32(spr_ref) +% (rt.r[0] << 1);
    abi.setRegNz(&rt.r[1], ((pal_bank +% 0x10) << 5) +% 0xE);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, ret3)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub const UiAnimatorMode = enum {
    add160_a3_arr_shr2,
    addd4_rom2f_add2,
    direct_a4_u8,
    fixed2f8_a2,
    fixed2f8_a2_prio1,
    add_pool_3_shr4,
    stack_a2_a3_shr4,
    fixed_0_6,
};


pub const UiAnimatorSpawnCfg = struct {
    mode: UiAnimatorMode,
    entry_fetches: u32,
    high_regs: u8,
    pool0: u32,
    pool1: u32,
    pool2: u32 = 0,
    pool3: u32 = 0,
    finish_90c: bool,
    tail_scale: u32,
    ret_spawn: u32,
    ret_anim: u32,
    ret_pos: u32,
    ret_f0: u32,
    ret_f1: u32,
    ret_prio: u32 = 0,
    ret_t0: u32,
    ret_t1: u32,
};


pub fn spawnUiAnimatorSlot(comptime cfg: UiAnimatorSpawnCfg) void {
    abi.fetches(cfg.entry_fetches);
    const entry_sp = rt.r[13];
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    if (cfg.high_regs >= 3) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], saved_r10);
    }
    if (cfg.high_regs >= 2) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], saved_r9);
    }
    if (cfg.high_regs >= 1) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], saved_r8);
    }
    rt.r[13] -%= 4;

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    const a4 = switch (cfg.mode) {
        .direct_a4_u8 => abi.read32(entry_sp) & 0xFF,
        .stack_a2_a3_shr4 => abi.read32(entry_sp),
        else => 0,
    };

    rt.r[0] = abi.read32(cfg.pool0);
    rt.r[2] = switch (cfg.mode) {
        .stack_a2_a3_shr4 => a4,
        else => abi.read32(cfg.pool1),
    };
    abi.write32(rt.r[13], 0);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(low_peel_10.func_080133C0, cfg.ret_spawn)) return;

    abi.fetches(switch (cfg.mode) {
        .add160_a3_arr_shr2 => 15,
        .addd4_rom2f_add2 => 17,
        .direct_a4_u8, .stack_a2_a3_shr4, .fixed_0_6 => 10,
        .fixed2f8_a2, .fixed2f8_a2_prio1 => 11,
        .add_pool_3_shr4 => 14,
    });
    const slot_i32 = abi.signExtend8(@truncate(rt.r[0]));
    const slot: u32 = @bitCast(slot_i32);
    rt.r[0] = slot;
    switch (cfg.mode) {
        .add160_a3_arr_shr2 => {
            rt.r[1] = (a2 +% 0x160) & 0xFFFF;
            rt.r[2] = a3;
        },
        .addd4_rom2f_add2 => {
            rt.r[1] = (a2 +% 0xD4) & 0xFFFF;
            rt.r[2] = abi.read8(abi.read32(abi.read32(cfg.pool2)) +% 0x2F) +% 2;
        },
        .direct_a4_u8, .stack_a2_a3_shr4 => {
            rt.r[1] = a2;
            rt.r[2] = a3;
        },
        .fixed2f8_a2, .fixed2f8_a2_prio1 => {
            rt.r[1] = 0x2F8;
            rt.r[2] = a2;
        },
        .add_pool_3_shr4 => {
            rt.r[1] = (a2 +% abi.read32(cfg.pool2)) & 0xFFFF;
            abi.setRegNz(&rt.r[2], 3);
        },
        .fixed_0_6 => {
            abi.setRegNz(&rt.r[1], 0);
            abi.setRegNz(&rt.r[2], 6);
        },
    }
    if (!abi.call(proc_mod.func_0801381C, cfg.ret_anim)) return;

    abi.fetches(switch (cfg.mode) {
        .add160_a3_arr_shr2, .addd4_rom2f_add2, .add_pool_3_shr4 => 13,
        else => 11,
    });
    rt.r[0] = slot;
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(a0)));
    rt.r[2] = @bitCast(abi.signExtend16(@truncate(a1)));
    if (!abi.call(sprite_anim.func_08013550, cfg.ret_pos)) return;

    switch (cfg.mode) {
        .add160_a3_arr_shr2, .direct_a4_u8, .add_pool_3_shr4, .stack_a2_a3_shr4 => {
            const arr_pool = switch (cfg.mode) {
                .add160_a3_arr_shr2, .direct_a4_u8 => cfg.pool2,
                .add_pool_3_shr4 => cfg.pool3,
                .stack_a2_a3_shr4 => cfg.pool1,
                else => unreachable,
            };
            const field_val: u16 = switch (cfg.mode) {
                .add160_a3_arr_shr2 => @truncate(a2 >> 2),
                .direct_a4_u8 => @truncate(a4),
                .add_pool_3_shr4, .stack_a2_a3_shr4 => @truncate(a2 >> 4),
                else => unreachable,
            };
            abi.fetches(if (cfg.mode == .direct_a4_u8) 12 else 13);
            abi.write16(abi.read32(arr_pool) +% (slot *% 0x60) +% 0x1C, field_val);
        },
        else => abi.fetches(5),
    }

    rt.r[0] = slot;
    if (!abi.call(proc_mod.func_080147B8, cfg.ret_f0)) return;

    abi.fetches(5);
    rt.r[0] = slot;
    if (!abi.call(if (cfg.finish_90c) sprite_anim.func_0801490C else sprite_anim.func_080148DC, cfg.ret_f1)) return;

    if (cfg.ret_prio != 0) {
        abi.fetches(6);
        rt.r[0] = slot;
        abi.setRegNz(&rt.r[1], 1);
        if (!abi.call(low_peel_3.func_080136A4, cfg.ret_prio)) return;
    }

    abi.fetches(8);
    rt.r[0] = slot;
    rt.r[1] = cfg.tail_scale;
    if (!abi.call(sprite_anim.func_08013744, cfg.ret_t0)) return;

    abi.fetches(6);
    rt.r[0] = slot;
    rt.r[1] = cfg.tail_scale;
    if (!abi.call(sprite_anim.func_08013794, cfg.ret_t1)) return;

    abi.fetches(if (cfg.high_regs == 0) 6 else 7 +% cfg.high_regs);
    rt.r[13] +%= 4;
    if (cfg.high_regs == 1) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
    } else if (cfg.high_regs == 2) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[4] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
        rt.r[9] = rt.r[4];
    } else if (cfg.high_regs == 3) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[4] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[5] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
        rt.r[9] = rt.r[4];
        rt.r[10] = rt.r[5];
    }
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn callTextLabel(x: u32, y: u32, str_ptr: u32, ret_lr: u32) bool {
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = str_ptr;
    rt.updateNz(y);
    return abi.call(low_peel_6.func_0800FADC, ret_lr);
}


pub fn callTextNum(x: u32, y: u32, val: u32, ret_lr: u32) bool {
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = val;
    rt.updateNz(y);
    return abi.call(low_peel_6.func_0800FB58, ret_lr);
}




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


pub fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}
