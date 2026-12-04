//! Lifted Advance Wars tilemap buffer, cursor position & display control helpers.

const std = @import("std");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
const sprite_anim = @import("../sprite_anim.zig");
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
const shared = @import("shared.zig");


/// Copy an 11-tile vertical column (`dy = 0..10`) of 2x2 terrain tiles from `terrain_tilemap_lut_rom` into `ai_map_overlay_buf` with `0x4000` fog bank when shrouded (`0x080214CC`).
pub fn drawOverlayTerrainRowStripNative(dst_x: u16, dst_y: u16, map_x: u16, map_y: u16) void {
    const col_base = types.addr.ai_map_overlay_buf +% (@as(u32, dst_x & 0xF) << 2);
    var row_off_idx: u32 = @as(u32, dst_y & 0xF) << 6;
    const ws = mem.cameraStateAddr();
    var dy: u16 = 0;
    while (dy <= 10) : (dy += 1) {
        const map_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, map_y +% dy));
        const cell = @as(u32, map_row) +% map_x;
        const fog = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell);
        const fog_bank: u16 = if (fog == 0) 0x4000 else 0;
        const terrain = mem.readU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell));
        const lut_entry = types.addr.terrain_tilemap_lut_rom +% (@as(u32, terrain) << 3);
        const dst = col_base +% (row_off_idx << 1);
        facade.terrain.writeMetaTile2x2(
            dst,
            mem.readU16(lut_entry +% 0) +% fog_bank,
            mem.readU16(lut_entry +% 4) +% fog_bank,
            mem.readU16(lut_entry +% 2) +% fog_bank,
            mem.readU16(lut_entry +% 6) +% fog_bank,
        );
        row_off_idx = (row_off_idx +% 0x40) & 0x3FF;
    }
}


/// Copy an 11-tile vertical column of 2x2 terrain tiles into `ai_map_overlay_buf` (`0x080214CC`).
pub fn drawOverlayTerrainRowStrip() callconv(.c) void {
    if (!abi.enter(0x080214CC)) return;
    if (comptime hal.config.is_native) {
        drawOverlayTerrainRowStripNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(28);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[7], rt.r[1] << 6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08021584);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x08021588);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.r[8] = rt.r[2];
            continue :blk 1;
        },1 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0802158C);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x08021590);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08021594);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },2 => {
            abi.fetches(52);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x08021598);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.r[1] = abi.read32(0x0802159C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            continue :blk 4;
        },3 => {
            abi.fetches(47);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x08021624);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.r[1] = abi.read32(0x08021628);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 4;
        },4 => {
            abi.fetches(14);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 22);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 22);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(3);
            continue :blk 1;
        },6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Copy a 16-tile horizontal row (`dx = 0..15`) of 2x2 terrain tiles from `terrain_tilemap_lut_rom` into `ai_map_overlay_buf` with `0x4000` fog bank when shrouded (`0x0802162C`).
pub fn drawOverlayTerrainColStripNative(dst_x: u16, dst_y: u16, map_x: u16, map_y: u16) void {
    const row_base = types.addr.ai_map_overlay_buf +% (@as(u32, dst_y & 0xF) << 7);
    var col_half_idx: u32 = @as(u32, dst_x & 0xF) << 1;
    const ws = mem.cameraStateAddr();
    var dx: u16 = 0;
    while (dx <= 15) : (dx += 1) {
        const map_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, map_y));
        const cell = @as(u32, map_row) +% @as(u32, map_x +% dx);
        const fog = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell);
        const fog_bank: u16 = if (fog == 0) 0x4000 else 0;
        const terrain = mem.readU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell));
        const lut_entry = types.addr.terrain_tilemap_lut_rom +% (@as(u32, terrain) << 3);
        const dst = row_base +% (col_half_idx << 1);
        facade.terrain.writeMetaTile2x2(
            dst,
            mem.readU16(lut_entry +% 0) +% fog_bank,
            mem.readU16(lut_entry +% 4) +% fog_bank,
            mem.readU16(lut_entry +% 2) +% fog_bank,
            mem.readU16(lut_entry +% 6) +% fog_bank,
        );
        col_half_idx = (col_half_idx +% 2) & 0x1E;
    }
}


/// Copy a 16-tile horizontal row of 2x2 terrain tiles into `ai_map_overlay_buf` (`0x0802162C`).
pub fn drawOverlayTerrainColStrip() callconv(.c) void {
    if (!abi.enter(0x0802162C)) return;
    if (comptime hal.config.is_native) {
        drawOverlayTerrainColStripNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[7], rt.r[0] << 1);
            continue :blk 1;
        },1 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[0] = abi.read32(0x080216E8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080216EC);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.r[8] = rt.r[2];
            continue :blk 2;
        },2 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x080216F0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.r[2] = abi.read32(0x080216F4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[13] +% 0x0);
            rt.r[6] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x080216F8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(52);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x080216FC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.r[1] = abi.read32(0x08021700);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            continue :blk 5;
        },4 => {
            abi.fetches(47);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x0802178C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.r[1] = abi.read32(0x08021790);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 5;
        },5 => {
            abi.fetches(16);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 13);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },6 => {
            abi.fetches(3);
            continue :blk 2;
        },7 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Redraw a 16-tile horizontal row (`dx = 0..15`) of units and status overlays at `(start_x + dx, tile_y)` (`0x08021794`).
pub fn redrawViewportRowStripNative(start_x: i16, tile_y: i16) void {
    const sx: u16 = @bitCast(start_x);
    var dx: u16 = 0;
    while (dx <= 15) : (dx += 1) {
        const tx = sx +% dx;
        facade.terrain.drawMapUnitAtTileNative(tx, @bitCast(tile_y));
        facade.terrain.drawViewportOverlayTileNative(@bitCast(tx), tile_y);
    }
}


/// Redraw a 16-tile horizontal row of units and overlays from `(r2=start_x, r3=tile_y)` (`0x08021794`).
pub fn redrawViewportRowStrip() callconv(.c) void {
    if (!abi.enter(0x08021794)) return;
    if (comptime hal.config.is_native) {
        redrawViewportRowStripNative(@bitCast(@as(u16, @truncate(rt.r[2]))), @bitCast(@as(u16, @truncate(rt.r[3]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(facade.terrain.drawMapUnitAtTile, 0x080217AF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(facade.terrain.drawViewportOverlayTile, 0x080217B7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Redraw an 11-tile vertical column (`dy = 0..10`) of units and status overlays at `(tile_x, start_y + dy)` (`0x080217C8`).
pub fn redrawViewportColStripNative(tile_x: i16, start_y: i16) void {
    const sy: u16 = @bitCast(start_y);
    var dy: u16 = 0;
    while (dy <= 10) : (dy += 1) {
        const ty = sy +% dy;
        facade.terrain.drawMapUnitAtTileNative(@bitCast(tile_x), ty);
        facade.terrain.drawViewportOverlayTileNative(tile_x, @bitCast(ty));
    }
}


/// Redraw an 11-tile vertical column of units and overlays from `(r2=tile_x, r3=start_y)` (`0x080217C8`).
pub fn redrawViewportColStrip() callconv(.c) void {
    if (!abi.enter(0x080217C8)) return;
    if (comptime hal.config.is_native) {
        redrawViewportColStripNative(@bitCast(@as(u16, @truncate(rt.r[2]))), @bitCast(@as(u16, @truncate(rt.r[3]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[7], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(facade.terrain.drawMapUnitAtTile, 0x080217E3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(facade.terrain.drawViewportOverlayTile, 0x080217EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Update a 16-tile horizontal row (`dx = 0..15`) of BG2 reachability highlight tiles at `(start_x + dx, tile_y)` (`0x080217FC`).
pub fn updateReachabilityRowStripNative(start_x: i16, tile_y: i16) void {
    const sx: u16 = @bitCast(start_x);
    var dx: u16 = 0;
    while (dx <= 15) : (dx += 1) {
        facade.terrain.updateReachabilityHighlightTileNative(sx +% dx, @bitCast(tile_y));
    }
}


/// Update a 16-tile horizontal row of BG2 reachability tiles from `(r2=start_x, r3=tile_y)` (`0x080217FC`).
pub fn updateReachabilityRowStrip() callconv(.c) void {
    if (!abi.enter(0x080217FC)) return;
    if (comptime hal.config.is_native) {
        updateReachabilityRowStripNative(@bitCast(@as(u16, @truncate(rt.r[2]))), @bitCast(@as(u16, @truncate(rt.r[3]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(facade.terrain.updateReachabilityHighlightTile, 0x08021815)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Update an 11-tile vertical column (`dy = 0..10`) of BG2 reachability highlight tiles at `(tile_x, start_y + dy)` (`0x08021824`).
pub fn updateReachabilityColStripNative(tile_x: i16, start_y: i16) void {
    const sy: u16 = @bitCast(start_y);
    var dy: u16 = 0;
    while (dy <= 10) : (dy += 1) {
        facade.terrain.updateReachabilityHighlightTileNative(@bitCast(tile_x), sy +% dy);
    }
}


/// Update an 11-tile vertical column of BG2 reachability tiles from `(r2=tile_x, r3=start_y)` (`0x08021824`).
pub fn updateReachabilityColStrip() callconv(.c) void {
    if (!abi.enter(0x08021824)) return;
    if (comptime hal.config.is_native) {
        updateReachabilityColStripNative(@bitCast(@as(u16, @truncate(rt.r[2]))), @bitCast(@as(u16, @truncate(rt.r[3]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(facade.terrain.updateReachabilityHighlightTile, 0x0802183D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Redraw a left scroll column strip (terrain, units/overlays, and reachability if visible) (`0x0802184C`).
pub fn redrawScrollColLeftNative(dst_x: i16, dst_y: i16, map_x: i16, map_y: i16) void {
    drawOverlayTerrainRowStripNative(@bitCast(dst_x), @bitCast(dst_y), @bitCast(map_x), @bitCast(map_y));
    redrawViewportColStripNative(map_x, map_y);
    if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
        updateReachabilityColStripNative(map_x, map_y);
    }
}


/// Redraw a left scroll column strip from `(r0..r3)` (`0x0802184C`).
pub fn redrawScrollColLeft() callconv(.c) void {
    if (!abi.enter(0x0802184C)) return;
    if (comptime hal.config.is_native) {
        redrawScrollColLeftNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(drawOverlayTerrainRowStrip, 0x0802186B)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(redrawViewportColStrip, 0x08021877)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021890);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(updateReachabilityColStrip, 0x0802188B)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Redraw a right scroll column strip (terrain, units/overlays, and reachability if visible) (`0x08021894`).
pub fn redrawScrollColRightNative(dst_x: i16, dst_y: i16, map_x: i16, map_y: i16) void {
    drawOverlayTerrainRowStripNative(@bitCast(dst_x), @bitCast(dst_y), @bitCast(map_x), @bitCast(map_y));
    redrawViewportColStripNative(map_x, map_y);
    if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
        updateReachabilityColStripNative(map_x, map_y);
    }
}


/// Redraw a right scroll column strip from `(r0..r3)` (`0x08021894`).
pub fn redrawScrollColRight() callconv(.c) void {
    if (!abi.enter(0x08021894)) return;
    if (comptime hal.config.is_native) {
        redrawScrollColRightNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(drawOverlayTerrainRowStrip, 0x080218B3)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(redrawViewportColStrip, 0x080218BF)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080218D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(updateReachabilityColStrip, 0x080218D3)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Redraw a top scroll row strip (terrain, units/overlays, and reachability if visible) (`0x080218DC`).
pub fn redrawScrollRowTopNative(dst_x: i16, dst_y: i16, map_x: i16, map_y: i16) void {
    drawOverlayTerrainColStripNative(@bitCast(dst_x), @bitCast(dst_y), @bitCast(map_x), @bitCast(map_y));
    redrawViewportRowStripNative(map_x, map_y);
    if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
        updateReachabilityRowStripNative(map_x, map_y);
    }
}


/// Redraw a top scroll row strip from `(r0..r3)` (`0x080218DC`).
pub fn redrawScrollRowTop() callconv(.c) void {
    if (!abi.enter(0x080218DC)) return;
    if (comptime hal.config.is_native) {
        redrawScrollRowTopNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(drawOverlayTerrainColStrip, 0x080218FB)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(redrawViewportRowStrip, 0x08021907)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021920);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(updateReachabilityRowStrip, 0x0802191B)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Redraw a bottom scroll row strip (terrain, units/overlays, and reachability if visible) (`0x08021924`).
pub fn redrawScrollRowBottomNative(dst_x: i16, dst_y: i16, map_x: i16, map_y: i16) void {
    drawOverlayTerrainColStripNative(@bitCast(dst_x), @bitCast(dst_y), @bitCast(map_x), @bitCast(map_y));
    redrawViewportRowStripNative(map_x, map_y);
    if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
        updateReachabilityRowStripNative(map_x, map_y);
    }
}


/// Redraw a bottom scroll row strip from `(r0..r3)` (`0x08021924`).
pub fn redrawScrollRowBottom() callconv(.c) void {
    if (!abi.enter(0x08021924)) return;
    if (comptime hal.config.is_native) {
        redrawScrollRowBottomNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(drawOverlayTerrainColStrip, 0x08021943)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(redrawViewportRowStrip, 0x0802194F)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021968);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(updateReachabilityRowStrip, 0x08021963)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Detect 16px camera tile boundary crossings, redraw incoming edge strips, mark BG layers dirty, and sync `prev_cam_px_x/y` (`0x0802196C`).
pub fn syncCameraScrollStripsNative() void {
    const ws = mem.cameraStateAddr();
    const cam_px_x: i32 = mem.readI16(ws +% types.CameraState.cam_px_x_off);
    const prev_px_x: i32 = mem.readI16(ws +% types.CameraState.prev_cam_px_x_off);
    var sync_x = false;
    if (cam_px_x < prev_px_x) {
        if ((cam_px_x >> 4) != (prev_px_x >> 4)) sync_x = true;
    } else if (cam_px_x > prev_px_x) {
        const prev_hi = mem.readI16(ws +% types.CameraState.prev_cam_px_x_off);
        if ((cam_px_x >> 4) != ((@as(i32, prev_hi) - 1) >> 4)) sync_x = true;
    }

    if (sync_x) {
        const ws_x = mem.cameraStateAddr();
        const cur_px_x: i32 = mem.readI16(ws_x +% types.CameraState.cam_px_x_off);
        const cur_prev_x: i32 = mem.readI16(ws_x +% types.CameraState.prev_cam_px_x_off);
        const cam_py: i32 = mem.readI16(ws_x +% types.CameraState.cam_px_y_off) >> 4;
        const cam_tx: i32 = mem.readU16(ws_x +% 0xC);
        const cam_ty: i32 = mem.readU16(ws_x +% 0xE);
        if (cur_px_x < cur_prev_x) {
            const map_x: i32 = cur_px_x >> 4;
            redrawScrollColLeftNative(
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_x -% cam_tx))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_py -% cam_ty))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_x))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_py))))),
            );
            _ = shared.callAbiPreservingLr(proc.bg1OffsetShadowSetAbi, 0x08021A03);
            _ = shared.callAbiPreservingLr(proc.bg2OffsetShadowSetAbi, 0x08021A07);
            _ = shared.callAbiPreservingLr(proc.bg3OffsetShadowSetAbi, 0x08021A0B);
            if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
                _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x08021A17);
            }
        } else {
            const map_x: i32 = (cur_px_x >> 4) +% 0xF;
            redrawScrollColRightNative(
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_x -% cam_tx))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_py -% cam_ty))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_x))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_py))))),
            );
            _ = shared.callAbiPreservingLr(proc.bg1OffsetShadowSetAbi, 0x08021A03);
            _ = shared.callAbiPreservingLr(proc.bg2OffsetShadowSetAbi, 0x08021A07);
            _ = shared.callAbiPreservingLr(proc.bg3OffsetShadowSetAbi, 0x08021A0B);
            if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
                _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x08021A17);
            }
        }
    }

    const ws_y0 = mem.cameraStateAddr();
    const cam_px_y: i32 = mem.readI16(ws_y0 +% types.CameraState.cam_px_y_off);
    const prev_px_y: i32 = mem.readI16(ws_y0 +% types.CameraState.prev_cam_px_y_off);
    var sync_y = false;
    if (cam_px_y < prev_px_y) {
        if ((cam_px_y >> 4) != (prev_px_y >> 4)) sync_y = true;
    } else if (cam_px_y > prev_px_y) {
        const prev_hi_y = mem.readI16(ws_y0 +% types.CameraState.prev_cam_px_y_off);
        if ((cam_px_y >> 4) != ((@as(i32, prev_hi_y) - 1) >> 4)) sync_y = true;
    }

    if (sync_y) {
        const ws_y = mem.cameraStateAddr();
        const cur_px_y: i32 = mem.readI16(ws_y +% types.CameraState.cam_px_y_off);
        const cur_prev_y: i32 = mem.readI16(ws_y +% types.CameraState.prev_cam_px_y_off);
        const cam_px: i32 = mem.readI16(ws_y +% types.CameraState.cam_px_x_off) >> 4;
        const cam_tx: i32 = mem.readU16(ws_y +% 0xC);
        const cam_ty: i32 = mem.readU16(ws_y +% 0xE);
        if (cur_px_y < cur_prev_y) {
            const map_y: i32 = cur_px_y >> 4;
            redrawScrollRowTopNative(
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_px -% cam_tx))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_y -% cam_ty))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_px))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_y))))),
            );
        } else {
            const map_y: i32 = (cur_px_y >> 4) +% 0xA;
            redrawScrollRowBottomNative(
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_px -% cam_tx))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_y -% cam_ty))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_px))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_y))))),
            );
        }
        _ = shared.callAbiPreservingLr(proc.bg1OffsetShadowSetAbi, 0x08021AAF);
        _ = shared.callAbiPreservingLr(proc.bg2OffsetShadowSetAbi, 0x08021AB3);
        _ = shared.callAbiPreservingLr(proc.bg3OffsetShadowSetAbi, 0x08021AB7);
        if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
            _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x08021AC3);
        }
    }

    const ws_end = mem.cameraStateAddr();
    mem.writeU16(ws_end +% types.CameraState.prev_cam_px_x_off, mem.readU16(ws_end +% types.CameraState.cam_px_x_off));
    mem.writeU16(ws_end +% types.CameraState.prev_cam_px_y_off, mem.readU16(ws_end +% types.CameraState.cam_px_y_off));
}


/// Sync camera scroll strip tilemaps on 16px boundary crossings (`0x0802196C`).
pub fn syncCameraScrollStrips() callconv(.c) void {
    if (!abi.enter(0x0802196C)) return;
    if (comptime hal.config.is_native) {
        syncCameraScrollStripsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x080219D4);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[2], 16));
            rt.r[1] = abi.read16(rt.r[3] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 20));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 20));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08021A80);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[2], 16));
            rt.r[1] = abi.read16(rt.r[3] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080219D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            rt.r[4] = abi.read16(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 20));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },8 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[4] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(redrawScrollColLeft, 0x080219D1)) return;
            continue :blk 13;
        },9 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xF, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[4] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(redrawScrollColRight, 0x080219FF)) return;
            continue :blk 14;
        },10 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08021A80);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            rt.r[2] = abi.read16(rt.r[1] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 20));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 10;
        },12 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08021AD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[0] +% 0x6);
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },13 => {
            abi.fetches(3);
            continue :blk 14;
        },14 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08021A03)) return;
            continue :blk 17;
        },15 => {
            abi.fetches(20);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.r[4] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(redrawScrollRowTop, 0x08021A79)) return;
            continue :blk 18;
        },16 => {
            abi.fetches(21);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.r[4] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xA, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(redrawScrollRowBottom, 0x08021AAB)) return;
            continue :blk 19;
        },17 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08021A07)) return;
            continue :blk 20;
        },18 => {
            abi.fetches(3);
            continue :blk 19;
        },19 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08021AAF)) return;
            continue :blk 21;
        },20 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08021A0B)) return;
            continue :blk 22;
        },21 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08021AB3)) return;
            continue :blk 23;
        },22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021A7C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 24;
        },23 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08021AB7)) return;
            continue :blk 25;
        },24 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08021A17)) return;
            continue :blk 4;
        },25 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021AD4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 26;
        },26 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08021AC3)) return;
            continue :blk 12;
        },
        else => unreachable,
    }
}


/// Toggle cursor tile graphic in VRAM (`0x0600_2E00`) between `cursor_tiles_frame_a` and `cursor_tiles_frame_b` (`0x08020260`).
pub fn animateTileCursorVramToggleNative() void {
    const frame = mem.readU32(types.addr.frame_gate_mask);
    if ((frame & 1) == 0) {
        rt.r[0] = types.addr.cursor_tiles_frame_a;
        rt.r[1] = types.addr.cursor_vram_dst;
        rt.r[2] = 0x80;
        _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08020293);
    } else {
        rt.r[0] = types.addr.cursor_tiles_frame_b;
        rt.r[1] = types.addr.cursor_vram_dst;
        rt.r[2] = 0x80;
        _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08020279);
    }
}


/// Toggle cursor tile graphic in VRAM on even/odd frame (`0x08020260`).
pub fn animateTileCursorVramToggle() callconv(.c) void {
    if (!abi.enter(0x08020260)) return;
    if (comptime hal.config.is_native) {
        animateTileCursorVramToggleNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802027C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020298);
            rt.r[1] = abi.read32(0x0802029C);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x08020293)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020280);
            rt.r[1] = abi.read32(0x08020284);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x08020279)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Update the cursor animation proc: stream cursor VRAM tiles (`step <= 7`) and cycle cursor palette (`0x080202C0`).
pub fn updateCursorAnimProcNative(proc_ptr: u32) void {
    const step = mem.readI16(proc_ptr +% types.ProcSlot.param_20_off);
    if (step <= 7) {
        rt.r[0] = (@as(u32, @bitCast(@as(i32, step))) << 7) +% types.addr.cursor_tiles_frame_a;
        rt.r[1] = types.addr.cursor_vram_dst;
        rt.r[2] = 0x80;
        _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x080202DB);
        mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, @bitCast(step +% 1));
    }

    const active_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const active_proc = types.addr.proc_table +% @as(u32, @bitCast((active_idx *% 3) << 5));
    const timer = mem.readI16(active_proc +% types.ProcSlot.timer_1e_off);
    const pal_idx = (mem.readU32(types.addr.frame_gate_mask) >> 2) % 0xF;
    if (timer == 0) {
        rt.r[0] = (pal_idx << 1) +% types.addr.cursor_pal_b;
        rt.r[1] = 0x81 << 1;
        rt.r[2] = 0x1E;
        _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08020315);
    } else {
        rt.r[0] = (pal_idx << 1) +% types.addr.cursor_pal_a;
        rt.r[1] = 0x81 << 1;
        rt.r[2] = 0x1E;
        _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x0802034D);
    }
}


/// Update cursor animation proc `r0` (`0x080202C0`).
pub fn updateCursorAnimProc() callconv(.c) void {
    if (!abi.enter(0x080202C0)) return;
    if (comptime hal.config.is_native) {
        updateCursorAnimProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08020320);
            rt.r[0] = abi.read32(0x08020324);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read32(0x08020318);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0802031C);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x080202DB)) return;
            continue :blk 5;
        },3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020328);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x08020305)) return;
            continue :blk 6;
        },4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08020354);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x0802033D)) return;
            continue :blk 7;
        },5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            continue :blk 1;
        },6 => {
            abi.fetches(3);
            continue :blk 8;
        },7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08020358);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x81);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x1E);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0802034D)) return;
            continue :blk 9;
        },8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0802032C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x81);
            continue :blk 10;
        },9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x1E);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08020315)) return;
            continue :blk 11;
        },11 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}


/// Draw the BG2 reachability overlay across the 16x11 viewport, mark display dirty, set `reachability_visible_flag = 1`, and spawn `cursor_anim_proc_script` (`0x08020380`).
pub fn showReachabilityOverlayNative(r0_unused: u32, r1_unused: u32, mode: u16) void {
    _ = r0_unused;
    _ = r1_unused;
    _ = shared.callAbiPreservingLr(proc.winBoxStyleInitAAbi, 0x0802038B);
    var y: u16 = 0;
    while (y <= 10) : (y += 1) {
        var x: u16 = 0;
        while (x <= 15) : (x += 1) {
            const ws = mem.cameraStateAddr();
            const ox = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
            const oy = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
            const map_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, x) +% ox)));
            const map_y: u16 = @truncate(@as(u32, @bitCast(@as(i32, y) +% oy)));
            facade.terrain.updateReachabilityHighlightTileNative(map_x, map_y);
        }
    }
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x080203C7);
    mem.writeU8(types.addr.reachability_visible_flag, 1);
    rt.r[0] = types.addr.cursor_anim_proc_script;
    rt.r[1] = 0xFF;
    _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x080203D5);
    mem.writeU16(rt.r[0] +% types.ProcSlot.timer_1e_off, mode);
}


/// Show BG2 reachability overlay with mode `u16(r2)` (`0x08020380`).
pub fn showReachabilityOverlay() callconv(.c) void {
    if (!abi.enter(0x08020380)) return;
    if (comptime hal.config.is_native) {
        showReachabilityOverlayNative(rt.r[0], rt.r[1], @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x0802038B)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 2;
        },2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            continue :blk 3;
        },3 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080203DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 20));
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(facade.terrain.updateReachabilityHighlightTile, 0x080203B1)) return;
            continue :blk 4;
        },4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 6;
        },6 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080203C7)) return;
            continue :blk 7;
        },7 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080203E0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080203E4);
            abi.setRegNz(&rt.r[1], 0xFF);
            if (!proc.spawnProcCall(0x080203D5)) return;
            continue :blk 8;
        },8 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[7]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Draw the 4 animated corner brackets around rectangle `(x, y, w, h)` using `hw.callIwramHandler6725Abi` (`0x08020584`).
pub fn drawCursorCornerBracketsNative(x: u8, y: u8, w: u8, h: u8) void {
    const t = mem.readU32(types.addr.frame_gate_mask) % 0x21;
    const off: u32 = if (t <= 4) 2 else if (t <= 8) 1 else if (t <= 0x1C) 0 else 1;
    const x1: u32 = @as(u32, x) +% off;
    const y1: u32 = (@as(u32, y) +% off) | 0x400;
    const x2: u32 = @as(u32, x) +% w -% off;
    const y2: u32 = (@as(u32, y) +% h -% off) | 0x400;

    rt.r[0] = x1;
    rt.r[1] = y1;
    rt.r[2] = types.addr.cursor_corner_oam_tl;
    rt.r[3] = 0x1368;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x080205EF);

    rt.r[0] = x2;
    rt.r[1] = y1;
    rt.r[2] = types.addr.cursor_corner_oam_tr;
    rt.r[3] = 0x1368;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08020601);

    rt.r[0] = x1;
    rt.r[1] = y2;
    rt.r[2] = types.addr.cursor_corner_oam_bl;
    rt.r[3] = 0x1368;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08020617);

    rt.r[0] = x2;
    rt.r[1] = y2;
    rt.r[2] = types.addr.cursor_corner_oam_br;
    rt.r[3] = 0x1368;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08020623);
}


/// Draw 4 animated cursor corner bracket sprites `(u8 r0, u8 r1, u8 r2, u8 r3)` (`0x08020584`).
pub fn drawCursorCornerBrackets() callconv(.c) void {
    if (!abi.enter(0x08020584)) return;
    if (comptime hal.config.is_native) {
        drawCursorCornerBracketsNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            rt.r[0] = abi.read32(0x080205BC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x080205B1)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[7], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x2);
            continue :blk 6;
        },4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1C, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 6;
        },6 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[8] = rt.r[0];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            rt.r[2] = abi.read32(0x08020634);
            rt.r[6] = abi.read32(0x08020638);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x080205EF)) return;
            continue :blk 8;
        },7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 6;
        },8 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[7], true);
            rt.r[2] = abi.read32(0x0802063C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x08020601)) return;
            continue :blk 9;
        },9 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            rt.r[4] +%= rt.r[10];
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[7], true);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            rt.r[2] = abi.read32(0x08020640);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x08020617)) return;
            continue :blk 10;
        },10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08020644);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x08020623)) return;
            continue :blk 11;
        },11 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Draw the animated tactical map cursor sprite for `mode` (`4`/`5`/`6`) at screen `(x, y)` (`0x0802064C`).
pub fn drawMapCursorSpriteNative(x: i16, y: i16, mode: i16) void {
    const t = mem.readU32(types.addr.frame_gate_mask) % 0x21;
    const anim: u8 = if (t <= 4) 0 else if (t <= 8) 2 else if (t <= 0x1C) 4 else 2;
    const base = types.addr.cursor_sprite_oam_base;

    var idx: u8 = anim;
    var sprite_ptr: u32 = 0;
    var ret_addr: u32 = 0x080207A9;
    switch (mode) {
        4 => {
            if (x <= 0xCF) {
                if (y <= 0x8F) {
                    idx = anim +% 6;
                    sprite_ptr = base +% 0x14;
                } else {
                    sprite_ptr = base +% 0x28;
                }
            } else {
                if (y <= 0x7F) {
                    idx = anim +% 0x12;
                    sprite_ptr = base +% 0x3C;
                } else {
                    idx = anim +% 0xC;
                    sprite_ptr = base +% 0x00;
                }
            }
        },
        5 => {
            if (x <= 0xCF) {
                if (y <= 0x8F) {
                    idx = anim +% 6;
                    sprite_ptr = base +% 0x64;
                } else {
                    sprite_ptr = base +% 0x78;
                }
            } else {
                if (y <= 0x7F) {
                    idx = anim +% 0x12;
                    sprite_ptr = base +% 0x8C;
                } else {
                    idx = anim +% 0xC;
                    sprite_ptr = base +% 0x50;
                }
            }
        },
        6 => {
            ret_addr = 0x08020855;
            if (x <= 0xCF) {
                if (y <= 0x8F) {
                    idx = anim +% 6;
                    sprite_ptr = base +% 0xB4;
                } else {
                    sprite_ptr = base +% 0xC8;
                }
            } else {
                if (y <= 0x7F) {
                    idx = anim +% 0x12;
                    sprite_ptr = base +% 0xDC;
                } else {
                    idx = anim +% 0xC;
                    sprite_ptr = base +% 0xA0;
                }
            }
        },
        else => return,
    }

    const dx: i32 = mem.readI16(types.addr.cursor_oam_offset_table +% (@as(u32, idx) << 1));
    const dy: i32 = mem.readI16(types.addr.cursor_oam_offset_table +% ((@as(u32, idx) +% 1) << 1));
    rt.r[13] -%= 8;
    mem.writeU32(rt.r[13] +% 0, 0x0000_1368);
    mem.writeU32(rt.r[13] +% 4, 0);
    rt.r[0] = @bitCast(@as(i32, x) +% dx);
    rt.r[1] = @bitCast(@as(i32, y) +% dy);
    rt.r[2] = sprite_ptr;
    rt.r[3] = 0;
    _ = shared.callAbiPreservingLr(sprite_anim.oamQueuePushWrapperAbi, ret_addr);
    rt.r[13] +%= 8;
}


/// Draw the map cursor sprite for `(i16 r0, i16 r1, i16 r2)` (`0x0802064C`).
pub fn drawMapCursorSprite() callconv(.c) void {
    if (!abi.enter(0x0802064C)) return;
    if (comptime hal.config.is_native) {
        drawMapCursorSpriteNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.r[0] = abi.read32(0x0802067C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x0802066F)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 6;
        },4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1C, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 6;
        },6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 6;
        },8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            continue :blk 12;
        },10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 17;
        },13 => {
            abi.fetches(3);
            continue :blk 18;
        },14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },15 => {
            abi.fetches(3);
            continue :blk 21;
        },16 => {
            abi.fetches(3);
            continue :blk 18;
        },17 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            continue :blk 22;
        },18 => {
            abi.fetches(6);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x8F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },22 => {
            abi.fetches(3);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080206C8);
            continue :blk 31;
        },24 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x080206D0);
            continue :blk 31;
        },25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080206EC);
            continue :blk 31;
        },26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x08020704);
            continue :blk 31;
        },27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x8F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },29 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x8F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },30 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },31 => {
            abi.fetches(5);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x08020708);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            continue :blk 40;
        },32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080207D8);
            continue :blk 41;
        },33 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x080207E0);
            continue :blk 41;
        },34 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080207FC);
            continue :blk 41;
        },35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x0802085C);
            continue :blk 41;
        },36 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x0802072C);
            continue :blk 42;
        },37 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x08020734);
            continue :blk 42;
        },38 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x08020750);
            continue :blk 42;
        },39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080207AC);
            continue :blk 42;
        },40 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 43;
        },41 => {
            abi.fetches(39);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x08020860);
            rt.r[7] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[7], 0xDA);
            abi.setRegNz(&rt.r[7], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[3] = abi.read32(0x08020864);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.oamQueuePushWrapperAbi, 0x08020855)) return;
            continue :blk 18;
        },42 => {
            abi.fetches(6);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x080207B0);
            rt.r[7] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            continue :blk 43;
        },43 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[7], 0xDA);
            abi.setRegNz(&rt.r[7], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[3] = abi.read32(0x080207B4);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.oamQueuePushWrapperAbi, 0x080207A9)) return;
            continue :blk 44;
        },44 => {
            abi.fetches(3);
            continue :blk 18;
        },
        else => unreachable,
    }
}


/// Draw contextual tactical cursor icon (normal/capture/load/supply/join/etc.) and map cursor sprite at `(x, y)` (`0x08020868`).
pub fn drawContextMapCursorNative(x: i16, y: i16, cursor_kind: i16) void {
    var kind: i16 = cursor_kind;
    var icon_idx: i16 = 0;

    const anim33 = struct {
        inline fn f(v: u32) i16 {
            return if (v <= 4) 0 else if (v <= 8) 1 else if (v <= 0x1C) 1 else 2;
        }
    };
    const anim_8_11 = struct {
        inline fn f(v: u32, k: i16) i16 {
            const base: i16 = if (v <= 3) 3 else if (v <= 5) 4 else if (v <= 0x15) 5 else 4;
            return base +% (k -% 8) *% 3;
        }
    };
    const anim_12_13 = struct {
        inline fn f(v: u32, k: i16) i16 {
            const base: i16 = if (v <= 3) 15 else if (v <= 5) 16 else if (v <= 0x15) 17 else 16;
            return base +% (k -% 12) *% 3;
        }
    };

    switch (cursor_kind) {
        0 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x21;
            const ws = mem.cameraStateAddr();
            const tx: i16 = @truncate((@as(i32, x) +% mem.readI16(ws +% types.CameraState.cam_px_x_off)) >> 4);
            const ty: i16 = @truncate((@as(i32, y) +% mem.readI16(ws +% types.CameraState.cam_px_y_off)) >> 4);
            const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(ty)));
            const u_val = mem.readU8(ws +% types.MapWorkspace.unit_layer_off +% @as(u32, @bitCast(@as(i32, row_off) +% tx)));
            if (u_val == 0 and facade.terrain.isOwnedProductionFacilityAtTileNative(tx, ty) != 0) {
                kind = 4;
                icon_idx = if (f <= 4) 10 else if (f <= 8) 11 else if (f <= 0x1C) 12 else 11;
            } else {
                icon_idx = anim33.f(f);
            }
        },
        1 => {
            icon_idx = anim33.f(mem.readU32(types.addr.frame_gate_mask) % 0x21);
        },
        2 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x14;
            icon_idx = if (f <= 4) 6 else if (f <= 9) 7 else if (f <= 0xE) 8 else 9;
        },
        3 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x1C;
            icon_idx = if (f <= 5) 3 else if (f <= 8) 4 else if (f <= 0x19) 5 else 4;
        },
        4 => {},
        5, 6 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x21;
            icon_idx = if (f <= 4) 10 else if (f <= 8) 11 else if (f <= 0x1C) 12 else 11;
        },
        7 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x1A;
            icon_idx = if (f <= 0xF) 0 else if (f <= 0x12) 1 else if (f <= 0x16) 2 else 1;
        },
        8, 9, 10, 11 => {
            icon_idx = anim_8_11.f(mem.readU32(types.addr.frame_gate_mask) % 0x18, cursor_kind);
        },
        12, 13 => {
            icon_idx = anim_12_13.f(mem.readU32(types.addr.frame_gate_mask) % 0x18, cursor_kind);
        },
        else => {},
    }

    if (kind < 6) {
        const preview = types.addr.cursor_action_preview;
        mem.writeU16(preview +% 0, @bitCast(x));
        mem.writeU16(preview +% 2, @bitCast(y));
        mem.writeU16(preview +% 4, @bitCast(icon_idx));
        rt.r[0] = @bitCast(@as(i32, mem.readI16(preview +% 0)));
        rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, y) | 0x400))));
        rt.r[2] = mem.readU32(types.addr.cursor_action_icon_oam_a +% (@as(u32, @bitCast(@as(i32, mem.readI16(preview +% 4)))) << 2));
        rt.r[3] = 0x308;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08020ACF);
    } else {
        rt.r[13] -%= 8;
        mem.writeU32(rt.r[13] +% 0, 0x0000_1368);
        mem.writeU32(rt.r[13] +% 4, 0);
        rt.r[0] = @bitCast(@as(i32, x));
        rt.r[1] = @bitCast(@as(i32, y));
        rt.r[2] = mem.readU32(types.addr.cursor_action_icon_oam_b +% (@as(u32, @bitCast(@as(i32, icon_idx))) << 2));
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(sprite_anim.oamQueuePushWrapperAbi, 0x08020B27);
        rt.r[13] +%= 8;
    }

    drawMapCursorSpriteNative(x, y, kind);
}


/// Draw context-sensitive map cursor icon and sprite `(i16 r0, i16 r1, i16 r2)` (`0x08020868`).
pub fn drawContextMapCursor() callconv(.c) void {
    if (!abi.enter(0x08020868)) return;
    if (comptime hal.config.is_native) {
        drawContextMapCursorNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(35);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.r[3] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x080208B8);
            rt.r[1] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], 0xDA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[3] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x080208BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080208F8 => continue :blk 3,
                0x08020964 => continue :blk 4,
                0x08020990 => continue :blk 5,
                0x080209B8 => continue :blk 6,
                0x08020A94 => continue :blk 11,
                0x080209E0 => continue :blk 7,
                0x08020A08 => continue :blk 8,
                0x08020A30 => continue :blk 9,
                0x08020A60 => continue :blk 10,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },2 => {
            abi.fetches(3);
            continue :blk 11;
        },3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08020954);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x08020903)) return;
            continue :blk 12;
        },4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802098C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x0802096F)) return;
            continue :blk 13;
        },5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080209B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!math.modUnsigned32Call(0x0802099B)) return;
            continue :blk 14;
        },6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080209DC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1C);
            if (!math.modUnsigned32Call(0x080209C3)) return;
            continue :blk 15;
        },7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020A04);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x080209EB)) return;
            continue :blk 16;
        },8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020A2C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1A);
            if (!math.modUnsigned32Call(0x08020A13)) return;
            continue :blk 17;
        },9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020A5C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!math.modUnsigned32Call(0x08020A3B)) return;
            continue :blk 18;
        },10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020AD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!math.modUnsigned32Call(0x08020A6B)) return;
            continue :blk 19;
        },11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },12 => {
            abi.fetches(3);
            continue :blk 22;
        },13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 23;
        },14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x6);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 24;
        },15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x3);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 25;
        },16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 26;
        },17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 27;
        },18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x3);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0xF);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },20 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(0x08020ADC);
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[6]));
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x08020AE0);
            abi.setRegNz(&rt.r[4], 0x4);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0xC2);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            if (!hw.drawDispatchCall(0x08020ACF)) return;
            continue :blk 32;
        },21 => {
            abi.fetches(35);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x08020B40);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[4], 0xDA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x5, @truncate(rt.r[0]));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[3] = abi.read32(0x08020B44);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            if (!abi.call(sprite_anim.oamQueuePushWrapperAbi, 0x08020B27)) return;
            continue :blk 33;
        },22 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08020958);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 34;
        },23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x7);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 37;
        },25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 38;
        },26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0xA);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 39;
        },27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 40;
        },28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 41;
        },29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            continue :blk 42;
        },30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x10);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 43;
        },31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], 0xC, true);
            continue :blk 42;
        },32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            continue :blk 44;
        },33 => {
            abi.fetches(3);
            rt.r[0] = rt.r[8];
            continue :blk 44;
        },34 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 4));
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[1] = abi.read32(0x0802095C);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[12] = rt.r[3];
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 4));
            rt.r[0] = rt.r[12];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.r[12] = rt.r[3];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.r[2] +%= rt.r[12];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },35 => {
            abi.fetches(3);
            continue :blk 11;
        },36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },37 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x9);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 49;
        },38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 50;
        },39 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0xB);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 51;
        },40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 52;
        },41 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x3);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 53;
        },42 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 11;
        },43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 54;
        },44 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[7], 16));
            if (!abi.call(drawMapCursorSprite, 0x08020B33)) return;
            continue :blk 55;
        },45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(facade.terrain.isOwnedProductionFacilityAtTile, 0x08020949)) return;
            continue :blk 56;
        },46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            continue :blk 23;
        },47 => {
            abi.fetches(3);
            continue :blk 11;
        },48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1C, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 57;
        },49 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x8);
            continue :blk 11;
        },50 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x5);
            continue :blk 11;
        },51 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1C, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 59;
        },52 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x2);
            continue :blk 11;
        },53 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x5);
            continue :blk 29;
        },54 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x11);
            continue :blk 31;
        },55 => {
            abi.fetches(8);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },56 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 60;
        },57 => {
            abi.fetches(3);
            continue :blk 11;
        },58 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x2);
            continue :blk 11;
        },59 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0xC);
            continue :blk 11;
        },60 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            continue :blk 26;
        },
        else => unreachable,
    }
}


/// Draw context map cursor at `(x, y)` if menu state `0x13` is inactive (`0x08020B48`).
pub fn drawMapCursorIfMenuInactiveNative(x: i16, y: i16, cursor_kind: i16) void {
    rt.r[0] = 0x13;
    _ = shared.callAbiPreservingLr(menu.setup.menuGuardLookupByteAbi, 0x08020B5D);
    if (@as(u8, @truncate(rt.r[0])) == 1) return;
    drawContextMapCursorNative(x, y, cursor_kind);
}


/// Draw context map cursor `(i16 r0, i16 r1, i16 r2)` if menu is inactive (`0x08020B48`).
pub fn drawMapCursorIfMenuInactive() callconv(.c) void {
    if (!abi.enter(0x08020B48)) return;
    if (comptime hal.config.is_native) {
        drawMapCursorIfMenuInactiveNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], 0x13);
            if (!abi.call(menu.setup.menuGuardLookupByteAbi, 0x08020B5D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            if (!abi.call(drawContextMapCursor, 0x08020B75)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Smoothly halve pixel cursor distance towards `(target_x, target_y)`, snapping within 1px, and write outputs (`0x08020B7C`).
pub fn easeCursorPxTowardsNative(target_x: i16, target_y: i16, unused_r2: u32, out_x_ptr: u32, out_y_ptr: u32) void {
    _ = unused_r2;
    const tx: u16 = @bitCast(target_x);
    const ty: u16 = @bitCast(target_y);
    var cur_x: u16 = mem.readU16(types.addr.cursor_x_px);
    var cur_y: u16 = mem.readU16(types.addr.cursor_y_px);

    const dx: i32 = @as(i32, target_x) - @as(i32, cur_x);
    const abs_x: i32 = if (dx < 0) -dx else dx;
    if (abs_x > 0) {
        if (abs_x == 1) {
            cur_x = tx;
        } else {
            cur_x = @truncate(@as(u32, @bitCast(@as(i32, cur_x) + (dx >> 1))));
        }
    }

    const dy: i32 = @as(i32, target_y) - @as(i32, cur_y);
    const abs_y: i32 = if (dy < 0) -dy else dy;
    if (abs_y > 0) {
        if (abs_y == 1) {
            cur_y = ty;
        } else {
            cur_y = @truncate(@as(u32, @bitCast(@as(i32, cur_y) + (dy >> 1))));
        }
    }

    mem.writeCursorPx(cur_x, cur_y);
    mem.writeU16(out_x_ptr, cur_x);
    mem.writeU16(out_y_ptr, cur_y);
}


/// Ease pixel cursor towards `(i16 r0, i16 r1)` writing `*u16(r3)` and `*(u16*)[sp+0]` (`0x08020B7C`).
pub fn easeCursorPxTowards() callconv(.c) void {
    if (!abi.enter(0x08020B7C)) return;
    if (comptime hal.config.is_native) {
        easeCursorPxTowardsNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
            rt.r[3],
            mem.readU32(rt.r[13]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            rt.r[1] = abi.read32(0x08020BA0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[12] = rt.r[1];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },5 => {
            abi.fetches(3);
            continue :blk 4;
        },6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 11;
        },7 => {
            abi.fetches(3);
            continue :blk 11;
        },8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 4;
        },9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },10 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            continue :blk 4;
        },12 => {
            abi.fetches(3);
            continue :blk 15;
        },13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 18;
        },15 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[4]));
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], rt.r[5] >> 16);
            continue :blk 15;
        },17 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 15;
        },18 => {
            abi.fetches(3);
            continue :blk 16;
        },
        else => unreachable,
    }
}


/// Step pixel cursor by +/-4px towards `(target_x, target_y)` (snapping both axes if either delta > 16) and write outputs (`0x08020C0C`).
pub fn stepCursorPxTowardsNative(target_x: i16, target_y: i16, unused_r2: u32, out_x_ptr: u32, out_y_ptr: u32) void {
    _ = unused_r2;
    const tx: u16 = @bitCast(target_x);
    const ty: u16 = @bitCast(target_y);
    var cur_x: u16 = mem.readU16(types.addr.cursor_x_px);
    var cur_y: u16 = mem.readU16(types.addr.cursor_y_px);

    const dx: i32 = @as(i32, target_x) - @as(i32, cur_x);
    const abs_x: i32 = if (dx < 0) -dx else dx;
    const dy: i32 = @as(i32, target_y) - @as(i32, cur_y);
    const abs_y: i32 = if (dy < 0) -dy else dy;

    if (abs_x > 0x10 or abs_y > 0x10) {
        cur_x = tx;
        cur_y = ty;
    } else {
        if (abs_x > 0) {
            if (dx > 0) {
                cur_x +%= 4;
            } else if (dx < 0) {
                cur_x -%= 4;
            }
        }
        if (abs_y > 0) {
            if (dy > 0) {
                cur_y +%= 4;
            } else if (dy < 0) {
                cur_y -%= 4;
            }
        }
    }

    mem.writeCursorPx(cur_x, cur_y);
    mem.writeU16(out_x_ptr, cur_x);
    mem.writeU16(out_y_ptr, cur_y);
}


/// Step pixel cursor towards `(i16 r0, i16 r1)` writing `*u16(r3)` and `*(u16*)[sp+0]` (`0x08020C0C`).
pub fn stepCursorPxTowards() callconv(.c) void {
    if (!abi.enter(0x08020C0C)) return;
    if (comptime hal.config.is_native) {
        stepCursorPxTowardsNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
            rt.r[3],
            mem.readU32(rt.r[13]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            rt.r[1] = abi.read32(0x08020C34);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[6], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[2], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[6] >> 16);
            continue :blk 8;
        },5 => {
            abi.fetches(3);
            continue :blk 3;
        },6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 9;
        },7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 4;
        },8 => {
            abi.fetches(14);
            rt.r[0] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[3]));
            rt.r[0] = rt.r[12];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },9 => {
            abi.fetches(3);
            continue :blk 10;
        },10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },12 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },13 => {
            abi.fetches(3);
            continue :blk 15;
        },14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[6], 16));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x4, true);
            continue :blk 22;
        },18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 24;
        },20 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x4, true);
            continue :blk 22;
        },21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            continue :blk 25;
        },22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 25;
        },23 => {
            abi.fetches(3);
            continue :blk 8;
        },24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 15;
        },26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },27 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
            continue :blk 30;
        },28 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x4, true);
            continue :blk 30;
        },29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            continue :blk 31;
        },30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 31;
        },31 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}


/// Step cursor tile & `cursor_snap_tile_pos` from AI held D-pad input when camera is idle (`0x08021010`).
pub fn stepAiDpadCursorRepeatNative() void {
    const ws = mem.cameraStateAddr();
    if ((mem.readU16(ws +% types.CameraState.flags_10_off) & 0xF) != 0) return;

    const dir_idx = (mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4)) >> 4) & 0xF;
    const dx = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2));
    const dy = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2) +% 2);

    if (dx < 0) {
        const ox = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(ox +% 2))));
    } else if (dx > 0) {
        const ox = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(ox +% 0xC))));
    }

    if (dy < 0) {
        const oy = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(oy +% 2))));
    } else if (dy > 0) {
        const oy = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(oy +% 0x7))));
    }

    const next_tx: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_x)) +% dx;
    const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
    if (next_tx >= 0 and next_tx < width) {
        const cur_sx = mem.readU16(types.addr.cursor_snap_tile_pos);
        mem.writeU16(types.addr.cursor_snap_tile_pos, cur_sx +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dx) << 2)))));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(next_tx))));
    }

    const next_ty: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_y)) +% dy;
    const height: i32 = mem.readU16(ws +% types.CameraState.height_off);
    if (next_ty >= 0 and next_ty < height) {
        const cur_sy = mem.readU16(types.addr.cursor_snap_tile_pos +% 2);
        mem.writeU16(types.addr.cursor_snap_tile_pos +% 2, cur_sy +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dy) << 2)))));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(next_ty))));
    }
}


/// Step cursor from AI held D-pad repeat state (`0x08021010`).
pub fn stepAiDpadCursorRepeat() callconv(.c) void {
    if (!abi.enter(0x08021010)) return;
    if (comptime hal.config.is_native) {
        stepAiDpadCursorRepeatNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[1] = abi.read32(0x080210DC);
            rt.r[6] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[2] = abi.read16(rt.r[6] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x080210E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 4);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[0] = abi.read32(0x080210E4);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.r[12] = rt.r[0];
            rt.r[5] = abi.read32(0x080210E8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(7);
            rt.r[6] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(9);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            continue :blk 8;
        },8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            continue :blk 10;
        },10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[3], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 13;
        },12 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 14;
        },13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080210EC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[2]));
            continue :blk 12;
        },14 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            continue :blk 15;
        },15 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 16;
        },16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080210EC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[2]));
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Step cursor tile & `cursor_snap_tile_pos` from newly-pressed D-pad input when camera is idle and play cursor SFX (`0x080210F0`).
pub fn stepPlayerDpadCursorNative() void {
    const ws = mem.cameraStateAddr();
    if ((mem.readU16(ws +% types.CameraState.flags_10_off) & 0xF) != 0) return;

    const dir_idx = (mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2) >> 4) & 0xF;
    const dx = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2));
    const dy = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2) +% 2);

    const next_tx: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_x)) +% dx;
    const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
    if (next_tx >= 0 and next_tx < width) {
        const cur_sx = mem.readU16(types.addr.cursor_snap_tile_pos);
        mem.writeU16(types.addr.cursor_snap_tile_pos, cur_sx +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dx) << 2)))));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(next_tx))));
        if (dx != 0) {
            rt.r[0] = 0x6A;
            _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08021141);
        }
    }

    const next_ty: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_y)) +% dy;
    const height: i32 = mem.readU16(mem.cameraStateAddr() +% types.CameraState.height_off);
    if (next_ty >= 0 and next_ty < height) {
        const cur_sy = mem.readU16(types.addr.cursor_snap_tile_pos +% 2);
        mem.writeU16(types.addr.cursor_snap_tile_pos +% 2, cur_sy +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dy) << 2)))));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(next_ty))));
        if (dy != 0) {
            rt.r[0] = 0x6A;
            _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802117B);
        }
    }
}


/// Step cursor from newly-pressed D-pad input (`0x080210F0`).
pub fn stepPlayerDpadCursor() callconv(.c) void {
    if (!abi.enter(0x080210F0)) return;
    if (comptime hal.config.is_native) {
        stepPlayerDpadCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x08021180);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[5] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08021184);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 4);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[6] = abi.read32(0x08021188);
            rt.r[1] = abi.read32(0x0802118C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(5);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x08021188);
            rt.r[0] = abi.read32(0x0802118C);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08021190);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08021180);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 8;
        },7 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x08021141)) return;
            continue :blk 4;
        },8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08021190);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[4] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 9;
        },9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x0802117B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Step cursor during unit path selection, blocking off-reach moves unless freshly pressed (`0x08021194`).
pub fn stepPathDpadCursorNative() void {
    const ws = mem.cameraStateAddr();
    if ((mem.readU16(ws +% types.CameraState.flags_10_off) & 0xF) != 0) return;

    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const newly_pressed = mem.readU16(input_ptr +% 2);
    const dir_idx = (newly_pressed >> 4) & 0xF;
    const dx = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2));
    const dy = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2) +% 2);

    const cur_x = mem.readU16(types.addr.cursor_tile_x);
    const cur_y = mem.readU16(types.addr.cursor_tile_y);
    const cand_x = cur_x +% @as(u16, @bitCast(dx));
    const cand_y = cur_y +% @as(u16, @bitCast(dy));

    const cur_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, cur_y));
    const cur_reach: i8 = @bitCast(mem.readU8(ws +% types.MapWorkspace.ai_reach_layer_off +% (@as(u32, cur_row) +% cur_x)));
    if (cur_reach > 0) {
        const cand_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, cand_y));
        const cand_reach = mem.readU8(ws +% types.MapWorkspace.ai_reach_layer_off +% (@as(u32, cand_row) +% cand_x));
        if (cand_reach > 0x78 and newly_pressed != mem.readU16(input_ptr +% 4)) {
            return;
        }
    }

    const next_tx: i32 = @as(i32, cur_x) +% dx;
    const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
    if (next_tx >= 0 and next_tx < width) {
        const cur_sx = mem.readU16(types.addr.cursor_snap_tile_pos);
        mem.writeU16(types.addr.cursor_snap_tile_pos, cur_sx +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dx) << 2)))));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(next_tx))));
        if (dx != 0) {
            rt.r[0] = 0x6A;
            _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08021257);
        }
    }

    const next_ty: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_y)) +% dy;
    const height: i32 = mem.readU16(mem.cameraStateAddr() +% types.CameraState.height_off);
    if (next_ty >= 0 and next_ty < height) {
        const cur_sy = mem.readU16(types.addr.cursor_snap_tile_pos +% 2);
        mem.writeU16(types.addr.cursor_snap_tile_pos +% 2, cur_sy +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dy) << 2)))));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(next_ty))));
        if (dy != 0) {
            rt.r[0] = 0x6A;
            _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802128F);
        }
    }
}


/// Step path cursor from D-pad input with reachability guard (`0x08021194`).
pub fn stepPathDpadCursor() callconv(.c) void {
    if (!abi.enter(0x08021194)) return;
    if (comptime hal.config.is_native) {
        stepPathDpadCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[1] = abi.read32(0x0802129C);
            rt.r[7] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[2] = abi.read16(rt.r[7] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(43);
            rt.r[0] = abi.read32(0x080212A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[5] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[6], rt.r[0] >> 20);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[4] = abi.read32(0x080212A4);
            rt.r[1] = abi.read32(0x080212A8);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[5] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[2] = abi.read32(0x080212AC);
            rt.cpuAdd(&rt.r[5], rt.r[7], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x080212B0);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(13);
            rt.r[7] = abi.read32(0x080212A4);
            rt.r[0] = abi.read32(0x080212A8);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[5]));
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(6);
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[8], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },6 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },7 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x080212A4);
            rt.r[0] = abi.read32(0x080212A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 9;
        },8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x080212B4);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 10;
        },9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802129C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 11;
        },10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x08021257)) return;
            continue :blk 7;
        },11 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x080212B4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[5] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 12;
        },12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x0802128F)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Step `addr.camera_step_pos` `(x, y)` by +/-1 towards `addr.cursor_snap_tile_pos` (`0x080212B8`).
pub fn stepCameraTargetTowardsGoalNative() void {
    var cur_x = mem.readU16(types.addr.camera_step_pos);
    const goal_x = mem.readU16(types.addr.cursor_snap_tile_pos);
    if (cur_x < goal_x) {
        cur_x +%= 1;
        mem.writeU16(types.addr.camera_step_pos, cur_x);
    }
    if (cur_x > goal_x) {
        cur_x -%= 1;
        mem.writeU16(types.addr.camera_step_pos, cur_x);
    }

    var cur_y = mem.readU16(types.addr.camera_step_pos +% 2);
    const goal_y = mem.readU16(types.addr.cursor_snap_tile_pos +% 2);
    if (cur_y < goal_y) {
        cur_y +%= 1;
        mem.writeU16(types.addr.camera_step_pos +% 2, cur_y);
    }
    if (cur_y > goal_y) {
        cur_y -%= 1;
        mem.writeU16(types.addr.camera_step_pos +% 2, cur_y);
    }
}


/// Step `camera_step_pos` by +/-1 towards `cursor_snap_tile_pos` (`0x080212B8`).
pub fn stepCameraTargetTowardsGoal() callconv(.c) void {
    if (!abi.enter(0x080212B8)) return;
    if (comptime hal.config.is_native) {
        stepCameraTargetTowardsGoalNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080212EC);
            rt.r[2] = abi.read32(0x080212F0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 2;
            }
            continue :blk 1;
        },1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },4 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 8;
        },8 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}


/// Sync BG0/BG1/BG2 HOFS/VOFS shadow registers (and `camera_scroll_x/y_off` when `cursor_anim_proc_script` is not active) (`0x080212F4`).
pub fn syncCameraScrollRegistersNative() void {
    rt.r[0] = types.addr.cursor_anim_proc_script;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x080212FD);
    const ws = mem.cameraStateAddr();
    const scroll_x = mem.readU16(ws +% types.CameraState.cam_px_x_off) -% (mem.readU16(ws +% 0xC) << 4);
    const scroll_y = mem.readU16(ws +% types.CameraState.cam_px_y_off) -% (mem.readU16(ws +% 0xE) << 4);
    if (@as(u8, @truncate(rt.r[0])) != 0xFF) {
        mem.writeU16(types.addr.camera_scroll_x_off, scroll_x);
        mem.writeU16(types.addr.camera_scroll_y_off, scroll_y);
    }
    mem.writeU16(types.addr.bg0_hofs_shadow, scroll_x);
    mem.writeU16(types.addr.bg0_vofs_shadow, scroll_y +% 3);
    mem.writeU16(types.addr.bg1_hofs_shadow, scroll_x);
    mem.writeU16(types.addr.bg1_vofs_shadow, scroll_y);
    mem.writeU16(types.addr.bg2_hofs_shadow, scroll_x);
    mem.writeU16(types.addr.bg2_vofs_shadow, scroll_y);
}


/// Sync BG scroll shadow registers from `CameraState` (`0x080212F4`).
pub fn syncCameraScrollRegisters() callconv(.c) void {
    if (!abi.enter(0x080212F4)) return;
    if (comptime hal.config.is_native) {
        syncCameraScrollRegistersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08021370);
            if (!proc.allocProcSlotCall(0x080212FD)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(40);
            rt.r[2] = abi.read32(0x08021380);
            rt.r[0] = abi.read32(0x08021378);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08021384);
            rt.r[3] = abi.read16(rt.r[1] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.r[3] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08021388);
            rt.r[5] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802138C);
            rt.r[5] = abi.read16(rt.r[1] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08021390);
            rt.r[5] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = abi.read32(0x08021394);
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },3 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08021374);
            rt.r[0] = abi.read32(0x08021378);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.r[5] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802137C);
            rt.r[3] = abi.read16(rt.r[1] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Update camera scroll state flags (`flags_10 & 0xF`) to follow the tile cursor within the inner viewport and step `cam_px_x/y` by +/-4px (`0x08021398`).
pub fn updateCameraFollowCursorNative() void {
    const ws = mem.cameraStateAddr();
    var flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 3) == 0) {
        const cam_tile_x: u16 = @truncate(@as(u32, @bitCast(types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off))))));
        const rel_x = mem.readU16(types.addr.cursor_tile_x) -% cam_tile_x;
        if (rel_x <= 1) {
            flags |= 2;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        }
        if (rel_x > 0xC) {
            flags |= 1;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 0xC) == 0) {
        const cam_tile_y: u16 = @truncate(@as(u32, @bitCast(types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off))))));
        const rel_y = mem.readU16(types.addr.cursor_tile_y) -% cam_tile_y;
        if (rel_y <= 1) {
            flags |= 4;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        }
        if (rel_y > 7) {
            flags |= 8;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 1) != 0) {
        var cam_x = mem.readI16(ws +% types.CameraState.cam_px_x_off);
        const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
        if ((width - (@as(i32, cam_x) >> 4)) == 0xF) {
            flags ^= 1;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        } else {
            cam_x +%= 4;
            mem.writeU16(ws +% types.CameraState.cam_px_x_off, @bitCast(cam_x));
            if ((cam_x & 0xF) == 0) {
                flags ^= 1;
                mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
            }
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 2) != 0) {
        var cam_x = mem.readI16(ws +% types.CameraState.cam_px_x_off);
        if (cam_x == 0) {
            flags ^= 2;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        } else {
            cam_x -%= 4;
            mem.writeU16(ws +% types.CameraState.cam_px_x_off, @bitCast(cam_x));
            if ((cam_x & 0xF) == 0) {
                flags ^= 2;
                mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
            }
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 4) != 0) {
        var cam_y = mem.readI16(ws +% types.CameraState.cam_px_y_off);
        if (cam_y == 0) {
            flags ^= 4;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        } else {
            cam_y -%= 4;
            mem.writeU16(ws +% types.CameraState.cam_px_y_off, @bitCast(cam_y));
            if ((cam_y & 0xF) == 0) {
                flags ^= 4;
                mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
            }
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 8) != 0) {
        var cam_y = mem.readI16(ws +% types.CameraState.cam_px_y_off);
        const height: i32 = mem.readU16(ws +% types.CameraState.height_off);
        if ((height - (@as(i32, cam_y) >> 4)) == 0xA) {
            flags ^= 8;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        } else {
            cam_y +%= 4;
            mem.writeU16(ws +% types.CameraState.cam_px_y_off, @bitCast(cam_y));
            if ((cam_y & 0xF) == 0) {
                flags ^= 8;
                mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
            }
        }
    }

    syncCameraScrollRegistersNative();
}


/// Update camera position smoothly to follow cursor (`0x08021398`).
pub fn updateCameraFollowCursor() callconv(.c) void {
    if (!abi.enter(0x08021398)) return;
    if (comptime hal.config.is_native) {
        updateCameraFollowCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x080214C4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080214C8);
            rt.r[5] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },3 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080214C8);
            rt.r[5] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },4 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xC, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 11;
        },7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 8;
        },8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 12;
        },9 => {
            abi.fetches(9);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[6] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },10 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[6] = abi.read16(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[6]);
            abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[1]));
            continue :blk 1;
        },12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[6] = abi.read16(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[6]);
            abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[1]));
            continue :blk 4;
        },13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            continue :blk 17;
        },14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[5]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 10;
        },15 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[6], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },16 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[5], 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },17 => {
            abi.fetches(3);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 14;
        },18 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 19;
        },19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[5]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 16;
        },20 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[6], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },21 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },22 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 23;
        },23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[5]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 21;
        },24 => {
            abi.fetches(9);
            rt.r[1] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[5] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },25 => {
            abi.fetches(4);
            if (!abi.call(syncCameraScrollRegisters, 0x080214BF)) return;
            continue :blk 28;
        },26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 27;
        },27 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[4]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 25;
        },28 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Update terrain tile at `(x, y)` to the owner `owner_bits` variant from `property_capture_tile_lut`, returning `group * 2` (`0x08021B38`).
pub fn toggleCapturedPropertyTileNative(x: u16, y: u16, owner_bits: u8) i16 {
    const ws = mem.cameraStateAddr();
    const idx = shared.findPropertyCaptureLutIndex(ws, x, y);
    const parity: i32 = @as(i32, idx) & 1;
    const group_x2: i16 = @truncate(@divTrunc(@as(i32, idx), 10) *% 10);
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i16, @bitCast(y)))));
    const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i16, @bitCast(x)));
    const new_idx: i32 = @as(i32, group_x2) +% @as(i32, owner_bits >> 4) +% parity;
    const new_tile = mem.readU16(types.addr.property_capture_tile_lut +% (@as(u32, @bitCast(new_idx)) << 1));
    mem.writeU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell), new_tile);
    return group_x2;
}


/// Toggle captured property tile at `(u16 r0, u16 r1)` for `u8 r2`, returning `i16` group*2 (`0x08021B38`).
pub fn toggleCapturedPropertyTile() callconv(.c) void {
    if (!abi.enter(0x08021B38)) return;
    if (comptime hal.config.is_native) {
        const res = toggleCapturedPropertyTileNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08021C0C);
            rt.r[1] = abi.read32(0x08021C10);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08021BBB)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(18);
            rt.r[4] = rt.r[8];
            rt.r[6] = abi.read32(0x08021C14);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[2] = abi.read32(0x08021C18);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[12] = rt.r[0];
            continue :blk 4;
        },3 => {
            abi.fetches(42);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x08021C14);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[5] = abi.read32(0x08021C18);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08021C1C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 17);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(0x08021C1C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Update terrain tile at `(x, y)` to the low-group (+10) `owner_bits` variant from `property_capture_tile_lut` iff `group * 2 <= 9`, returning `group * 2` (`0x08021C20`).
pub fn setCapturedPropertyTileIfLowGroupNative(x: u16, y: u16, owner_bits: u8) i16 {
    const ws = mem.cameraStateAddr();
    const idx = shared.findPropertyCaptureLutIndex(ws, x, y);
    const parity: i32 = @as(i32, idx) & 1;
    const group_x2: i16 = @truncate(@divTrunc(@as(i32, idx), 10) *% 10);
    if (group_x2 <= 9) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i16, @bitCast(y)))));
        const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i16, @bitCast(x)));
        const new_idx: i32 = @as(i32, group_x2) +% @as(i32, (owner_bits >> 4) +% 10) +% parity;
        const new_tile = mem.readU16(types.addr.property_capture_tile_lut +% (@as(u32, @bitCast(new_idx)) << 1));
        mem.writeU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell), new_tile);
    }
    return group_x2;
}


/// Set low-group captured property tile at `(u16 r0, u16 r1)` for `u8 r2` (`0x08021C20`).
pub fn setCapturedPropertyTileIfLowGroup() callconv(.c) void {
    if (!abi.enter(0x08021C20)) return;
    if (comptime hal.config.is_native) {
        const res = setCapturedPropertyTileIfLowGroupNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08021CF8);
            rt.r[1] = abi.read32(0x08021CFC);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08021CA3)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(18);
            rt.r[4] = rt.r[8];
            rt.r[0] = abi.read32(0x08021D00);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[2] = abi.read32(0x08021D04);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[12] = rt.r[0];
            continue :blk 4;
        },3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[3], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(0x08021D08);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(28);
            rt.r[0] = abi.read32(0x08021D00);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[5] = abi.read32(0x08021D04);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08021D08);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },7 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Update terrain tile at `(x, y)` to the high-group (-0x28) `owner_bits` variant from `property_capture_tile_lut` iff `group * 2 >= 0x28`, returning `group * 2` (`0x08021D0C`).
pub fn setCapturedPropertyTileIfHighGroupNative(x: u16, y: u16, owner_bits: u8) i16 {
    const ws = mem.cameraStateAddr();
    const idx = shared.findPropertyCaptureLutIndex(ws, x, y);
    const parity: i32 = @as(i32, idx) & 1;
    const group_x2: i16 = @truncate(@divTrunc(@as(i32, idx), 10) *% 10);
    if (group_x2 > 0x27) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i16, @bitCast(y)))));
        const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i16, @bitCast(x)));
        const new_idx: i32 = @as(i32, group_x2) +% @as(i32, @as(i32, owner_bits >> 4) - 0x28) +% parity;
        const new_tile = mem.readU16(types.addr.property_capture_tile_lut +% (@as(u32, @bitCast(new_idx)) << 1));
        mem.writeU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell), new_tile);
    }
    return group_x2;
}


/// Set high-group captured property tile at `(u16 r0, u16 r1)` for `u8 r2` (`0x08021D0C`).
pub fn setCapturedPropertyTileIfHighGroup() callconv(.c) void {
    if (!abi.enter(0x08021D0C)) return;
    if (comptime hal.config.is_native) {
        const res = setCapturedPropertyTileIfHighGroupNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08021DE4);
            rt.r[1] = abi.read32(0x08021DE8);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08021D8F)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(18);
            rt.r[4] = rt.r[8];
            rt.r[0] = abi.read32(0x08021DEC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[2] = abi.read32(0x08021DF0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[12] = rt.r[0];
            continue :blk 4;
        },3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[3], 0x27, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(0x08021DF4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(28);
            rt.r[0] = abi.read32(0x08021DEC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[5] = abi.read32(0x08021DF0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08021DF4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },7 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Return `1` if `(x, y)` has no unit, belongs to the active army, and is a Base (`0x0E`), Airport (`0x0A`), or Port (`0x0B`) (`0x08021E40`).
pub fn isTileOwnedBaseOrAirportOrPortNative(x: i16, y: i16) u8 {
    const ws = mem.cameraStateAddr();
    const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @as(u32, @bitCast(@as(i32, y))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return 0;
    const fog_overlay = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    const owner_bits: u16 = fog_overlay & 0xE0;
    if (owner_bits != mem.readU16(types.addr.active_army_owner_mask)) return 0;
    const terrain = fog_overlay & 0x1F;
    return if (terrain == 0x0E or terrain == 0x0A or terrain == 0x0B) 1 else 0;
}


/// Return `1` in `r0` if `(i16(r0), i16(r1))` is an unoccupied active-army production facility (`0x08021E40`).
pub fn isTileOwnedBaseOrAirportOrPort() callconv(.c) void {
    if (!abi.enter(0x08021E40)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isTileOwnedBaseOrAirportOrPortNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(27);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08021E8C);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[4] = abi.read32(0x08021E90);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read32(0x08021E94);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xE0);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x12, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021E98);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}


/// Blink BG palette slot 14 (`0x0500_01C0`) every 40 frames (`0x08021EA4`).
pub fn animateBlinkPaletteSlot14Native() void {
    const frame = mem.readU32(types.addr.frame_gate_mask);
    const rem = frame % 0x28;
    if (rem == 0) {
        dma.cpuCopyAuto(types.addr.blink_pal_slot14_a, types.addr.pal_ram_slot14, 0x20);
    } else if (rem == 4) {
        dma.cpuCopyAuto(types.addr.blink_pal_slot14_b, types.addr.pal_ram_slot14, 0x20);
    }
}


/// Blink BG palette slot 14 on `frame_gate_mask % 40` (`0x08021EA4`).
pub fn animateBlinkPaletteSlot14() callconv(.c) void {
    if (!abi.enter(0x08021EA4)) return;
    if (comptime hal.config.is_native) {
        animateBlinkPaletteSlot14Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08021EBC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!math.modUnsigned32Call(0x08021EB1)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08021ECC);
            rt.r[1] = abi.read32(0x08021ED0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x08021ECB)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(3);
            continue :blk 7;
        },5 => {
            abi.fetches(3);
            continue :blk 7;
        },6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08021EE4);
            rt.r[1] = abi.read32(0x08021EE8);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x08021EDF)) return;
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Configure BG priorities, window shadows, and weather/fog blend registers (`0x08021FC8`).
pub fn configWeatherFogBlendRegsNative() void {
    mem.writeU8(types.addr.bg0_cnt_shadow, mem.readU8(types.addr.bg0_cnt_shadow) & 0xFC);
    mem.writeU8(types.addr.bg1_cnt_shadow, (mem.readU8(types.addr.bg1_cnt_shadow) & 0xFC) | 0x01);
    mem.writeU8(types.addr.bg2_cnt_shadow, (mem.readU8(types.addr.bg2_cnt_shadow) & 0xFC) | 0x02);
    mem.writeU8(types.addr.bg3_cnt_shadow, mem.readU8(types.addr.bg3_cnt_shadow) | 0x03);
    _ = shared.callAbiPreservingLr(hw.clearWindowShadows, 0x08022001);
    mem.writeU8(types.addr.ui_blend_ctrl, (mem.readU8(types.addr.ui_blend_ctrl) & 0x3F) | 0x41);
    mem.writeU8(types.addr.ui_blend_ctrl +% 1, mem.readU8(types.addr.ui_blend_ctrl +% 1) | 0x18);
    const weather = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    if (weather == 1) {
        mem.writeU16(types.addr.co_fade_level_1e60, 8);
        mem.writeU16(types.addr.co_fade_inv_2f30, 0xA);
    } else {
        mem.writeU16(types.addr.co_fade_level_1e60, 6);
        mem.writeU16(types.addr.co_fade_inv_2f30, 0x10);
    }
    _ = shared.callAbiPreservingLr(proc.fadeChannelInitAbi, 0x08022065);
}


/// Configure BG priorities, window shadows, and weather/fog blend registers (`0x08021FC8`).
pub fn configWeatherFogBlendRegs() callconv(.c) void {
    if (!abi.enter(0x08021FC8)) return;
    if (comptime hal.config.is_native) {
        configWeatherFogBlendRegsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(30);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08022034);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08022038);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802203C);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08022040);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(hw.clearWindowShadows, 0x08022001)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x08022044);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08022048);
            rt.cpuAdd(&rt.r[0], rt.r[0], types.BattleUiState.weather_off, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802206C);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08022070);
            abi.setRegNz(&rt.r[0], 0x10);
            continue :blk 4;
        },3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802204C);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08022050);
            abi.setRegNz(&rt.r[0], 0xA);
            continue :blk 4;
        },4 => {
            abi.fetches(5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.fadeChannelInitAbi, 0x08022065)) return;
            continue :blk 5;
        },5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Append one map-effect OAM sprite from `oam_desc_ptr` at map tile `(tile_x, tile_y)` (`0x0802222C`).
pub fn pushMapEffectOamSpriteNative(tile_x: i16, tile_y: i16, oam_desc_ptr: u32) void {
    const count = mem.readU16(types.addr.oam_debug_count_2f60);
    if (count >= 0x80) return;

    const ws = mem.cameraStateAddr();
    const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @as(u32, @bitCast(@as(i32, tile_y))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, tile_x));
    const fog = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell);
    const attr2_mask: u16 = if (fog == 0) 0x0FFF else 0xFFFF;
    const attr2_or: u16 = if (fog == 0) 0xD000 else 0x0000;

    const px_x: i16 = @truncate((@as(i32, tile_x) << 4) -% @as(i32, mem.readU16(ws +% types.CameraState.cam_px_x_off)));
    const px_y: i16 = @truncate((@as(i32, tile_y) << 4) -% @as(i32, mem.readU16(ws +% types.CameraState.cam_px_y_off)));
    const dst = types.addr.oam_attr_table +% (@as(u32, count) << 3);

    const d_attr0 = mem.readU16(oam_desc_ptr +% 2);
    const attr0_lo: u16 = @truncate(((d_attr0 & 0xFF) +% (@as(u16, @bitCast(px_y)) & 0xFF)) & 0xFF);
    mem.writeU16(dst +% 0, (d_attr0 & 0xFF00) +% attr0_lo);

    const d_attr1 = mem.readU16(oam_desc_ptr +% 4);
    const attr1_lo: u16 = @truncate(((d_attr1 & 0x1FF) +% (@as(u16, @bitCast(px_x)) & 0x1FF)) & 0x1FF);
    mem.writeU16(dst +% 2, (d_attr1 & 0xFE00) +% attr1_lo);

    const d_attr2 = mem.readU16(oam_desc_ptr +% 6);
    mem.writeU16(dst +% 4, ((d_attr2 +% 0x36) & attr2_mask) +% attr2_or);
    mem.writeU16(dst +% 6, 0);
    mem.writeU16(types.addr.oam_debug_count_2f60, count +% 1);
}


/// Append one map-effect OAM sprite from `r2` at `(i16(r0), i16(r1))` (`0x0802222C`).
pub fn pushMapEffectOamSprite() callconv(.c) void {
    if (!abi.enter(0x0802222C)) return;
    if (comptime hal.config.is_native) {
        pushMapEffectOamSpriteNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))), rt.r[2]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(22);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(0x08022308);
            rt.r[12] = rt.r[2];
            rt.r[5] = abi.read32(0x0802230C);
            rt.r[9] = rt.r[5];
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x08022310);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.r[5] = abi.read32(0x08022314);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[5] = abi.read32(0x08022318);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802231C);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[10] = rt.r[1];
            continue :blk 4;
        },4 => {
            abi.fetches(61);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.r[5] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.r[0] = abi.read32(0x08022320);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[6] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[6]);
            abi.setRegNz(&rt.r[5], 0xFF);
            rt.r[8] = rt.r[5];
            abi.setRegNz(&rt.r[5], 0xFF);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.r[5] = abi.read16(rt.r[7] +% 0x4);
            abi.setRegNz(&rt.r[3], 0xFE);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[5]);
            rt.r[1] = abi.read32(0x08022324);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.r[0] = abi.read16(rt.r[7] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[5] = rt.r[12];
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.r[12] = rt.r[5];
            rt.r[0] = rt.r[10];
            rt.r[0] +%= rt.r[12];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Emit OAM sprites for visible map-effect overlay entries in `addr.map_effect_overlay_list` (`0x08022328`).
pub fn drawActiveMapEffectOverlaysNative() void {
    const ws = mem.cameraStateAddr();
    const cam_px_x: i32 = @as(i16, @bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
    const cam_px_y: i32 = @as(i16, @bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
    const min_x: i16 = @bitCast(@as(u16, @truncate((@as(u32, @bitCast(if (cam_px_x < 0) cam_px_x +% 15 else cam_px_x)) << 12) >> 16)));
    const min_y: i16 = @bitCast(@as(u16, @truncate((@as(u32, @bitCast(if (cam_px_y < 0) cam_px_y +% 15 else cam_px_y)) << 12) >> 16)));
    const map_w: i32 = @as(i32, mem.readU16(ws +% types.CameraState.width_off)) - 1;
    const map_h: i32 = @as(i32, mem.readU16(ws +% types.CameraState.height_off)) - 1;
    const max_dx: i32 = if (@as(i32, min_x) + 14 == map_w) 14 else 15;
    const max_dy: i32 = if (@as(i32, min_y) + 9 == map_h) 9 else 10;

    var idx: i32 = 0;
    while (idx <= 0x5B) : (idx += 1) {
        const entry = types.addr.map_effect_overlay_list +% (@as(u32, @intCast(idx)) << 2);
        const b0 = mem.readU8(entry +% 0);
        if (b0 == 0xFF) break;
        const ex: i32 = mem.readU8(entry +% 1);
        if (ex < @as(i32, min_x) or ex > @as(i32, min_x) + max_dx) continue;
        const ey: i32 = mem.readU8(entry +% 2);
        if (ey < @as(i32, min_y) or ey > @as(i32, min_y) + max_dy) continue;

        const kind = b0 & 0x1F;
        const slot_off: u32 = @as(u32, b0 & 0xE0) >> 3;
        const desc_ptr: ?u32 = switch (kind) {
            0x06 => mem.readU32(types.addr.map_effect_oam_city +% slot_off),
            0x0A => mem.readU32(types.addr.map_effect_oam_base +% slot_off),
            0x0B => mem.readU32(types.addr.map_effect_oam_airport +% slot_off),
            0x0E => blk: {
                const ws_cur = mem.cameraStateAddr();
                const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(ey))));
                const cell: u32 = @bitCast(row_off +% ex);
                const fog = mem.readU8(types.MapWorkspace.fogLayerAddr(ws_cur, 1) +% cell);
                break :blk if (fog == 0)
                    mem.readU32(types.addr.map_effect_oam_port)
                else
                    mem.readU32(types.addr.map_effect_oam_port +% slot_off);
            },
            0x08 => blk: {
                const army: i32 = (b0 & 0xE0) >> 5;
                const base_off: i32 = (army - 1) << 2;
                const off: i32 = if (army == 0)
                    base_off - 0x10
                else blk2: {
                    const ent = mem.entitySlotAddr(mem.entityTableBase(), @intCast(army));
                    const army_id: i32 = mem.readU8(ent +% @offsetOf(types.UnitEntity, "army_id"));
                    break :blk2 base_off +% ((army_id - 1) << 4);
                };
                break :blk mem.readU32(types.addr.map_effect_oam_hq +% @as(u32, @bitCast(off)));
            },
            else => null,
        };
        if (desc_ptr) |dp| {
            pushMapEffectOamSpriteNative(@intCast(ex), @intCast(ey), dp);
        }
    }
}


/// Emit OAM sprites for visible map-effect overlays (`0x08022328`).
pub fn drawActiveMapEffectOverlays() callconv(.c) void {
    if (!abi.enter(0x08022328)) return;
    if (comptime hal.config.is_native) {
        drawActiveMapEffectOverlaysNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[0] = abi.read32(0x080223DC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[6], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xE);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9, true);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x9);
            rt.r[10] = rt.r[6];
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[7], 0xE0);
            rt.r[0] = abi.read32(0x080223E0);
            rt.r[9] = rt.r[0];
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080223E4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        13 => {
            abi.fetches(3);
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5B, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            continue :blk 15;
        },
        17 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.r[4] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] +%= rt.r[10];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08022444);
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08022400);
            continue :blk 25;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        29 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802242C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[6] = abi.read32(0x08022430);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x08022434);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(pushMapEffectOamSprite, 0x0802245D)) return;
            continue :blk 37;
        },
        31 => {
            abi.fetches(3);
            continue :blk 15;
        },
        32 => {
            abi.fetches(11);
            rt.r[6] = abi.read32(0x0802248C);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 29);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 42;
        },
        35 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            rt.r[0] +%= rt.r[9];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 30;
        },
        36 => {
            abi.fetches(5);
            rt.r[6] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            continue :blk 30;
        },
        37 => {
            abi.fetches(3);
            continue :blk 15;
        },
        38 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08022490);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 43;
        },
        39 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            continue :blk 43;
        },
        40 => {
            abi.fetches(3);
            continue :blk 15;
        },
        41 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08022460);
            continue :blk 25;
        },
        42 => {
            abi.fetches(3);
            continue :blk 15;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(pushMapEffectOamSprite, 0x080224A5)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}


/// Animate capture-flag palette slots (`0x32A..0x38A`) and VRAM tile frames (`0x0601_13C0`) (`0x080224E0`).
pub fn animateCaptureFlagPaletteAndTilesNative() void {
    const frame = mem.readU32(types.addr.frame_gate_mask);
    const pal_idx = (frame >> 2) & 0xF;
    const flag_val = mem.readU8(types.addr.capture_flag_anim_frames +% pal_idx);
    const pal_src: ?u32 = if (flag_val == 1)
        types.addr.capture_flag_pal_a
    else if (flag_val == 2)
        types.addr.capture_flag_pal_b
    else
        null;
    if (pal_src) |src| {
        const slots = [_]struct { slot: u32, ret1: u32, ret2: u32 }{
            .{ .slot = 0x32A, .ret1 = 0x08022515, .ret2 = 0x08022555 },
            .{ .slot = 0x34A, .ret1 = 0x0802251F, .ret2 = 0x0802255F },
            .{ .slot = 0x36A, .ret1 = 0x08022529, .ret2 = 0x08022569 },
            .{ .slot = 0x38A, .ret1 = 0x08022533, .ret2 = 0x08022573 },
        };
        for (slots) |s| {
            rt.r[0] = src;
            rt.r[1] = s.slot;
            rt.r[2] = 2;
            _ = shared.callAbiPreservingLr(dma.copyPaletteShadowAndHw, if (flag_val == 1) s.ret1 else s.ret2);
        }
    }
    const q: i32 = @divTrunc(@as(i32, @bitCast(frame)), 20);
    const tile_frame: i32 = @rem(q, 4);
    const tile_src = types.addr.capture_flag_tiles +% @as(u32, @bitCast(tile_frame << 7));
    dma.cpuCopyAuto(tile_src, types.addr.vram_capture_flag_dst, 0x80);
}


/// Animate capture-flag palette slots and VRAM tile frames (`0x080224E0`).
pub fn animateCaptureFlagPaletteAndTiles() callconv(.c) void {
    if (!abi.enter(0x080224E0)) return;
    if (comptime hal.config.is_native) {
        animateCaptureFlagPaletteAndTilesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08022500);
            rt.r[0] = abi.read32(0x08022504);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08022534);
            rt.r[1] = abi.read32(0x08022538);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022515)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802253C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802251F)) return;
            continue :blk 6;
        },4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080225B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x0802257D)) return;
            continue :blk 9;
        },6 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08022540);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022529)) return;
            continue :blk 10;
        },7 => {
            abi.fetches(3);
            continue :blk 5;
        },8 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080225A0);
            rt.r[1] = abi.read32(0x080225A4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022555)) return;
            continue :blk 11;
        },9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },10 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08022544);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022533)) return;
            continue :blk 14;
        },11 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080225A8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802255F)) return;
            continue :blk 15;
        },12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x3, true);
            continue :blk 13;
        },13 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read32(0x080225B8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080225BC);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x08022599)) return;
            continue :blk 16;
        },14 => {
            abi.fetches(3);
            continue :blk 5;
        },15 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080225AC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022569)) return;
            continue :blk 17;
        },16 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },17 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080225B0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022573)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Update animated army status palette entries for armies 1..4 (`0x080225C0`).
pub fn updateArmyStatusPalettesNative() void {
    const frame_slot: u32 = (mem.readU32(types.addr.frame_gate_mask) >> 2) & 0xF;
    const entity_base = mem.entityTableBase();
    var army: u16 = 1;
    while (army <= 4) : (army += 1) {
        const ent = mem.entitySlotAddr(entity_base, army);
        if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "controller_type")) == 0) continue;
        const active_flag = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
        const pal_src = if (active_flag == 0)
            types.addr.army_status_blink_pal
        else
            types.addr.army_status_blink_pal +% (frame_slot << 1);
        const pal_slot: u16 = ((army +% 0xB) << 5) +% 0x12;
        rt.r[0] = pal_src;
        rt.r[1] = pal_slot;
        rt.r[2] = 2;
        _ = shared.callAbiPreservingLr(dma.copyPaletteShadowAndHw, if (active_flag == 0) @as(u32, 0x0802262D) else 0x0802260B);
    }
}


/// Update animated army status palette entries for armies 1..4 (`0x080225C0`).
pub fn updateArmyStatusPalettes() callconv(.c) void {
    if (!abi.enter(0x080225C0)) return;
    if (comptime hal.config.is_native) {
        updateArmyStatusPalettesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0802260C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08022610);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(state.init.stateEntityReadByte1EAbi, 0x080225E7)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0802263C);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802262D)) return;
            continue :blk 3;
        },8 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08022614);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802260B)) return;
            continue :blk 9;
        },9 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Decompress standard ROM map tiles or load custom Design Map tiles for `tile_id` (`0x08022640`).
pub fn openTileInfoScreenOrMapTilesNative(tile_id: u16) void {
    if ((tile_id -% 0xA4) > 0xB) {
        rt.r[0] = 0xA14;
        _ = shared.callAbiPreservingLr(proc.winFrameTileApplyAbi, 0x08022677);
        _ = shared.callAbiPreservingLr(state.loop.setTileInfoProcPtr, 0x0802267B);
        rt.r[0] = mem.readU32(types.addr.tile_info_table +% @as(u32, tile_id) *% types.tile_info_stride +% 4);
        rt.r[1] = mem.readU32(types.addr.tile_info_proc_ptr);
        _ = shared.callAbiPreservingLr(bios.lz77UnCompWramAbi, 0x08022691);
    } else {
        rt.r[0] = 0xE5 << 3;
        _ = shared.callAbiPreservingLr(proc.winFrameTileApplyAbi, 0x08022659);
        _ = shared.callAbiPreservingLr(state.loop.setTileInfoProcPtr, 0x0802265D);
        rt.r[1] = mem.readU32(types.addr.tile_info_proc_ptr);
        rt.r[0] = 8;
        _ = shared.callAbiPreservingLr(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08022667);
    }
}


/// Load ROM or custom Design Map tiles for `u16(r0)` (`0x08022640`).
pub fn openTileInfoScreenOrMapTiles() callconv(.c) void {
    if (!abi.enter(0x08022640)) return;
    if (comptime hal.config.is_native) {
        openTileInfoScreenOrMapTilesNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x08022668);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08022698);
            if (!abi.call(proc.winFrameTileApplyAbi, 0x08022677)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            if (!abi.call(proc.winFrameTileApplyAbi, 0x08022659)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            if (!abi.call(state.loop.setTileInfoProcPtr, 0x0802267B)) return;
            continue :blk 5;
        },4 => {
            abi.fetches(4);
            if (!abi.call(state.loop.setTileInfoProcPtr, 0x0802265D)) return;
            continue :blk 6;
        },5 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0802269C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080226A0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(bios.lz77UnCompWramAbi, 0x08022691)) return;
            continue :blk 7;
        },6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802266C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08022667)) return;
            continue :blk 8;
        },7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Return category/tileset byte (`+0x1C`) from `tile_info_table` or custom Design Map record (`0x08022814`).
pub fn getTileInfoCategoryByteNative(tile_id: u16) u8 {
    if ((tile_id -% 0xA4) <= 0xB) {
        rt.r[0] = @as(u8, @truncate(tile_id +% 0x5C));
        _ = shared.callAbiPreservingLr(campaign.save_flags.campaignSaveSlotReadByte15Abi, 0x08022849);
        return @truncate(rt.r[0]);
    }
    return mem.readU8(types.addr.tile_info_table +% @as(u32, tile_id) *% types.tile_info_stride +% 0x1C);
}


/// Return category/tileset byte in `r0` for map `u16(r0)` (`0x08022814`).
pub fn getTileInfoCategoryByte() callconv(.c) void {
    if (!abi.enter(0x08022814)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getTileInfoCategoryByteNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(10);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x08022834);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(campaign.save_flags.campaignSaveSlotReadByte15Abi, 0x08022849)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08022838);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1C);
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            continue :blk 4;
        },4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}


/// Return map param/name pointer word (`+0x18`) from `tile_info_table` or custom Design Map record (`0x08022850`).
pub fn getTileInfoParamWordNative(tile_id: u16) u32 {
    if ((tile_id -% 0xA4) <= 0xB) {
        rt.r[0] = @as(u8, @truncate(tile_id +% 0x5C));
        _ = shared.callAbiPreservingLr(campaign.scoring.campaignSaveSlotMetaReadAbi, 0x08022885);
        return rt.r[0];
    }
    return mem.readU32(types.addr.tile_info_table +% @as(u32, tile_id) *% types.tile_info_stride +% 0x18);
}


/// Return map param/name pointer word in `r0` for map `u16(r0)` (`0x08022850`).
pub fn getTileInfoParamWord() callconv(.c) void {
    if (!abi.enter(0x08022850)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getTileInfoParamWordNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(10);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x08022870);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(campaign.scoring.campaignSaveSlotMetaReadAbi, 0x08022885)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08022874);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 3;
        },3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}


/// Mark `unit_idx` hidden (`status_hidden_mask`) and subtract its fog vision if fog is active (`0x08023908`).
pub fn hideUnitAndRemoveVisionNative(unit_idx: u8) void {
    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    mem.writeU8(uptr +% @offsetOf(types.UnitRecord, "status"), mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status")) | types.UnitRecord.status_hidden_mask);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) != 0) {
        facade.terrain.applyUnitVisionNative(unit_idx, 0xFF);
    }
}


/// Mark `u8(r0)` hidden and subtract its fog vision if fog is enabled (`0x08023908`).
pub fn hideUnitAndRemoveVision() callconv(.c) void {
    if (!abi.enter(0x08023908)) return;
    if (comptime hal.config.is_native) {
        hideUnitAndRemoveVisionNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(19);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08023938);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802393C);
            rt.r[0] = abi.read8(rt.r[0] +% types.BattleUiState.fog_enabled_off);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(facade.terrain.applyUnitVision, 0x08023935)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Clear `status_hidden_mask` on `unit_idx` and add its fog vision if fog is active (`0x08023940`).
pub fn revealUnitAndAddVisionNative(unit_idx: u8) void {
    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    mem.writeU8(uptr +% @offsetOf(types.UnitRecord, "status"), mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status")) & ~types.UnitRecord.status_hidden_mask);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) != 0) {
        facade.terrain.applyUnitVisionNative(unit_idx, 1);
    }
}


/// Clear `status_hidden_mask` on `u8(r0)` and add its fog vision if fog is enabled (`0x08023940`).
pub fn revealUnitAndAddVision() callconv(.c) void {
    if (!abi.enter(0x08023940)) return;
    if (comptime hal.config.is_native) {
        revealUnitAndAddVisionNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(19);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08023970);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFD);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08023974);
            rt.r[0] = abi.read8(rt.r[0] +% types.BattleUiState.fog_enabled_off);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(facade.terrain.applyUnitVision, 0x0802396B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Return `1` if `(x, y)` is occupied by a unit whose army entity has `(flags_1c & 2) != 0`, else `0` (`0x08023BA0`).
pub fn hasAlliedUnitAtTileNative(x: i16, y: i16) u8 {
    const ws = mem.cameraStateAddr();
    const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @as(u32, @bitCast(@as(i32, y))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, x));
    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
    if (occ == 0) return 0;
    const ent = mem.entitySlotAddr(mem.entityTableBase(), (@as(u32, occ) >> 6) +% 1);
    return if ((mem.readU8(ent +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0) 1 else 0;
}


/// Return `1` in `r0` if `(i16(r0), i16(r1))` has an allied unit (`0x08023BA0`).
pub fn hasAlliedUnitAtTile() callconv(.c) void {
    if (!abi.enter(0x08023BA0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = hasAlliedUnitAtTileNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08023BE4);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[4] = abi.read32(0x08023BE8);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x08023BEC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },2 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 22);
            rt.r[0] = abi.read32(0x08023BF0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Sync camera scroll/fog layers, rebuild unit occupancy & visibility layers, and redraw viewport tiles (`0x08023EDC`).
pub fn refreshMapFogAndDisplayNative() void {
    const ws = mem.cameraStateAddr();
    const px_x: i32 = @as(i16, @bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
    const px_y: i32 = @as(i16, @bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
    const cam_x: i16 = @truncate((if (px_x < 0) px_x +% 15 else px_x) >> 4);
    const cam_y: i16 = @truncate((if (px_y < 0) px_y +% 15 else px_y) >> 4);
    mem.writeU16(ws +% 0x0C, @bitCast(cam_x));
    mem.writeU16(ws +% 0x0E, @bitCast(cam_y));
    mem.writeU16(ws +% types.CameraState.prev_cam_px_x_off, @bitCast(@as(i16, @truncate(px_x))));
    mem.writeU16(ws +% types.CameraState.prev_cam_px_y_off, @bitCast(@as(i16, @truncate(px_y))));

    syncCameraScrollRegistersNative();
    facade.terrain.rebuildAllFogLayersNative();

    const ws_after = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws_after +% types.CameraState.width_off));
    const height: i32 = @intCast(mem.readU16(ws_after +% types.CameraState.height_off));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_after, @intCast(y))));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const cell: u32 = @bitCast(row_off +% x);
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_layer_off, cell), 0);
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
        }
    }

    const unit_list = mem.unitListBase();
    const entity_base = mem.entityTableBase();
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const active_ctrl = mem.readU8(mem.entitySlotAddr(entity_base, active_army) +% @offsetOf(types.UnitEntity, "controller_type"));

    var unit_idx: u16 = 1;
    while (unit_idx <= 0xFF) : (unit_idx += 1) {
        const uptr = mem.unitRecordAddr(unit_list, unit_idx);
        if (mem.readU8(uptr +% @offsetOf(types.UnitRecord, "unit_type")) == 0) continue;
        const status = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status"));
        if ((status & (types.UnitRecord.status_hidden_mask | types.UnitRecord.status_spotted_mask)) == types.UnitRecord.status_hidden_mask) continue;

        const ux = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const uy = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
        const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_after, uy)));
        const cell: u32 = @bitCast(row_off +% @as(i32, ux));
        const existing_occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_occupancy_layer_off, cell));
        if (existing_occ != 0) {
            const occ_uptr = mem.unitRecordAddr(unit_list, existing_occ);
            if ((mem.readU8(occ_uptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_spotted_mask) == 0) continue;
        }
        mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_occupancy_layer_off, cell), @truncate(unit_idx));

        if ((status & types.UnitRecord.status_hidden_mask) == 0) {
            if (active_ctrl != 2) {
                if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws_after, 0) +% cell) == 0) continue;
            }
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_layer_off, cell), @truncate(unit_idx));
        }
    }

    unit_idx = 1;
    while (unit_idx <= 0xFF) : (unit_idx += 1) {
        const uptr = mem.unitRecordAddr(unit_list, unit_idx);
        if (mem.readU8(uptr +% @offsetOf(types.UnitRecord, "unit_type")) == 0) continue;
        const status = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status"));
        if ((status & types.UnitRecord.status_hidden_mask) != 0) continue;
        if (active_ctrl == 2) continue;

        const ux = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const uy = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
        const vis = battle.damage.isUnitVisibleWithAlliesNative(uptr, ux, uy);
        const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_after, uy)));
        const cell: u32 = @bitCast(row_off +% @as(i32, ux));
        if (vis != 0 and mem.readU8(types.MapWorkspace.fogLayerAddr(ws_after, 0) +% cell) != 0) continue;
        mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_layer_off, cell), 0);
    }

    facade.terrain.redrawFullViewportTerrainNative();
    _ = shared.callAbiPreservingLr(facade.terrain.refreshViewportTerrainTiles, 0x080240BF);
    _ = shared.callAbiPreservingLr(facade.terrain.refreshViewportOverlayTiles, 0x080240C3);
}


/// Sync camera scroll, rebuild fog and unit layers, and refresh viewport (`0x08023EDC`).
pub fn refreshMapFogAndDisplay() callconv(.c) void {
    if (!abi.enter(0x08023EDC)) return;
    if (comptime hal.config.is_native) {
        refreshMapFogAndDisplayNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[4] = abi.read32(0x080240D0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 1;
        },3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 4;
        },4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x6);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            if (!abi.call(syncCameraScrollRegisters, 0x08023F11)) return;
            continue :blk 5;
        },5 => {
            abi.fetches(4);
            if (!abi.call(facade.terrain.rebuildAllFogLayers, 0x08023F15)) return;
            continue :blk 6;
        },6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            rt.r[8] = rt.r[4];
            rt.r[9] = rt.r[8];
            continue :blk 9;
        },8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[3] = abi.read32(0x080240DC);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[7], 0xC);
            continue :blk 10;
        },9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[7] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },10 => {
            abi.fetches(8);
            rt.r[0] = rt.r[12];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },11 => {
            abi.fetches(8);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.r[6] = abi.read32(0x080240D4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x080240D8);
            rt.r[12] = rt.r[0];
            continue :blk 15;
        },12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0xC, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xFF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },15 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] +%= rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 12;
        },16 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x080240D0);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[6] = abi.read32(0x080240D4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read32(0x080240D8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[2] = abi.read32(0x080240DC);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[4], 0xC);
            continue :blk 20;
        },18 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 19;
        },19 => {
            abi.fetches(11);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[5]));
            rt.r[3] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 21;
        },20 => {
            abi.fetches(8);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },21 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x080240E0);
            rt.r[0] = abi.read32(0x080240E4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x3);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },22 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 26;
        },23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xFF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 27;
        },24 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x080240E8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 25;
        },25 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 14;
        },26 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x080240E0);
            rt.r[0] = abi.read32(0x080240E4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 28;
        },27 => {
            abi.fetches(4);
            if (!abi.call(facade.terrain.redrawFullViewportTerrain, 0x080240BB)) return;
            continue :blk 29;
        },28 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(battle.scene_ui.battleUnitVisibleWithAlliesAbi, 0x08024063)) return;
            continue :blk 30;
        },29 => {
            abi.fetches(4);
            if (!abi.call(facade.terrain.refreshViewportTerrainTiles, 0x080240BF)) return;
            continue :blk 31;
        },30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },31 => {
            abi.fetches(4);
            if (!abi.call(facade.terrain.refreshViewportOverlayTiles, 0x080240C3)) return;
            continue :blk 34;
        },32 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x080240D0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[3], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x080240D4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x080240E8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 33;
        },33 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080240D0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[3], rt.r[7] << 1);
            rt.r[7] = abi.read32(0x080240D4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[6]));
            continue :blk 23;
        },34 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


test "wrapped 2x2 tilemap offset wraps inside 16x16 meta-grid" {
    try std.testing.expectEqual(@as(u16, 0), facade.terrain.tileToPx(0));
    try std.testing.expectEqual(@as(u16, 16), facade.terrain.tileToPx(1));
    try std.testing.expectEqual(@as(u16, 240), facade.terrain.tileToPx(15));
    try std.testing.expectEqual(@as(u32, 0), facade.terrain.wrappedTilemapByteOffset(4, 5, 4, 5));
    try std.testing.expectEqual(@as(u32, (2 << 2) + (3 << 7)), facade.terrain.wrappedTilemapByteOffset(6, 8, 4, 5));
    try std.testing.expectEqual(@as(u32, (15 << 2)), facade.terrain.wrappedTilemapByteOffset(3, 5, 4, 5));
}


test "map typed call bridges have expected inline signatures" {
    inline for (.{ facade.terrain.writeTileGridCall, facade.terrain.readTileGridCall, facade.terrain.queryTileAttrCall, facade.terrain.updateTileOverlayCall }) |bridge| {
        const info = @typeInfo(@TypeOf(bridge)).@"fn";
        try std.testing.expectEqual(@as(usize, 1), info.param_types.len);
        try std.testing.expect(info.param_types[0].? == u32);
        try std.testing.expect(info.return_type.? == bool);
    }
    try std.testing.expectEqual(@as(usize, 1), @typeInfo(@TypeOf(facade.terrain.initFogVisibilityLayerNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.terrain.initFogVisibilityLayerNative)).@"fn".return_type.? == void);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(facade.terrain.buildMapRowOffsetTableNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.terrain.buildMapRowOffsetTableNative)).@"fn".return_type.? == void);
    try std.testing.expect(@TypeOf(facade.terrain.getPropertyIncomeValueNative) == fn (u8) u32);
    try std.testing.expect(@TypeOf(facade.terrain.recountAllArmyPropertiesNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.grantActiveArmyTurnIncomeNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.updateArmyFogViewerMasksNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.markFogShroudedDiamondOnReachGridNative) == fn (i16, i16, i16, u8) void);
    try std.testing.expect(@TypeOf(facade.terrain.markUnitFogAttackRangeNative) == fn (i16, i16, u32) void);
    try std.testing.expect(@TypeOf(facade.terrain.isAlliedSpotterAtTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.terrain.isTileVisibleInFogNative) == fn (u8, u8, u8) u8);
    try std.testing.expect(@TypeOf(facade.terrain.isSubmergedUnitVisibleNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(facade.terrain.addVisionDiamondToFogLayerNative) == fn (i16, i16, i16, u32, u8, u8) void);
    try std.testing.expect(@TypeOf(facade.terrain.applyArmyVisionDiamondNative) == fn (i16, i16, i16, i16, u8) void);
    try std.testing.expect(@TypeOf(facade.terrain.applyUnitVisionNative) == fn (u8, u8) void);
    try std.testing.expect(@TypeOf(facade.terrain.rebuildArmyFogVisionNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(facade.terrain.rebuildAllFogLayersNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.canUnloadCargoAtTileNative) == fn (i16, i16, u32) u8);
    try std.testing.expect(@TypeOf(facade.terrain.getCargoUnloadDirectionMaskNative) == fn (i16, i16, u32) u8);
    try std.testing.expect(@TypeOf(facade.terrain.canTransportUnloadAnyCargoNative) == fn (u32, i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.terrain.canTransportUnloadSlot0Native) == fn (u32, i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.terrain.canTransportUnloadSlot1Native) == fn (u32, i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.terrain.canActiveUnitLoadAtTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.terrain.canActiveUnitCaptureTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.terrain.isOwnedProductionFacilityAtTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.terrain.initDefaultTerrainLookupTableNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.loadCustomMapLayoutNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(facade.terrain.loadMapLayoutNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(facade.terrain.countMapFactoriesAndCitiesNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(facade.terrain.rebuildMapPropertyListsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.redrawFullViewportTerrainNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.tickMapTerrainAndUnitAnimNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.tickMapShorelineTileAnimNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.terrain.drawUnitMapMetaTileNative) == fn (u32, u8, u16, u8, u8, u16, u16, u8) void);
    try std.testing.expect(@TypeOf(facade.terrain.drawMapUnitAtTileNative) == fn (u16, u16) void);
    try std.testing.expect(@TypeOf(facade.terrain.updateReachabilityHighlightTileNative) == fn (u16, u16) void);
    try std.testing.expect(@TypeOf(facade.terrain.drawViewportOverlayTileNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(drawOverlayTerrainRowStripNative) == fn (u16, u16, u16, u16) void);
    try std.testing.expect(@TypeOf(drawOverlayTerrainColStripNative) == fn (u16, u16, u16, u16) void);
    try std.testing.expect(@TypeOf(redrawViewportRowStripNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(redrawViewportColStripNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(updateReachabilityRowStripNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(updateReachabilityColStripNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(redrawScrollColLeftNative) == fn (i16, i16, i16, i16) void);
    try std.testing.expect(@TypeOf(redrawScrollColRightNative) == fn (i16, i16, i16, i16) void);
    try std.testing.expect(@TypeOf(redrawScrollRowTopNative) == fn (i16, i16, i16, i16) void);
    try std.testing.expect(@TypeOf(redrawScrollRowBottomNative) == fn (i16, i16, i16, i16) void);
    try std.testing.expect(@TypeOf(syncCameraScrollStripsNative) == fn () void);
    try std.testing.expect(@TypeOf(animateTileCursorVramToggleNative) == fn () void);
    try std.testing.expect(@TypeOf(updateCursorAnimProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(showReachabilityOverlayNative) == fn (u32, u32, u16) void);
    try std.testing.expect(@TypeOf(drawCursorCornerBracketsNative) == fn (u8, u8, u8, u8) void);
    try std.testing.expect(@TypeOf(drawMapCursorSpriteNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(drawContextMapCursorNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(drawMapCursorIfMenuInactiveNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(easeCursorPxTowardsNative) == fn (i16, i16, u32, u32, u32) void);
    try std.testing.expect(@TypeOf(stepCursorPxTowardsNative) == fn (i16, i16, u32, u32, u32) void);
    try std.testing.expect(@TypeOf(stepAiDpadCursorRepeatNative) == fn () void);
    try std.testing.expect(@TypeOf(stepPlayerDpadCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(stepPathDpadCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(stepCameraTargetTowardsGoalNative) == fn () void);
    try std.testing.expect(@TypeOf(syncCameraScrollRegistersNative) == fn () void);
    try std.testing.expect(@TypeOf(updateCameraFollowCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(toggleCapturedPropertyTileNative) == fn (u16, u16, u8) i16);
    try std.testing.expect(@TypeOf(setCapturedPropertyTileIfLowGroupNative) == fn (u16, u16, u8) i16);
    try std.testing.expect(@TypeOf(setCapturedPropertyTileIfHighGroupNative) == fn (u16, u16, u8) i16);
    try std.testing.expect(@TypeOf(isTileOwnedBaseOrAirportOrPortNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(animateBlinkPaletteSlot14Native) == fn () void);
    try std.testing.expect(@TypeOf(configWeatherFogBlendRegsNative) == fn () void);
    try std.testing.expect(@TypeOf(pushMapEffectOamSpriteNative) == fn (i16, i16, u32) void);
    try std.testing.expect(@TypeOf(drawActiveMapEffectOverlaysNative) == fn () void);
    try std.testing.expect(@TypeOf(animateCaptureFlagPaletteAndTilesNative) == fn () void);
    try std.testing.expect(@TypeOf(updateArmyStatusPalettesNative) == fn () void);
    try std.testing.expect(@TypeOf(openTileInfoScreenOrMapTilesNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(getTileInfoCategoryByteNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(getTileInfoParamWordNative) == fn (u16) u32);
    try std.testing.expect(@TypeOf(hideUnitAndRemoveVisionNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(revealUnitAndAddVisionNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(hasAlliedUnitAtTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(refreshMapFogAndDisplayNative) == fn () void);
}
