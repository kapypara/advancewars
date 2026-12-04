//! Barrel facade for `ui` submodules under `src/game/ui/`.

pub const hud = @import("ui/hud.zig");
pub const menus = @import("ui/menus.zig");
pub const screens = @import("ui/screens.zig");
pub const legacy_wrap_2 = @import("ui/legacy_wrap_2.zig");
const shared = @import("ui/shared.zig");

test {
    _ = hud;
    _ = menus;
    _ = screens;
    _ = legacy_wrap_2;
    _ = shared;
}

pub const text = @import("ui/text.zig");
