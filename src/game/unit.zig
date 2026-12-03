//! Barrel facade for `unit` submodules under `src/game/unit/`.

pub const records = @import("unit/records.zig");
pub const actions = @import("unit/actions.zig");
pub const legacy_wrap = @import("unit/legacy_wrap.zig");
const shared = @import("unit/shared.zig");

test {
    _ = records;
    _ = actions;
    _ = legacy_wrap;
    _ = shared;
}
