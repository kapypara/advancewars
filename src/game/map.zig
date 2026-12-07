//! Barrel facade for `map` submodules under `src/game/map/`.

pub const terrain = @import("map/terrain.zig");
pub const cursor_fog = @import("map/cursor_fog.zig");
pub const overlay = @import("map/overlay.zig");
const shared = @import("map/shared.zig");

test {
    _ = terrain;
    _ = cursor_fog;
    _ = overlay;
    _ = shared;
    _ = tile_grid;
    _ = map_gen;
}

pub const autotile = @import("map/autotile.zig");
pub const minimap = @import("map/minimap.zig");
pub const viewport = @import("map/viewport.zig");
pub const tile_grid = @import("map/tile_grid.zig");
pub const map_gen = @import("map/map_gen.zig");
