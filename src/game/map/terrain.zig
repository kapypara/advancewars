//! Lifted Advance Wars tilemap buffer, cursor position & display control helpers.

const std = @import("std");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
const render = @import("render.zig");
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

/// Blank tile index (`0xBA << 1`) written into BG tilemap buffers (`0x0201_3340`).
pub const blank_tile_entry: u16 = 0x0174;


/// Typed cross-module bridge writing into a map tile grid layer (`setMapTerrainTile` / `0x08000D68`).
pub inline fn writeTileGridCall(comptime ret_addr: u32) bool {
    return abi.call(setMapTerrainTile, ret_addr);
}


/// Typed cross-module bridge reading from a map tile grid layer (`setMapFogOverlayByte` / `0x08000E04`).
pub inline fn readTileGridCall(comptime ret_addr: u32) bool {
    return abi.call(setMapFogOverlayByte, ret_addr);
}


/// Typed cross-module bridge querying a map tile attribute (`isMapTileFogClear` / `0x080011E4`).
pub inline fn queryTileAttrCall(comptime ret_addr: u32) bool {
    return abi.call(isMapTileFogClear, ret_addr);
}


/// Typed cross-module bridge updating a tile overlay grid cell (`func_0800E698`).
pub inline fn updateTileOverlayCall(comptime ret_addr: u32) bool {
    return abi.call(hw.drawMapTileGridRowAbi, ret_addr);
}


/// Convert tile coordinate (`16px` per map cell) to pixel coordinate.
pub inline fn tileToPx(tile: u16) u16 {
    return tile << 4;
}


/// Compute byte offset inside a 32x32 halfword tilemap (`0x40` bytes/row) relative to `(cam_x, cam_y)`.
pub inline fn wrappedTilemapByteOffset(tile_x: u16, tile_y: u16, cam_x: u16, cam_y: u16) u32 {
    return hal.video.wrappedTilemapByteOffset(tile_x, tile_y, cam_x, cam_y);
}


/// Write a 2x2 tile block into a 32x32 halfword tilemap (`0x40` bytes per row).
pub inline fn writeMetaTile2x2(base: u32, tl: u16, tr: u16, bl: u16, br: u16) void {
    hal.video.writeMetaTile2x2(base, tl, tr, bl, br);
}


/// Clear a 2x2 meta-tile at `(r0, r1)` in BG tilemap buffer `0x0201_3340` relative to active camera (`0x0801FD98`).
pub fn clearMapMetaTile2x2() callconv(.c) void {
    if (!abi.enter(0x0801FD98)) return;
    abi.fetches(38);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const cam = mem.readCameraState();
    const cell_off = wrappedTilemapByteOffset(@truncate(rt.r[0]), @truncate(rt.r[1]), cam.cam_x, cam.cam_y);
    const buf_base = abi.read32(0x0801FDE4);

    writeMetaTile2x2(cell_off +% buf_base, blank_tile_entry, blank_tile_entry, blank_tile_entry, blank_tile_entry);

    rt.r[1] = cell_off +% (buf_base +% 0x40);
    rt.r[2] = buf_base +% 0x42;
    rt.r[3] = blank_tile_entry;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(blank_tile_entry);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Fill the entire map reachability grid (`addr.reachability_rows`) with `fill_val` (`0x0801D048`).
pub fn fillReachabilityGridNative(fill_val: u8) void {
    const ws = mem.cameraStateAddr();
    const width: u32 = mem.readU16(ws);
    const height: u32 = mem.readU16(ws +% 2);
    var y: u32 = 0;
    while (y < height) : (y += 1) {
        const row = mem.readU32(types.addr.reachability_rows +% (y << 2));
        var x: u32 = 0;
        while (x < width) : (x += 1) {
            mem.writeU8(row +% x, fill_val);
        }
    }
}


/// Fill the entire map reachability grid (`addr.reachability_rows`) with `u8(r0)` (`0x0801D048`).
pub fn fillReachabilityGrid() callconv(.c) void {
    if (!abi.enter(0x0801D048)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const fill_val: u8 = @truncate(rt.r[0]);
    rt.r[4] = fill_val;
    const cam_ptr = types.addr.camera_state_ptr;
    rt.r[6] = cam_ptr;
    var height: u32 = mem.readU16(mem.readU32(cam_ptr) +% 2);
    var y: u32 = 0;
    rt.r[2] = 0;
    rt.cpuSub(null, 0, height, true);
    if (!(rt.CPU_N == rt.CPU_V)) {
        abi.fetches(4);
        rt.r[5] = cam_ptr;
        rt.r[7] = types.addr.reachability_rows;
        while (true) {
            abi.fetches(8);
            var x: u32 = 0;
            const width: u32 = mem.readU16(mem.readU32(cam_ptr));
            const next_y = y +% 1;
            rt.cpuSub(null, 0, width, true);
            if (!(rt.CPU_N == rt.CPU_V)) {
                abi.fetches(4);
                const row_ptr_addr = types.addr.reachability_rows +% (y << 2);
                while (true) {
                    abi.fetches(10);
                    mem.writeReachability(x, y, fill_val);
                    x +%= 1;
                    rt.cpuSub(null, x, width, true);
                    if (rt.CPU_N == rt.CPU_V) break;
                }
                rt.r[0] = width;
                rt.r[1] = x;
                rt.r[2] = row_ptr_addr;
                rt.r[3] = next_y;
            } else {
                rt.r[0] = width;
                rt.r[1] = 0;
                rt.r[3] = next_y;
            }
            abi.fetches(7);
            y = next_y;
            height = mem.readU16(mem.readU32(cam_ptr) +% 2);
            rt.cpuSub(null, y, height, true);
            if (rt.CPU_N == rt.CPU_V) break;
        }
        rt.r[2] = y;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Native Zig helper updating the BG2 reachability 2x2 highlight tile at map `(tx, ty)` (`0x080201D8`).
pub fn updateReachabilityHighlightTileNative(tx: u16, ty: u16) void {
    const cam = mem.readCameraState();
    const dst = wrappedTilemapByteOffset(tx, ty, cam.cam_x, cam.cam_y) +% types.addr.bg2_reach_tilemap_buf;
    const cost: i32 = mem.readReachability(tx, ty);
    if (cost < 0) {
        writeMetaTile2x2(dst, blank_tile_entry, blank_tile_entry, blank_tile_entry, blank_tile_entry);
    } else {
        writeMetaTile2x2(dst, types.reach_tile_tl, types.reach_tile_tr, types.reach_tile_bl, types.reach_tile_br);
    }
}


/// Update the BG2 reachability 2x2 highlight tile at map `(u16 r0, u16 r1)` (`0x080201D8`).
pub fn updateReachabilityHighlightTile() callconv(.c) void {
    if (!abi.enter(0x080201D8)) return;
    if (comptime hal.config.is_native) {
        updateReachabilityHighlightTileNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(34);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tx: u16 = @truncate(rt.r[0]);
    const ty: u16 = @truncate(rt.r[1]);
    const cam = mem.readCameraState();
    const dst = wrappedTilemapByteOffset(tx, ty, cam.cam_x, cam.cam_y) +% types.addr.bg2_reach_tilemap_buf;
    const cost: i32 = mem.readReachability(tx, ty);
    rt.cpuSub(null, @bitCast(cost), 0, true);
    if (rt.CPU_N != rt.CPU_V) {
        abi.fetches(12);
        writeMetaTile2x2(dst, blank_tile_entry, blank_tile_entry, blank_tile_entry, blank_tile_entry);
        rt.r[2] = types.addr.reachability_rows;
        rt.r[3] = dst;
        rt.r[1] = dst +% 0x42;
        rt.cpuAdd(&rt.r[0], blank_tile_entry, 0, true);
    } else {
        abi.fetches(16);
        writeMetaTile2x2(dst, types.reach_tile_tl, types.reach_tile_tr, types.reach_tile_bl, types.reach_tile_br);
        rt.r[2] = types.reach_tile_bl;
        rt.r[3] = types.reach_tile_br;
        rt.r[1] = dst +% 0x42;
        rt.cpuAdd(&rt.r[0], types.reach_tile_br, 0, true);
    }

    abi.fetches(6);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Native Zig helper setting both tile and pixel cursors.
pub fn setMapCursorTileAndPixelNative(tx: u16, ty: u16) void {
    mem.writeCursorTile(tx, ty);
    mem.writeCursorPx(tileToPx(tx), tileToPx(ty));
}


/// Native Zig helper setting pixel cursor coordinates.
pub fn setMapCursorPixelNative(px: u16, py: u16) void {
    mem.writeCursorPx(px, py);
}


/// Native Zig helper synchronizing pixel cursor from tile cursor.
pub fn syncMapCursorPixelFromTileNative() void {
    const tile = mem.readCursorTile();
    mem.writeCursorPx(tileToPx(tile.x), tileToPx(tile.y));
}


/// Native Zig helper saving the active tile cursor.
pub fn saveMapCursorTileNative() void {
    const tile = mem.readCursorTile();
    mem.writeSavedCursorTile(tile.x, tile.y);
}


/// Native Zig helper restoring the saved tile cursor to `dst_tile_addr` and syncing pixels.
pub fn restoreMapCursorTileNative(dst_tile_addr: u32) void {
    const saved = mem.readSavedCursorTile();
    mem.writeU16(dst_tile_addr, saved.x);
    mem.writeU16(dst_tile_addr +% 2, saved.y);
    mem.writeCursorPx(tileToPx(saved.x), tileToPx(saved.y));
}


/// Set both tile cursor (`0x0300_36A4`) and pixel cursor (`0x0300_36A0`) from `(u16 r0, u16 r1)` (`0x08020538`).
pub fn setMapCursorTileAndPixel() callconv(.c) void {
    if (!abi.enter(0x08020538)) return;
    if (comptime hal.config.is_native) {
        setMapCursorTileAndPixelNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(15);
    const tx: u16 = @truncate(rt.r[0]);
    const ty: u16 = @truncate(rt.r[1]);
    mem.writeCursorTile(tx, ty);
    rt.r[2] = types.addr.cursor_x_px;
    const px = tileToPx(tx);
    const py = tileToPx(ty);
    abi.setRegNz(&rt.r[0], px);
    abi.setRegNz(&rt.r[1], py);
    mem.writeCursorPx(px, py);
    abi.retLr();
}


/// Write pixel cursor coordinates `(x, y)` to `0x0300_36A0` (`0x0802055C`).
pub fn setMapCursorPixel() callconv(.c) void {
    if (!abi.enter(0x0802055C)) return;
    if (comptime hal.config.is_native) {
        setMapCursorPixelNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(6);
    mem.writeCursorPx(@truncate(rt.r[0]), @truncate(rt.r[1]));
    rt.r[2] = types.addr.cursor_x_px;
    abi.retLr();
}


/// Sync pixel cursor (`0x0300_36A0`) = tile cursor (`0x0300_36A4`) * 16 (`0x08020568`).
pub fn syncMapCursorPixelFromTile() callconv(.c) void {
    if (!abi.enter(0x08020568)) return;
    if (comptime hal.config.is_native) {
        syncMapCursorPixelFromTileNative();
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const tile = mem.readCursorTile();
    const px = tileToPx(tile.x);
    const py = tileToPx(tile.y);
    mem.writeCursorPx(px, py);
    rt.r[3] = tile.x;
    rt.r[2] = types.addr.cursor_x_px;
    rt.r[1] = tile.y;
    abi.setRegNz(&rt.r[0], py);
    abi.retLr();
}


/// Save active cursor tile (`0x0300_36A4`) into `addr.saved_cursor_tile` (`0x0300_4444`) (`0x08021E04`).
pub fn saveMapCursorTile() callconv(.c) void {
    if (!abi.enter(0x08021E04)) return;
    if (comptime hal.config.is_native) {
        saveMapCursorTileNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    const tile = mem.readCursorTile();
    mem.writeSavedCursorTile(tile.x, tile.y);
    rt.r[2] = types.addr.saved_cursor_tile;
    rt.r[1] = types.addr.cursor_tile_x;
    rt.r[0] = tile.y;
    abi.retLr();
}


/// Restore `addr.saved_cursor_tile` into `addr.cursor_tile_x` and sync pixel cursor (`0x08021E1C`).
pub fn restoreMapCursorTile() callconv(.c) void {
    if (!abi.enter(0x08021E1C)) return;
    if (comptime hal.config.is_native) {
        restoreMapCursorTileNative(types.addr.cursor_tile_x);
        abi.retLr();
        return;
    }
    abi.fetches(3);
    rt.r[2] = types.addr.cursor_tile_x;
    shared.restoreSavedCursorTo(rt.r[2]);
}


/// Restore `addr.saved_cursor_tile` into `r2` tile destination and sync pixel cursor (`0x08021E1E`).
pub fn restoreMapCursorTileTo() callconv(.c) void {
    if (!abi.enter(0x08021E1E)) return;
    if (comptime hal.config.is_native) {
        restoreMapCursorTileNative(rt.r[2]);
        abi.retLr();
        return;
    }
    shared.restoreSavedCursorTo(rt.r[2]);
}


/// Return pointer to map workspace metadata at `+0x4722` (`0x080227EC`).
pub fn getMapWorkspaceMetaPtr() callconv(.c) void {
    if (!abi.enter(0x080227EC)) return;
    abi.fetches(7);
    rt.r[0] = mem.cameraStateAddr();
    rt.r[1] = types.map_meta_4722_off;
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.retLr();
}


/// Apply `(dx, dy)` deltas from `[r0 + 0x1E]` and `[r0 + 0x20]` to scroll globals `0x0300_1D48` / `0x0300_0DBC` (`0x0803B73C`).
pub fn applyMapScrollDelta() callconv(.c) void {
    if (!abi.enter(0x0803B73C)) return;
    abi.fetches(13);
    const scroll_x_addr = abi.read32(0x0803B754);
    const cur_x = abi.read16(scroll_x_addr);
    const dx = abi.read16(rt.r[0] +% 0x1E);
    abi.write16(scroll_x_addr, cur_x +% dx);

    const scroll_y_addr = abi.read32(0x0803B758);
    const cur_y = abi.read16(scroll_y_addr);
    const dy = abi.read16(rt.r[0] +% 0x20);
    const next_y: u32 = @as(u32, cur_y) +% dy;
    abi.write16(scroll_y_addr, @truncate(next_y));

    rt.r[3] = dx;
    rt.r[2] = scroll_y_addr;
    rt.r[1] = next_y;
    rt.r[0] = dy;
    abi.retLr();
}


/// Native Zig helper writing terrain ID (`& terrain_id_mask`) when `val >= 0`.
pub fn setMapTerrainTileNative(x: u32, y: u32, val: i32) void {
    if (val < 0) return;
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const dst = types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, row +% x);
    mem.writeU16(dst, @as(u16, @truncate(@as(u32, @bitCast(val)))) & types.MapWorkspace.terrain_id_mask);
}


/// Native Zig helper returning whether a unit occupies `addr.unit_move_target`.
pub fn isMoveTargetTileOccupiedNative() bool {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    return mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, tx +% row)) != 0;
}


/// Write `r2 & terrain_id_mask` into the map terrain tile layer at `(r0, r1)` when `@as(i32, r2) >= 0` (`0x08000D68`).
pub fn setMapTerrainTile() callconv(.c) void {
    if (!abi.enter(0x08000D68)) return;
    if (comptime hal.config.is_native) {
        setMapTerrainTileNative(rt.r[0], rt.r[1], @bitCast(rt.r[2]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const x = rt.r[0];
    const y = rt.r[1];
    const val = rt.r[2];
    rt.r[5] = x;
    rt.r[4] = y;
    rt.r[3] = val;
    rt.cpuSub(null, val, 0, true);
    if (rt.CPU_N == rt.CPU_V) {
        abi.fetches(18);
        const ws = mem.readU32(types.addr.camera_state_ptr);
        const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
        const cell = row +% x;
        const dst = types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell);
        const masked = val & types.MapWorkspace.terrain_id_mask;
        mem.writeU16(dst, @truncate(masked));
        rt.r[0] = types.MapWorkspace.terrain_id_mask;
        rt.r[1] = dst;
        rt.r[2] = ws;
        rt.cpuAdd(&rt.r[3], masked, 0, false);
        rt.updateNz(masked);
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Write fog/overlay byte `u8(r2)` into `fog_overlay_layer_off` at `(r0, r1)` and notify `0x080087A4` on `7` (`0x08000E04`).
pub fn setMapFogOverlayByte() callconv(.c) void {
    if (!abi.enter(0x08000E04)) return;
    abi.fetches(19);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const x = rt.r[0];
    const y = rt.r[1];
    const val = rt.r[2];
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const cell = row +% x;
    const dst = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell);
    mem.writeU8(dst, @truncate(val));
    rt.r[4] = x;
    rt.r[5] = y;
    rt.r[6] = types.MapWorkspace.row_table_off;
    rt.r[0] = cell;
    rt.r[1] = dst;
    rt.r[3] = types.MapWorkspace.fog_overlay_layer_off;
    rt.cpuSub(null, val, 0x7, true);
    if (rt.CPU_Z) {
        abi.fetches(6);
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(render.mapRenderCursorCommitAbi, 0x08000E2F)) return;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Return `1` in `r0` if map tile `(r0, r1)` is clear of fog/obscuring overlays (`0x080011E4`).
pub fn isMapTileFogClear() callconv(.c) void {
    if (!abi.enter(0x080011E4)) return;
    abi.fetches(19);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const x = rt.r[0];
    const y = rt.r[1];
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const overlay = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, row +% x));
    var hidden_flag: u32 = 0;
    if (overlay == 2) {
        abi.fetches(6);
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(render.mapGridBoundsCheckAbi, 0x0800120F)) return;
        abi.fetches(4);
        hidden_flag = rt.r[0];
    } else {
        abi.fetches(3);
    }
    abi.fetches(6);
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(render.mapRenderTileModePrimaryAbi, 0x0800122B)) return;
    abi.fetches(5);
    const sight_block = rt.r[0];
    var clear: u32 = 0;
    rt.cpuSub(null, overlay, 0x7, true);
    if (overlay != 0x7) {
        abi.fetches(4);
        rt.cpuSub(null, overlay, 0xD, true);
        if (overlay != 0xD) {
            abi.fetches(4);
            rt.cpuSub(null, overlay, 0x13, true);
            if (overlay != 0x13) {
                abi.fetches(4);
                rt.cpuSub(null, sight_block, 0, true);
                if (sight_block == 0) {
                    abi.fetches(4);
                    rt.cpuSub(null, hidden_flag, 0, true);
                    if (hidden_flag == 0) {
                        abi.fetches(3);
                        clear = 1;
                    }
                }
            }
        }
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], clear);
    rt.r[1] = clear;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}


/// Return `1` in `r0` if a unit occupies `addr.unit_move_target`, else `0` (`0x0802DA30`).
pub fn isMoveTargetTileOccupied() callconv(.c) void {
    if (!abi.enter(0x0802DA30)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isMoveTargetTileOccupiedNative());
        abi.retLr();
        return;
    }
    abi.fetches(19);
    abi.pushLr();
    abi.pushReg(4);
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    const cell = tx +% row;
    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    rt.r[3] = types.addr.unit_move_target;
    rt.r[4] = types.MapWorkspace.row_table_off;
    rt.r[2] = @as(u32, ty) << 1;
    rt.r[1] = ws +% types.MapWorkspace.unit_layer_off +% cell;
    rt.cpuSub(null, occ, 0, true);
    const res: u32 = if (occ == 0) 0 else 1;
    abi.fetches(if (occ == 0) 3 else 4);
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}


/// Redraw all 16x16 visible viewport terrain tiles and mark BG dirty (`0x0801FF70`).
pub fn refreshViewportTerrainTiles() callconv(.c) void {
    if (!abi.enter(0x0801FF70)) return;
    shared.forEachViewportTile(drawMapUnitAtTile, 0x0801FF99, proc.bg1OffsetShadowSetAbi, 0x0801FFAF);
}


/// Redraw all 16x16 visible viewport overlay tiles and trigger overlay refresh (`0x08020190`).
pub fn refreshViewportOverlayTiles() callconv(.c) void {
    if (!abi.enter(0x08020190)) return;
    shared.forEachViewportTile(drawViewportOverlayTile, 0x080201B9, proc.bg2OffsetShadowSetAbi, 0x080201CF);
}



/// Initialize `dst_buf` fog visibility layer (`1` visible, `0` hidden in forest/reef unless occupied by an air unit).
pub fn initFogVisibilityLayerNative(dst_buf: u32) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws +% 2)));
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const unit_stride: u32 = @intCast(types.unit_record_stride);
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const cell_idx: u32 = @bitCast(row_off +% x);
            const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell_idx) & 0x1F;
            var visible: u8 = 1;
            if (types.isFogHidingTerrain(terrain)) {
                const occ = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell_idx);
                if (occ == 0) {
                    visible = 0;
                } else {
                    const utype = mem.readU8(unit_list +% @as(u32, occ) *% unit_stride);
                    if (!types.isAirUnitType(utype)) visible = 0;
                }
            }
            mem.writeU8(dst_buf +% cell_idx, visible);
        }
    }
}


/// Populate `MapWorkspace.row_table_off[y] = y * width` for `0..height`.
pub fn buildMapRowOffsetTableNative() void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width = mem.readU16(ws);
    const height = mem.readU16(ws +% 2);
    var y: u32 = 0;
    while (y < height) {
        mem.writeU16(types.MapWorkspace.rowEntryAddr(ws, y), @truncate(width *% y));
        y = (y +% 1) & 0xFF;
    }
}


/// Initialize fog visibility byte layer `r0` (`0x0801DF34`).
pub fn initFogVisibilityLayer() callconv(.c) void {
    if (!abi.enter(0x0801DF34)) return;
    if (comptime hal.config.is_native) {
        initFogVisibilityLayerNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(15);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    const dst_buf = rt.r[0];
    const ws0 = mem.readU32(types.addr.camera_state_ptr);
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws0 +% 2)));
    var y: i32 = 0;
    var x: i32 = 0;
    if (height <= 0) {
        rt.r[1] = types.addr.camera_state_ptr;
        rt.r[2] = @bitCast(height);
        rt.cpuSub(null, 0, @bitCast(height), true);
    } else {
        abi.fetches(3);
        while (y < height) : (y += 1) {
            abi.fetches(9);
            const ws = mem.readU32(types.addr.camera_state_ptr);
            const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
            if (width > 0) {
                abi.fetches(16);
                x = 0;
                while (x < width) : (x += 1) {
                    abi.fetches(15);
                    const ws_cur = mem.readU32(types.addr.camera_state_ptr);
                    const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(y)))));
                    const cell_idx: u32 = @bitCast(row_off +% x);
                    const terrain = mem.readU8(ws_cur +% types.MapWorkspace.fog_overlay_layer_off +% cell_idx) & 0x1F;
                    if (!types.isFogHidingTerrain(terrain)) {
                        abi.fetches(9);
                        mem.writeU8(dst_buf +% cell_idx, 1);
                    } else {
                        abi.fetches(6);
                        const occ = mem.readU8(ws_cur +% types.MapWorkspace.unit_occupancy_layer_off +% cell_idx);
                        var visible: u8 = 0;
                        if (occ != 0) {
                            abi.fetches(15);
                            const unit_list = mem.readU32(types.addr.unit_list_ptr);
                            const utype = mem.readU8(unit_list +% @as(u32, occ) *% @as(u32, types.unit_record_stride));
                            if (types.isAirUnitType(utype)) {
                                abi.fetches(6);
                                visible = 1;
                            } else {
                                abi.fetches(13);
                            }
                        } else {
                            abi.fetches(13);
                        }
                        mem.writeU8(dst_buf +% cell_idx, visible);
                    }
                    abi.fetches(12);
                }
            }
            abi.fetches(12);
        }
        rt.r[1] = @bitCast(y);
        rt.r[2] = types.addr.camera_state_ptr;
        rt.r[12] = @as(u32, @bitCast(y - 1)) << 16;
        rt.cpuSub(null, @bitCast(y), @bitCast(height), true);
    }
    abi.fetches(10);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Populate `MapWorkspace.row_table_off` row byte offsets (`0x0801F140`).
pub fn buildMapRowOffsetTable() callconv(.c) void {
    if (!abi.enter(0x0801F140)) return;
    if (comptime hal.config.is_native) {
        buildMapRowOffsetTableNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const ws0 = mem.readU32(types.addr.camera_state_ptr);
    const h0 = mem.readU16(ws0 +% 2);
    if (h0 == 0) {
        rt.r[2] = types.addr.camera_state_ptr;
        rt.r[3] = 0;
        rt.cpuSub(null, 0, 0, true);
    } else {
        abi.fetches(4);
        var y: u32 = 0;
        var last_row: u32 = 0;
        var last_h: u32 = h0;
        while (true) {
            abi.fetches(16);
            const ws = mem.readU32(types.addr.camera_state_ptr);
            const width = mem.readU16(ws);
            last_row = width *% y;
            mem.writeU16(types.MapWorkspace.rowEntryAddr(ws, y), @truncate(last_row));
            y = (y +% 1) & 0xFF;
            last_h = mem.readU16(ws +% 2);
            if (y >= last_h) break;
        }
        rt.r[1] = last_row;
        rt.r[2] = last_h;
        rt.r[3] = y;
        rt.cpuSub(null, y, last_h, true);
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Return income per turn for property `terrain_id`, or `0` for non-income terrain (`0x08025138`).
pub fn getPropertyIncomeValueNative(terrain_id: u8) u32 {
    return switch (terrain_id) {
        6, 8, 10, 11, 14, 17, 18 => mem.readU32(types.addr.battle_ui_state +% types.BattleUiState.funds_per_property_off),
        else => 0,
    };
}


/// Recompute every army's property counts, daily income, and HQ tile coordinates from the map (`0x080251BC`).
pub fn recountAllArmyPropertiesNative() void {
    const entity_base = mem.entityTableBase();
    for (0..5) |army| {
        const e = mem.entitySlotAddr(entity_base, army);
        mem.writeU32(e +% @offsetOf(types.UnitEntity, "daily_income"), 0);
        mem.writeU8(e +% @offsetOf(types.UnitEntity, "port_count"), 0);
        mem.writeU8(e +% @offsetOf(types.UnitEntity, "city_count"), 0);
        mem.writeU8(e +% @offsetOf(types.UnitEntity, "base_count"), 0);
        mem.writeU8(e +% @offsetOf(types.UnitEntity, "airport_count"), 0);
        const hqx_addr = e +% @offsetOf(types.UnitEntity, "hq_x");
        mem.writeU8(hqx_addr, mem.readU8(hqx_addr) | 0x80);
    }

    const map_base = mem.cameraStateAddr();
    const width: u32 = mem.readU16(map_base);
    const height: u32 = mem.readU16(map_base +% 2);
    var y: u32 = 0;
    while (y < height) : (y += 1) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(map_base, y));
        var x: u32 = 0;
        while (x < width) : (x += 1) {
            const tile = mem.readU8(
                types.MapWorkspace.tileAddrU8(map_base, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row_off) +% x),
            );
            const owner = tile >> 5;
            if (owner == 0) continue;
            const tid = tile & 0x1F;
            const e = mem.entitySlotAddr(entity_base, owner);
            switch (tid) {
                6, 8, 10, 11, 14 => {
                    const inc_addr = e +% @offsetOf(types.UnitEntity, "daily_income");
                    mem.writeU32(inc_addr, mem.readU32(inc_addr) +% getPropertyIncomeValueNative(tid));
                    switch (tid) {
                        8 => {
                            mem.writeU8(e +% @offsetOf(types.UnitEntity, "hq_x"), @truncate(x));
                            mem.writeU8(e +% @offsetOf(types.UnitEntity, "hq_y"), @truncate(y));
                        },
                        14 => {
                            const cnt = e +% @offsetOf(types.UnitEntity, "port_count");
                            mem.writeU8(cnt, mem.readU8(cnt) +% 1);
                        },
                        6 => {
                            const cnt = e +% @offsetOf(types.UnitEntity, "city_count");
                            mem.writeU8(cnt, mem.readU8(cnt) +% 1);
                        },
                        10 => {
                            const cnt = e +% @offsetOf(types.UnitEntity, "base_count");
                            mem.writeU8(cnt, mem.readU8(cnt) +% 1);
                        },
                        11 => {
                            const cnt = e +% @offsetOf(types.UnitEntity, "airport_count");
                            mem.writeU8(cnt, mem.readU8(cnt) +% 1);
                        },
                        else => unreachable,
                    }
                },
                else => {},
            }
        }
    }
}


/// Grant start-of-turn property income (plus CO daily/day-1 bonus) to the active army (`0x08025310`).
pub fn grantActiveArmyTurnIncomeNative() void {
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const base_income = mem.readU32(
        mem.entitySlotAddr(mem.entityTableBase(), active_army) +% @offsetOf(types.UnitEntity, "daily_income"),
    );
    const off = co.armyCoTableOffsetNative(active_army);
    const co_entry = types.addr.co_data_table +% off.co_off +% off.active_off;
    const daily_bonus: i32 = mem.readI16(co_entry +% types.CoPower.daily_income_bonus_off);
    const day1_bonus: i32 = if (mem.readU16(types.addr.day_counter) == 1)
        mem.readI16(co_entry +% types.CoPower.day1_income_bonus_off)
    else
        0;
    const total = base_income +% @as(u32, @bitCast(day1_bonus)) +% @as(u32, @bitCast(daily_bonus));
    unit.records.addArmyFundsNative(active_army, total);
}


/// Return per-turn income value for property `u8(r0)` (`0x08025138`).
pub fn getPropertyIncomeValue() callconv(.c) void {
    if (!abi.enter(0x08025138)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getPropertyIncomeValueNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0802514C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08025184 => continue :blk 3,
                0x08025190 => continue :blk 2,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802518C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x28);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}


/// Recount all armies' properties, daily income, and HQ coords (`0x080251BC`).
pub fn recountAllArmyProperties() callconv(.c) void {
    if (!abi.enter(0x080251BC)) return;
    if (comptime hal.config.is_native) {
        recountAllArmyPropertiesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08025200);
            rt.r[12] = rt.r[0];
            rt.r[4] = abi.read32(0x08025204);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(26);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x8, rt.r[3]);
            abi.write8(rt.r[0] +% 0xC, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[0] +% 0xD, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[0] +% 0xE, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[0] +% 0xF, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x08025250);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x08025254);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 3;
        },
        10 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x08025258);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 29);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[1] = abi.read32(0x0802530C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[12] = rt.r[1];
            continue :blk 7;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0802525C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080252B0 => continue :blk 15,
                0x080252EA => continue :blk 11,
                0x08025284 => continue :blk 13,
                0x080252C4 => continue :blk 16,
                0x080252D8 => continue :blk 17,
                0x0802529C => continue :blk 14,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x0802528B)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x080252A3)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x080252B7)) return;
            continue :blk 20;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x080252CB)) return;
            continue :blk 21;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x080252DF)) return;
            continue :blk 22;
        },
        18 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 11;
        },
        19 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[4] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            continue :blk 11;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 11;
        },
        21 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[4] +% 0xE);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            continue :blk 11;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[4] +% 0xF);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xF, @truncate(rt.r[0]));
            continue :blk 11;
        },
        else => unreachable,
    }
}


/// Grant active army start-of-turn property & CO income (`0x08025310`).
pub fn grantActiveArmyTurnIncome() callconv(.c) void {
    if (!abi.enter(0x08025310)) return;
    if (comptime hal.config.is_native) {
        grantActiveArmyTurnIncomeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[3] = abi.read32(0x08025358);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(0x0802535C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = rt.r[12];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read32(rt.r[4] +% 0x8);
            rt.r[6] = abi.read32(0x08025360);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[5], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x08025364);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x28);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.r[0] = abi.read32(0x080253A8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[5] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[5] << 7);
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            if (!abi.call(unit.records.addArmyFunds, 0x080253C7)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            continue :blk 8;
        },
        10 => {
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


/// Recompute primary/secondary Fog-of-War viewer masks (`UnitEntity.flags_1c`) and layer indices (`0x0801E188`).
pub fn updateArmyFogViewerMasksNative() void {
    const base = mem.entityTableBase();
    var idx: u16 = 0;
    while (idx <= 4) : (idx += 1) {
        mem.writeU8(mem.entitySlotAddr(base, idx) +% @offsetOf(types.UnitEntity, "flags_1c"), 0);
    }

    const active = mem.readU16(types.addr.active_cursor_state);
    const active_ent = mem.entitySlotAddr(base, active);
    const ctrl = mem.readU8(active_ent +% @offsetOf(types.UnitEntity, "controller_type"));
    var mask: u16 = mem.readU16(types.addr.controller_fog_mask_table +% @as(u32, ctrl) *% 2);
    if (mask == 1 and unit.records.hasOtherHumanTeammateNative(active) != 0) {
        mask = 3;
    }
    mem.writeU8(active_ent +% @offsetOf(types.UnitEntity, "flags_1c"), @truncate(mask));

    var d: u16 = 1;
    while (d <= 3) : (d += 1) {
        var other = active +% d;
        if (other > 4) other -%= 4;
        if (unit.records.getArmyTeamRelationNative(active, other) == 2) {
            mem.writeU8(mem.entitySlotAddr(base, other) +% @offsetOf(types.UnitEntity, "flags_1c"), @truncate(mask));
        }
    }

    if (unit.records.hasMultipleHostileHumanTeamsNative(active) == 0) {
        const inv_mask: u8 = @truncate(mask ^ 3);
        var od: u16 = 1;
        while (od <= 3) : (od += 1) {
            var other = active +% od;
            if (other > 4) other -%= 4;
            if (unit.records.getArmyTeamRelationNative(active, other) == 1) {
                const other_ent = mem.entitySlotAddr(base, other);
                if (mem.readU8(other_ent +% @offsetOf(types.UnitEntity, "controller_type")) == 1) {
                    mem.writeU8(other_ent +% @offsetOf(types.UnitEntity, "flags_1c"), inv_mask);
                    var kd: u16 = 1;
                    while (kd <= 3) : (kd += 1) {
                        var ally = other +% kd;
                        if (ally > 4) ally -%= 4;
                        if (unit.records.getArmyTeamRelationNative(other, ally) == 2) {
                            mem.writeU8(mem.entitySlotAddr(base, ally) +% @offsetOf(types.UnitEntity, "flags_1c"), inv_mask);
                        }
                    }
                }
            }
        }
    }

    var need_secondary_fallback = true;
    var a: u16 = 1;
    while (a <= 4) : (a += 1) {
        if (unit.records.isArmyAliveNative(@truncate(a)) != 0) {
            const ent = mem.entitySlotAddr(base, a);
            if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "controller_type")) == 1 or
                (mem.readU8(ent +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0)
            {
                need_secondary_fallback = false;
                break;
            }
        }
    }
    if (need_secondary_fallback) {
        const cur = mem.readU8(active_ent +% @offsetOf(types.UnitEntity, "flags_1c"));
        mem.writeU8(active_ent +% @offsetOf(types.UnitEntity, "flags_1c"), cur | 2);
    }

    mem.writeU16(types.addr.fog_layer_primary_idx, 0);
    mem.writeU16(types.addr.fog_layer_secondary_idx, 1);
}


/// Recompute Fog-of-War viewer masks and layer indices (`0x0801E188`).
pub fn updateArmyFogViewerMasks() callconv(.c) void {
    if (!abi.enter(0x0801E188)) return;
    if (comptime hal.config.is_native) {
        updateArmyFogViewerMasksNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[6] = abi.read32(0x0801E298);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0801E29C);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(unit.records.hasOtherHumanTeammate, 0x0801E1D9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0801E29C);
            rt.r[0] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[10] = rt.r[2];
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = rt.r[10];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x3);
            continue :blk 4;
        },
        8 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(0x0801E29C);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(unit.records.getArmyTeamRelation, 0x0801E211)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[7]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[10] = rt.r[6];
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            if (!abi.call(unit.records.hasMultipleHostileHumanTeams, 0x0801E237)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[3], 0x68);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[7], rt.r[7] ^ rt.r[0]);
            rt.r[8] = rt.r[7];
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[6] = abi.read32(0x0801E304);
            abi.setRegNz(&rt.r[7], 0x68);
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801E29C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!abi.call(unit.records.getArmyTeamRelation, 0x0801E265)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0801E308);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x0801E317)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[4];
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0801E370);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801E374);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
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
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        28 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x0801E331)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(6);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x1);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            continue :blk 32;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[6], true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        33 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 24;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            continue :blk 37;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 37;
        },
        37 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!abi.call(unit.records.getArmyTeamRelation, 0x0801E2AF)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        40 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 27;
        },
        41 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[3]);
            continue :blk 43;
        },
        42 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[3]);
            continue :blk 43;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[2]));
            continue :blk 40;
        },
        else => unreachable,
    }
}


/// Mark Manhattan diamond at `(cx, cy)` radius `radius` with `val` on reachability grid where `fog_visibility == 0` (`0x0801E378`).
pub fn markFogShroudedDiamondOnReachGridNative(cx: i16, cy: i16, radius: i16, val: u8) void {
    const y_start: i16 = cy -% radius;
    const y_end: i32 = @as(i32, cy) + @as(i32, radius);
    if (@as(i32, y_start) > y_end) return;

    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i16 = @bitCast(mem.readU16(ws));
    const height: i16 = @bitCast(mem.readU16(ws +% 2));

    var y: i16 = y_start;
    var dy: i16 = -%radius;
    while (@as(i32, y) <= y_end) : ({
        y +%= 1;
        dy +%= 1;
    }) {
        if (y < 0 or y >= height) continue;
        const abs_dy: i32 = if (dy < 0) -@as(i32, dy) else @as(i32, dy);
        const x_start: i16 = @truncate(@as(i32, cx) - @as(i32, radius) + abs_dy);
        const x_end: i32 = @as(i32, cx) + @as(i32, radius) - abs_dy;
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, y))))));
        const reach_row = mem.reachabilityRowPtr(@intCast(@as(i32, y)));
        var x: i16 = x_start;
        while (@as(i32, x) <= x_end) : (x +%= 1) {
            if (x < 0 or x >= width) continue;
            const cell: u32 = @bitCast(row_off +% @as(i32, x));
            if (mem.readU8(ws +% types.MapWorkspace.fog_visibility_layer_off +% cell) == 0) {
                mem.writeU8(reach_row +% @as(u32, @intCast(@as(i32, x))), val);
            }
        }
    }
}


/// Fill fog-shrouded Manhattan diamond on reachability grid (`0x0801E378`).
pub fn markFogShroudedDiamondOnReachGrid() callconv(.c) void {
    if (!abi.enter(0x0801E378)) return;
    if (comptime hal.config.is_native) {
        markFogShroudedDiamondOnReachGridNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(33);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[5], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], 0, rt.r[5], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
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
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] << 16);
            rt.r[8] = rt.r[7];
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0801E3FC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(18);
            rt.r[7] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 16));
            rt.r[5] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(&rt.r[2], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[12] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 9;
        },
        9 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 5;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.r[7] = abi.read32(0x0801E490);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 9;
        },
        15 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x0801E494);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[7] = abi.read32(0x0801E498);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[1] = abi.read32(0x0801E49C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 14;
        },
        else => unreachable,
    }
}


/// Mark attackable fog-shrouded ring (`0`, inner hole `0xFF`) for unit `unit_ptr` at `(cx, cy)` (`0x0801E5F8`).
pub fn markUnitFogAttackRangeNative(cx: i16, cy: i16, unit_ptr: u32) void {
    const utype = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(utype);
    const base_max = mem.readU8(stats +% types.UnitStats.max_range_off);
    const eff_max: i16 = if (base_max <= 1) @intCast(base_max) else @truncate(co.effectiveMaxRangeNative(unit_ptr));
    markFogShroudedDiamondOnReachGridNative(cx, cy, eff_max, 0);
    if (base_max != 1) {
        const min_r: i16 = @as(i16, @intCast(mem.readU8(stats +% types.UnitStats.min_range_off))) - 1;
        markFogShroudedDiamondOnReachGridNative(cx, cy, min_r, 0xFF);
    }
}


/// Mark attackable fog-shrouded diamond ring for unit `r2` at `(i16 r0, i16 r1)` (`0x0801E5F8`).
pub fn markUnitFogAttackRange() callconv(.c) void {
    if (!abi.enter(0x0801E5F8)) return;
    if (comptime hal.config.is_native) {
        markUnitFogAttackRangeNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 16));
            rt.r[1] = abi.read32(0x0801E674);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.r[2] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 3;
        },
        2 => {
            abi.fetches(34);
            rt.r[0] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0801E678);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = abi.read32(0x0801E67C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0801E680);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0801E684);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(markFogShroudedDiamondOnReachGrid, 0x0801E6AD)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0801E6E4);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x11);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[0], true);
            continue :blk 3;
        },
        8 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read8(rt.r[2] +% 0x10);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            if (!abi.call(markFogShroudedDiamondOnReachGrid, 0x0801E6D7)) return;
            continue :blk 9;
        },
        9 => {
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


/// Return `1` if tile `(x, y)` holds a visible/spotted unit allied with the active army (`0x08023D54`).
pub fn isAlliedSpotterAtTileNative(x: i16, y: i16) u8 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, y))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, x));
    const occ = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell);
    if (occ == 0) return 0;
    if (mem.readU8(ws +% types.MapWorkspace.fog_visibility_layer_off +% cell) == 0) return 0;
    if (mem.readU8(ws +% types.MapWorkspace.unit_layer_off +% cell) == 0) {
        const uptr = mem.unitRecordAddr(mem.unitListBase(), occ);
        if ((mem.readU8(uptr +% 1) & types.UnitRecord.status_spotted_mask) == 0) return 0;
    }
    return @intFromBool(unit.records.isUnitAlliedWithActiveArmyNative(occ));
}


/// Return `1` in `r0` if tile `(i16 r0, i16 r1)` holds an allied spotter unit (`0x08023D54`).
pub fn isAlliedSpotterAtTile() callconv(.c) void {
    if (!abi.enter(0x08023D54)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isAlliedSpotterAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08023DAC);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[4] = abi.read32(0x08023DB0);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x08023DB4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08023DB8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08023DBC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.isUnitAlliedWithActiveArmy, 0x08023DC7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Return `1` if tile `(x, y)` is visible to `army_id` in Fog of War (handling forest/reef hiding, Sonja pierce, adjacent spotters & air units) (`0x0801E7D8`).
pub fn isTileVisibleInFogNative(army_id: u8, x: u8, y: u8) u8 {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) == 0) return 1;

    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const cell = row_off +% x;
    if (mem.readU8(ws +% types.MapWorkspace.fog_visibility_layer_off +% cell) == 0) return 0;

    const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell) & 0x1F;
    if (!types.isFogHidingTerrain(terrain)) return 1;

    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(ent +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
    const pwr: u32 = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
    if (mem.readU8(types.addr.co_data_table +% co_off +% pwr *% types.CoPower.power_active_stride +% types.CoPower.pierce_hiding_off) != 0) {
        return 1;
    }

    const width = mem.readU16(ws);
    const height = mem.readU16(ws +% 2);
    var adj: u16 = 0;
    if (x != 0) adj +%= isAlliedSpotterAtTileNative(@as(i16, x) - 1, @as(i16, y));
    if (y != 0) adj +%= isAlliedSpotterAtTileNative(@as(i16, x), @as(i16, y) - 1);
    if (@as(i32, x) < @as(i32, width) - 1) adj +%= isAlliedSpotterAtTileNative(@as(i16, x) + 1, @as(i16, y));
    if (@as(i32, y) < @as(i32, height) - 1) adj +%= isAlliedSpotterAtTileNative(@as(i16, x), @as(i16, y) + 1);
    if (adj != 0) return 1;

    const vis_occ = mem.readU8(ws +% types.MapWorkspace.unit_layer_off +% cell);
    if (vis_occ != 0 and types.isAirUnitType(mem.readU8(mem.unitRecordAddr(mem.unitListBase(), vis_occ)))) {
        return 1;
    }
    return 0;
}


/// Return `1` in `r0` if tile `(u8 r1, u8 r2)` is visible to army `u8 r0` in Fog of War (`0x0801E7D8`).
pub fn isTileVisibleInFog() callconv(.c) void {
    if (!abi.enter(0x0801E7D8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isTileVisibleInFogNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(0x0801E860);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0801E864);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0801E868);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[5], true);
            rt.r[7] = abi.read32(0x0801E86C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801E870);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(16);
            rt.r[3] = abi.read32(0x0801E874);
            rt.r[0] = abi.read32(0x0801E878);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[7] << 7);
            rt.r[7] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 5;
        },
        11 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x0801E899)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 16;
        },
        18 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x0801E8AF)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0801E92C);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 19;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x0801E8CD)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 22;
        },
        24 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x0801E8E9)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 26;
        },
        28 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x0801E930);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0801E934);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}


/// Return `1` if unit `unit_idx` is visible (not submerged, allied, on allied property, or adjacent to an allied spotter) (`0x08023DD0`).
pub fn isSubmergedUnitVisibleNative(unit_idx: u16) u8 {
    const unit_list = mem.unitListBase();
    const uptr = unit_list +% @as(u32, unit_idx) *% @as(u32, types.unit_record_stride);
    if (uptr == 0) return 1;
    if ((mem.readU8(uptr +% 1) & types.UnitRecord.status_submerged_mask) == 0) return 1;

    const idx_from_ptr: i16 = @bitCast(@as(u16, @truncate(types.UnitRecord.unitIndexFromOffset(uptr -% unit_list))));
    if (unit.records.isUnitAlliedWithActiveArmyNative(idx_from_ptr)) return 1;

    const tx = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
    const active = mem.readU16(types.addr.active_cursor_state);
    const active_base_unit: u16 = mem.readU16(types.addr.army_unit_base_idx_table +% @as(u32, active) *% 2);

    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    const tile_byte = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% tx);
    if (unit.records.isUnitAlliedWithTileOwnerNative(active_base_unit, tile_byte)) return 1;

    const width = mem.readU16(ws);
    const height = mem.readU16(ws +% 2);
    var adj: u16 = 0;
    if (tx != 0) adj = isAlliedSpotterAtTileNative(@as(i16, tx) - 1, @as(i16, ty));
    if (ty != 0) adj +%= isAlliedSpotterAtTileNative(@as(i16, tx), @as(i16, ty) - 1);
    if (@as(i32, tx) < @as(i32, @as(i16, @bitCast(width))) - 1) adj +%= isAlliedSpotterAtTileNative(@as(i16, tx) + 1, @as(i16, ty));
    if (@as(i32, ty) < @as(i32, @as(i16, @bitCast(height))) - 1) adj +%= isAlliedSpotterAtTileNative(@as(i16, tx), @as(i16, ty) + 1);
    return if (adj != 0) 1 else 0;
}


/// Return `1` in `r0` if unit `u16(r0)` is visible (not hidden submerged) (`0x08023DD0`).
pub fn isSubmergedUnitVisible() callconv(.c) void {
    if (!abi.enter(0x08023DD0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isSubmergedUnitVisibleNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read32(0x08023EB8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[8] = rt.r[0];
            rt.r[4] = abi.read8(rt.r[1] +% 0x3);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            if (!abi.call(unit.records.isUnitAlliedWithActiveArmy, 0x08023E19)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(25);
            rt.r[1] = abi.read32(0x08023EBC);
            rt.r[0] = abi.read32(0x08023EC0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[7] = abi.read32(0x08023EC4);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[5] << 1);
            rt.r[4] = abi.read32(0x08023EC8);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[4] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[3] = abi.read32(0x08023ECC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            if (!abi.call(unit.records.isUnitAlliedWithTileOwner, 0x08023E4D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x08023E5F)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            continue :blk 10;
        },
        12 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x08023E6F)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 13;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x08023E8B)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 16;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x08023EA7)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 19;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Propagate `delta` (`+1` / `0xFF`) across Manhattan diamond centered at `(cx, cy)` radius `radius` into fog layer `dst_buf` (`0x0801E948`).
pub fn addVisionDiamondToFogLayerNative(cx: i16, cy: i16, radius: i16, dst_buf: u32, delta: u8, army_id: u8) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    if (radius == 0) {
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, cy))))));
        const cell: u32 = @bitCast(row_off +% @as(i32, cx));
        mem.writeU8(dst_buf +% cell, mem.readU8(dst_buf +% cell) +% delta);
        return;
    }

    const y_start: i16 = cy -% radius;
    const y_end: i32 = @as(i32, cy) + @as(i32, radius);
    if (@as(i32, y_start) > y_end) return;

    const width: i16 = @bitCast(mem.readU16(ws));
    const height: i16 = @bitCast(mem.readU16(ws +% 2));

    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(ent +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
    const pwr: u32 = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
    const co_pierce = mem.readU8(types.addr.co_data_table +% co_off +% pwr *% types.CoPower.power_active_stride +% types.CoPower.pierce_hiding_off) != 0;
    const unit_list = mem.unitListBase();

    var y: i16 = y_start;
    var dy: i16 = -%radius;
    while (@as(i32, y) <= y_end) : ({
        y +%= 1;
        dy +%= 1;
    }) {
        if (y < 0 or y >= height) continue;
        const abs_dy: i32 = if (dy < 0) -@as(i32, dy) else @as(i32, dy);
        const x_start: i16 = @truncate(@as(i32, cx) - @as(i32, radius) + abs_dy);
        const x_end: i32 = @as(i32, cx) + @as(i32, radius) - abs_dy;
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, y))))));

        var x: i16 = x_start;
        while (@as(i32, x) <= x_end) : (x +%= 1) {
            if (x < 0 or x >= width) continue;
            const cell: u32 = @bitCast(row_off +% @as(i32, x));
            var reveal = co_pierce;
            if (!reveal) {
                const dx_abs: i32 = @intCast(@abs(@as(i32, x) - @as(i32, cx)));
                if (dx_abs + abs_dy <= 1) {
                    reveal = true;
                } else {
                    const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell) & 0x1F;
                    if (!types.isFogHidingTerrain(terrain)) {
                        reveal = true;
                    } else {
                        const occ = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell);
                        if (occ != 0 and types.isAirUnitType(mem.readU8(mem.unitRecordAddr(unit_list, occ)))) {
                            reveal = true;
                        }
                    }
                }
            }
            if (reveal) {
                mem.writeU8(dst_buf +% cell, mem.readU8(dst_buf +% cell) +% delta);
            }
        }
    }
}


/// Propagate vision diamond `(r0, r1, r2)` into fog buffer `r3` with stack args `delta=[sp]`, `army=[sp+4]` (`0x0801E948`).
pub fn addVisionDiamondToFogLayer() callconv(.c) void {
    if (!abi.enter(0x0801E948)) return;
    if (comptime hal.config.is_native) {
        const delta: u8 = @truncate(mem.readU32(rt.r[13]));
        const army_id: u8 = @truncate(mem.readU32(rt.r[13] +% 4));
        addVisionDiamondToFogLayerNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            rt.r[3],
            delta,
            army_id,
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(28);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x20;
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x40);
            rt.r[4] = abi.read32(rt.r[13] +% 0x44);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[0], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[7], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[7], 16));
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0801E9A0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[2] = abi.read32(0x0801E9A4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801EA10);
            rt.r[9] = rt.r[0];
            abi.write32(rt.r[13] +% 0x18, rt.r[7]);
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x20;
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
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[6]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[5] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.r[5] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.r[12] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            continue :blk 6;
        },
        13 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 15;
        },
        15 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 16));
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[5] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[7], 16));
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 15;
        },
        22 => {
            abi.fetches(15);
            rt.r[3] = abi.read32(0x0801EA4C);
            rt.r[0] = abi.read32(0x0801EA50);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[7] << 7);
            rt.r[7] = abi.read32(0x0801EA54);
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 25;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(16);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 15));
            rt.r[2] = abi.read32(0x0801EB58);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        28 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            continue :blk 29;
        },
        29 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 16));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(3);
            continue :blk 27;
        },
        33 => {
            abi.fetches(19);
            rt.r[0] = rt.r[9];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 15));
            rt.r[2] = abi.read32(0x0801EB58);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read32(0x0801EB5C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x13, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0801EB60);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(15);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[7] = abi.read32(0x0801EB64);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 27;
        },
        else => unreachable,
    }
}


/// Apply vision diamond for `army_id` according to its `flags_1c` viewer mask (`1=primary, 2=secondary, 3=both`) (`0x0801EB68`).
pub fn applyArmyVisionDiamondNative(cx: i16, cy: i16, radius: i16, army_id: i16, delta: u8) void {
    const uarmy: u16 = @bitCast(army_id);
    const mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), uarmy) +% @offsetOf(types.UnitEntity, "flags_1c"));
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const p_buf = types.MapWorkspace.fogLayerAddr(ws, mem.readU16(types.addr.fog_layer_primary_idx));
    const s_buf = types.MapWorkspace.fogLayerAddr(ws, mem.readU16(types.addr.fog_layer_secondary_idx));
    const army_u8: u8 = @truncate(uarmy);
    if (mask == 1) {
        addVisionDiamondToFogLayerNative(cx, cy, radius, p_buf, delta, army_u8);
    } else if (mask == 2) {
        addVisionDiamondToFogLayerNative(cx, cy, radius, s_buf, delta, army_u8);
    } else if (mask == 3) {
        addVisionDiamondToFogLayerNative(cx, cy, radius, p_buf, delta, army_u8);
        addVisionDiamondToFogLayerNative(cx, cy, radius, s_buf, delta, army_u8);
    }
}


/// Apply army vision diamond `(r0, r1, r2, r3)` with stack arg `delta=[sp]` (`0x0801EB68`).
pub fn applyArmyVisionDiamond() callconv(.c) void {
    if (!abi.enter(0x0801EB68)) return;
    if (comptime hal.config.is_native) {
        const delta: u8 = @truncate(mem.readU32(rt.r[13]));
        applyArmyVisionDiamondNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
            delta,
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(31);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[4] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.r[9] = rt.r[4];
            abi.setRegNz(&rt.r[0], rt.r[3] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[0] = abi.read32(0x0801EBB0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(31);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(0x0801EBF0);
            rt.r[3] = abi.read32(0x0801EBF4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0801EBF8);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(addVisionDiamondToFogLayer, 0x0801EBEF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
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
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(31);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(0x0801EC80);
            rt.r[3] = abi.read32(0x0801EC8C);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0801EC88);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(addVisionDiamondToFogLayer, 0x0801EC71)) return;
            continue :blk 5;
        },
        8 => {
            abi.fetches(3);
            continue :blk 5;
        },
        9 => {
            abi.fetches(31);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(0x0801EC80);
            rt.r[3] = abi.read32(0x0801EC84);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0801EC88);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(addVisionDiamondToFogLayer, 0x0801EC37)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Apply or remove (`delta`) unit `unit_idx`'s vision diamond including mountain bonus, CO vision mod, and rain penalty (`0x0801EC90`).
pub fn applyUnitVisionNative(unit_idx: u8, delta: u8) void {
    const unit_list = mem.unitListBase();
    const uptr = mem.unitRecordAddr(unit_list, unit_idx);
    const utype = mem.readU8(uptr);
    if (utype == 0) return;
    if ((mem.readU8(uptr +% 1) & 0x06) == 0x02) return;

    const tx = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
    var mtn_bonus: i32 = 0;
    if (utype <= 2) {
        const ws = mem.readU32(types.addr.camera_state_ptr);
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
        const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% tx) & 0x1F;
        if (terrain == types.terrain_id_mountain) mtn_bonus = 3;
    }

    const army_slot: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(uptr -% unit_list));
    const mod_ptr = co.unitModifierPtrNative(army_slot, utype);
    const v_mod: i32 = @as(i8, @bitCast(mem.readU8(mod_ptr +% types.CoPower.mod_vision_bonus_off)));
    const base_v: i32 = @as(i32, mem.readU8(types.UnitStats.entryAddr(utype) +% types.UnitStats.base_vision_off)) + v_mod;
    const weather = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    const radius: i32 = if (weather == 2)
        (if (base_v == 1) mtn_bonus + 1 else base_v + mtn_bonus - 1)
    else
        (if (base_v == 0) mtn_bonus + 1 else base_v + mtn_bonus);
    const army_id: i16 = @intCast((@as(u32, unit_idx) >> 6) + 1);
    applyArmyVisionDiamondNative(@intCast(tx), @intCast(ty), @truncate(radius), army_id, delta);
}


/// Apply or remove vision diamond for unit `u8(r0)` with delta `u8(r1)` (`0x0801EC90`).
pub fn applyUnitVision() callconv(.c) void {
    if (!abi.enter(0x0801EC90)) return;
    if (comptime hal.config.is_native) {
        applyUnitVisionNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[2] = abi.read32(0x0801ED58);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[2] = abi.read8(rt.r[7] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[4] = abi.read8(rt.r[7] +% 0x3);
            rt.r[3] = abi.read8(rt.r[7] +% 0x2);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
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
        6 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0801ED5C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[6] = abi.read32(0x0801ED60);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read32(0x0801ED64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(44);
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            rt.r[12] = rt.r[5];
            rt.r[6] = abi.read32(0x0801ED68);
            rt.r[3] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xE);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0801ED6C);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[5], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x0801ED58);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[4] = abi.read32(0x0801ED70);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(0x0801ED74);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[2], true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(16);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[6] = rt.r[9];
            rt.cpuAdd(&rt.r[5], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            continue :blk 16;
        },
        15 => {
            abi.fetches(36);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x0801EDF8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0xE);
            rt.r[5] = abi.read32(0x0801EDFC);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x0801EE00);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0801EE04);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.r[2] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 19;
        },
        17 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 20;
        },
        19 => {
            abi.fetches(13);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[0] >> 6);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(applyArmyVisionDiamond, 0x0801EE51)) return;
            continue :blk 5;
        },
        20 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            continue :blk 19;
        },
        22 => {
            abi.fetches(5);
            rt.r[6] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[6], true);
            continue :blk 19;
        },
        else => unreachable,
    }
}


/// Add vision for all alive units (`0..=50`) and owned properties of `army_id` (`0x0801EE60`).
pub fn rebuildArmyFogVisionNative(army_id: u16) void {
    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "controller_type")) == 0) return;
    if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "flags_1c")) == 0) return;

    const unit_base = mem.readU8(types.addr.army_unit_base_idx_table +% @as(u32, army_id) *% 2);
    var i: u32 = 0;
    while (i <= 50) : (i += 1) {
        applyUnitVisionNative(@truncate(unit_base +% i), 1);
    }

    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i16 = @bitCast(mem.readU16(ws));
    const height: i16 = @bitCast(mem.readU16(ws +% 2));
    const owner_bits: i32 = @as(i16, @bitCast(mem.readU16(types.addr.army_tile_owner_mask_table +% @as(u32, army_id) *% 2)));
    var y: i16 = 0;
    while (y < height) : (y +%= 1) {
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, y))))));
        var x: i16 = 0;
        while (x < width) : (x +%= 1) {
            const cell: u32 = @bitCast(row_off +% @as(i32, x));
            if (@as(i32, mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell) & 0xE0) == owner_bits) {
                applyArmyVisionDiamondNative(x, y, 0, @bitCast(army_id), 1);
            }
        }
    }
}


/// Rebuild fog vision for army `u16(r0)` (`0x0801EE60`).
pub fn rebuildArmyFogVision() callconv(.c) void {
    if (!abi.enter(0x0801EE60)) return;
    if (comptime hal.config.is_native) {
        rebuildArmyFogVisionNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x0801EF48);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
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
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[6], rt.r[2] << 1);
            rt.r[0] = abi.read32(0x0801EF4C);
            rt.cpuAdd(&rt.r[5], rt.r[6], rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(applyUnitVision, 0x0801EEA1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0801EF50);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0801EF54);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[10] = rt.r[6];
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x0801EF50);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[9] = rt.r[2];
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[7], rt.r[3] << 16);
            continue :blk 11;
        },
        10 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0801EF50);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 1;
        },
        11 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x0801EF58);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[2] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read32(0x0801EF5C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xE0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[7], 16));
            if (!abi.call(applyArmyVisionDiamond, 0x0801EF13)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        else => unreachable,
    }
}


/// Reset primary & secondary fog visibility layers and rebuild vision for armies 1..4 when Fog of War is enabled (`0x0801EF60`).
pub fn rebuildAllFogLayersNative() void {
    const fog_on = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off);
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const p_buf = types.MapWorkspace.fogLayerAddr(ws, mem.readU16(types.addr.fog_layer_primary_idx));
    const s_buf = types.MapWorkspace.fogLayerAddr(ws, mem.readU16(types.addr.fog_layer_secondary_idx));
    const active = mem.readU16(types.addr.active_cursor_state);
    if (fog_on != 0 and mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active) +% @offsetOf(types.UnitEntity, "controller_type")) == 2) {
        initFogVisibilityLayerNative(p_buf);
    } else {
        pathfinding.fillMapByteLayerNative(p_buf, 1 -% fog_on);
    }
    pathfinding.fillMapByteLayerNative(s_buf, 1 -% fog_on);
    if (fog_on != 0) {
        rebuildArmyFogVisionNative(1);
        rebuildArmyFogVisionNative(2);
        rebuildArmyFogVisionNative(3);
        rebuildArmyFogVisionNative(4);
    }
}


/// Reset & rebuild primary and secondary fog visibility layers (`0x0801EF60`).
pub fn rebuildAllFogLayers() callconv(.c) void {
    if (!abi.enter(0x0801EF60)) return;
    if (comptime hal.config.is_native) {
        rebuildAllFogLayersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0801EF9C);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x0801F020);
            rt.r[0] = abi.read32(0x0801F024);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(0x0801F028);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x0801F02C);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read8(rt.r[2] +% 0xD);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!abi.call(pathfinding.fillMapByteLayer, 0x0801EFD9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0801EFA0);
            rt.r[0] = abi.read32(0x0801EFA4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x0801F020);
            rt.r[0] = abi.read32(0x0801F030);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(0x0801F028);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(0x0801F02C);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0xD);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!abi.call(pathfinding.fillMapByteLayer, 0x0801EFFD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x0801EFA8);
            rt.r[0] = abi.read32(0x0801EFAC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(0x0801EFB0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(initFogVisibilityLayer, 0x0801EF9B)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        7 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(rebuildArmyFogVision, 0x0801F009)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(rebuildArmyFogVision, 0x0801F00F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(rebuildArmyFogVision, 0x0801F015)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(rebuildArmyFogVision, 0x0801F01B)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}


/// Return `1` if cargo of unit type `cargo_unit_type` can unload onto `(x, y)` (`0x080255EC`).
pub fn canUnloadCargoAtTileNative(x: i16, y: i16, cargo_unit_type: u32) u8 {
    if (x < 0 or y < 0) return 0;
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const map_w: i32 = @intCast(mem.readU16(ws +% 0));
    const map_h: i32 = @intCast(mem.readU16(ws +% 2));
    if (x >= map_w or y >= map_h) return 0;
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return 0;
    const terrain_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
    const move_cost: i8 = @bitCast(mem.readU8(
        types.addr.unit_stats_table +% cargo_unit_type *% types.unit_stats_stride +%
            types.UnitStats.terrain_move_cost_off +% terrain_id,
    ));
    return if (move_cost >= 0) 1 else 0;
}


/// Return `1` if cargo unit type `r2` can disembark onto `(i16(r0), i16(r1))` (`0x080255EC`).
pub fn canUnloadCargoAtTile() callconv(.c) void {
    if (!abi.enter(0x080255EC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canUnloadCargoAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
        );
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const res = canUnloadCargoAtTileNative(x, y, rt.r[2]);
    if (x >= 0) {
        abi.fetches(6);
        if (y >= 0) {
            abi.fetches(7);
            const ws = mem.readU32(types.addr.camera_state_ptr);
            if (x < @as(i32, mem.readU16(ws))) {
                abi.fetches(5);
                if (y < @as(i32, mem.readU16(ws +% 2))) {
                    abi.fetches(14);
                    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
                    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) == 0) {
                        abi.fetches(19);
                    }
                }
            }
        }
    }
    abi.fetches(if (res != 0) @as(u32, 4) else 3);
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}


/// Return 4-bit adjacent unload mask (`0x1`=up, `0x2`=down, `0x4`=left, `0x8`=right) around `(x, y)` (`0x0802566C`).
pub fn getCargoUnloadDirectionMaskNative(x: i16, y: i16, cargo_unit_idx: u32) u8 {
    if (cargo_unit_idx == 0) return 0;
    const cargo_ptr = mem.readU32(types.addr.unit_list_ptr) +% cargo_unit_idx *% @as(u32, types.unit_record_stride);
    const cargo_type = mem.readU8(cargo_ptr);
    var mask: u8 = 0;
    if (canUnloadCargoAtTileNative(x -% 1, y, cargo_type) == 1) mask |= 0x4;
    if (canUnloadCargoAtTileNative(x +% 1, y, cargo_type) == 1) mask |= 0x8;
    if (canUnloadCargoAtTileNative(x, y -% 1, cargo_type) == 1) mask |= 0x1;
    if (canUnloadCargoAtTileNative(x, y +% 1, cargo_type) == 1) mask |= 0x2;
    return mask;
}


/// Return 4-bit adjacent unload direction bitmask in `r0` for `(i16(r0), i16(r1), cargo_idx=r2)` (`0x0802566C`).
pub fn getCargoUnloadDirectionMask() callconv(.c) void {
    if (!abi.enter(0x0802566C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getCargoUnloadDirectionMaskNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
        );
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const cargo_idx = rt.r[2];
    var mask: u32 = 0;
    if (cargo_idx == 0) {
        abi.fetches(4);
    } else {
        abi.fetches(18);
        const cargo_ptr = mem.readU32(types.addr.unit_list_ptr) +% cargo_idx *% @as(u32, types.unit_record_stride);
        const cargo_type = mem.readU8(cargo_ptr);

        rt.r[0] = @bitCast(@as(i32, x -% 1));
        rt.r[1] = @bitCast(@as(i32, y));
        rt.r[2] = cargo_type;
        if (!abi.call(canUnloadCargoAtTile, 0x080256A1)) return;
        abi.fetches(6);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            abi.fetches(3);
            mask = 0x4;
        }

        abi.fetches(9);
        rt.r[0] = @bitCast(@as(i32, x +% 1));
        rt.r[1] = @bitCast(@as(i32, y));
        rt.r[2] = cargo_type;
        if (!abi.call(canUnloadCargoAtTile, 0x080256B9)) return;
        abi.fetches(6);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            abi.fetches(4);
            mask |= 0x8;
        }

        abi.fetches(12);
        rt.r[0] = @bitCast(@as(i32, x));
        rt.r[1] = @bitCast(@as(i32, y -% 1));
        rt.r[2] = cargo_type;
        if (!abi.call(canUnloadCargoAtTile, 0x080256D9)) return;
        abi.fetches(6);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            abi.fetches(4);
            mask |= 0x1;
        }

        abi.fetches(10);
        rt.r[0] = @bitCast(@as(i32, x));
        rt.r[1] = @bitCast(@as(i32, y +% 1));
        rt.r[2] = cargo_type;
        if (!abi.call(canUnloadCargoAtTile, 0x080256F5)) return;
        abi.fetches(6);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            abi.fetches(6);
            mask = (mask | 0x2) & 0xFF;
        }
        abi.fetches(3);
    }
    abi.setRegNz(&rt.r[0], mask);
    abi.fetches(7);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}


/// Return `1` if `transport_ptr` at `(x, y)` can unload either cargo slot (`0x08025944`).
pub fn canTransportUnloadAnyCargoNative(transport_ptr: u32, x: i16, y: i16) u8 {
    if (!shared.canTransportUnloadTerrainOk(transport_ptr, x, y)) return 0;
    if (getCargoUnloadDirectionMaskNative(x, y, mem.readU8(transport_ptr +% 7)) != 0) return 1;
    if (getCargoUnloadDirectionMaskNative(x, y, mem.readU8(transport_ptr +% 8)) != 0) return 1;
    return 0;
}


/// Return `1` if transport `r0` at `(i16(r1), i16(r2))` can unload any carried unit (`0x08025944`).
pub fn canTransportUnloadAnyCargo() callconv(.c) void {
    if (!abi.enter(0x08025944)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canTransportUnloadAnyCargoNative(
            rt.r[0],
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    shared.canTransportUnloadAbi(.any);
}


/// Return `1` if `transport_ptr` at `(x, y)` can unload cargo slot 0 (`0x080259C4`).
pub fn canTransportUnloadSlot0Native(transport_ptr: u32, x: i16, y: i16) u8 {
    if (!shared.canTransportUnloadTerrainOk(transport_ptr, x, y)) return 0;
    return if (getCargoUnloadDirectionMaskNative(x, y, mem.readU8(transport_ptr +% 7)) != 0) 1 else 0;
}


/// Return `1` if transport `r0` at `(i16(r1), i16(r2))` can unload cargo slot 0 (`0x080259C4`).
pub fn canTransportUnloadSlot0() callconv(.c) void {
    if (!abi.enter(0x080259C4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canTransportUnloadSlot0Native(
            rt.r[0],
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    shared.canTransportUnloadAbi(.slot0);
}


/// Return `1` if `transport_ptr` at `(x, y)` can unload cargo slot 1 (`0x08025A34`).
pub fn canTransportUnloadSlot1Native(transport_ptr: u32, x: i16, y: i16) u8 {
    if (!shared.canTransportUnloadTerrainOk(transport_ptr, x, y)) return 0;
    return if (getCargoUnloadDirectionMaskNative(x, y, mem.readU8(transport_ptr +% 8)) != 0) 1 else 0;
}


/// Return `1` if transport `r0` at `(i16(r1), i16(r2))` can unload cargo slot 1 (`0x08025A34`).
pub fn canTransportUnloadSlot1() callconv(.c) void {
    if (!abi.enter(0x08025A34)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canTransportUnloadSlot1Native(
            rt.r[0],
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    shared.canTransportUnloadAbi(.slot1);
}


/// Return `1` if `active_unit` can load onto an allied transport at `(x, y)` (`0x08025AA4`).
pub fn canActiveUnitLoadAtTileNative(x: i16, y: i16) u8 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const occ_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    if (occ_idx == 0) return 0;
    const sel_idx: i16 = @intCast(mem.readU8(types.addr.selected_unit_idx));
    if (!unit.records.areUnitsSameTeamNative(occ_idx, sel_idx)) return 0;
    const transport_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, occ_idx) *% @as(u32, types.unit_record_stride);
    const cargo_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    if (!unit.records.canTransportCarryTypeNative(transport_ptr, cargo_type)) return 0;
    return if (shared.canTransportUnloadTerrainOk(transport_ptr, x, y)) 1 else 0;
}


/// Return `1` if `active_unit` can load onto the transport at `(i16(r0), i16(r1))` (`0x08025AA4`).
pub fn canActiveUnitLoadAtTile() callconv(.c) void {
    if (!abi.enter(0x08025AA4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canActiveUnitLoadAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    abi.fetches(32);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r10 = rt.r[10];
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const occ_addr = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell);
    const occ_idx = mem.readU8(occ_addr);
    var res: u32 = 0;
    if (occ_idx == 0) {
        abi.fetches(3);
        rt.r[2] = occ_addr;
    } else {
        abi.fetches(7);
        rt.r[0] = occ_idx;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        if (!abi.call(unit.records.areUnitsSameTeam, 0x08025AEB)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) == 0) {
            abi.fetches(3);
        } else {
            abi.fetches(9);
            const transport_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, occ_idx) *% @as(u32, types.unit_record_stride);
            rt.r[0] = transport_ptr;
            rt.r[1] = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
            if (!abi.call(unit.records.canTransportCarryType, 0x08025AFF)) return;
            abi.fetches(5);
            if (@as(u8, @truncate(rt.r[0])) == 0) {
                abi.fetches(3);
            } else {
                abi.fetches(28);
                const terr_chk = shared.canTransportUnloadTerrainOkWithAddr(transport_ptr, x, y);
                rt.r[2] = terr_chk.tbl_entry_addr;
                if (terr_chk.ok) {
                    abi.fetches(4);
                    res = 1;
                } else {
                    abi.fetches(3);
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(9);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}


/// Return `1` if tile `(x, y)` is a capturable property not already owned by an allied army (`0x08025B68`).
pub fn canActiveUnitCaptureTileNative(x: i16, y: i16) u8 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    const sel_idx: u16 = mem.readU8(types.addr.selected_unit_idx);
    if (unit.records.isUnitAlliedWithTileOwnerNative(sel_idx, tile_byte)) return 0;
    return switch (tile_byte & 0x1F) {
        0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12 => 1,
        else => 0,
    };
}


/// Return `1` if `(i16(r0), i16(r1))` is a capturable non-allied property tile (`0x08025B68`).
pub fn canActiveUnitCaptureTile() callconv(.c) void {
    if (!abi.enter(0x08025B68)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canActiveUnitCaptureTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    abi.fetches(23);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    rt.r[0] = mem.readU8(types.addr.selected_unit_idx);
    rt.r[1] = tile_byte;
    if (!abi.call(unit.records.isUnitAlliedWithTileOwner, 0x08025B93)) return;
    abi.fetches(6);
    var res: u32 = 0;
    if (@as(u8, @truncate(rt.r[0])) == 1) {
        abi.fetches(3);
    } else {
        abi.fetches(17);
        rt.r[2] = types.MapWorkspace.row_table_off;
        const tid = tile_byte & 0x1F;
        if (tid < 0x6 or tid > 0x12) {
            abi.fetches(3);
        } else {
            abi.fetches(7);
            res = switch (tid) {
                0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12 => 1,
                else => 0,
            };
            abi.fetches(if (res != 0) @as(u32, 4) else 3);
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturnR1();
}


/// Return `1` if tile `(x, y)` is a Base (`0x0A`), Airport (`0x0B`), or Port (`0x0E`) owned by the active army (`0x08025C18`).
pub fn isOwnedProductionFacilityAtTileNative(x: i16, y: i16) u8 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    return shared.isOwnedProductionFacilityTile(tile_byte);
}


/// Return `1` if `(i16(r0), i16(r1))` is an active-army Base, Airport, or Port (`0x08025C18`).
pub fn isOwnedProductionFacilityAtTile() callconv(.c) void {
    if (!abi.enter(0x08025C18)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isOwnedProductionFacilityAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    abi.fetches(24);
    abi.pushLr();
    abi.pushReg(4);
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% @as(u32, @intCast(x))));
    rt.r[2] = row;
    rt.r[3] = tile_byte;
    const res = shared.isOwnedProductionFacilityTile(tile_byte);
    abi.fetches(if (res != 0) @as(u32, 10) else 6);
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}


/// Copy the `1024`-byte default terrain LUT from ROM into `*(addr.terrain_tile_lut_ptr)` (`0x0801F114`).
pub fn initDefaultTerrainLookupTableNative() void {
    const dst = mem.readU32(types.addr.terrain_tile_lut_ptr);
    var i: u32 = 0;
    while (i < 0x400) : (i += 1) {
        mem.writeU8(dst +% i, mem.readU8(types.addr.default_terrain_lut_rom +% i));
    }
}


/// Copy `1024`-byte default terrain LUT from ROM (`0x0801F114`).
pub fn initDefaultTerrainLookupTable() callconv(.c) void {
    if (!abi.enter(0x0801F114)) return;
    if (comptime hal.config.is_native) {
        initDefaultTerrainLookupTableNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0801F134);
            rt.r[0] = abi.read32(0x0801F138);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x0801F13C);
            continue :blk 1;
        },1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Load custom design map `map_id` into `MapWorkspace` and translate terrain tiles (`0x0801F28C`).
pub fn loadCustomMapLayoutNative(map_id: u16) void {
    const ws0 = mem.cameraStateAddr();
    rt.r[0] = @as(u8, @truncate(map_id +% 0x5C));
    rt.r[1] = ws0 +% types.map_meta_4722_off;
    _ = shared.callAbiPreservingLr(campaign.scoring.campaignWarRoomSlotUpdateCommitAbi, 0x0801F2AB);

    const ws = mem.cameraStateAddr();
    var off: u32 = 0x04;
    while (off <= 0x10) : (off += 2) {
        mem.writeU16(ws +% off, 0);
    }
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws +% 2)));
    const lut_base = mem.readU32(types.addr.terrain_tile_lut_ptr);
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const ws_cur = mem.cameraStateAddr();
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(y)));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const cell = row_off +% @as(u32, @intCast(x));
            const terrain = mem.readU16(types.MapWorkspace.tileAddrU16(ws_cur, types.MapWorkspace.terrain_layer_off, cell));
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_cur, types.MapWorkspace.fog_overlay_layer_off, cell), mem.readU8(lut_base +% terrain));
        }
    }
}


/// Load custom map layout for `u16(r0)` (`0x0801F28C`).
pub fn loadCustomMapLayout() callconv(.c) void {
    if (!abi.enter(0x0801F28C)) return;
    if (comptime hal.config.is_native) {
        loadCustomMapLayoutNative(@truncate(rt.r[0]));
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
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[4] = abi.read32(0x0801F334);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0801F338);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!abi.call(campaign.scoring.campaignWarRoomSlotUpdateCommitAbi, 0x0801F2AB)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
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
        },3 => {
            abi.fetches(5);
            rt.r[9] = rt.r[4];
            rt.r[7] = abi.read32(0x0801F33C);
            rt.r[10] = rt.r[7];
            continue :blk 4;
        },4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x1, true);
            rt.r[12] = rt.r[7];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x0801F334);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[6] = rt.r[10];
            rt.r[0] = abi.read32(0x0801F340);
            rt.r[8] = rt.r[0];
            continue :blk 7;
        },6 => {
            abi.fetches(8);
            rt.r[2] = rt.r[12];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },7 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.r[7] = abi.read32(0x0801F344);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x0801F348);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            continue :blk 8;
        },8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}


/// Load standard or custom map `map_id` into `MapWorkspace` (`0x0801F17C`).
pub fn loadMapLayoutNative(map_id: u16) void {
    if ((@as(u32, map_id) -% 0xA4) <= 0xB) {
        loadCustomMapLayoutNative(map_id);
        return;
    }
    facade.cursor_fog.openTileInfoScreenOrMapTilesNative(map_id);

    const ws = mem.cameraStateAddr();
    const info_ptr = mem.readU32(types.addr.tile_info_proc_ptr);
    mem.writeU16(ws +% 0, mem.readU16(info_ptr +% 0));
    mem.writeU16(ws +% 2, mem.readU16(info_ptr +% 2));
    var off: u32 = 0x04;
    while (off <= 0x10) : (off += 2) {
        mem.writeU16(ws +% off, 0);
    }

    rt.r[1] = facade.cursor_fog.getTileInfoParamWordNative(map_id);
    rt.r[0] = ws +% types.map_meta_4722_off;
    _ = shared.callAbiPreservingLr(campaign.scoring.campaignMapWorkspaceResetAbi, 0x0801F1D5);

    mem.writeU8(mem.cameraStateAddr() +% types.map_meta_473b_off, facade.cursor_fog.getTileInfoCategoryByteNative(map_id));

    buildMapRowOffsetTableNative();

    const ws_after = mem.cameraStateAddr();
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws_after)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws_after +% 2)));
    const lut_base = mem.readU32(types.addr.terrain_tile_lut_ptr);
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const ws_cur = mem.cameraStateAddr();
        const src_ptr = mem.readU32(types.addr.tile_info_proc_ptr);
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(y)));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const cell = row_off +% @as(u32, @intCast(x));
            const tile = mem.readU16(src_ptr +% (cell << 1) +% 4);
            mem.writeU16(types.MapWorkspace.tileAddrU16(ws_cur, types.MapWorkspace.terrain_layer_off, cell), tile);
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_cur, types.MapWorkspace.fog_overlay_layer_off, cell), mem.readU8(lut_base +% tile));
        }
    }

    _ = shared.callAbiPreservingLr(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x0801F25D);
}


/// Load standard or custom map layout for `u16(r0)` (`0x0801F17C`).
pub fn loadMapLayout() callconv(.c) void {
    if (!abi.enter(0x0801F17C)) return;
    if (comptime hal.config.is_native) {
        loadMapLayoutNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA4, true);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(facade.cursor_fog.openTileInfoScreenOrMapTiles, 0x0801F1A3)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(loadCustomMapLayout, 0x0801F197)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(23);
            rt.r[6] = abi.read32(0x0801F26C);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.r[7] = abi.read32(0x0801F270);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[1]));
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0x6, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801F274);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(facade.cursor_fog.getTileInfoParamWord, 0x0801F1CD)) return;
            continue :blk 5;
        },4 => {
            abi.fetches(3);
            continue :blk 6;
        },5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceResetAbi, 0x0801F1D5)) return;
            continue :blk 7;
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
        },7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(facade.cursor_fog.getTileInfoCategoryByte, 0x0801F1DB)) return;
            continue :blk 8;
        },8 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read32(0x0801F278);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(buildMapRowOffsetTable, 0x0801F1E7)) return;
            continue :blk 9;
        },9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },10 => {
            abi.fetches(3);
            rt.r[10] = rt.r[6];
            continue :blk 12;
        },11 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x0801F25D)) return;
            continue :blk 6;
        },12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[9] = rt.r[7];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },13 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0801F26C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(0x0801F270);
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x0801F27C);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            continue :blk 15;
        },14 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },15 => {
            abi.fetches(32);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read32(0x0801F280);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[4], true);
            rt.r[3] +%= rt.r[8];
            rt.r[7] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x4);
            rt.r[7] = abi.read32(0x0801F284);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.r[1] = abi.read32(0x0801F288);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        else => unreachable,
    }
}


/// Count total properties and peak per-army property count (+1) for active `map_id` (`0x0801F34C`).
pub fn countMapFactoriesAndCitiesNative(out_cities: u32, out_factories: u32) void {
    const map_id = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off);
    if (@as(u8, map_id +% 0x5C) <= 0xB) {
        const rec = types.addr.save_records +% (@as(u32, map_id -% 0xA4) << 5);
        mem.writeU8(out_factories, mem.readU8(rec +% 0x1B));
        mem.writeU8(out_cities, mem.readU8(rec +% 0x1C));
        return;
    }

    loadMapLayoutNative(map_id);
    var counts = [_]u8{ 0, 0, 0, 0, 0, 0 };
    const ws = mem.cameraStateAddr();
    const height = mem.readU16(ws +% 2);
    const width = mem.readU16(ws);
    var y: u8 = 0;
    while (y < height) : (y +%= 1) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
        var x: u8 = 0;
        while (x < width) : (x +%= 1) {
            const cell: u32 = @as(u32, row_off) +% x;
            const tile = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
            switch (tile & 0x1F) {
                0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12 => {
                    counts[5] +%= 1;
                    counts[tile >> 5] +%= 1;
                },
                else => {},
            }
        }
    }
    counts[0] = 0;
    for (counts[0..5]) |c| {
        if (c > counts[0]) counts[0] = c;
    }
    mem.writeU8(out_factories, counts[5]);
    mem.writeU8(out_cities, counts[0] +% 1);
}


/// Count map property totals into `*(u8*)r0` and `*(u8*)r1` (`0x0801F34C`).
pub fn countMapFactoriesAndCities() callconv(.c) void {
    if (!abi.enter(0x0801F34C)) return;
    if (comptime hal.config.is_native) {
        countMapFactoriesAndCitiesNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[2] = abi.read32(0x0801F384);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            if (!abi.call(loadMapLayout, 0x0801F393)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0801F388);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[3] = rt.r[9];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 5;
        },4 => {
            abi.fetches(11);
            rt.r[7] = rt.r[8];
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },5 => {
            abi.fetches(10);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0801F3B0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 7;
        },7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 8;
        },8 => {
            abi.fetches(6);
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 10;
        },9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            continue :blk 11;
        },10 => {
            abi.fetches(8);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 14;
            }
            continue :blk 15;
        },12 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 16;
        },14 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[7] = abi.read32(0x0801F3E8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[7] = abi.read32(0x0801F3EC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 7;
        },16 => {
            abi.fetches(9);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.r[3] = rt.r[9];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 4;
        },17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0801F3F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0801F428 => continue :blk 19,
                0x0801F450 => continue :blk 18,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 11;
        },19 => {
            abi.fetches(22);
            rt.r[1] = rt.r[13];
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read32(0x0801F4B0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read32(0x0801F4B4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 5);
            rt.r[0] +%= rt.r[13];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 18;
        },
        else => unreachable,
    }
}


/// Rebuild AI zone property list (`ai_zone_table_ptr`), `ai_zone_layer`, entity `+0x10`, and `map_effect_overlay_list` (`0x0801F4B8`).
pub fn rebuildMapPropertyListsNative() void {
    const ws0 = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws0 +% types.MapWorkspace.ai_zone_layer_off);
    fillReachabilityGridNative(0xFF);

    const entity_base = mem.entityTableBase();
    var slot: u32 = 0;
    while (slot < 4) : (slot += 1) {
        mem.writeU8(mem.entitySlotAddr(entity_base, slot) +% types.UnitEntity.zone_prop_count_10_off, 0);
    }

    const ws_head = mem.cameraStateAddr();
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws_head)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws_head +% 2)));
    const zone_tbl = mem.readU32(types.addr.ai_zone_table_ptr);

    var zone_count: u32 = 0;
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const ws = mem.cameraStateAddr();
            const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))));
            const cell: u32 = @bitCast(row_off +% x);
            const tile = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
            const tid = tile & 0x1F;
            switch (tid) {
                0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12 => {
                    const ent = mem.entitySlotAddr(entity_base, tile >> 5);
                    mem.writeU8(ent +% types.UnitEntity.zone_prop_count_10_off, mem.readU8(ent +% types.UnitEntity.zone_prop_count_10_off) +% 1);
                    mem.writeU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_zone_layer_off, cell), @truncate(zone_count));
                    const entry = zone_tbl +% (zone_count << 3);
                    mem.writeU8(entry +% 0, tid);
                    mem.writeU8(entry +% 1, @truncate(@as(u32, @bitCast(x))));
                    mem.writeU8(entry +% 2, @truncate(@as(u32, @bitCast(y))));
                    mem.writeU8(entry +% 3, 0);
                    zone_count +%= 1;
                },
                else => {},
            }
        }
    }

    mem.writeU8(zone_tbl +% (zone_count << 3), 0xFF);
    mem.writeU8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off, 1);

    var overlay_count: u32 = 0;
    var ry: i32 = height - 1;
    while (ry >= 0) : (ry -= 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const ws = mem.cameraStateAddr();
            const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(ry)))));
            const cell: u32 = @bitCast(row_off +% x);
            const tile = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
            const tid = tile & 0x1F;
            const is_prop = switch (tid) {
                0x0A, 0x0B, 0x0E => blk: {
                    mem.writeU8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off, 0);
                    break :blk true;
                },
                0x06, 0x08, 0x11, 0x12 => true,
                else => false,
            };
            if (is_prop) {
                const entry = types.addr.map_effect_overlay_list +% (overlay_count << 2);
                mem.writeU8(entry +% 0, tile);
                mem.writeU8(entry +% 1, @truncate(@as(u32, @bitCast(x))));
                mem.writeU8(entry +% 2, @truncate(@as(u32, @bitCast(ry))));
                overlay_count +%= 1;
            }
        }
    }
    mem.writeU8(types.addr.map_effect_overlay_list +% (overlay_count << 2), 0xFF);
}


/// Rebuild AI zone and map-effect property lists (`0x0801F4B8`).
pub fn rebuildMapPropertyLists() callconv(.c) void {
    if (!abi.enter(0x0801F4B8)) return;
    if (comptime hal.config.is_native) {
        rebuildMapPropertyListsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0801F508);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801F50C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0801F4D5)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(fillReachabilityGrid, 0x0801F4DB)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0801F510);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[6], 0x4);
            continue :blk 3;
        },3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[0] +% 0x10, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },4 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[12] = rt.r[2];
            rt.r[1] = abi.read32(0x0801F508);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[1];
            rt.r[3] = abi.read32(0x0801F514);
            rt.r[10] = rt.r[3];
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0801F518);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            continue :blk 5;
        },5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },6 => {
            abi.fetches(20);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x47, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[9] = rt.r[2];
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[12] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },7 => {
            abi.fetches(3);
            continue :blk 10;
        },8 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[3] = abi.read32(0x0801F748);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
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
        },9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[12];
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 11;
        },10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[12];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            continue :blk 12;
        },11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },12 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },13 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[4] = abi.read32(0x0801F6A8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[4] = abi.read32(0x0801F6AC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },14 => {
            abi.fetches(5);
            rt.r[12] = rt.r[3];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },15 => {
            abi.fetches(3);
            continue :blk 19;
        },16 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            rt.r[12] = rt.r[4];
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 5;
        },17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0801F6B0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0801F6F0 => continue :blk 21,
                0x0801F71A => continue :blk 18,
                0x0801F6E8 => continue :blk 20,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 11;
        },19 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0801F558);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[4] = abi.read32(0x0801F55C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 22;
        },20 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x47, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },21 => {
            abi.fetches(23);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0801F748);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[4] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[4] = abi.read32(0x0801F74C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[4] = abi.read32(0x0801F750);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[6]));
            rt.r[0] = rt.r[12];
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[9] +%= rt.r[1];
            continue :blk 18;
        },22 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0801F560);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0801F598 => continue :blk 24,
                0x0801F614 => continue :blk 23,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[3] << 3);
            continue :blk 12;
        },24 => {
            abi.fetches(64);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0801F668);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[5] = abi.read32(0x0801F66C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 5);
            rt.r[4] = abi.read32(0x0801F670);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x10, @truncate(rt.r[1]));
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x0801F674);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = rt.r[9];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = rt.r[10];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[4], true);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[3] = rt.r[12];
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write8(rt.r[2] +% 0x3, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] +%= rt.r[0];
            continue :blk 23;
        },
        else => unreachable,
    }
}


/// Redraw all 16 viewport terrain rows around the current camera and mark BG dirty (`0x0801F75C`).
pub fn redrawFullViewportTerrainNative() void {
    var row: i32 = 0;
    while (row < 16) : (row += 1) {
        const ws = mem.cameraStateAddr();
        const cam_tile_px_x: i32 = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% 4)));
        const cam_tile_x: i32 = mem.readU16(ws +% 0xC);
        const cam_tile_px_y: i32 = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% 6)));
        const cam_tile_y: i32 = mem.readU16(ws +% 0xE);
        facade.cursor_fog.drawOverlayTerrainColStripNative(
            @truncate(@as(u32, @bitCast(cam_tile_px_x -% cam_tile_x))),
            @truncate(@as(u32, @bitCast(row +% cam_tile_px_y -% cam_tile_y))),
            @truncate(@as(u32, @bitCast(cam_tile_px_x))),
            @truncate(@as(u32, @bitCast(row +% cam_tile_px_y))),
        );
    }
    _ = shared.callAbiPreservingLr(proc.bg3OffsetShadowSetAbi, 0x0801F7A5);
}


/// Redraw full viewport terrain tilemap (`0x0801F75C`).
pub fn redrawFullViewportTerrain() callconv(.c) void {
    if (!abi.enter(0x0801F75C)) return;
    if (comptime hal.config.is_native) {
        redrawFullViewportTerrainNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },1 => {
            abi.fetches(28);
            rt.r[0] = abi.read32(0x0801F7AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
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
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(facade.cursor_fog.drawOverlayTerrainColStrip, 0x0801F795)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[5], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0801F7A5)) return;
            continue :blk 4;
        },4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step animated terrain and unit tile frames when pending DMA load `<= 0x1000` (`0x0801F824`).
pub fn tickMapTerrainAndUnitAnimNative() void {
    _ = shared.callAbiPreservingLr(hw.setBgControlShadowAbi, 0x0801F82B);
    const pending: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    if (pending > 0x1000) return;

    const t_cnt = mem.readU32(types.addr.terrain_anim_counter) +% 1;
    mem.writeU32(types.addr.terrain_anim_counter, t_cnt);
    const t_frame = t_cnt % 0x70;
    const t_slot: ?struct { idx: u32, ret: u32 } = switch (t_frame) {
        0 => .{ .idx = 0, .ret = 0x0801F885 },
        14 => .{ .idx = 1, .ret = 0x0801F88D },
        28 => .{ .idx = 2, .ret = 0x0801F895 },
        42 => .{ .idx = 3, .ret = 0x0801F89D },
        56 => .{ .idx = 4, .ret = 0x0801F8A5 },
        70 => .{ .idx = 5, .ret = 0x0801F8AD },
        84 => .{ .idx = 6, .ret = 0x0801F8B5 },
        98 => .{ .idx = 7, .ret = 0x0801F8BD },
        else => null,
    };
    if (t_slot) |s| {
        rt.r[0] = s.idx;
        _ = shared.callAbiPreservingLr(facade.overlay.mapCopy3KbGraphicsChunkAbi, s.ret);
        return;
    }

    const u_cnt = mem.readU32(types.addr.unit_anim_counter) +% 1;
    mem.writeU32(types.addr.unit_anim_counter, u_cnt);
    const u_frame = u_cnt % 0x64;
    const u_slot: ?struct { idx: u32, ret: u32 } = switch (u_frame) {
        0 => .{ .idx = 0, .ret = 0x0801FA4F },
        1 => .{ .idx = 1, .ret = 0x0801FA57 },
        22, 86 => .{ .idx = 2, .ret = 0x0801FA87 },
        23 => .{ .idx = 3, .ret = 0x0801FA5F },
        36, 72 => .{ .idx = 4, .ret = 0x0801FA77 },
        37, 73 => .{ .idx = 5, .ret = 0x0801FA7F },
        50 => .{ .idx = 6, .ret = 0x0801FA67 },
        51 => .{ .idx = 7, .ret = 0x0801FA6F },
        87 => .{ .idx = 3, .ret = 0x0801FA8F },
        else => null,
    };
    if (u_slot) |s| {
        rt.r[0] = s.idx;
        _ = shared.callAbiPreservingLr(unit.overlay.unitMapTilesetBankUploadAbi, s.ret);
    }
}


/// Step animated terrain/unit tile frames (`0x0801F824`).
pub fn tickMapTerrainAndUnitAnim() callconv(.c) void {
    if (!abi.enter(0x0801F824)) return;
    if (comptime hal.config.is_native) {
        tickMapTerrainAndUnitAnimNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(hw.setBgControlShadowAbi, 0x0801F82B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = types.addr.terrain_anim_counter;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x70);
            if (!math.modUnsigned32Call(0x0801F847)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2A, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2A, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(facade.overlay.mapCopy3KbGraphicsChunkAbi, 0x0801F89D)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            continue :blk 5;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(facade.overlay.mapCopy3KbGraphicsChunkAbi, 0x0801F88D)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(facade.overlay.mapCopy3KbGraphicsChunkAbi, 0x0801F8AD)) return;
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1C, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(3);
            continue :blk 5;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x38, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x54, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(3);
            continue :blk 5;
        },
        21 => {
            abi.fetches(3);
            continue :blk 29;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(facade.overlay.mapCopy3KbGraphicsChunkAbi, 0x0801F885)) return;
            continue :blk 30;
        },
        23 => {
            abi.fetches(3);
            continue :blk 29;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(facade.overlay.mapCopy3KbGraphicsChunkAbi, 0x0801F895)) return;
            continue :blk 31;
        },
        25 => {
            abi.fetches(3);
            continue :blk 29;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(facade.overlay.mapCopy3KbGraphicsChunkAbi, 0x0801F8A5)) return;
            continue :blk 32;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x62, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(facade.overlay.mapCopy3KbGraphicsChunkAbi, 0x0801F8B5)) return;
            continue :blk 35;
        },
        29 => {
            abi.fetches(10);
            rt.r[0] = types.addr.unit_anim_counter;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modUnsigned32Call(0x0801F8CF)) return;
            continue :blk 36;
        },
        30 => {
            abi.fetches(3);
            continue :blk 5;
        },
        31 => {
            abi.fetches(3);
            continue :blk 5;
        },
        32 => {
            abi.fetches(3);
            continue :blk 5;
        },
        33 => {
            abi.fetches(3);
            continue :blk 29;
        },
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(facade.overlay.mapCopy3KbGraphicsChunkAbi, 0x0801F8BD)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(3);
            continue :blk 5;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x57, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(3);
            continue :blk 5;
        },
        38 => {
            abi.fetches(3);
            continue :blk 5;
        },
        39 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = 0x0801F8E8;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0801FA48 => continue :blk 40,
                0x0801FA50 => continue :blk 41,
                0x0801FA8E => continue :blk 5,
                0x0801FA80 => continue :blk 47,
                0x0801FA58 => continue :blk 42,
                0x0801FA70 => continue :blk 45,
                0x0801FA78 => continue :blk 46,
                0x0801FA60 => continue :blk 43,
                0x0801FA68 => continue :blk 44,
                0x0801FA88 => continue :blk 48,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA4F)) return;
            continue :blk 49;
        },
        41 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA57)) return;
            continue :blk 50;
        },
        42 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA5F)) return;
            continue :blk 51;
        },
        43 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA67)) return;
            continue :blk 52;
        },
        44 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA6F)) return;
            continue :blk 53;
        },
        45 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA77)) return;
            continue :blk 54;
        },
        46 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA7F)) return;
            continue :blk 55;
        },
        47 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA87)) return;
            continue :blk 56;
        },
        48 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(unit.overlay.unitMapTilesetBankUploadAbi, 0x0801FA8F)) return;
            continue :blk 5;
        },
        49, 50, 51, 52, 53, 54, 55, 56 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Step animated shoreline tiles in VRAM (`0x0600_3EC0`) when pending DMA load `<= 0x1000` (`0x0801FA94`).
pub fn tickMapShorelineTileAnimNative() void {
    _ = shared.callAbiPreservingLr(hw.setBgControlShadowAbi, 0x0801FA9B);
    const pending: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    if (pending > 0x1000) return;

    const cnt = mem.readU32(types.addr.shoreline_anim_counter) +% 1;
    mem.writeU32(types.addr.shoreline_anim_counter, cnt);
    const frame = cnt % 0x32;
    const hit: ?struct { src: u32, ret: u32 } = switch (frame) {
        0 => .{ .src = types.addr.shoreline_anim_tiles_0, .ret = 0x0801FAF1 },
        17 => .{ .src = types.addr.shoreline_anim_tiles_1, .ret = 0x0801FAF1 },
        25 => .{ .src = types.addr.shoreline_anim_tiles_2, .ret = 0x0801FAF1 },
        42 => .{ .src = types.addr.shoreline_anim_tiles_1, .ret = 0x0801FB09 },
        else => null,
    };
    if (hit) |h| {
        rt.r[0] = h.src;
        rt.r[1] = types.addr.vram_shoreline_anim_dst;
        rt.r[2] = 0xD00;
        _ = shared.callAbiPreservingLr(dma.copyAutoAbi, h.ret);
    }
}


/// Step animated shoreline tiles in VRAM (`0x0801FA94`).
pub fn tickMapShorelineTileAnim() callconv(.c) void {
    if (!abi.enter(0x0801FA94)) return;
    if (comptime hal.config.is_native) {
        tickMapShorelineTileAnimNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(hw.setBgControlShadowAbi, 0x0801FA9B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = types.addr.shoreline_anim_counter;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x32);
            if (!math.modUnsigned32Call(0x0801FAB5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = types.addr.shoreline_anim_tiles_1;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = types.addr.vram_shoreline_anim_dst;
            abi.setRegNz(&rt.r[2], 0xD0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x0801FAF1)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 2;
        },
        11 => {
            abi.fetches(4);
            rt.r[0] = types.addr.shoreline_anim_tiles_0;
            continue :blk 9;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2A, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            rt.r[0] = types.addr.shoreline_anim_tiles_2;
            continue :blk 9;
        },
        14, 15 => {
            abi.fetches(3);
            continue :blk 2;
        },
        16 => {
            abi.fetches(4);
            rt.r[0] = types.addr.shoreline_anim_tiles_1;
            rt.r[1] = types.addr.vram_shoreline_anim_dst;
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0xD0);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x0801FB09)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Write a 2x2 unit tilemap block (`bg_dst + 0, +2, +0x40, +0x42`) with status/HP/cargo/submerged badges (`0x0801FB14`).
pub fn drawUnitMapMetaTileNative(
    bg_dst: u32,
    unit_type: u8,
    army_slot_or_acted: u16,
    has_cargo: u8,
    facing_or_flag: u8,
    hp_disp: u16,
    submerged: u16,
    show_hp: u8,
) void {
    var unit_idx: u16 = army_slot_or_acted;
    var pal_base: u16 = undefined;
    if (unit_idx == 0x100) {
        unit_idx = mem.readU16(types.addr.active_army_unit_base);
        pal_base = mem.readU16(types.addr.unit_map_tile_palette_table);
    } else {
        pal_base = mem.readU16(types.addr.unit_map_tile_palette_table +% (((@as(u32, unit_idx) >> 6) +% 1) << 1));
    }

    const cargo_flag: u8 = if (has_cargo != 0) 1 else 0;
    const army_slot: u32 = @as(u32, unit_idx) >> 6;
    rt.r[0] = army_slot +% 1;
    _ = shared.callAbiPreservingLr(co.coLookupRosterSlotAAbi, 0x0801FB91);
    const pal_bank: u8 = @truncate(rt.r[0]);

    const raw_tile = mem.readU16(types.addr.unit_map_tile_base_table +% (@as(u32, pal_bank) +% 1) *% 0x32 +% (@as(u32, unit_type) << 1));
    const tile_base: u16 = @truncate((@as(u32, raw_tile) << 18) >> 16);

    const flipped = (unit_idx == 0 or unit_idx == 0x80);
    if (flipped) {
        mem.writeU16(bg_dst +% 0x0, tile_base +% 1 +% pal_base +% 0x400);
        mem.writeU16(bg_dst +% 0x2, tile_base +% pal_base +% 0x400);
    } else {
        mem.writeU16(bg_dst +% 0x0, tile_base +% pal_base);
        mem.writeU16(bg_dst +% 0x2, tile_base +% 1 +% pal_base);
    }

    const can_transport = unit.records.canArmyTransportUnitNative(unit_type, @truncate(army_slot +% 1));
    const bl_tile: u16 = if (can_transport)
        pal_base +% 0x75
    else if (cargo_flag != 0)
        pal_base +% 0x72
    else if (facing_or_flag != 0)
        pal_base +% 0x73
    else if (submerged != 0)
        pal_base +% 0x74
    else if (flipped)
        tile_base +% 3 +% pal_base +% 0x400
    else
        tile_base +% 2 +% pal_base;
    mem.writeU16(bg_dst +% 0x40, bl_tile);

    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_slot +% 1);
    const ally_vis = (mem.readU8(ent +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0;
    const br_tile: u16 = if (ally_vis or show_hp != 0) blk: {
        const hp_off = mem.readI16(types.addr.unit_cargo_sub_tile_table +% (@as(u32, hp_disp) << 1));
        if (hp_off < 0) {
            break :blk if (flipped) tile_base +% 2 +% pal_base +% 0x400 else tile_base +% 3 +% pal_base;
        }
        break :blk @as(u16, @bitCast(hp_off)) +% pal_base +% 0x68;
    } else pal_base +% 0x76;
    mem.writeU16(bg_dst +% 0x42, br_tile);
}


/// Write a 2x2 unit meta-tile to BG buffer `r0` (`0x0801FB14`).
pub fn drawUnitMapMetaTile() callconv(.c) void {
    if (!abi.enter(0x0801FB14)) return;
    if (comptime hal.config.is_native) {
        drawUnitMapMetaTileNative(
            rt.r[0],
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
            @truncate(mem.readU32(rt.r[13] +% 0x0)),
            @truncate(mem.readU32(rt.r[13] +% 0x4)),
            @truncate(mem.readU32(rt.r[13] +% 0x8)),
            @truncate(mem.readU32(rt.r[13] +% 0xC)),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(38);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x34);
            rt.r[4] = abi.read32(rt.r[13] +% 0x38);
            rt.r[5] = abi.read32(rt.r[13] +% 0x3C);
            rt.r[6] = abi.read32(rt.r[13] +% 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[5]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            abi.write32(rt.r[13] +% 0x10, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0801FBE8);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 3;
        },2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801FB68);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0801FB6C);
            continue :blk 3;
        },3 => {
            abi.fetches(6);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 5;
        },5 => {
            abi.fetches(7);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[1] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            if (!abi.call(co.coLookupRosterSlotAAbi, 0x0801FB91)) return;
            continue :blk 6;
        },6 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(0x0801FBEC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x32);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 18);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[10] = rt.r[4];
            rt.r[2] = rt.r[8];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },8 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[7] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801FBF0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(unit.records.canArmyTransportUnit, 0x0801FBD9)) return;
            continue :blk 10;
        },9 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write16(rt.r[7] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801FCA8);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(unit.records.canArmyTransportUnit, 0x0801FC99)) return;
            continue :blk 11;
        },10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x75, true);
            continue :blk 16;
        },13 => {
            abi.fetches(5);
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x75, true);
            continue :blk 19;
        },15 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },16 => {
            abi.fetches(15);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801FC58);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            continue :blk 16;
        },18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },19 => {
            abi.fetches(9);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801FD10);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            continue :blk 26;
        },20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            continue :blk 19;
        },21 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },22 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 29;
        },23 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801FC7C);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x73, true);
            continue :blk 16;
        },25 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },26 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 34;
        },27 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x73, true);
            continue :blk 19;
        },28 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            continue :blk 37;
        },30 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 37;
        },31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 37;
        },32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            continue :blk 16;
        },33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            continue :blk 16;
        },34 => {
            abi.fetches(3);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            continue :blk 38;
        },35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            continue :blk 19;
        },36 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            continue :blk 19;
        },37 => {
            abi.fetches(11);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },38 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },39 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 41;
        },40 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801FD30);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 42;
        },41 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            continue :blk 37;
        },42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            continue :blk 37;
        },
        else => unreachable,
    }
}


/// Draw or clear the map unit 2x2 meta-tile at `(x, y)` in BG tilemap buffer (`0x0801FDE8`).
pub fn drawMapUnitAtTileNative(x: u16, y: u16) void {
    const ws = mem.cameraStateAddr();
    const height = mem.readU16(ws +% 2);
    if (y >= height) {
        shared.clearMapTile2x2Native(x, y);
        return;
    }

    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const cell = @as(u32, row_off) +% x;
    const unit_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
    if (unit_idx == 0) {
        shared.clearMapTile2x2Native(x, y);
        return;
    }

    if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell) == 0) {
        shared.clearMapTile2x2Native(x, y);
        return;
    }

    rt.r[0] = unit_idx;
    _ = shared.callAbiPreservingLr(battle.scene_ui.battleUnitVisibleWithAlliesAbi, 0x0801FE2F);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        shared.clearMapTile2x2Native(x, y);
        return;
    }

    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    const status = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_spotted_mask) != 0) {
        shared.clearMapTile2x2Native(x, y);
        return;
    }

    const army_or_acted: u16 = if ((status & types.UnitRecord.status_acted_mask) != 0) 0x100 else (unit_idx & 0xC0);
    const hp_val = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F;
    const hp_disp: u16 = if (hp_val == 0) 0 else @truncate(@as(u32, @bitCast(@divTrunc(@as(i32, hp_val) - 1, 10) + 1)));

    const cam_x = mem.readU16(ws +% 0xC);
    const cam_y = mem.readU16(ws +% 0xE);
    const bg_dst = types.addr.bg_tilemap_buffer +% wrappedTilemapByteOffset(x, y, cam_x, cam_y);
    const unit_type = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "unit_type"));
    const has_cargo: u8 = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_b")) | mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_a"));
    const facing_or_flag: u8 = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "state_flags")) >> 3;
    const submerged: u16 = status & types.UnitRecord.status_submerged_mask;

    const ent = mem.entitySlotAddr(mem.entityTableBase(), (unit_idx >> 6) +% 1);
    const active_flag = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(ent +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
    const show_hp = mem.readU8(types.addr.co_data_table +% (@as(u32, active_flag) << 7) +% co_off +% types.CoPower.show_enemy_hp_off);

    drawUnitMapMetaTileNative(bg_dst, unit_type, army_or_acted, has_cargo, facing_or_flag, hp_disp, submerged, show_hp);
}


/// Draw or clear unit meta-tile at `(u16(r0), u16(r1))` (`0x0801FDE8`).
pub fn drawMapUnitAtTile() callconv(.c) void {
    if (!abi.enter(0x0801FDE8)) return;
    if (comptime hal.config.is_native) {
        drawMapUnitAtTileNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 1;
        },1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0801FE58);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 2;
        },2 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0801FE5C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[3] = abi.read32(0x0801FE60);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(clearMapMetaTile2x2, 0x0801FE55)) return;
            continue :blk 5;
        },4 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x0801FE64);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(3);
            continue :blk 7;
        },6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(battle.scene_ui.battleUnitVisibleWithAlliesAbi, 0x0801FE2F)) return;
            continue :blk 8;
        },7 => {
            abi.fetches(9);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 9;
        },9 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0801FE68);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 3;
        },10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 13;
        },12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[5]);
            continue :blk 13;
        },13 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(0x0801FEC4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read16(rt.r[2] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[7], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0801FEC8);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },14 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            if (!bios.divSwiCall(0x0801FEBB)) return;
            continue :blk 16;
        },15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 17;
        },16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            continue :blk 17;
        },17 => {
            abi.fetches(25);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[7] << 6);
            rt.r[1] = abi.read32(0x0801FF34);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read32(0x0801FF38);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read8(rt.r[4] +% 0x8);
            rt.r[0] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[0]);
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 3);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x20);
            continue :blk 18;
        },18 => {
            abi.fetches(8);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[6] = abi.read32(0x0801FF3C);
            continue :blk 19;
        },19 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[2], rt.r[5] >> 6);
            rt.r[0] = abi.read32(0x0801FF40);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[4], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x0801FF44);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },20 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            continue :blk 22;
        },21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            continue :blk 22;
        },22 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[0] = rt.r[12];
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            if (!abi.call(drawUnitMapMetaTile, 0x0801FF63)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Draw or clear the 2x2 unit status overlay (ammo/fuel low warning) at `(tile_x, tile_y)` in `addr.bg_overlay_tilemap_buf` (`0x0802000C`).
pub fn drawViewportOverlayTileNative(tile_x: i16, tile_y: i16) void {
    const tx: u16 = @bitCast(tile_x);
    const ty: u16 = @bitCast(tile_y);
    const ws = mem.cameraStateAddr();
    if (ty >= mem.readU16(ws +% types.CameraState.height_off)) return;

    const cam_x = mem.readU16(ws +% 0xC);
    const cam_y = mem.readU16(ws +% 0xE);
    const dst = types.addr.bg_overlay_tilemap_buf +% wrappedTilemapByteOffset(tx, ty, cam_x, cam_y);
    const clear_overlay = struct {
        inline fn f(base: u32) void {
            writeMetaTile2x2(base, 0x033F, 0x033F, 0x033F, 0x033F);
        }
    }.f;

    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    const cell = @as(u32, row_off) +% tx;
    const unit_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
    if (unit_idx == 0) {
        clear_overlay(dst);
        return;
    }

    if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell) == 0) {
        clear_overlay(dst);
        return;
    }

    rt.r[0] = unit_idx;
    _ = shared.callAbiPreservingLr(battle.scene_ui.battleUnitVisibleWithAlliesAbi, 0x0802006F);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        clear_overlay(dst);
        return;
    }

    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    const status = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_spotted_mask) != 0) {
        clear_overlay(dst);
        return;
    }

    mem.writeU16(dst +% 0x00, 0x033F);
    var low_flags: u16 = 0;
    const unit_type = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "unit_type"));
    const stats = types.UnitStats.entryAddr(unit_type);
    const max_ammo = mem.readU8(stats +% types.UnitStats.max_ammo_off);
    if (max_ammo != 0) {
        const ammo = types.UnitRecord.primaryAmmo(mem.readU16(uptr +% 4));
        if (ammo <= @divTrunc(@as(i32, max_ammo), 3)) {
            low_flags = 1;
        }
    }
    const max_fuel = mem.readU8(stats +% types.UnitStats.max_fuel_off);
    if (max_fuel != 0) {
        const fuel = types.UnitRecord.fuelValue(mem.readU8(uptr +% 6));
        if (fuel <= @divTrunc(@as(i32, max_fuel), 3)) {
            low_flags +%= 2;
        }
    }
    mem.writeU16(dst +% 0x02, if (low_flags == 0) 0x033F else (0xA32C +% low_flags));
    mem.writeU16(dst +% 0x40, 0x033F);
    mem.writeU16(dst +% 0x42, 0x033F);
}


/// Draw or clear the unit status overlay tile at `(i16(r0), i16(r1))` (`0x0802000C`).
pub fn drawViewportOverlayTile() callconv(.c) void {
    if (!abi.enter(0x0802000C)) return;
    if (comptime hal.config.is_native) {
        drawViewportOverlayTileNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x08020098);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(27);
            rt.r[1] = abi.read16(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[9] = rt.r[0];
            rt.r[3] = abi.read16(rt.r[2] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[4] = abi.read32(0x0802009C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read32(0x080200A0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(3);
            continue :blk 5;
        },3 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080200A4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(facade.overlay.mapWriteWrappedTileBlock2x2Abi, 0x08020095)) return;
            continue :blk 7;
        },5 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 16);
            if (!abi.call(battle.scene_ui.battleUnitVisibleWithAlliesAbi, 0x0802006F)) return;
            continue :blk 8;
        },7 => {
            abi.fetches(3);
            continue :blk 5;
        },8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 9;
        },9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            continue :blk 10;
        },10 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080200A8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 4;
        },11 => {
            abi.fetches(27);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 15);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08020138);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(0x0802013C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x08020140);
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },12 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[4], rt.r[0] << 21);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 28);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!bios.divSwiCall(0x080200ED)) return;
            continue :blk 14;
        },13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08020140);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            continue :blk 15;
        },14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 16;
        },15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            continue :blk 17;
        },16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 13;
        },17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 18;
        },18 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[1] +% 0x12);
            continue :blk 19;
        },19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },20 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[5] +% 0x6);
            abi.setRegNz(&rt.r[4], rt.r[5] << 25);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 25);
            continue :blk 22;
        },21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!bios.divSwiCall(0x08020111)) return;
            continue :blk 25;
        },23 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 15);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[4] >> 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08020144);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x08020148);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            continue :blk 26;
        },24 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 15);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[4] >> 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08020184);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08020188);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 26;
        },25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 27;
        },26 => {
            abi.fetches(15);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[7] >> 15);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] >> 10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802018C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(0x08020188);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 5;
        },27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 21;
        },
        else => unreachable,
    }
}
