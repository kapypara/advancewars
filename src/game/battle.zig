//! Barrel facade for `battle` submodules under `src/game/battle/`.

pub const damage = @import("battle/damage.zig");
pub const combat_flow = @import("battle/combat_flow.zig");
pub const preview = @import("battle/preview.zig");
pub const legacy_wrap = @import("battle/legacy_wrap.zig");
const shared = @import("battle/shared.zig");

test {
    _ = damage;
    _ = combat_flow;
    _ = preview;
    _ = legacy_wrap;
    _ = shared;
}

pub const scene = @import("battle/scene.zig");
