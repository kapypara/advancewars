//! Barrel facade for `state` submodules under `src/game/state/`.

pub const shared = @import("state/shared.zig");
pub const legacy_wrap = @import("state/legacy_wrap.zig");
pub const link = @import("state/link.zig");
pub const loop = @import("state/loop.zig");

test {
    _ = shared;
    _ = legacy_wrap;
    _ = link;
    _ = loop;
}
