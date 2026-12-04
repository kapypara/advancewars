//! Lifted Advance Wars pathfinding, reachability grid, and tile-layer fill cluster.

const std = @import("std");
const rt = @import("runtime");
const legacy_clusters = @import("legacy_clusters.zig");
const abi = @import("abi.zig");
const battle = @import("battle.zig");
const co = @import("co.zig");
const hal = @import("hal.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const types = @import("types.zig");
const unit = @import("unit.zig");

pub const tile_info_count: u32 = 0xB0;
pub const tile_info_stride: u32 = 60;
pub const max_path_steps: usize = 20;

/// Reverse a slice of path step direction bytes in place.
pub fn reverseStepsSlice(steps: []u8) void {
    std.mem.reverse(u8, steps);
}

/// Bind `addr.reachability_rows` to `buf_ptr + MapWorkspace.row_table` and record map dimensions.
pub fn bindReachabilityGridNative(buf_ptr: u32) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const height: i16 = @bitCast(mem.readU16(ws +% 2));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const yu: u32 = @intCast(y);
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, yu));
        mem.writeU32(types.addr.reachability_rows +% (yu << 2), buf_ptr +% row_off);
    }
    const pf = mem.readU32(types.addr.pathfinder_state_ptr);
    mem.writeU8(pf +% 0x20, @truncate(mem.readU16(ws)));
    mem.writeU8(pf +% 0x21, @truncate(mem.readU16(ws +% 2)));
}

/// Mark in-bounds orthogonal neighbors around `(x, y)` as reachable (`0`) in `reachability_rows`.
pub fn markOrthogonalNeighborsReachableNative(x: i32, y: i32) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws +% 2)));
    const row_y = mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y)) << 2));
    if (x > 0) mem.writeU8(@as(u32, @bitCast(x)) +% row_y -% 1, 0);
    if (x <= width) mem.writeU8(@as(u32, @bitCast(x)) +% row_y +% 1, 0);
    if (y > 0) {
        const row_prev = mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y - 1)) << 2));
        mem.writeU8(row_prev +% @as(u32, @bitCast(x)), 0);
    }
    if (y <= height) {
        const row_next = mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y + 1)) << 2));
        mem.writeU8(row_next +% @as(u32, @bitCast(x)), 0);
    }
}

/// Reverse queued path step directions `[begin_addr .. end_addr)` and append `PathDir.end`.
pub fn reversePathStepsNative(begin_addr: u32, end_addr: u32) void {
    var tmp: [max_path_steps]u8 = undefined;
    var p = end_addr;
    var count: usize = 0;
    while (p != begin_addr and count + 1 < max_path_steps) {
        p -%= 1;
        tmp[count] = mem.readU8(p);
        count += 1;
    }
    tmp[count] = @intFromEnum(types.PathDir.end);
    for (0..count + 1) |i| {
        mem.writeU8(begin_addr +% @as(u32, @intCast(i)), tmp[i]);
    }
}

/// Fill an entire `width x height` map byte layer at `layer_base` with `val`.
pub fn fillMapByteLayerNative(layer_base: u32, val: u8) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i16 = @bitCast(mem.readU16(ws));
    const height: i16 = @bitCast(mem.readU16(ws +% 2));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            mem.writeU8(layer_base +% @as(u32, @bitCast(row_off +% x)), val);
        }
    }
}

/// Clear the map pathfinding scratch byte layer (`MapWorkspace.path_scratch_layer_off`).
pub fn clearMapPathScratchLayerNative() void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    fillMapByteLayerNative(ws +% types.MapWorkspace.path_scratch_layer_off, 0);
}

/// Find the index (`0..0xAF`) in `addr.tile_info_table` whose `+4` key matches `key`, or `0xB0`.
pub fn findTileInfoIndexNative(key: u32) u16 {
    var idx: u32 = 0;
    while (idx < tile_info_count) : (idx += 1) {
        if (mem.readU32(types.addr.tile_info_table +% idx *% tile_info_stride +% 4) == key) {
            return @truncate(idx);
        }
    }
    return tile_info_count;
}

/// Populate the 20-entry pathfinder terrain movement cost table for `(army_slot, unit_type)` under active CO & weather.
pub fn loadCoTerrainMoveCostsNative(army_slot: u16, unit_type: u8) void {
    const off = co.armyCoTableOffsetNative(army_slot);
    const weather: u32 = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    const move_table_ptr = mem.readU32(types.addr.co_data_table +% types.CoPower.move_cost_table_off +%
        (weather << 2) +% off.active_off +% off.co_off);
    const move_type: u32 = mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.move_type_off);
    const dst_buf = mem.readU32(types.addr.pathfinder_state_ptr);
    const src_base = move_table_ptr +% (move_type *% @as(u32, types.terrain_move_cost_count));
    for (0..types.terrain_move_cost_count) |i| {
        const idx: u32 = @intCast(i);
        mem.writeU8(dst_buf +% idx, mem.readU8(src_base +% idx));
    }
}

fn fillReachabilitySpanRow(y: i32, cx: i32, span: i32, width: i32, val: u8) void {
    const x_start = @max(0, cx - span);
    const x_end = @min(cx + span + 1, width);
    if (x_start >= x_end) return;
    const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
    var x = x_start;
    while (x < x_end) : (x += 1) {
        mem.writeU8(row_ptr +% @as(u32, @intCast(x)), val);
    }
}

/// Enqueue orthogonal BFS neighbor `(cur.x + dx, cur.y + dy)` if traversable, in bounds, and queue has room.
pub fn enqueueBfsNodeNative(dir: u8, dx: u8, dy: u8) void {
    const cur_node = mem.readU32(types.addr.bfs_cur_node_ptr);
    const cur_x = mem.readU8(cur_node);
    const cur_y = mem.readU8(cur_node +% 1);
    const nx: u8 = cur_x +% dx;
    const ny: u8 = cur_y +% dy;
    const pf = mem.readU32(types.addr.pathfinder_state_ptr);
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell_idx: u32 = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ny))) +% nx;
    const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell_idx) & 0x1F;
    const cur_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, cur_y) << 2));
    const cur_cost: i32 = @as(i8, @bitCast(mem.readU8(cur_row +% cur_x)));
    const new_cost_i32 = cur_cost +% @as(i32, mem.readU8(pf +% terrain));
    const new_cost_s16: i16 = @bitCast(@as(u16, @truncate(@as(u32, @bitCast(new_cost_i32)))));
    const dst_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, ny) << 2));
    const old_cost: i32 = mem.readU8(dst_row +% nx);
    if (@as(i32, new_cost_s16) >= old_cost) return;

    const check_units: i16 = @bitCast(mem.readU16(pf +% types.PathfinderState.check_units_off));
    if (check_units != 0) {
        const occ = mem.readU8(ws +% types.MapWorkspace.unit_layer_off +% cell_idx);
        if (occ != 0) {
            const army_idx = occ >> 6;
            const active_mask = mem.readU8(pf +% types.PathfinderState.active_team_mask_off);
            const tile_mask = mem.readU8(pf +% types.PathfinderState.team_mask_table_off +% army_idx);
            if ((active_mask & tile_mask) != 0) return;
        }
    }

    const max_move: i16 = @bitCast(mem.readU16(pf +% types.PathfinderState.max_move_off));
    if (new_cost_s16 > max_move) return;
    if (nx >= mem.readU8(pf +% types.PathfinderState.width_off)) return;
    if (ny >= mem.readU8(pf +% types.PathfinderState.height_off)) return;

    const q_count: i32 = @bitCast(mem.readU32(types.addr.bfs_queue_count));
    if (q_count > types.PathfinderState.max_bfs_queue_len) return;

    mem.writeU32(types.addr.bfs_queue_count, @bitCast(q_count +% 1));
    const tail = mem.readU32(types.addr.bfs_queue_tail_ptr);
    const cost_byte: u8 = @truncate(@as(u16, @bitCast(new_cost_s16)));
    mem.writeU8(tail, nx);
    mem.writeU8(tail +% 1, ny);
    mem.writeU8(tail +% 2, dir);
    mem.writeU8(tail +% 3, cost_byte);
    mem.writeU32(types.addr.bfs_queue_tail_ptr, tail +% 4);
    mem.writeU8(dst_row +% nx, cost_byte);
}

/// Fill Manhattan diamond centered at unsigned `(cx, cy)` with `radius` in `reachability_rows`.
pub fn fillReachabilityDiamondNative(cx: u16, cy: u16, radius: u16, val: u8) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws +% 2)));
    const cy_i: i32 = cy;
    const rad_i: i32 = radius;

    if (cy_i <= height) {
        var y: i32 = cy_i;
        var span: i32 = rad_i;
        const max_y = cy_i + rad_i;
        while (y <= max_y and y < height) : ({
            y += 1;
            span -= 1;
        }) {
            if (y >= 0) fillReachabilitySpanRow(y, cx, span, width, val);
        }
    }

    var y_up: i32 = cy_i - 1;
    var span_up: i32 = rad_i - 1;
    const min_y = cy_i - rad_i;
    while (y_up >= min_y and y_up >= 0) : ({
        y_up -= 1;
        span_up -= 1;
    }) {
        fillReachabilitySpanRow(y_up, cx, span_up, width, val);
    }
}

/// Dilate non-negative reachability tiles (excluding `marker`) by 1 orthogonal step into negative tiles.
pub fn expandReachableFrontierNative(marker: u8) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws +% 2)));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const yu: u32 = @intCast(y);
        const row = mem.readU32(types.addr.reachability_rows +% (yu << 2));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const xu: u32 = @intCast(x);
            const val: i8 = @bitCast(mem.readU8(row +% xu));
            if (val < 0 or val == @as(i32, marker)) continue;

            if (x > 0 and @as(i8, @bitCast(mem.readU8(row +% xu -% 1))) < 0) {
                mem.writeU8(row +% xu -% 1, marker);
            }
            if (x < width - 1 and @as(i8, @bitCast(mem.readU8(row +% xu +% 1))) < 0) {
                mem.writeU8(row +% xu +% 1, marker);
            }
            if (y > 0) {
                const row_up = mem.readU32(types.addr.reachability_rows +% ((yu -% 1) << 2));
                if (@as(i8, @bitCast(mem.readU8(row_up +% xu))) < 0) {
                    mem.writeU8(row_up +% xu, marker);
                }
            }
            if (y < height - 1) {
                const row_dn = mem.readU32(types.addr.reachability_rows +% ((yu +% 1) << 2));
                if (@as(i8, @bitCast(mem.readU8(row_dn +% xu))) < 0) {
                    mem.writeU8(row_dn +% xu, marker);
                }
            }
        }
    }
}

/// Dilate non-negative reachability tiles by 1 orthogonal step with marker `1`.
pub fn expandReachableFrontierByOneNative() void {
    expandReachableFrontierNative(1);
}

/// Fill Manhattan diamond centered at signed `(cx, cy)` with signed `radius` into `reachability_rows`.
pub fn fillReachabilityDiamondSignedNative(cx: i16, cy: i16, radius: i16, val: u8) void {
    if (radius < 0) return;
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws +% 2)));
    const cy_i: i32 = cy;
    const rad_i: i32 = radius;
    var y: i32 = cy_i - rad_i;
    const y_end: i32 = cy_i + rad_i;
    while (y <= y_end) : (y += 1) {
        if (y < 0 or y >= height) continue;
        const abs_dy: i32 = @intCast(@abs(y - cy_i));
        fillReachabilitySpanRow(y, cx, rad_i - abs_dy, width, val);
    }
}

/// Mark attackable range (`1`) around signed `(cx, cy)` for `unit_ptr`, clearing `< min_range` (`0xFF`) for indirect units.
pub fn markUnitAttackRangeSignedNative(cx: i16, cy: i16, unit_ptr: u32) void {
    const eff_max: i16 = @truncate(co.effectiveMaxRangeNative(unit_ptr));
    fillReachabilityDiamondSignedNative(cx, cy, eff_max, 1);
    if (eff_max != 1) {
        const min_range: i16 = mem.readU8(types.UnitStats.entryAddr(mem.readU8(unit_ptr)) +% types.UnitStats.min_range_off);
        fillReachabilityDiamondSignedNative(cx, cy, min_range - 1, 0xFF);
    }
}

/// Mark attackable ring (`0`) around unsigned `(cx, cy)` for `unit_ptr` and clear `< min_range` (`0xFF`).
pub fn markUnitAttackRangeRingNative(cx: u16, cy: u16, unit_ptr: u32) void {
    const eff_max: u16 = @truncate(@as(u32, @bitCast(co.effectiveMaxRangeNative(unit_ptr))));
    fillReachabilityDiamondNative(cx, cy, eff_max, 0);
    const min_range: u16 = mem.readU8(types.UnitStats.entryAddr(mem.readU8(unit_ptr)) +% types.UnitStats.min_range_off);
    fillReachabilityDiamondNative(cx, cy, min_range -% 1, 0xFF);
}

/// Bind `addr.reachability_rows[0..height]` to `r0 + row_table[y]` and store map dimensions (`0x0801D148`).
pub fn bindReachabilityGrid() callconv(.c) void {
    if (!abi.enter(0x0801D148)) return;
    if (comptime hal.config.is_native) {
        bindReachabilityGridNative(rt.r[0]);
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
    const buf_ptr = rt.r[0];
    const ws_ptr = types.addr.camera_state_ptr;
    const pf_ptr = types.addr.pathfinder_state_ptr;
    const ws0 = mem.readU32(ws_ptr);
    const h0: i32 = @as(i16, @bitCast(mem.readU16(ws0 +% 2)));
    var y: i32 = 0;
    var row_slot = types.addr.reachability_rows;
    var last_val: u32 = buf_ptr;
    var r2_out: u32 = @as(u16, @bitCast(@as(i16, @truncate(h0))));
    if (y < h0) {
        abi.fetches(5);
        while (true) {
            abi.fetches(14);
            const ws_cur = mem.readU32(ws_ptr);
            const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @bitCast(y)));
            last_val = row_off +% buf_ptr;
            mem.writeU32(row_slot, last_val);
            row_slot +%= 4;
            y +%= 1;
            r2_out = mem.readU16(ws_cur +% 2);
            if (y >= @as(i16, @bitCast(@as(u16, @truncate(r2_out))))) break;
        }
    }
    abi.fetches(19);
    const ws_end = mem.readU32(ws_ptr);
    const pf_end = mem.readU32(pf_ptr);
    const map_w: u16 = mem.readU16(ws_end);
    const map_h: u16 = mem.readU16(ws_end +% 2);
    mem.writeU8(pf_end +% 0x20, @truncate(map_w));
    mem.writeU8(pf_end +% 0x21, @truncate(map_h));
    rt.r[12] = ws_ptr;
    rt.r[0] = pf_end +% 0x21;
    rt.r[1] = map_h;
    rt.r[2] = r2_out;
    rt.r[3] = @bitCast(y);
    rt.cpuSub(null, @bitCast(y), r2_out, true);
    rt.r[8] = saved_r8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Walk `map.height x map.width` bounds without side effects (`0x0801D1B4`).
pub fn noopMapBoundsWalk() callconv(.c) void {
    if (!abi.enter(0x0801D1B4)) return;
    if (comptime hal.config.is_native) {
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const ws_ptr = types.addr.camera_state_ptr;
    const ws = mem.readU32(ws_ptr);
    const height = mem.readU16(ws +% 2);
    var y: i32 = 0;
    rt.cpuSub(null, 0, height, true);
    if (y < @as(i16, @bitCast(height))) {
        abi.fetches(5);
        const width = mem.readU16(ws);
        rt.r[2] = height;
        while (true) {
            abi.fetches(5);
            y +%= 1;
            if (width != 0) {
                abi.fetches(4);
                var x: u32 = mem.readU16(mem.readU32(ws_ptr));
                while (x != 0) {
                    abi.fetches(5);
                    x -%= 1;
                }
            }
            abi.fetches(4);
            if (y >= height) break;
        }
        rt.r[0] = 0;
        rt.r[3] = height;
        rt.cpuSub(null, @bitCast(y), height, true);
    } else {
        rt.r[0] = ws_ptr;
        rt.r[2] = ws;
        rt.r[3] = height;
    }
    rt.r[1] = @bitCast(y);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}

/// Zero orthogonal reachability neighbors `(x±1, y)` and `(x, y±1)` inside map bounds (`0x0801DBCC`).
pub fn markOrthogonalNeighborsReachable() callconv(.c) void {
    if (!abi.enter(0x0801DBCC)) return;
    if (comptime hal.config.is_native) {
        markOrthogonalNeighborsReachableNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(7);
    abi.pushLr();
    abi.pushReg(4);
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    if (x > 0) {
        abi.fetches(10);
        const row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y)) << 2));
        mem.writeU8(@as(u32, @bitCast(x)) +% row -% 1, 0);
    }
    abi.fetches(7);
    const ws_ptr = types.addr.camera_state_ptr;
    const width: i32 = @as(i16, @bitCast(mem.readU16(mem.readU32(ws_ptr))));
    if (x <= width) {
        abi.fetches(9);
        const row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y)) << 2));
        mem.writeU8(@as(u32, @bitCast(x)) +% row +% 1, 0);
    }
    abi.fetches(4);
    if (y > 0) {
        abi.fetches(10);
        const row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y - 1)) << 2));
        mem.writeU8(row +% @as(u32, @bitCast(x)), 0);
    }
    abi.fetches(6);
    const height: i32 = @as(i16, @bitCast(mem.readU16(mem.readU32(ws_ptr) +% 2)));
    rt.r[2] = @bitCast(y);
    rt.r[3] = @bitCast(x);
    if (y <= height) {
        abi.fetches(10);
        const row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y + 1)) << 2));
        const addr = row +% @as(u32, @bitCast(x));
        mem.writeU8(addr, 0);
        rt.r[0] = addr;
    } else {
        rt.r[0] = @bitCast(height);
    }
    rt.r[1] = 0;
    rt.cpuSub(null, @bitCast(y), @bitCast(height), true);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Reverse queued path step directions `[r0 .. r1)` in place and terminate with `4` (`0x0801DE0C`).
pub fn reversePathSteps() callconv(.c) void {
    if (!abi.enter(0x0801DE0C)) return;
    if (comptime hal.config.is_native) {
        reversePathStepsNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(4);
    rt.r[13] -%= max_path_steps;
    const dst_base = rt.r[0];
    var src = rt.r[1];
    var count: u32 = 0;
    while (src != dst_base) {
        abi.fetches(10);
        src -%= 1;
        mem.writeU8(rt.r[13] +% count, mem.readU8(src));
        count +%= 1;
    }
    abi.fetches(11);
    mem.writeU8(rt.r[13] +% count, @intFromEnum(types.PathDir.end));
    const first = mem.readU8(rt.r[13]);
    mem.writeU8(dst_base, first);
    var cur_byte: u32 = first;
    var dst = dst_base;
    var idx: u32 = 1;
    while (true) {
        abi.fetches(6);
        if (cur_byte == @intFromEnum(types.PathDir.end)) break;
        abi.fetches(8);
        dst +%= 1;
        cur_byte = mem.readU8(rt.r[13] +% idx);
        mem.writeU8(dst, @truncate(cur_byte));
        idx +%= 1;
    }
    rt.r[1] = rt.r[13];
    rt.r[2] = src;
    rt.r[3] = dst;
    rt.cpuSub(null, cur_byte, @intFromEnum(types.PathDir.end), true);
    abi.fetches(6);
    rt.r[13] +%= max_path_steps;
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Search `0xB0` 60-byte entries at `addr.tile_info_table` for matching `+4` key (`0x0801DE88`).
pub fn findTileInfoIndex() callconv(.c) void {
    if (!abi.enter(0x0801DE88)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findTileInfoIndexNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(8);
    const key = rt.r[0];
    var base = types.addr.tile_info_table;
    var idx: u16 = 0;
    if (mem.readU32(base +% 4) == key) {
        abi.fetches(4);
        rt.r[1] = 0;
        rt.r[2] = key;
        rt.r[3] = base;
        rt.cpuAdd(&rt.r[0], 0, 0, true);
        abi.retLr();
        return;
    }
    abi.fetches(3);
    base +%= 4;
    while (true) {
        abi.fetches(7);
        idx +%= 1;
        if (idx > 0xAF) break;
        abi.fetches(9);
        if (mem.readU32(base +% @as(u32, idx) *% tile_info_stride) == key) break;
    }
    abi.fetches(4);
    rt.r[1] = idx;
    rt.r[2] = key;
    rt.r[3] = base;
    rt.cpuAdd(&rt.r[0], idx, 0, true);
    abi.retLr();
}

fn fillMapLayerImpl(comptime uses_row_ptr_r4: bool, comptime addr_pool_ptr: u32, layer_base_arg: u32, fill_val_arg: u16) void {
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    _ = uses_row_ptr_r4;
    const ws_ptr = addr_pool_ptr;
    const h_u16 = mem.readU16(mem.readU32(ws_ptr) +% 2);
    const height: i32 = @as(i16, @bitCast(h_u16));
    var y: i32 = 0;
    var x: i32 = 0;
    var last_dst: u32 = layer_base_arg;
    while (y < height) : (y += 1) {
        abi.fetches(8);
        const ws = mem.readU32(ws_ptr);
        const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
        if (width > 0) {
            abi.fetches(8);
            const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))));
            x = 0;
            while (x < width) : (x += 1) {
                abi.fetches(15);
                last_dst = layer_base_arg +% @as(u32, @bitCast(row_off +% x));
                mem.writeU8(last_dst, @truncate(fill_val_arg));
            }
        }
        abi.fetches(12);
    }
    rt.r[12] = ws_ptr;
    rt.r[1] = last_dst;
    rt.r[2] = @bitCast(y);
    rt.r[3] = @bitCast(x);
    rt.cpuSub(null, @bitCast(y), @bitCast(height), true);
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
}

/// Fill an entire `map.width x map.height` byte layer starting at `r0` with `u16(r1)` (`0x0801DEB8`).
pub fn fillMapByteLayer() callconv(.c) void {
    if (!abi.enter(0x0801DEB8)) return;
    if (comptime hal.config.is_native) {
        fillMapByteLayerNative(rt.r[0], @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    fillMapLayerImpl(true, types.addr.camera_state_ptr, rt.r[0], @truncate(rt.r[1]));
    abi.fetches(8);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Clear the `map.width x map.height` pathfinding scratch layer at `ws + path_scratch_layer_off` (`0x0801D564`).
pub fn clearMapPathScratchLayer() callconv(.c) void {
    if (!abi.enter(0x0801D564)) return;
    if (comptime hal.config.is_native) {
        clearMapPathScratchLayerNative();
        abi.retLr();
        return;
    }
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    const ws_ptr = types.addr.camera_state_ptr;
    const height: i32 = @as(i16, @bitCast(mem.readU16(mem.readU32(ws_ptr) +% 2)));
    var y: i32 = 0;
    var x: i32 = 0;
    while (y < height) : (y += 1) {
        abi.fetches(9);
        const ws = mem.readU32(ws_ptr);
        const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
        if (width > 0) {
            abi.fetches(7);
            x = 0;
            while (x < width) : (x += 1) {
                abi.fetches(22);
                const ws_cur = mem.readU32(ws_ptr);
                const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(y)))));
                mem.writeU8(ws_cur +% types.MapWorkspace.path_scratch_layer_off +% @as(u32, @bitCast(row_off +% x)), 0);
            }
        }
        abi.fetches(12);
    }
    rt.r[12] = types.MapWorkspace.row_table_off;
    rt.r[1] = mem.readU16(mem.readU32(ws_ptr) +% 2);
    rt.r[2] = @bitCast(y);
    rt.r[3] = @bitCast(x);
    rt.cpuSub(null, @bitCast(y), @bitCast(height), true);
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.fetches(9);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Populate `[0x08285ABC][0..20]` terrain move costs for `unit_type` (`r0`) under active army/weather/CO (`0x0801D098`).
pub fn loadCoTerrainMoveCosts() callconv(.c) void {
    if (!abi.enter(0x0801D098)) return;
    if (comptime hal.config.is_native) {
        const army_slot = mem.readU16(types.addr.active_army_slot_4870);
        loadCoTerrainMoveCostsNative(army_slot, @truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(24);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    const unit_type = rt.r[0];
    const move_type_addr = types.addr.unit_stats_table +%
        (((unit_type << 3) -% unit_type) << 4) +% types.UnitStats.move_type_off;
    var last_cost: u32 = 0;
    var last_src: u32 = 0;
    var last_move_type: u32 = 0;
    var i: u32 = 0;
    while (i < types.terrain_move_cost_count) : (i += 1) {
        abi.fetches(23);
        const pf_buf = mem.readU32(types.addr.pathfinder_state_ptr);
        const army_slot = mem.readU16(types.addr.active_army_slot_4870);
        const off = co.armyCoTableOffsetNative(army_slot);
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        abi.fetches(if (co_enabled) @as(u32, 10) else 5);
        abi.fetches(15);
        const weather: u32 = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
        const move_table = mem.readU32(types.addr.co_data_table +% types.CoPower.move_cost_table_off +%
            (weather << 2) +% off.active_off +% off.co_off);
        const move_type: u32 = mem.readU8(move_type_addr);
        const cost = mem.readU8(move_table +% (move_type *% @as(u32, types.terrain_move_cost_count)) +% i);
        abi.write8(pf_buf +% i, cost);
        last_cost = cost;
        last_src = move_table +% (move_type *% @as(u32, types.terrain_move_cost_count)) +% i;
        last_move_type = move_type;
    }
    rt.r[1] = last_src;
    rt.r[2] = last_move_type;
    rt.r[12] = types.addr.battle_ui_state;
    rt.cpuSub(null, @as(u32, types.terrain_move_cost_count), 0x13, true);
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.fetches(9);
    rt.r[3] = saved_r8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Enqueue adjacent BFS node if traversable and within move budget (`0x0801CF1C`).
pub fn enqueueBfsNode() callconv(.c) void {
    if (!abi.enter(0x0801CF1C)) return;
    if (comptime hal.config.is_native) {
        enqueueBfsNodeNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(65);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 24);
            rt.r[0] = types.addr.bfs_cur_node_ptr;
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.r[5] = types.addr.pathfinder_state_ptr;
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.r[0] = types.MapWorkspace.row_table_off;
            rt.r[0] +%= rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[9] = rt.r[0];
            rt.r[0] = types.MapWorkspace.fog_overlay_layer_off;
            rt.r[0] +%= rt.r[12];
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[2] +%= rt.r[8];
            rt.r[3] = types.addr.reachability_rows;
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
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
        },
        2 => {
            abi.fetches(7);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            rt.r[4] = abi.read16(rt.r[5] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x22, true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 30);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[4] = types.addr.bfs_queue_count;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xAE);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[1] = types.addr.bfs_queue_tail_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x3, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Fill Manhattan diamond at `(u16 r0, u16 r1)` radius `u16 r2` with `u8 r3` (`0x0801D1E8`).
pub fn fillReachabilityDiamond() callconv(.c) void {
    if (!abi.enter(0x0801D1E8)) return;
    if (comptime hal.config.is_native) {
        fillReachabilityDiamondNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            rt.r[9] = rt.r[3];
            rt.r[5] = rt.r[12];
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[5] = rt.r[12];
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = rt.r[8];
            rt.r[1] = rt.r[12];
            rt.cpuSub(&rt.r[6], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[6] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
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
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(3);
            rt.r[10] = rt.r[6];
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[3] = types.addr.camera_state_ptr;
            rt.r[8] = rt.r[3];
            rt.r[7] = types.addr.reachability_rows;
            rt.r[10] = rt.r[7];
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[3] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            rt.r[6] = rt.r[8];
            rt.r[6] +%= rt.r[12];
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[4] = types.addr.reachability_rows;
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            continue :blk 21;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[7] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[7], true);
            continue :blk 23;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[9];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 18;
        },
        22 => {
            abi.fetches(7);
            rt.r[7] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 1;
        },
        23 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[7] = rt.r[9];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 20;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Dilate non-negative reachability tiles (excluding `u8(r0)`) orthogonally (`0x0801D2EC`).
pub fn expandReachableFrontier() callconv(.c) void {
    if (!abi.enter(0x0801D2EC)) return;
    if (comptime hal.config.is_native) {
        expandReachableFrontierNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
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
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = types.addr.reachability_rows;
            rt.r[9] = rt.r[0];
            rt.r[10] = rt.r[1];
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[6] = rt.r[10];
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[9];
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.r[0] +%= rt.r[9];
            rt.r[12] = rt.r[0];
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        9 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[3]));
            continue :blk 14;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 17;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Dilate non-negative reachability tiles orthogonally by 1 step with marker `1` (`0x0801D5F0`).
pub fn expandReachableFrontierByOne() callconv(.c) void {
    if (!abi.enter(0x0801D5F0)) return;
    if (comptime hal.config.is_native) {
        expandReachableFrontierByOneNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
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
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = types.addr.reachability_rows;
            rt.r[9] = rt.r[0];
            rt.r[10] = rt.r[1];
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            rt.r[12] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[6] = rt.r[10];
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[9];
            rt.r[8] = rt.r[0];
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[3] = rt.r[12];
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        9 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[5]));
            continue :blk 14;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 17;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Fill Manhattan diamond at signed `(i16 r0, i16 r1)` radius `i16 r2` with `u8 r3` (`0x0801D6C4`).
pub fn fillReachabilityDiamondSigned() callconv(.c) void {
    if (!abi.enter(0x0801D6C4)) return;
    if (comptime hal.config.is_native) {
        fillReachabilityDiamondSignedNative(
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
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[5], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], 0, rt.r[5], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 16));
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[7], rt.r[0] << 16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 16));
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[5], rt.r[1] << 16);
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
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[7], 16));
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
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 5;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 9;
        },
        15 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 14));
            rt.r[1] = types.addr.reachability_rows;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 14;
        },
        else => unreachable,
    }
}

/// Mark attackable diamond at signed `(i16 r0, i16 r1)` for unit `r2` (`0x0801D7B8`).
pub fn markUnitAttackRangeSigned() callconv(.c) void {
    if (!abi.enter(0x0801D7B8)) return;
    if (comptime hal.config.is_native) {
        markUnitAttackRangeSignedNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(24);
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    legacy_clusters.pushRegs(&.{ 6, 7 });
    const unit_ptr = rt.r[2];
    const cx_i: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const cy_i: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const eff_max: u16 = @truncate(@as(u32, @bitCast(co.effectiveMaxRangeNative(unit_ptr))));
    const base_max = mem.readU8(types.UnitStats.entryAddr(mem.readU8(unit_ptr)) +% types.UnitStats.max_range_off);
    abi.fetches(if (base_max <= 1) @as(u32, 3) else blk: {
        const co_on = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        break :blk @as(u32, 34) + @as(u32, 12) + (if (co_on) @as(u32, 9) else 4);
    });
    abi.fetches(7);
    rt.r[0] = @bitCast(@as(i32, cx_i));
    rt.r[1] = @bitCast(@as(i32, cy_i));
    rt.r[2] = eff_max;
    rt.r[3] = 1;
    if (!abi.call(fillReachabilityDiamondSigned, 0x0801D86D)) return;
    abi.fetches(11);
    const eff_i: i32 = co.effectiveMaxRangeNative(unit_ptr);
    const base_max2 = mem.readU8(types.UnitStats.entryAddr(mem.readU8(unit_ptr)) +% types.UnitStats.max_range_off);
    abi.fetches(if (base_max2 <= 1) @as(u32, 3) else blk2: {
        const co_on = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        break :blk2 @as(u32, 32) + @as(u32, 12) + (if (co_on) @as(u32, 9) else 4);
    });
    abi.fetches(4);
    if (eff_i != 1) {
        abi.fetches(20);
        const min_range: u32 = mem.readU8(types.UnitStats.entryAddr(mem.readU8(unit_ptr)) +% types.UnitStats.min_range_off);
        rt.r[0] = @bitCast(@as(i32, cx_i));
        rt.r[1] = @bitCast(@as(i32, cy_i));
        rt.r[2] = min_range -% 1;
        rt.r[3] = 0xFFFF_FFFF;
        if (!abi.call(fillReachabilityDiamondSigned, 0x0801D91F)) return;
    }
    abi.fetches(8);
    legacy_clusters.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
    legacy_clusters.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

/// Mark attackable ring (`0`, hole `0xFF`) at unsigned `(u16 r0, u16 r1)` for unit `r2` (`0x0801DAE0`).
pub fn markUnitAttackRangeRing() callconv(.c) void {
    if (!abi.enter(0x0801DAE0)) return;
    if (comptime hal.config.is_native) {
        markUnitAttackRangeRingNative(@truncate(rt.r[0]), @truncate(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(24);
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    legacy_clusters.pushRegs(&.{ 6, 7 });
    const cx: u16 = @truncate(rt.r[0]);
    const cy: u16 = @truncate(rt.r[1]);
    const unit_ptr = rt.r[2];
    const utype = mem.readU8(unit_ptr);
    const base_max = mem.readU8(types.UnitStats.entryAddr(utype) +% types.UnitStats.max_range_off);
    const eff_max: u16 = @truncate(@as(u32, @bitCast(co.effectiveMaxRangeNative(unit_ptr))));
    abi.fetches(if (base_max <= 1) @as(u32, 3) else blk: {
        const co_on = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        break :blk @as(u32, 34) + @as(u32, 14) + (if (co_on) @as(u32, 9) else 4);
    });
    abi.fetches(7);
    rt.r[0] = cx;
    rt.r[1] = cy;
    rt.r[2] = eff_max;
    rt.r[3] = 0;
    if (!abi.call(fillReachabilityDiamond, 0x0801DB99)) return;
    abi.fetches(19);
    const min_range: u16 = mem.readU8(types.UnitStats.entryAddr(utype) +% types.UnitStats.min_range_off);
    rt.r[0] = cx;
    rt.r[1] = cy;
    rt.r[2] = (min_range -% 1) & 0xFFFF;
    rt.r[3] = 0xFF;
    if (!abi.call(fillReachabilityDiamond, 0x0801DBBB)) return;
    abi.fetches(8);
    legacy_clusters.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
    legacy_clusters.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

/// Flood-fill reachable tiles using double-buffered BFS into the currently bound
/// `addr.reachability_rows` grid (`0x0801CD00`).
pub fn computeReachableTilesNative(start_x: u8, start_y: u8, unit_type: u8, max_mp: i16, check_units: u16) void {
    mem.writeU32(types.addr.bfs_queue_count, 0);
    mem.writeU8(types.addr.bfs_queue_bank_flag, 0);
    const pf = mem.readU32(types.addr.pathfinder_state_ptr);
    mem.writeU32(types.addr.bfs_queue_tail_ptr, pf +% types.PathfinderState.bfs_bank_a_off);
    mem.writeU32(types.addr.bfs_cur_node_ptr, pf +% types.PathfinderState.bfs_bank_b_off);
    mem.writeU16(pf +% types.PathfinderState.max_move_off, @bitCast(max_mp));
    mem.writeU16(pf +% types.PathfinderState.check_units_off, check_units);
    mem.writeU8(pf +% types.PathfinderState.team_mask_table_off +% 0, 1);
    mem.writeU8(pf +% types.PathfinderState.team_mask_table_off +% 1, 2);
    mem.writeU8(pf +% types.PathfinderState.team_mask_table_off +% 2, 4);
    mem.writeU8(pf +% types.PathfinderState.team_mask_table_off +% 3, 8);

    const army_slot = mem.readU16(types.addr.active_army_slot_4870);
    const enemy_mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")));
    mem.writeU8(pf +% types.PathfinderState.active_team_mask_off, enemy_mask);

    map.terrain.fillReachabilityGridNative(0xFF);
    loadCoTerrainMoveCostsNative(army_slot, unit_type);

    const tail0 = mem.readU32(types.addr.bfs_queue_tail_ptr);
    mem.writeU8(tail0, start_x);
    mem.writeU8(tail0 +% 1, start_y);
    mem.writeU8(tail0 +% 2, 1);
    mem.writeU8(tail0 +% 3, 0);
    mem.writeU8(mem.readU32(types.addr.reachability_rows +% (@as(u32, start_y) << 2)) +% start_x, 0);
    const tail1 = tail0 +% 4;
    mem.writeU32(types.addr.bfs_queue_tail_ptr, tail1);
    mem.writeU8(tail1 +% 2, 0);

    while (true) {
        if (mem.readU8(types.addr.bfs_queue_bank_flag) == 0) {
            mem.writeU32(types.addr.bfs_queue_tail_ptr, pf +% types.PathfinderState.bfs_bank_b_off);
            mem.writeU32(types.addr.bfs_cur_node_ptr, pf +% types.PathfinderState.bfs_bank_a_off);
            mem.writeU8(types.addr.bfs_queue_bank_flag, 1);
        } else {
            mem.writeU32(types.addr.bfs_queue_tail_ptr, pf +% types.PathfinderState.bfs_bank_a_off);
            mem.writeU32(types.addr.bfs_cur_node_ptr, pf +% types.PathfinderState.bfs_bank_b_off);
            mem.writeU8(types.addr.bfs_queue_bank_flag, 0);
        }
        mem.writeU32(types.addr.bfs_queue_count, 0);

        var cur = mem.readU32(types.addr.bfs_cur_node_ptr);
        var dir = mem.readU8(cur +% 2);
        if (dir == 0) break;

        while (dir != 0) {
            switch (dir) {
                1 => {
                    enqueueBfsNodeNative(2, 0, 0xFF);
                    enqueueBfsNodeNative(3, 0, 1);
                    enqueueBfsNodeNative(4, 0xFF, 0);
                    enqueueBfsNodeNative(5, 1, 0);
                },
                2 => {
                    enqueueBfsNodeNative(2, 0, 0xFF);
                    enqueueBfsNodeNative(4, 0xFF, 0);
                    enqueueBfsNodeNative(5, 1, 0);
                },
                3 => {
                    enqueueBfsNodeNative(3, 0, 1);
                    enqueueBfsNodeNative(4, 0xFF, 0);
                    enqueueBfsNodeNative(5, 1, 0);
                },
                4 => {
                    enqueueBfsNodeNative(2, 0, 0xFF);
                    enqueueBfsNodeNative(3, 0, 1);
                    enqueueBfsNodeNative(4, 0xFF, 0);
                },
                5 => {
                    enqueueBfsNodeNative(2, 0, 0xFF);
                    enqueueBfsNodeNative(3, 0, 1);
                    enqueueBfsNodeNative(5, 1, 0);
                },
                else => {},
            }
            mem.writeU8(mem.readU32(types.addr.bfs_queue_tail_ptr) +% 2, 0);
            cur +%= 4;
            mem.writeU32(types.addr.bfs_cur_node_ptr, cur);
            dir = mem.readU8(cur +% 2);
        }
    }
}

/// Flood-fill reachable tiles via GBA ABI `(r0=x, r1=y, r2=type, r3=max_mp, [sp]=check_units)` (`0x0801CD00`).
pub fn computeReachableTiles() callconv(.c) void {
    if (!abi.enter(0x0801CD00)) return;
    const start_x: u8 = @truncate(rt.r[0]);
    const start_y: u8 = @truncate(rt.r[1]);
    const unit_type: u8 = @truncate(rt.r[2]);
    const max_mp: i16 = @bitCast(@as(u16, @truncate(rt.r[3])));
    const check_units = mem.readU16(rt.r[13]);
    if (comptime hal.config.is_native) {
        computeReachableTilesNative(start_x, start_y, unit_type, max_mp, check_units);
        abi.retLr();
        return;
    }
    abi.fetches(57);
    computeReachableTilesNative(start_x, start_y, unit_type, max_mp, check_units);
    abi.retLr();
}

/// Compute reachable tiles for unit record `unit_ptr` capped by fuel and CO-adjusted movement range (`0x0801D968`).
pub fn computeUnitReachableTilesNative(unit_ptr: u32) void {
    const fuel: i32 = mem.readU8(unit_ptr +% 6) & 0x7F;
    const u_type = mem.readU8(unit_ptr);
    const base_move: i32 = mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.move_range_off);
    const diff: i32 = @bitCast(unit_ptr -% mem.readU32(types.addr.unit_list_ptr));
    const army_id: u32 = @bitCast((@divTrunc(diff, @as(i32, @intCast(types.unit_record_stride))) >> 6) +% 1);
    const entity_ptr = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_id = mem.readU8(entity_ptr +% @as(u32, @offsetOf(types.UnitEntity, "co_id")));
    const pwr: u32 = mem.readU8(entity_ptr +% @as(u32, @offsetOf(types.UnitEntity, "active_flag")));
    const co_off = types.CoPower.coOffset(co_id, co_enabled);
    const mod_ptr = mem.readU32(types.addr.co_data_table +% co_off +% types.CoPower.unit_mod_table_off +% (pwr << 7) +% (@as(u32, u_type) << 2));
    const move_bonus: i32 = mem.readI8(mod_ptr +% types.CoPower.mod_move_bonus_off);
    const eff_move: i32 = base_move +% move_bonus;
    const mp_i32: i32 = if (fuel < eff_move) fuel else eff_move;
    const mp: i16 = @bitCast(@as(u16, @truncate(@as(u32, @bitCast(mp_i32)))));
    computeReachableTilesNative(mem.readU8(unit_ptr +% 2), mem.readU8(unit_ptr +% 3), u_type, mp, 1);
}

/// Compute reachable tiles for unit record `r0` (`0x0801D968`).
pub fn computeUnitReachableTiles() callconv(.c) void {
    if (!abi.enter(0x0801D968)) return;
    if (comptime hal.config.is_native) {
        computeUnitReachableTilesNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(52);
    computeUnitReachableTilesNative(rt.r[0]);
    abi.retLr();
}

/// Compute unbounded (`max_mp = 0x78`, `check_units = 0`) reachable distance map for unit record `unit_ptr` (`0x0801DAB8`).
pub fn computeUnitUnlimitedReachableTilesNative(unit_ptr: u32) void {
    computeReachableTilesNative(mem.readU8(unit_ptr +% 2), mem.readU8(unit_ptr +% 3), mem.readU8(unit_ptr), 0x78, 0);
}

/// Compute unbounded reachable distance map for unit record `r0` (`0x0801DAB8`).
pub fn computeUnitUnlimitedReachableTiles() callconv(.c) void {
    if (!abi.enter(0x0801DAB8)) return;
    if (comptime hal.config.is_native) {
        computeUnitUnlimitedReachableTilesNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(15);
    computeUnitUnlimitedReachableTilesNative(rt.r[0]);
    abi.retLr();
}

/// Pack 12 directional step bytes at `src_path` into 6 nibble-pair bytes at `dst_packed` (`0x08034850`).
pub fn packPathDirectionsToNibblesNative(src_path: u32, dst_packed: u32) void {
    for (0..6) |i| {
        const off: u32 = @intCast(i);
        const hi = mem.readU8(src_path +% (off << 1)) & 0x0F;
        const lo = mem.readU8(src_path +% (off << 1) +% 1) & 0x0F;
        mem.writeU8(dst_packed +% off, (hi << 4) | lo);
    }
}

/// Pack 12 direction bytes at `r0` into 6 nibble-pair bytes at `r1` (`0x08034850`).
pub fn packPathDirectionsToNibbles() callconv(.c) void {
    if (!abi.enter(0x08034850)) return;
    if (comptime hal.config.is_native) {
        packPathDirectionsToNibblesNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(14);
    packPathDirectionsToNibblesNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

/// Unpack 6 nibble-pair bytes at `src_packed` into 12 directional step bytes at `dst_path`, mapping nibble `0xF` to `0xFF` (`0x0803487C`).
pub fn unpackPathNibblesToDirectionsNative(src_packed: u32, dst_path: u32) void {
    for (0..6) |i| {
        const off: u32 = @intCast(i);
        const packed_byte = mem.readU8(src_packed +% off);
        const hi = packed_byte >> 4;
        const lo = packed_byte & 0x0F;
        mem.writeU8(dst_path +% (off << 1), if (hi == 0x0F) 0xFF else hi);
        mem.writeU8(dst_path +% (off << 1) +% 1, if (lo == 0x0F) 0xFF else lo);
    }
}

/// Unpack 6 nibble-pair bytes at `r0` into 12 direction bytes at `r1` (`0x0803487C`).
pub fn unpackPathNibblesToDirections() callconv(.c) void {
    if (!abi.enter(0x0803487C)) return;
    if (comptime hal.config.is_native) {
        unpackPathNibblesToDirectionsNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[6], 0xFF);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 4);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            abi.setRegNz(&rt.r[2], 0xF);
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[7]);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[6]));
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[2]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x5, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Backtrack a shortest-cost path from `(dest_x, dest_y)` on the bound reachability grid into `out_path_ptr` (`0x0801DC38`).
pub fn reconstructShortestPathNative(dest_x: i32, dest_y: i32, out_path_ptr: u32) void {
    var x: i32 = dest_x;
    var y: i32 = dest_y;
    var out_ptr: u32 = out_path_ptr;

    const ws = mem.cameraStateAddr();
    const map_w: i32 = @intCast(mem.readU16(ws));
    const map_h: i32 = @intCast(mem.readU16(ws +% 2));

    const start_cost = mem.readU8(mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y)) << 2)) +% @as(u32, @bitCast(x)));
    mem.writeU8(types.addr.move_fuel_cost, start_cost);

    var cur_cost: i8 = @bitCast(start_cost);
    while (cur_cost != 0) {
        const row_y = mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y)) << 2));
        const neighbors = [4]u16{
            if (x + 1 == map_w) 0xFF else mem.readU8(row_y +% @as(u32, @bitCast(x + 1))),
            if (x == 0) 0xFF else mem.readU8(row_y +% @as(u32, @bitCast(x - 1))),
            if (y == 0) 0xFF else mem.readU8(mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y - 1)) << 2)) +% @as(u32, @bitCast(x))),
            if (y + 1 == map_h) 0xFF else mem.readU8(mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y + 1)) << 2)) +% @as(u32, @bitCast(x))),
        };

        var best_cost: i16 = 0x100;
        for (neighbors) |n| {
            const ns: i16 = @bitCast(n);
            if (ns < best_cost) best_cost = ns;
        }

        var ties: [4]u16 = .{ 0, 0, 0, 0 };
        var tie_cnt: u16 = 0;
        for (neighbors, 0..) |n, d| {
            if (@as(i16, @bitCast(n)) == best_cost) {
                ties[tie_cnt] = @intCast(d);
                tie_cnt +%= 1;
            }
        }

        const dir: u16 = switch (tie_cnt) {
            1 => ties[0],
            2 => ties[(math.nextRngNative() >> 14) & 1],
            3 => ties[math.modUnsigned32(math.nextRngNative(), 3)],
            4 => ties[math.nextRngNative() & 3],
            else => 0,
        };

        mem.writeU8(out_ptr, @truncate(dir));
        out_ptr +%= 1;
        switch (dir) {
            0 => x += 1,
            1 => x -= 1,
            2 => y -= 1,
            3 => y += 1,
            else => {},
        }
        cur_cost = mem.readI8(mem.readU32(types.addr.reachability_rows +% (@as(u32, @bitCast(y)) << 2)) +% @as(u32, @bitCast(x)));
    }

    reversePathStepsNative(out_path_ptr, out_ptr);
}

/// Backtrack shortest path to `(i32(r0), i32(r1))` into `r2` (`0x0801DC38`).
pub fn reconstructShortestPath() callconv(.c) void {
    if (!abi.enter(0x0801DC38)) return;
    if (comptime hal.config.is_native) {
        reconstructShortestPathNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(24);
    reconstructShortestPathNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
    abi.retLr();
}

fn markBorderNeighborIfNotMarked(addr: u32) void {
    const cur = mem.readU8(addr);
    if (cur != 0x40) {
        mem.writeU8(addr, (cur +% 1) | 0x40);
    }
}

/// Mark 4-connected border ring around empty/zero reachable cells (`0x40` bit) and clear unmarked cells (`0xFF`) (`0x0801D3C0`).
pub fn markReachableTileBorderRingNative() void {
    const ws = mem.cameraStateAddr();
    const width = mem.readU16(ws);
    const height = mem.readU16(ws +% 2);

    var y: u8 = 0;
    while (y < height) : (y +%= 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, y) << 2));
        const map_row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
        var x: u8 = 0;
        while (x < width) : (x +%= 1) {
            const v: i8 = @bitCast(mem.readU8(row_ptr +% x));
            if (v < 0 or v == 0x40) continue;
            if (v != 0 and mem.readU8(ws +% types.MapWorkspace.unit_layer_off +% map_row_off +% x) != 0) continue;

            if (x != 0) markBorderNeighborIfNotMarked(row_ptr +% x -% 1);
            if (x != width -% 1) markBorderNeighborIfNotMarked(row_ptr +% x +% 1);
            if (y != 0) {
                const up_row = mem.readU32(types.addr.reachability_rows +% ((@as(u32, y) -% 1) << 2));
                markBorderNeighborIfNotMarked(up_row +% x);
            }
            if (y != height -% 1) {
                const dn_row = mem.readU32(types.addr.reachability_rows +% ((@as(u32, y) +% 1) << 2));
                markBorderNeighborIfNotMarked(dn_row +% x);
            }
        }
    }

    y = 0;
    while (y < height) : (y +%= 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, y) << 2));
        var x: u8 = 0;
        while (x < width) : (x +%= 1) {
            const p = row_ptr +% x;
            if ((mem.readU8(p) & 0x40) == 0) {
                mem.writeU8(p, 0xFF);
            }
        }
    }
}

/// Mark 4-connected border ring on `addr.reachability_rows` and clear unmarked tiles (`0x0801D3C0`).
pub fn markReachableTileBorderRing() callconv(.c) void {
    if (!abi.enter(0x0801D3C0)) return;
    if (comptime hal.config.is_native) {
        markReachableTileBorderRingNative();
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
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[9] = rt.r[2];
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(10);
            rt.r[7] = types.addr.reachability_rows;
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[10] = rt.r[0];
            rt.r[0] +%= rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x40);
            rt.r[12] = rt.r[1];
            continue :blk 9;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[7] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[10] = rt.r[8];
            rt.r[1] = types.addr.reachability_rows;
            rt.r[9] = rt.r[1];
            continue :blk 11;
        },
        8 => {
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
        9 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            continue :blk 3;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[3] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 6;
        },
        14 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[3] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0x40);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            continue :blk 17;
        },
        15 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 11;
            }
            continue :blk 8;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(15);
            rt.r[7] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[7] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 21;
        },
        21 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 15;
        },
        22 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[3], 0x1, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        25 => {
            abi.fetches(9);
            rt.r[2] = rt.r[10];
            rt.r[2] +%= rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = rt.r[12];
            rt.r[7] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[7]);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            continue :blk 26;
        },
        28 => {
            abi.fetches(11);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(8);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = rt.r[12];
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        31 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = rt.r[12];
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        else => unreachable,
    }
}

/// Scan Manhattan diamond of `radius` around `(cx, cy)` and write `mark_val` into `reachability_rows` for attackable enemies (`0x0801E4A0`).
pub fn markAttackableEnemiesInRangeNative(cx: i16, cy: i16, radius: i16, mark_val: u8) void {
    var cur_y: i16 = cy -% radius;
    var span: i16 = -%radius;
    const max_y: i32 = @as(i32, cy) + @as(i32, radius);
    while (@as(i32, cur_y) <= max_y) : ({
        cur_y +%= 1;
        span +%= 1;
    }) {
        const ws = mem.cameraStateAddr();
        const map_h: i32 = @intCast(mem.readU16(ws +% 2));
        if (cur_y < 0 or @as(i32, cur_y) >= map_h) continue;

        const abs_span: i32 = if (span < 0) -@as(i32, span) else @as(i32, span);
        var cur_x: i16 = @truncate(@as(i32, cx) -% @as(i32, radius) +% abs_span);
        const max_x: i32 = @as(i32, cx) +% @as(i32, radius) -% abs_span;
        while (@as(i32, cur_x) <= max_x) : (cur_x +%= 1) {
            const ws_inner = mem.cameraStateAddr();
            const map_w: i32 = @intCast(mem.readU16(ws_inner));
            if (cur_x < 0 or @as(i32, cur_x) >= map_w) continue;

            const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws_inner, @intCast(cur_y)));
            const occ = mem.readU8(ws_inner +% types.MapWorkspace.unit_layer_off +% @as(u32, row_off) +% @as(u32, @intCast(cur_x)));
            if (occ == 0) continue;

            const sel_idx: i16 = @intCast(mem.readU8(types.addr.selected_unit_idx));
            if (unit.records.areUnitsSameTeamNative(sel_idx, @intCast(occ))) continue;

            battle.damage.simulateCombatNative(sel_idx, @intCast(occ), types.addr.unit_move_target);
            const weapon_used: i16 = @bitCast(mem.readU16(types.addr.battle_ctx_attacker +% @offsetOf(types.BattleSideCtx, "weapon_used")));
            if (weapon_used != 0) {
                const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(cur_y)) << 2));
                mem.writeU8(reach_row +% @as(u32, @intCast(cur_x)), mark_val);
            }
        }
    }
}

/// Mark attackable enemy tiles within Manhattan radius `i16(r2)` around `(i16(r0), i16(r1))` with `u8(r3)` (`0x0801E4A0`).
pub fn markAttackableEnemiesInRange() callconv(.c) void {
    if (!abi.enter(0x0801E4A0)) return;
    if (comptime hal.config.is_native) {
        markAttackableEnemiesInRangeNative(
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
            rt.r[13] -%= 0x1C;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            abi.setRegNz(&rt.r[5], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], 0, rt.r[5], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0x1C;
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
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 16));
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            rt.r[9] = rt.r[4];
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.r[8] = rt.r[6];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 16));
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[10] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 4;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 8;
        },
        14 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 1);
            rt.r[4] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[6] = types.addr.selected_unit_idx;
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x18, rt.r[3]);
            if (!abi.call(unit.records.areUnitsSameTeam, 0x0801E557)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[3] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = types.addr.unit_move_target;
            if (!abi.call(battle.scene_ui.battleSimulateCombatPairAAbi, 0x0801E56B)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = types.addr.battle_ctx_attacker;
            abi.setRegNz(&rt.r[1], 0x18);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[3] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = types.addr.reachability_rows;
            abi.setRegNz(&rt.r[1], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read8(rt.r[2] +% 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 13;
        },
        else => unreachable,
    }
}

/// Mark attackable enemy targets (`0`, clearing `< min_range` with `0xFF`) for `unit_ptr` at `(tx, ty)` (`0x0801E6E8`).
pub fn markUnitAttackableTargetsAtTileNative(tx: i16, ty: i16, unit_ptr: u32) void {
    const utype = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(utype);
    const base_max = mem.readU8(stats +% types.UnitStats.max_range_off);
    const eff_max: i16 = @truncate(co.effectiveMaxRangeNative(unit_ptr));
    markAttackableEnemiesInRangeNative(tx, ty, eff_max, 0);
    if (base_max != 1) {
        const min_range: i16 = @intCast(mem.readU8(stats +% types.UnitStats.min_range_off));
        markAttackableEnemiesInRangeNative(tx, ty, min_range -% 1, 0xFF);
    }
}

/// Mark attackable enemy targets around `(i16(r0), i16(r1))` for unit `r2` (`0x0801E6E8`).
pub fn markUnitAttackableTargetsAtTile() callconv(.c) void {
    if (!abi.enter(0x0801E6E8)) return;
    if (comptime hal.config.is_native) {
        markUnitAttackableTargetsAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            continue :blk 1;
        },
        1 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 16));
            rt.r[1] = types.addr.unit_stats_table;
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(34);
            rt.r[0] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = types.addr.co_data_table;
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = types.addr.unit_list_ptr;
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
            rt.r[1] = types.addr.entity_table_ptr;
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.r[2] = abi.read8(rt.r[0] +% 0x11);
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
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(markAttackableEnemiesInRange, 0x0801E79D)) return;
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
            continue :blk 6;
        },
        8 => {
            abi.fetches(11);
            rt.r[1] = types.addr.unit_stats_table;
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x11);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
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
            if (!abi.call(markAttackableEnemiesInRange, 0x0801E7C7)) return;
            continue :blk 10;
        },
        10 => {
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

test "reverseStepsSlice reverses paths cleanly and PathDir matches GBA opcodes" {
    var empty = [_]u8{};
    reverseStepsSlice(&empty);

    var one = [_]u8{2};
    reverseStepsSlice(&one);
    try std.testing.expectEqualSlices(u8, &.{2}, &one);

    var even = [_]u8{ 0, 1, 2, 3 };
    reverseStepsSlice(&even);
    try std.testing.expectEqualSlices(u8, &.{ 3, 2, 1, 0 }, &even);

    try std.testing.expectEqual(@as(u8, 4), @intFromEnum(types.PathDir.end));
    try std.testing.expectEqual(@as(usize, 1), @typeInfo(@TypeOf(bindReachabilityGridNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(markOrthogonalNeighborsReachableNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(loadCoTerrainMoveCostsNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(@TypeOf(enqueueBfsNodeNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 4), @typeInfo(@TypeOf(fillReachabilityDiamondNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 1), @typeInfo(@TypeOf(expandReachableFrontierNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(expandReachableFrontierByOneNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 4), @typeInfo(@TypeOf(fillReachabilityDiamondSignedNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(@TypeOf(markUnitAttackRangeSignedNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(@TypeOf(markUnitAttackRangeRingNative)).@"fn".param_types.len);
    try std.testing.expect(@TypeOf(computeReachableTilesNative) == fn (u8, u8, u8, i16, u16) void);
    try std.testing.expect(@TypeOf(computeUnitReachableTilesNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(computeUnitUnlimitedReachableTilesNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(packPathDirectionsToNibblesNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(unpackPathNibblesToDirectionsNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(reconstructShortestPathNative) == fn (i32, i32, u32) void);
    try std.testing.expect(@TypeOf(markReachableTileBorderRingNative) == fn () void);
    try std.testing.expect(@TypeOf(markAttackableEnemiesInRangeNative) == fn (i16, i16, i16, u8) void);
    try std.testing.expect(@TypeOf(markUnitAttackableTargetsAtTileNative) == fn (i16, i16, u32) void);
    try std.testing.expect(@typeInfo(@TypeOf(findTileInfoIndexNative)).@"fn".return_type.? == u16);
}
