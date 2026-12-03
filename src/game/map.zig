//! Barrel facade for `map` submodules under `src/game/map/`.

pub const terrain = @import("map/terrain.zig");
pub const cursor_fog = @import("map/cursor_fog.zig");
pub const legacy_wrap = @import("map/legacy_wrap.zig");
const shared = @import("map/shared.zig");

test {
    _ = terrain;
    _ = cursor_fog;
    _ = legacy_wrap;
    _ = shared;
}

pub const render = @import("map/render.zig");
