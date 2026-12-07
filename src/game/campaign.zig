//! Barrel facade for `campaign` submodules under `src/game/campaign/`.

pub const briefings = @import("campaign/briefings.zig");
pub const save_flags = @import("campaign/save_flags.zig");
pub const scoring = @import("campaign/scoring.zig");
pub const tutorials = @import("campaign/tutorials.zig");
pub const minimap = @import("campaign/minimap.zig");
pub const flow = @import("campaign/flow.zig");
pub const world_map = @import("campaign/world_map.zig");

test {
    _ = briefings;
    _ = save_flags;
    _ = scoring;
    _ = tutorials;
    _ = minimap;
    _ = flow;
    _ = world_map;
}
