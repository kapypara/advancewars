//! Native Zig game decompilation root module, compiled side-by-side with `gen/`.
//! Any strong `pub export fn func_080XXXXX()` symbol referenced here overrides the
//! corresponding weak fallback emitted by `gen/`.

pub const abi = @import("abi.zig");
pub const hal = @import("hal.zig");
pub const types = @import("types.zig");
pub const mem = @import("mem.zig");
pub const main_loop = @import("main_loop.zig");
pub const bios = @import("bios.zig");
pub const math = @import("math.zig");
pub const crt = @import("crt.zig");
pub const dma = @import("dma.zig");
pub const sound = @import("sound.zig");
pub const save_flash = @import("save_flash.zig");
pub const legacy_clusters = @import("legacy_clusters.zig");
pub const hw = @import("hw.zig");
pub const lz77 = @import("lz77.zig");
pub const link = @import("link.zig");
pub const proc = @import("proc.zig");
pub const cutscene = @import("cutscene.zig");
pub const sprite_anim = @import("sprite_anim.zig");
pub const campaign = @import("campaign.zig");
pub const state = @import("state.zig");
pub const map = @import("map.zig");
pub const pathfinding = @import("pathfinding.zig");
pub const ui = @import("ui.zig");
pub const co = @import("co.zig");
pub const unit = @import("unit.zig");
pub const battle = @import("battle.zig");
pub const turn = @import("turn.zig");
pub const menu = @import("menu.zig");
pub const ai = @import("ai.zig");

comptime {
    _ = abi;
    _ = hal;
    _ = types;
    _ = mem;
    _ = main_loop;
    _ = bios;
    _ = math;
    _ = dma;
    _ = sound;
    _ = hw;
    _ = proc;
    _ = cutscene;
    _ = sprite_anim;
    _ = campaign;
    _ = state;
    _ = map;
    _ = pathfinding;
    _ = ui;
    _ = co;
    _ = unit;
    _ = battle;
    _ = turn;
    _ = menu;
    _ = ai;
}

test {
    _ = abi;
    _ = hal;
    _ = types;
    _ = mem;
    _ = main_loop;
    _ = bios;
    _ = math;
    _ = dma;
    _ = sound;
    _ = hw;
    _ = proc;
    _ = cutscene;
    _ = sprite_anim;
    _ = campaign;
    _ = state;
    _ = map;
    _ = pathfinding;
    _ = ui;
    _ = co;
    _ = unit;
    _ = battle;
    _ = turn;
    _ = menu;
    _ = ai;
}
