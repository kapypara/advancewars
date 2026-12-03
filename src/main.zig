const std = @import("std");
const builtin = @import("builtin");
const rt = @import("runtime");
const game = @import("game");

var interp_bx_depth: i32 = 0;

fn interpRecompLookup(_: u32) u32 {
    return 0;
}

fn interpRecompLookupFn(_: u32) ?*const fn () callconv(.c) void {
    return null;
}

fn interpCpuBx(target: u32) callconv(.c) void {
    if (target == 0 or target == 1) return;
    const region = target >> 24;
    if (region == 0x02 or region == 0x03) {
        rt.run_iwram_function(target);
        return;
    }
    rt.run_rom_function(target);
}

fn interpEntry() void {
    rt.run_rom_function_unlimited(0x0800_00C0);
}

const c_env = if (builtin.os.tag != .freestanding) struct {
    extern "c" fn getenv(name: [*:0]const u8) ?[*:0]const u8;
} else struct {};

pub fn main(init: std.process.Init.Minimal) u8 {
    rt.linkShardExports();
    const use_interp = builtin.os.tag != .freestanding and
        if (c_env.getenv("GBA_INTERP")) |v| v[0] != 0 and v[0] != '0' else false;
    if (use_interp) {
        rt.registerGameCallbacks(.{
            .bx_depth = &interp_bx_depth,
            .cpu_bx = interpCpuBx,
            .recomp_lookup = interpRecompLookup,
            .recomp_lookup_fn = interpRecompLookupFn,
        });
    } else {
        rt.registerGameCallbacks(.{
            .bx_depth = &game.g_bx_depth,
            .cpu_bx = game.awre_cpu_bx,
            .recomp_lookup = game.recompLookup,
            .recomp_lookup_fn = game.recompLookupFn,
        });
    }
    const rom_path = rt.dispParseArgs(init.args.vector);
    const save_path = rt.dispSavePath();
    const exe_arg0: ?[*:0]const u8 = if (init.args.vector.len > 0) init.args.vector[0] else null;
    rt.gba_init(rom_path, save_path, exe_arg0);
    rt.gba_run(if (use_interp) interpEntry else game.gameEntry);
    rt.gba_shutdown();
    return 0;
}
