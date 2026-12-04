//! Barrel facade for `campaign` submodules under `src/game/campaign/`.

pub const save_flags = @import("campaign/save_flags.zig");
pub const scoring = @import("campaign/scoring.zig");
pub const tutorials = @import("campaign/tutorials.zig");
pub const minimap = @import("campaign/minimap.zig");
pub const flow = @import("campaign/flow.zig");

test {
    _ = save_flags;
    _ = scoring;
    _ = tutorials;
    _ = minimap;
    _ = flow;
}
