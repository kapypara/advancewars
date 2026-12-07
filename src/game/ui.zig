//! Barrel facade for `ui` submodules under `src/game/ui/`.

pub const hud = @import("ui/hud.zig");
pub const intel = @import("ui/intel.zig");
pub const menus = @import("ui/menus.zig");
pub const screens = @import("ui/screens.zig");
pub const shop = @import("ui/shop.zig");
pub const dialogs = @import("ui/dialogs.zig");
pub const world_map = @import("ui/world_map.zig");
pub const design_maps = @import("ui/design_maps.zig");
pub const credits = @import("ui/credits.zig");
pub const fx = @import("ui/fx.zig");
const shared = @import("ui/shared.zig");

test {
    _ = hud;
    _ = intel;
    _ = menus;
    _ = screens;
    _ = shop;
    _ = dialogs;
    _ = world_map;
    _ = design_maps;
    _ = credits;
    _ = fx;
    _ = shared;
}

pub const text = @import("ui/text.zig");
