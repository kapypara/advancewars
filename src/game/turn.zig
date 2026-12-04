//! Barrel facade for `turn` submodules under `src/game/turn/`.

pub const cycle = @import("turn/cycle.zig");
pub const missions = @import("turn/missions.zig");
pub const phase_ui = @import("turn/phase_ui.zig");
const shared = @import("turn/shared.zig");

test {
    _ = cycle;
    _ = missions;
    _ = phase_ui;
    _ = shared;
}
