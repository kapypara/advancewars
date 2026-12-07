//! Barrel facade for `menu` submodules under `src/game/menu/`.

pub const system = @import("menu/system.zig");
pub const setup = @import("menu/setup.zig");

test {
    _ = system;
    _ = setup;
}
