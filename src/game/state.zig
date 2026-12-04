//! Barrel facade for `state` submodules under `src/game/state/`.

pub const shared = @import("state/shared.zig");
pub const init = @import("state/init.zig");
pub const link = @import("state/link.zig");
pub const loop = @import("state/loop.zig");

test {
    _ = shared;
    _ = init;
    _ = link;
    _ = loop;
}
