//! Lifted Advance Wars tilemap buffer, cursor position & display control helpers.

const std = @import("std");
const rt = @import("runtime");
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
const low_peel_11 = @import("../legacy/low_peel_11.zig");
const low_peel_14 = @import("../legacy/low_peel_14.zig");
const low_peel_15 = @import("../legacy/low_peel_15.zig");
const low_peel_2 = @import("../legacy/low_peel_2.zig");
const low_peel_3 = @import("../legacy/low_peel_3.zig");
const low_peel_4 = @import("../legacy/low_peel_4.zig");
const low_peel_6 = @import("../legacy/low_peel_6.zig");
const low_peel_8 = @import("../legacy/low_peel_8.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const state = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

const facade = @import("../map.zig");


pub fn restoreSavedCursorTo(dst_tile_addr: u32) void {
    abi.fetches(13);
    const saved = mem.readSavedCursorTile();
    mem.writeU16(dst_tile_addr, saved.x);
    mem.writeU16(dst_tile_addr +% 2, saved.y);
    rt.r[2] = types.addr.cursor_x_px;
    const px = facade.terrain.tileToPx(saved.x);
    const py = facade.terrain.tileToPx(saved.y);
    abi.setRegNz(&rt.r[0], px);
    abi.setRegNz(&rt.r[1], py);
    mem.writeCursorPx(px, py);
    abi.retLr();
}


pub fn clearMapRegion0FBEC(comptime pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(pool_ref);
    if (!abi.call(low_peel_3.func_0800FBEC, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub fn popReturnR1Map() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn uploadBgCharSlotFromDispcnt(comptime src_ref: u32, comptime ctrl_ref: u32, comptime base_ref: u32, comptime ret_addr: u32) bool {
    const ctrl_val = abi.read32(abi.read32(ctrl_ref));
    const char_bank = ((ctrl_val << 28) >> 30) << 14;
    const dst = char_bank +% abi.read32(base_ref);
    rt.r[0] = abi.read32(src_ref);
    rt.r[1] = dst;
    rt.r[2] = abi.read32(base_ref);
    return abi.call(low_peel_3.func_0800FE24, ret_addr);
}


pub fn configMapWindowBlendRegs(
    comptime disp_ref: u32,
    comptime reg_a: u32,
    comptime reg_b: u32,
    comptime reg_c: u32,
    comptime reg_d: u32,
    comptime bg_a: u32,
    comptime bg_b: u32,
    bg0_prio: u8,
    bg1_prio: u8,
    bg2_prio: u8,
    t1_mask: u8,
    t2_mask: u8,
    val_a: u16,
    val_b: u16,
    save_r5: bool,
    mid_fetches: u32,
    comptime ret1: u32,
    comptime ret2: u32,
) void {
    abi.fetches(30);
    abi.pushLr();
    rt.r[13] -%= 4;
    if (save_r5) {
        abi.write32(rt.r[13], rt.r[5]);
        rt.r[13] -%= 4;
    }
    abi.write32(rt.r[13], rt.r[4]);

    const mask_fc: u8 = 0xFC;
    const p0 = abi.read32(disp_ref);
    abi.write8(p0, (abi.read8(p0) & mask_fc) | bg0_prio);
    const p1 = abi.read32(reg_a);
    abi.write8(p1, (abi.read8(p1) & mask_fc) | bg1_prio);
    const p2 = abi.read32(reg_b);
    abi.write8(p2, (abi.read8(p2) & mask_fc) | bg2_prio);
    const p3 = abi.read32(reg_c);
    abi.write8(p3, abi.read8(p3) | 3);
    if (!abi.call(hw.clearWindowShadows, ret1)) return;

    abi.fetches(mid_fetches);
    const ctrl = abi.read32(reg_d);
    abi.write8(ctrl, (abi.read8(ctrl) & 0x3F) | 0x40 | t1_mask);
    abi.write8(ctrl +% 1, abi.read8(ctrl +% 1) | t2_mask);
    abi.write16(abi.read32(bg_a), val_a);
    abi.write16(abi.read32(bg_b), val_b);
    if (!abi.call(low_peel_3.func_080104D4, ret2)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    if (save_r5) {
        rt.r[5] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    abi.popReturn();
}


pub fn drawMapLayerEntry(
    comptime arg4_ref: u32,
    comptime pal_ref: u32,
    comptime rows_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret2_b: ?u32,
    comptime ret3: u32,
    comptime ret4: u32,
) void {
    abi.fetches(19);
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

    const p0 = rt.r[0];
    const bg_id = rt.r[1];
    const tx = rt.r[2];
    const ty = rt.r[3];
    const pal_bank = abi.read32(rt.r[13] +% 0x18);
    abi.write32(abi.read32(arg4_ref), pal_bank);
    rt.r[0] = abi.read32(pal_ref);
    abi.setRegNz(&rt.r[1], (pal_bank << 21) >> 16);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, ret1)) return;

    if (ret2_b) |r2b| {
        abi.fetches(5);
        rt.r[0] = p0;
        if (!abi.call(hw.func_0801B850, ret2)) return;
        abi.fetches(5);
        rt.r[0] = p0;
        if (!abi.call(hw.func_0801B860, r2b)) return;
    } else {
        abi.fetches(5);
        rt.r[0] = p0;
        if (!abi.call(campaign.minimap.initMapPreviewTilemap, ret2)) return;
    }

    abi.fetches(16);
    const row_base = abi.read32(abi.read32(rows_ref) +% (bg_id << 2));
    rt.r[0] = row_base +% (ty << 6) +% (tx << 1);
    abi.setRegNz(&rt.r[1], pal_bank << 12);
    if (!abi.call(campaign.minimap.fillTilemapRectSequential, ret3)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], bg_id & 0xFF);
    if (!abi.call(low_peel_1.func_080117EC, ret4)) return;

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


pub fn uploadFactionPalettes(
    state_ptr_pool: u32,
    pal_a_pool: u32,
    pal_b_pool: u32,
    pal_c_pool: u32,
    rets: [11]u32,
) bool {
    const state_base = abi.read32(abi.read32(state_ptr_pool));
    const pal_a = abi.read32(pal_a_pool);
    const a_srcs = [_]u32{ 0x82, 0xEA, 0x152, 0x1BA };
    const a_dsts = [_]u32{ 0x180, 0x1A0, 0x1C0, 0x1E0 };
    inline for (0..4) |i| {
        const idx = @as(u32, abi.read8(state_base +% a_srcs[i])) -% 1;
        rt.r[0] = (idx << 5) +% pal_a;
        rt.r[1] = a_dsts[i];
        rt.r[2] = 0x20;
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, rets[i])) return false;
        abi.fetches(if (i < 3) 14 else 12);
    }

    const pal_b = abi.read32(pal_b_pool);
    const b_srcs = [_]u32{ 0x1A, 0x82, 0xEA, 0x152, 0x1BA };
    inline for (0..5) |i| {
        const idx: u32 = abi.read8(state_base +% b_srcs[i]);
        rt.r[0] = (idx << 5) +% pal_b;
        rt.r[1] = 0x300 +% @as(u32, i * 0x20);
        rt.r[2] = 0x20;
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, rets[4 + i])) return false;
        abi.fetches(if (i < 4) 12 else 9);
    }

    rt.r[0] = pal_b +% 0xC0;
    rt.r[1] = 0x3A0;
    rt.r[2] = 0x20;
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, rets[9])) return false;

    if (rets[10] != 0) {
        abi.fetches(8);
        rt.r[0] = abi.read32(pal_c_pool);
        rt.r[1] = 0x140;
        rt.r[2] = 0x20;
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, rets[10])) return false;
    }
    return true;
}


pub fn refreshMapViewAndCursor(view_pool: u32, cursor_pool: u32, rets: [4]u32) bool {
    abi.fetches(7);
    rt.r[0] = abi.read8(abi.read32(view_pool) +% 0x2C);
    if (!abi.call(turn.missions.loadWeatherTilesAndPalette, rets[0])) return false;
    abi.fetches(4);
    if (!abi.call(facade.legacy_wrap.func_080204B4, rets[1])) return false;
    abi.fetches(6);
    const cursor_ptr = abi.read32(cursor_pool);
    rt.r[4] = cursor_ptr;
    rt.r[0] = abi.read16(cursor_ptr);
    if (!abi.call(facade.legacy_wrap.func_080199A0, rets[2])) return false;
    abi.fetches(5);
    rt.r[0] = abi.read16(rt.r[4]);
    if (!abi.call(unit.legacy_wrap.func_08019970, rets[3])) return false;
    return true;
}


pub fn forEachViewportTile(
    comptime tile_fn: *const fn () callconv(.c) void,
    comptime tile_ret: u32,
    comptime dirty_fn: *const fn () callconv(.c) void,
    comptime dirty_ret: u32,
) void {
    abi.fetches(4);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var ty: u32 = 0;
    while (ty < types.MapWorkspace.viewport_tiles) : (ty += 1) {
        abi.fetches(4);
        var tx: u32 = 0;
        while (tx < types.MapWorkspace.viewport_tiles) : (tx += 1) {
            abi.fetches(18);
            const ws = mem.readU32(types.addr.camera_state_ptr);
            const ox = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% 4)));
            const oy = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% 6)));
            const map_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, @intCast(tx)) +% ox)));
            const map_y: u16 = @truncate(@as(u32, @bitCast(@as(i32, @intCast(ty)) +% oy)));
            rt.r[0] = map_x;
            rt.r[1] = map_y;
            if (!abi.call(tile_fn, tile_ret)) return;
            abi.fetches(7);
        }
        abi.fetches(6);
    }
    abi.fetches(4);
    if (!abi.call(dirty_fn, dirty_ret)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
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


pub fn canTransportUnloadTerrainOkWithAddr(transport_ptr: u32, x: i16, y: i16) struct { ok: bool, tbl_entry_addr: u32, tile_byte: u8 } {
    const unit_type = mem.readU8(transport_ptr);
    const tbl_ptr = mem.readU32(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.transport_table_ptr_off);
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    const terrain_id = tile_byte & 0x1F;
    const tbl_entry_addr = tbl_ptr +% 0x1A +% terrain_id;
    return .{ .ok = mem.readU8(tbl_entry_addr) != 0, .tbl_entry_addr = tbl_entry_addr, .tile_byte = tile_byte };
}


pub fn canTransportUnloadTerrainOk(transport_ptr: u32, x: i16, y: i16) bool {
    return canTransportUnloadTerrainOkWithAddr(transport_ptr, x, y).ok;
}


pub fn canTransportUnloadAbi(comptime mode: enum { any, slot0, slot1 }) void {
    abi.fetches(35);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const transport_ptr = rt.r[0];
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[2])));
    var res: u32 = 0;
    const terr_chk = canTransportUnloadTerrainOkWithAddr(transport_ptr, x, y);
    if (!terr_chk.ok) {
        abi.fetches(3);
        rt.r[2] = types.MapWorkspace.fog_overlay_layer_off;
        rt.r[3] = terr_chk.tile_byte;
    } else {
        switch (mode) {
            .any => {
                abi.fetches(7);
                rt.r[0] = @bitCast(@as(i32, x));
                rt.r[1] = @bitCast(@as(i32, y));
                rt.r[2] = mem.readU8(transport_ptr +% 7);
                if (!abi.call(facade.terrain.getCargoUnloadDirectionMask, 0x08025991)) return;
                abi.fetches(5);
                if (@as(u8, @truncate(rt.r[0])) != 0) {
                    abi.fetches(4);
                    res = 1;
                } else {
                    abi.fetches(7);
                    rt.r[0] = @bitCast(@as(i32, x));
                    rt.r[1] = @bitCast(@as(i32, y));
                    rt.r[2] = mem.readU8(transport_ptr +% 8);
                    if (!abi.call(facade.terrain.getCargoUnloadDirectionMask, 0x080259A1)) return;
                    abi.fetches(5);
                    if (@as(u8, @truncate(rt.r[0])) != 0) {
                        abi.fetches(4);
                        res = 1;
                    } else {
                        abi.fetches(3);
                    }
                }
            },
            .slot0 => {
                abi.fetches(7);
                rt.r[0] = @bitCast(@as(i32, x));
                rt.r[1] = @bitCast(@as(i32, y));
                rt.r[2] = mem.readU8(transport_ptr +% 7);
                if (!abi.call(facade.terrain.getCargoUnloadDirectionMask, 0x08025A11)) return;
                abi.fetches(5);
                if (@as(u8, @truncate(rt.r[0])) != 0) {
                    abi.fetches(3);
                    res = 1;
                } else {
                    abi.fetches(4);
                }
            },
            .slot1 => {
                abi.fetches(7);
                rt.r[0] = @bitCast(@as(i32, x));
                rt.r[1] = @bitCast(@as(i32, y));
                rt.r[2] = mem.readU8(transport_ptr +% 8);
                if (!abi.call(facade.terrain.getCargoUnloadDirectionMask, 0x08025A81)) return;
                abi.fetches(5);
                if (@as(u8, @truncate(rt.r[0])) != 0) {
                    abi.fetches(3);
                    res = 1;
                } else {
                    abi.fetches(4);
                }
            },
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}


pub inline fn isOwnedProductionFacilityTile(tile_byte: u8) u8 {
    if ((tile_byte & 0xE0) != mem.readU16(types.addr.active_army_owner_mask)) return 0;
    return switch (tile_byte & 0x1F) {
        0x0A, 0x0B, 0x0E => 1,
        else => 0,
    };
}


pub fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}


pub inline fn clearMapTile2x2Native(x: u16, y: u16) void {
    const cam = mem.readCameraState();
    const cell_off = facade.terrain.wrappedTilemapByteOffset(x, y, cam.cam_x, cam.cam_y);
    facade.terrain.writeMetaTile2x2(types.addr.bg_tilemap_buffer +% cell_off, facade.terrain.blank_tile_entry, facade.terrain.blank_tile_entry, facade.terrain.blank_tile_entry, facade.terrain.blank_tile_entry);
}


pub fn findPropertyCaptureLutIndex(ws: u32, x: u16, y: u16) i16 {
    const lut = types.addr.property_capture_tile_lut;
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i16, @bitCast(y)))));
    const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i16, @bitCast(x)));
    const cur_tile = mem.readU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell));
    var idx: i16 = 0;
    while (true) {
        const entry = mem.readU16(lut +% (@as(u32, @bitCast(@as(i32, idx))) << 1));
        if (entry == 0xFFFF or entry == cur_tile) break;
        idx +%= 1;
    }
    return idx;
}
