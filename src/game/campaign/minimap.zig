//! Lifted Advance Wars campaign/save unlock bitsets (`0x0201_F9A8`) and mission record accessors (`0x0201_F9F0`).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const legacy_wrap = @import("legacy_wrap.zig");
const clusters_low_2 = @import("../legacy/clusters_low_2.zig");
const co = @import("../co.zig");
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
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const tail_low = @import("../legacy/tail_low.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");
const pathfinding = @import("../pathfinding.zig");

const save_flags = @import("save_flags.zig");

/// Check if map `map_id` is available for the current mode and player count `players` (`0x08038DB8`).
pub fn isMapAvailableForModeNative(map_id: u16, players: u16) u8 {
    const ui_base = types.addr.battle_ui_state;
    if (mem.readU8(ui_base +% 0x32) == 0) {
        if ((map_id -% 0xA7) <= 8) return 0;
        if (mem.readU8(ui_base +% 1) != 3) return 1;
        rt.r[0] = map_id;
        _ = abi.call(legacy_wrap.func_0803F0A8, 0x08038E01);
        return if ((rt.r[0] & 0xFF) != 0) 1 else 0;
    }
    return if (map.cursor_fog.getTileInfoCategoryByteNative(map_id) == @as(u8, @truncate(players))) 1 else 0;
}
/// Check if map `r0` is available for the current mode (`0x08038DB8`).
pub fn isMapAvailableForMode() callconv(.c) void {
    if (!abi.enter(0x08038DB8)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = isMapAvailableForModeNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Populate `0x0201F8F0..` with available maps matching `category` (`0x08038E10`).
pub fn populateAvailableMapsForModeNative(category: u8) u8 {
    const players = unit.records.countAliveArmiesNative();
    const mode = mem.readU8(types.addr.battle_ui_state +% 1);
    if (mode != 2 and mode != 4) {
        rt.r[0] = category;
        _ = abi.call(save_flags.func_0803F014, 0x08038E37);
        if ((rt.r[0] & 0xFF) == 0) return 0;
    }
    var count: u8 = 0;
    var map_id: u8 = 0;
    while (map_id <= 0xAF) : (map_id += 1) {
        if (mem.readU16(types.addr.tile_info_table +% (@as(u32, map_id) *% 0x3C) +% 0x1E) == category) {
            if (isMapAvailableForModeNative(map_id, players) != 0) {
                mem.writeU8(0x0201_F8F0 +% @as(u32, count), map_id);
                count += 1;
                if (count > 0x31) break;
            }
        }
    }
    if (count == 0) return 0;
    mem.writeU8(0x0201_F8EC +% 0x36, 0);
    mem.writeU8(0x0201_F8EC +% 0x37, count -% 1);
    return 1;
}
/// Populate `0x0201F8F0..` with available maps matching `r0` (`0x08038E10`).
pub fn populateAvailableMapsForMode() callconv(.c) void {
    if (!abi.enter(0x08038E10)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = populateAvailableMapsForModeNative(@truncate(rt.r[0]));
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

fn fillUnlockPool(start_val: u8, max_idx: u16, tail_count: u8) void {
    const base: u32 = 0x0201_F8EC;
    var i: u16 = 0;
    while (i <= max_idx) : (i += 1) {
        mem.writeU8(base +% 4 +% i, start_val +% @as(u8, @truncate(i)));
    }
    mem.writeU8(base +% 0x36, 0);
    mem.writeU8(base +% 0x37, tail_count);
}

/// Populate unlock pool A (`0x60..0x6D`, `tail=0xD`) (`0x08038EBC`).
pub fn populateUnlockPoolA() callconv(.c) void {
    if (!abi.enter(0x08038EBC)) return;
    fillUnlockPool(0x60, 0x0D, 0x0D);
    abi.retLr();
}
/// Populate unlock pool B (`0x60..0x81`, `tail=0xD`) (`0x08038EF4`).
pub fn populateUnlockPoolB() callconv(.c) void {
    if (!abi.enter(0x08038EF4)) return;
    fillUnlockPool(0x60, 0x21, 0x0D);
    abi.retLr();
}
/// Populate unlock pool C (`0x01..0x5F`, `tail=0x5E`) (`0x08038F2C`).
pub fn populateUnlockPoolC() callconv(.c) void {
    if (!abi.enter(0x08038F2C)) return;
    fillUnlockPool(0x01, 0x5E, 0x5E);
    abi.retLr();
}
/// Populate unlock pool D (`0x01..0x5F`, `tail=0x5E`) (`0x08038F64`).
pub fn populateUnlockPoolD() callconv(.c) void {
    if (!abi.enter(0x08038F64)) return;
    fillUnlockPool(0x01, 0x5E, 0x5E);
    abi.retLr();
}

/// Step map preview reveal animation (`0x08038FC8`).
pub fn stepMapPreviewRevealAnimNative(proc_ptr: u32) void {
    const v = mem.readU16(proc_ptr +% 0x1E);
    mem.writeU16(proc_ptr +% 0x1E, v +% 1);
    const m = v & 0x3F;
    const arg = mem.readU32(proc_ptr +% 0x18);
    if (m == 0x14) {
        overlayMinimapUnitBlipsNative(arg);
    } else if (m == 0x3E) {
        rt.r[0] = arg;
        _ = abi.call(hw.func_0801B850, 0x08038FF9);
    } else if (m == 0x3F) {
        rt.r[0] = arg;
        _ = abi.call(hw.func_0801B860, 0x08039001);
    }
}
/// Step map preview reveal animation (`0x08038FC8`).
pub fn stepMapPreviewRevealAnim() callconv(.c) void {
    if (!abi.enter(0x08038FC8)) return;
    const saved_lr = rt.r[14];
    stepMapPreviewRevealAnimNative(rt.r[0]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Initialize map preview tilemap and scroll offsets (`0x080391C8`).
pub fn initMapPreviewTilemapNative(tilemap_dst: u32) void {
    rt.r[0] = 0xA14;
    _ = abi.call(low_peel_3.func_08012D8C, 0x080391DD);
    state.loop.setTileInfoProcPtrNative(rt.r[0]);
    const proc_buf = mem.readU32(types.addr.tile_info_proc_ptr);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const w = mem.readI16(cam);
    const h = mem.readI16(cam +% 2);
    mem.writeU16(proc_buf, @bitCast(w));
    mem.writeU16(proc_buf +% 2, @bitCast(h));
    var y: i16 = 0;
    while (y < h) : (y += 1) {
        const row_off = mem.readU16(cam +% 0x4682 +% @as(u32, @intCast(y)) *% 2);
        var x: i16 = 0;
        while (x < w) : (x += 1) {
            const idx = @as(u32, row_off) +% @as(u32, @intCast(x));
            mem.writeU16(proc_buf +% 4 +% (idx << 1), mem.readU16(cam +% 0xA22 +% (idx << 1)));
        }
    }
    rt.r[0] = tilemap_dst;
    _ = abi.call(hw.func_0801B850, 0x08039251);
    rt.r[0] = tilemap_dst;
    _ = abi.call(hw.func_0801B860, 0x08039257);
    const pb = mem.readU32(types.addr.tile_info_proc_ptr);
    const sx: i32 = @divFloor((@as(i32, mem.readI16(pb)) << 2) - 0xF0, 2);
    const sy: i32 = @divFloor((@as(i32, mem.readI16(pb +% 2)) << 2) - 0xA0, 2);
    mem.writeU16(types.addr.camera_scroll_x_off, @truncate(@as(u32, @bitCast(sx))));
    mem.writeU16(types.addr.camera_scroll_y_off, @truncate(@as(u32, @bitCast(sy))));
    _ = abi.call(low_peel_3.func_08012E14, 0x08039277);
}
/// Initialize map preview tilemap and scroll offsets (`0x080391C8`).
pub fn initMapPreviewTilemap() callconv(.c) void {
    if (!abi.enter(0x080391C8)) return;
    const saved_lr = rt.r[14];
    initMapPreviewTilemapNative(rt.r[0]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Render minimap preview tiles and terrain counts into `0x0201F8EC` (`0x080392A4`).
pub fn renderMinimapPreviewTilesNative(tilemap_dst: u32) void {
    const counts: u32 = 0x0201_F8EC;
    mem.writeU32(counts, 0);
    const pb = mem.readU32(types.addr.tile_info_proc_ptr);
    const map_w = mem.readU16(pb);
    const map_h = mem.readU16(pb +% 2);
    var grid_w: u32 = if (map_w < 0x20) 0x20 else map_w;
    var grid_h: u32 = if (map_h < 0x20) 0x20 else map_h;
    var row_stride: u32 = (map_w -% grid_w) >> 1;
    if ((grid_w & 1) != 0) grid_w +%= 1;
    if ((grid_h & 1) != 0) grid_h +%= 1;
    const lut = mem.readU32(types.addr.terrain_tile_lut_ptr);
    var y: u32 = 0;
    while (y < grid_h) : (y += 1) {
        var x: u32 = 0;
        while (x < grid_w) : (x += 1) {
            var quad_ptr: u32 = 0x082E_2470;
            if (x < map_w and y < map_h) {
                const tile_id = mem.readU16(pb +% 4 +% ((row_stride +% x) << 1));
                const tval = mem.readU8(lut +% tile_id);
                const ttype = tval & 0x1F;
                if (ttype == 0xA) mem.writeU8(counts +% 2, mem.readU8(counts +% 2) +% 1)
                else if (ttype == 6) mem.writeU8(counts, mem.readU8(counts) +% 1)
                else if (ttype == 0xB) mem.writeU8(counts +% 3, mem.readU8(counts +% 3) +% 1)
                else if (ttype == 0xE) mem.writeU8(counts +% 1, mem.readU8(counts +% 1) +% 1);
                const mapped = mem.readU16(0x082E_2438 +% (@as(u32, ttype) << 1)) +% (tval >> 5);
                const qoff = mem.readU16(0x082E_24B0 +% (@as(u32, mapped) << 1));
                quad_ptr = 0x080B_C750 +% (@as(u32, qoff) << 1);
            }
            const dst_x = mem.readU16(0x082E_24B0 +% (x << 1));
            const dst_y = mem.readU16(0x082E_2530 +% (y << 1));
            const dst = tilemap_dst +% ((@as(u32, dst_x) +% @as(u32, dst_y)) << 1);
            mem.writeU16(dst +% 0x0, mem.readU16(quad_ptr +% 0x0));
            mem.writeU16(dst +% 0x4, mem.readU16(quad_ptr +% 0x4));
            mem.writeU16(dst +% 0x8, mem.readU16(quad_ptr +% 0x8));
            mem.writeU16(dst +% 0xC, mem.readU16(quad_ptr +% 0xC));
        }
        row_stride +%= map_w;
    }
}
/// Render minimap preview tiles and terrain counts (`0x080392A4`).
pub fn renderMinimapPreviewTiles() callconv(.c) void {
    if (!abi.enter(0x080392A4)) return;
    renderMinimapPreviewTilesNative(rt.r[0]);
    abi.retLr();
}

/// Fill a BG tilemap rectangle with sequential tile IDs starting at `base_tile` (`0x0803942C`).
pub fn fillTilemapRectSequentialNative(tilemap_dst: u32, base_tile: u32) void {
    const pb = mem.readU32(types.addr.tile_info_proc_ptr);
    const w_half: i32 = @as(i32, @as(u16, (mem.readU16(pb) +% 1) & 0xFFFE)) >> 1;
    const h_rows: i32 = @as(i32, (mem.readU16(pb +% 2) +% 1) & 0xFFFE) << 3;
    var tile = base_tile;
    var y: i32 = 0;
    while (y < h_rows) : (y += 0x10) {
        if (w_half != 0) {
            var ptr = tilemap_dst +% @as(u32, @bitCast(y << 2));
            var rem = w_half;
            while (rem > 0) : (rem -= 1) {
                mem.writeU16(ptr, @truncate(tile));
                tile += 1;
                ptr +%= 2;
            }
        }
    }
}
/// Fill a BG tilemap rectangle with sequential tile IDs (`0x0803942C`).
pub fn fillTilemapRectSequential() callconv(.c) void {
    if (!abi.enter(0x0803942C)) return;
    fillTilemapRectSequentialNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

/// Overlay unit/building blips onto minimap preview (`0x08039484`).
pub fn overlayMinimapUnitBlipsNative(tilemap_dst: u32) void {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const w: i16 = mem.readI16(cam);
    const h: i16 = mem.readI16(cam +% 2);
    var y: i16 = 0;
    while (y < h) : (y += 1) {
        const row_off = mem.readU16(cam +% 0x4682 +% @as(u32, @intCast(y)) *% 2);
        const y_off = mem.readU16(0x0300_3590 +% @as(u32, @intCast(y)) *% 2);
        var x: i16 = 0;
        while (x < w) : (x += 1) {
            const unit_b = mem.readU8(cam +% 0x12 +% @as(u32, row_off) +% @as(u32, @intCast(x)));
            if (unit_b == 0) continue;
            const army = mem.readU8(types.addr.ai_army_team_snapshot +% (unit_b >> 6) +% 1);
            const blip_idx = mem.readU16(0x083B_AD88 +% ((@as(u32, army) +% 0x12) << 1));
            const src = 0x080B_C750 +% (@as(u32, blip_idx) << 1);
            const x_off = mem.readU16(0x0300_4360 +% @as(u32, @intCast(x)) *% 2);
            const dst = tilemap_dst +% ((@as(u32, x_off) +% @as(u32, y_off)) << 1);
            const masks = [_]u16{ mem.readU16(0x082E_2570), mem.readU16(0x082E_2572), mem.readU16(0x082E_2574), mem.readU16(0x082E_2576) };
            var k: u32 = 0;
            while (k < 4) : (k += 1) {
                const off = k *% 4;
                mem.writeU16(dst +% off, (mem.readU16(dst +% off) & masks[k]) | mem.readU16(src +% off));
            }
        }
    }
}
/// Overlay unit/building blips onto minimap preview (`0x08039484`).
pub fn overlayMinimapUnitBlips() callconv(.c) void {
    if (!abi.enter(0x08039484)) return;
    overlayMinimapUnitBlipsNative(rt.r[0]);
    abi.retLr();
}

/// Render world map minimap BG into `bg_tilemap_buffer` (`0x080395B4`).
pub fn renderWorldMapMinimapBgNative() void {
    const buf = types.addr.bg_tilemap_buffer;
    var i: u32 = 0;
    while (i <= 0x3FF) : (i += 1) {
        mem.writeU16(buf +% (i << 1), 0x174);
    }
    const pb = mem.readU32(types.addr.tile_info_proc_ptr);
    const mw: u16 = mem.readU16(pb);
    const mh: u16 = mem.readU16(pb +% 2);
    const gw: u8 = if (mw > 0x20) 0x20 else @truncate(mw);
    const gh: u8 = if (mh > 0x20) 0x20 else @truncate(mh);
    const cols: i32 = @divTrunc(@as(i32, gw) + 1, 2);
    const rows_px: i32 = @divTrunc(@as(i32, gh) + 1, 2) << 4;
    var x: i32 = 0;
    while (x < cols) : (x += 1) {
        var y: i32 = 0;
        while (y < rows_px) : (y += 0x10) {
            const idx: u32 = @bitCast((y << 1) + x);
            mem.writeU16(buf +% (idx << 1), @truncate(@as(u32, @bitCast(y + x + 0x175 + 0x1000))));
        }
    }
    rt.r[0] = 1;
    _ = hw.markBgDirtyCall(0x0803964B);
}
/// Render world map minimap BG into `bg_tilemap_buffer` (`0x080395B4`).
pub fn renderWorldMapMinimapBg() callconv(.c) void {
    if (!abi.enter(0x080395B4)) return;
    const saved_lr = rt.r[14];
    renderWorldMapMinimapBgNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Count map terrain totals (cities/bases/airports/ports) into `0x0201F8EC` (`0x08039668`).
pub fn countMapTerrainTotalsNative() void {
    const counts: u32 = 0x0201_F8EC;
    mem.writeU32(counts, 0);
    const pb = mem.readU32(types.addr.tile_info_proc_ptr);
    const w = mem.readU16(pb);
    const h = mem.readU16(pb +% 2);
    const lut = mem.readU32(types.addr.terrain_tile_lut_ptr);
    var row_off: u16 = 0;
    var y: u8 = 0;
    while (y < h) : (y += 1) {
        var x: u8 = 0;
        while (x < w) : (x += 1) {
            const tile_id = mem.readU16(pb +% 4 +% ((@as(u32, row_off) +% x) << 1));
            const ttype = mem.readU8(lut +% tile_id) & 0x1F;
            if (ttype == 0xA) mem.writeU8(counts +% 2, mem.readU8(counts +% 2) +% 1)
            else if (ttype == 6) mem.writeU8(counts, mem.readU8(counts) +% 1)
            else if (ttype == 0xB) mem.writeU8(counts +% 3, mem.readU8(counts +% 3) +% 1)
            else if (ttype == 0xE) mem.writeU8(counts +% 1, mem.readU8(counts +% 1) +% 1);
        }
        row_off +%= w;
    }
}
/// Count map terrain totals into `0x0201F8EC` (`0x08039668`).
pub fn countMapTerrainTotals() callconv(.c) void {
    if (!abi.enter(0x08039668)) return;
    countMapTerrainTotalsNative();
    abi.retLr();
}
