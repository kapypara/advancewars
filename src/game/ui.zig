//! Barrel facade for `ui` submodules under `src/game/ui/`.

pub const hud = @import("ui/hud.zig");
pub const menus = @import("ui/menus.zig");
pub const screens = @import("ui/screens.zig");
pub const dialogs = @import("ui/dialogs.zig");
pub const fx = @import("ui/fx.zig");
const shared = @import("ui/shared.zig");

test {
    _ = hud;
    _ = menus;
    _ = screens;
    _ = dialogs;
    _ = fx;
    _ = shared;
}

pub const text = @import("ui/text.zig");
