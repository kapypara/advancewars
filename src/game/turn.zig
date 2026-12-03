//! Barrel facade for `turn` submodules under `src/game/turn/`.

pub const cycle = @import("turn/cycle.zig");
pub const missions = @import("turn/missions.zig");
pub const legacy_wrap = @import("turn/legacy_wrap.zig");
const shared = @import("turn/shared.zig");

test {
    _ = cycle;
    _ = missions;
    _ = legacy_wrap;
    _ = shared;
}
