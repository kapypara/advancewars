//! Barrel facade for `campaign` submodules under `src/game/campaign/`.

pub const save_flags = @import("campaign/save_flags.zig");
pub const legacy_wrap = @import("campaign/legacy_wrap.zig");
pub const tutorials = @import("campaign/tutorials.zig");
pub const minimap = @import("campaign/minimap.zig");
pub const flow = @import("campaign/flow.zig");

test {
    _ = save_flags;
    _ = legacy_wrap;
    _ = tutorials;
    _ = minimap;
    _ = flow;
}
