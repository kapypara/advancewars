//! Lifted Advance Wars pathfinding, reachability grid, and tile-layer fill cluster.

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const co = @import("co.zig");
const hal = @import("hal.zig");
const mem = @import("mem.zig");
const types = @import("types.zig");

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
    try std.testing.expect(@typeInfo(@TypeOf(findTileInfoIndexNative)).@"fn".return_type.? == u16);
}
