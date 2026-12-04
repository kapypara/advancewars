//! Barrel facade for `unit` submodules under `src/game/unit/`.

pub const records = @import("unit/records.zig");
pub const actions = @import("unit/actions.zig");
pub const overlay = @import("unit/overlay.zig");
const shared = @import("unit/shared.zig");

test {
    _ = records;
    _ = actions;
    _ = overlay;
    _ = shared;
}
