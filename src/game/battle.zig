//! Barrel facade for `battle` submodules under `src/game/battle/`.

pub const damage = @import("battle/damage.zig");
pub const combat_flow = @import("battle/combat_flow.zig");
pub const preview = @import("battle/preview.zig");
pub const scene_ui = @import("battle/scene_ui.zig");
pub const fx = @import("battle/fx.zig");
const shared = @import("battle/shared.zig");

test {
    _ = damage;
    _ = combat_flow;
    _ = preview;
    _ = scene_ui;
    _ = fx;
    _ = shared;
    _ = scene_anim;
    _ = scene_bg;
    _ = scene_hud;
}

pub const scene_anim = @import("battle/scene_anim.zig");
pub const scene_bg = @import("battle/scene_bg.zig");
pub const scene_hud = @import("battle/scene_hud.zig");
