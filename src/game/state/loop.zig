//! Lifted Advance Wars battle/menu/entity state helpers (`0x0300_4310`, `0x0201_AB34`, etc.).

const std = @import("std");
const rt = @import("runtime");
const math = @import("../math.zig");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const clusters_low = @import("../legacy/clusters_low.zig");
const clusters_low_2 = @import("../legacy/clusters_low_2.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("../legacy/low_peel_1.zig");
const low_peel_10 = @import("../legacy/low_peel_10.zig");
const low_peel_11 = @import("../legacy/low_peel_11.zig");
const low_peel_14 = @import("../legacy/low_peel_14.zig");
const low_peel_19 = @import("../legacy/low_peel_19.zig");
const low_peel_2 = @import("../legacy/low_peel_2.zig");
const low_peel_3 = @import("../legacy/low_peel_3.zig");
const low_peel_4 = @import("../legacy/low_peel_4.zig");
const low_peel_6 = @import("../legacy/low_peel_6.zig");
const low_peel_8 = @import("../legacy/low_peel_8.zig");
const low_peel_9 = @import("../legacy/low_peel_9.zig");
const main_loop = @import("../main_loop.zig");
const map = @import("../map.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const tail_low = @import("../legacy/tail_low.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

/// Byte offset stride for entries in the battle entity/unit info table at `*[0x0828_2CBC]`.
const shared = @import("shared.zig");
const legacy_wrap = @import("legacy_wrap.zig");
const link = @import("link.zig");

/// Load mission COs and rules from `tile_info_table` into `battle_ui_state` (`0x080380B0`).
pub fn loadBattleMissionCoAndRulesNative() void {
    _ = abi.call(clusters_low_2.func_08018290, 0x080380BB);
    const ui_base = types.addr.battle_ui_state;
    const mode = mem.readU8(ui_base +% 1);
    const map_id: u32 = mem.readU8(ui_base +% 2);
    const entry_off = map_id *% 0x3C;
    const table = types.addr.tile_info_table;

    if (mode == 0) {
        var i: u32 = 1;
        while (i <= 4) : (i += 1) {
            mem.writeU8(ui_base +% 0x3D +% i, mem.readU8(table +% entry_off +% 0x2F +% i));
        }
    } else if (mode <= 2) {
        var i: u32 = 1;
        while (i <= 4) : (i += 1) {
            mem.writeU8(ui_base +% 0x42 +% i, mem.readU8(table +% entry_off +% 0x37 +% i));
            mem.writeU8(ui_base +% 0x33 +% i, mem.readU8(table +% entry_off +% 0x33 +% i));
            if (i != 1) {
                mem.writeU8(ui_base +% 0x3D +% i, mem.readU8(table +% entry_off +% 0x2F +% i));
            }
        }
    }

    const script_ptr = mem.readU32(table +% entry_off +% 8);
    if (script_ptr == 0 or mem.readU16(table +% entry_off +% 0x1E) > 2) {
        _ = abi.call(map.legacy_wrap.func_0803809C, 0x080381A9);
    } else {
        rt.r[0] = script_ptr;
        _ = abi.call(low_peel_6.func_08018400, 0x0803819F);
    }
}
/// Load mission COs and rules from `tile_info_table` into `battle_ui_state` (`0x080380B0`).
pub fn loadBattleMissionCoAndRules() callconv(.c) void {
    if (!abi.enter(0x080380B0)) return;
    const saved_lr = rt.r[14];
    loadBattleMissionCoAndRulesNative();
    if (rt.g_ret == 0) {
        rt.r[0] = saved_lr;
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Set active VBlank callback pointer `[0x0300_4460] = cb` (`0x0803826C`).
pub fn setVBlankCallbackNative(cb: u32) void {
    mem.writeU32(0x0300_4460, cb);
}
/// Set active scene callback pointer `[0x0300_4478] = cb` (`0x08038260`).
pub fn setActiveSceneCallbackNative(cb: u32) void {
    mem.writeU32(0x0300_4478, cb);
}
/// Set active VBlank callback pointer `[0x0300_4460] = r0` (`0x0803826C`).
pub fn setVBlankCallback() callconv(.c) void {
    if (!abi.enter(0x0803826C)) return;
    setVBlankCallbackNative(rt.r[0]);
    abi.retLr();
}

/// Read active main-loop callback pointer `[0x0300_4478]` (`0x08038278`).
pub fn getMainLoopCallbackNative() u32 {
    return mem.readU32(0x0300_4478);
}
/// Read active main-loop callback pointer `[0x0300_4478]` (`0x08038278`).
pub fn getMainLoopCallback() callconv(.c) void {
    if (!abi.enter(0x08038278)) return;
    rt.r[0] = getMainLoopCallbackNative();
    abi.retLr();
}

/// Dispatch active VBlank callback `[0x0300_4460]` if non-zero (`0x08038290`).
pub fn dispatchVBlankCallbackNative() void {
    const cb = mem.readU32(0x0300_4460);
    if (cb == 0) return;
    rt.r[0] = cb;
    _ = abi.call(math.func_0807B44C, 0x0803829F);
}
/// Dispatch active VBlank callback `[0x0300_4460]` if non-zero (`0x08038290`).
pub fn dispatchVBlankCallback() callconv(.c) void {
    if (!abi.enter(0x08038290)) return;
    const saved_lr = rt.r[14];
    dispatchVBlankCallbackNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

fn copyAutoDirect(src: u32, dst: u32, len: u32, comptime ret_addr: u32) void {
    rt.r[0] = src;
    rt.r[1] = dst;
    rt.r[2] = len;
    _ = dma.copyAutoAbiCall(ret_addr);
}

/// Animate title banner BG tiles in VRAM based on `frame_gate_mask % 46` (`0x080382A8`).
pub fn animateTitleBannerTilesNative() void {
    const m = mem.readU32(types.addr.frame_gate_mask) % 0x2E;
    const stage: u32 = if (m <= 0xB) 0 else if (m <= 0x11 or m > 0x27) 1 else 2;
    const base: u32 = 0x0809_4D6C;
    copyAutoDirect(base +% (stage << 5), 0x0600_3920, 0x20, 0x080382E1);
    copyAutoDirect(base +% 0x60 +% (stage << 6), 0x0600_3940, 0x40, 0x080382EF);
}
/// Animate title banner BG tiles in VRAM based on `frame_gate_mask % 46` (`0x080382A8`).
pub fn animateTitleBannerTiles() callconv(.c) void {
    if (!abi.enter(0x080382A8)) return;
    const saved_lr = rt.r[14];
    animateTitleBannerTilesNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Animate menu overlay BG tiles in VRAM based on `frame_gate_mask % 50` (`0x08038300`).
pub fn animateMenuOverlayTilesNative() void {
    const m = mem.readU32(types.addr.frame_gate_mask) % 0x32;
    if (m == 0) {
        const src: u32 = 0x080C_573C;
        copyAutoDirect(src, 0x0600_E5A0, 0x20, 0x08038333);
        copyAutoDirect(src +% 0x20, 0x0600_E5C0, 0x20, 0x0803833F);
        copyAutoDirect(src +% 0x20, 0x0600_E5E0, 0x20, 0x0803835F);
    } else if (m == 0x14) {
        copyAutoDirect(0x080C_573C, 0x0600_E5E0, 0x20, 0x0803835F);
    } else if (m == 0x28) {
        const src: u32 = 0x0808_1EF4;
        copyAutoDirect(src, 0x0600_E5A0, 0x20, 0x08038375);
        copyAutoDirect(src, 0x0600_E5C0, 0x20, 0x0803837F);
        copyAutoDirect(src, 0x0600_E5E0, 0x20, 0x08038389);
    }
}
/// Animate menu overlay BG tiles in VRAM based on `frame_gate_mask % 50` (`0x08038300`).
pub fn animateMenuOverlayTiles() callconv(.c) void {
    if (!abi.enter(0x08038300)) return;
    const saved_lr = rt.r[14];
    animateMenuOverlayTilesNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

fn runVBlankCoreNative(immediate_dma: bool, with_sprite_anim: bool) void {
    abi.fetches(14);
    if (immediate_dma) mem.writeU16(types.addr.dma_immediate_flag, 1);
    if (!abi.call(sound.func_0803D79C, 0x080383A7)) return;
    link.processLinkIncomingPacketsNative();
    if (!abi.call(low_peel_3.func_0800FCD4, 0x080383AF)) return;
    if (!abi.call(hw.func_08015A54, 0x080383B3)) return;
    if (!abi.call(hw.resetPaletteFadeState, 0x080383B7)) return;
    if (mem.readU8(types.addr.frame_tick_done) != 0) {
        abi.fetches(12);
        mem.writeU8(types.addr.frame_tick_done, 0);
        if (!abi.call(hw.func_08015A38, 0x080383C7)) return;
        if (!abi.call(low_peel_6.func_08010974, 0x080383CB)) return;
        if (!abi.call(low_peel_14.func_08010144, 0x080383CF)) return;
        if (!abi.call(low_peel_10.func_08011844, 0x080383D3)) return;
        if (!abi.call(low_peel_6.func_0800FC18, 0x080383D7)) return;
        if (with_sprite_anim) {
            if (!abi.call(sprite_anim.func_080159CC, 0x08038543)) return;
        }
    }
    abi.fetches(12);
    if (!abi.call(hw.flushOamQueueB, 0x080383E3)) return;
    mem.writeU32(types.addr.frame_gate_mask, mem.readU32(types.addr.frame_gate_mask) +% 1);
    if (!abi.call(sound.func_0803D7AC, 0x080383EF)) return;
    if (immediate_dma) mem.writeU16(types.addr.dma_immediate_flag, 0);
}

/// Standard VBlank frame handler (`0x080383A0`).
pub fn vblankHandlerStandardNative() void { runVBlankCoreNative(false, false); }
/// Standard VBlank frame handler (`0x080383A0`).
pub fn vblankHandlerStandard() callconv(.c) void {
    if (!abi.enter(0x080383A0)) return;
    const saved_lr = rt.r[14];
    vblankHandlerStandardNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Immediate-DMA VBlank frame handler (`0x08038430`).
pub fn vblankHandlerImmediateDmaNative() void { runVBlankCoreNative(true, false); }
/// Immediate-DMA VBlank frame handler (`0x08038430`).
pub fn vblankHandlerImmediateDma() callconv(.c) void {
    if (!abi.enter(0x08038430)) return;
    const saved_lr = rt.r[14];
    vblankHandlerImmediateDmaNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// VBlank frame handler with sprite-anim update (`0x08038508`).
pub fn vblankHandlerWithSpriteAnimNative() void { runVBlankCoreNative(false, true); }
/// VBlank frame handler with sprite-anim update (`0x08038508`).
pub fn vblankHandlerWithSpriteAnim() callconv(.c) void {
    if (!abi.enter(0x08038508)) return;
    const saved_lr = rt.r[14];
    vblankHandlerWithSpriteAnimNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Main-loop frame tick: poll input, step procs/OAM/sound, and set `frame_tick_done = 1` (`0x08038564`).
pub fn runFrameLoopStepNative() void {
    abi.fetches(12);
    if (mem.readU8(types.addr.frame_tick_done) != 0) return;
    if ((mem.readU32(types.addr.frame_gate_mask) & @as(u32, mem.readU16(types.addr.frame_gate_flags))) != 0) return;
    abi.fetches(14);
    _ = abi.call(hw.pollKeypadInput, 0x08038581);
    _ = abi.call(main_loop.snapshotFrameInput, 0x08038585);
    _ = abi.call(low_peel_10.func_08018530, 0x08038589);
    _ = abi.call(low_peel_6.func_080138F8, 0x0803858D);
    _ = abi.call(hw.flushOamQueueA, 0x08038591);
    _ = abi.call(low_peel_6.func_08015874, 0x08038595);
    _ = abi.call(sound.func_0803D7A8, 0x08038599);
    mem.writeU8(types.addr.frame_tick_done, 1);
}
/// Main-loop frame tick (`0x08038564`).
pub fn runFrameLoopStep() callconv(.c) void {
    if (!abi.enter(0x08038564)) return;
    const saved_lr = rt.r[14];
    runFrameLoopStepNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Infinite halt loop on fatal init error (`0x080385C8`).
pub fn haltInfiniteLoop() callconv(.c) void {
    if (!abi.enter(0x080385C8)) return;
    while (true) {}
}

/// Full engine/graphics/sound reset and enter title (`0x080385CC`).
pub fn resetEngineAndEnterTitleNative() void {
    abi.fetches(50);
    mem.writeU32(0x0300_4440, 0);
    _ = abi.call(low_peel_1.func_0800F1B0, 0x080385D9);
    setActiveSceneCallbackNative(0);
    setVBlankCallbackNative(0);
    mem.writeU8(types.addr.frame_tick_done, 0);
    mem.writeU32(types.addr.frame_gate_mask, 0);
    mem.writeU32(types.addr.shoreline_anim_counter, 0);
    mem.writeU32(types.addr.unit_anim_counter, 0);
    mem.writeU32(types.addr.terrain_anim_counter, 0);
    mem.writeU16(0x0300_36B0, 0);
    mem.writeU16(types.addr.frame_gate_flags, 0);
    _ = abi.call(clusters_low.func_0801B820, 0x08038605);
    _ = abi.call(turn.legacy_wrap.func_08034C98, 0x08038609);
    _ = abi.call(turn.legacy_wrap.func_08034C74, 0x0803860D);
    _ = abi.call(clusters_low_2.func_080149E0, 0x08038611);
    _ = abi.call(clusters_low_2.func_080134D4, 0x08038615);
    _ = abi.call(clusters_low_2.func_0800FD54, 0x08038619);
    _ = abi.call(clusters_low_2.func_0800FC58, 0x0803861D);
    _ = abi.call(clusters_low_2.func_0800FBC4, 0x08038621);
    _ = abi.call(clusters_low_2.func_08018290, 0x08038625);
    _ = abi.call(clusters_low_2.func_080130A0, 0x08038629);
    turn.missions.resetMapAnimSlotsAndTilesNative();
    _ = abi.call(clusters_low_2.func_0800F164, 0x08038631);
    _ = abi.call(clusters_low_2.func_0801114C, 0x08038635);
    _ = abi.call(legacy_wrap.func_0801CCF0, 0x08038639);
    _ = abi.call(clusters_low_2.func_08010A00, 0x0803863D);
    _ = abi.call(low_peel_6.func_08010974, 0x08038641);
    _ = abi.call(sound.func_0803D72C, 0x08038645);
    rt.r[0] = 3;
    _ = abi.call(sound.func_0803D760, 0x0803864B);
    _ = abi.call(turn.legacy_wrap.func_08030708, 0x0803864F);
    _ = abi.call(clusters_low_2.func_08042E24, 0x08038653);
}
/// Full engine/graphics/sound reset and enter title (`0x080385CC`).
pub fn resetEngineAndEnterTitle() callconv(.c) void {
    if (!abi.enter(0x080385CC)) return;
    const saved_lr = rt.r[14];
    resetEngineAndEnterTitleNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// GBA entry point main (`0x080386E4`).
pub fn gbaEntryPointMain() callconv(.c) void {
    if (!abi.enter(0x080386E4)) return;
    abi.fetches(60);
    const saved_sp = rt.r[13];
    rt.r[13] -%= 0x10;
    mem.writeU32(rt.r[13] +% 8, 0);
    mem.writeU32(types.addr.reg_dma3_sad, rt.r[13] +% 8);
    mem.writeU32(types.addr.reg_dma3_sad +% 4, 0x0300_0000);
    mem.writeU32(types.addr.reg_dma3_sad +% 8, 0x8500_1FE0);
    _ = mem.readU32(types.addr.reg_dma3_sad +% 8);
    mem.writeU16(rt.r[13] +% 0xC, 0);
    mem.writeU32(types.addr.reg_dma3_sad, rt.r[13] +% 0xC);
    mem.writeU32(types.addr.reg_dma3_sad +% 4, 0x0200_0000);
    mem.writeU32(types.addr.reg_dma3_sad +% 8, 0x8101_6800);
    _ = mem.readU32(types.addr.reg_dma3_sad +% 8);
    mem.writeU16(0x0400_0204, 0x45B4);
    const keys: u16 = (~mem.readU16(types.addr.reg_keyinput)) & 0x3FF;
    mem.writeU16(rt.r[13] +% 4, keys);
    if (!abi.call(hw.func_0807AE14, 0x0803872B)) return;
    rt.r[0] = 0x0200_8000;
    rt.r[1] = 0x8000;
    if (!abi.call(low_peel_3.func_08012CF0, 0x08038735)) return;
    gbaPostSramMainBody(rt.r[0], saved_sp);
}

/// Post-SRAM entry point main (`0x08038734`).
pub fn gbaPostSramMain() callconv(.c) void {
    if (!abi.enter(0x08038734)) return;
    gbaPostSramMainBody(rt.r[0], rt.r[13]);
}

fn gbaPostSramMainBody(sram_res: u32, saved_sp: u32) void {
    _ = saved_sp;
    if (sram_res == 0xFFFF_FFFF) while (true) {};
    rt.r[0] = 0x0801_5CA9;
    rt.r[1] = 0x0801_5B79;
    rt.r[2] = types.addr.link_map_preview_buf;
    rt.r[3] = 2;
    mem.writeU32(rt.r[13], 0x0300_3314);
    if (!abi.call(clusters_low.func_0801A768, 0x08038751)) return;
    if (!abi.call(low_peel_3.func_08015FB4, 0x08038755)) return;
    if (!abi.call(campaign.legacy_wrap.func_0803F87C, 0x08038759)) return;
    rt.r[0] = 0x0A6B_99CD;
    if (!abi.call(low_peel_1.func_08010A78, 0x0803875F)) return;
    if (!abi.call(low_peel_1.func_08010968, 0x08038763)) return;
    if (!abi.call(low_peel_6.func_08010974, 0x08038767)) return;
    rt.r[0] = 0;
    rt.r[1] = 0x0803_8291;
    if (!abi.call(hw.registerIrqHandler, 0x0803876F)) return;
    const ent = mem.readU32(types.addr.entity_table_ptr);
    mem.writeU8(ent +% 0x85, 0);
    mem.writeU8(ent +% 0xD0 +% 0x1D, 3);
    mem.writeU8(ent +% 0x138 +% 0x1D, 8);
    mem.writeU8(ent +% 0x1A0 +% 0x1D, 6);
    const keys = mem.readU16(rt.r[13] +% 4);
    const debug_boot = (keys & 0xF) != 0xF and keys == 0x214;
    if (debug_boot) {
        if (!abi.call(legacy_wrap.func_08038848, 0x080387BD)) return;
    } else {
        if (!abi.call(legacy_wrap.func_080386B4, 0x08038801)) return;
    }
    rt.r[0] = 2;
    rt.r[1] = 0x12001;
    if (!abi.call(math.func_0807AE60, 0x08038809)) return;
    while (true) {
        abi.fetches(12);
        const cb = mem.readU32(0x0300_4478);
        if (cb != 0) {
            rt.r[0] = cb;
            if (!abi.call(math.func_0807B44C, 0x08038815)) return;
        }
        if (!abi.call(main_loop.checkSoftResetCombo, 0x08038819)) return;
    }
}

/// Install standard VBlank (`0x080383A1`) and Main (`0x080383F9`) callbacks if proc `0x083BA5B0` allocates (`0x08038BF4`).
pub fn installStandardVBlankAndMainLoopNative() void {
    rt.r[0] = 0x083B_A5B0;
    _ = proc.allocProcSlotCall(0x08038BFD);
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) != -1) {
        setVBlankCallbackNative(0x0803_83A1);
        setActiveSceneCallbackNative(0x0803_83F9);
    }
}
/// Install standard VBlank and Main callbacks (`0x08038BF4`).
pub fn installStandardVBlankAndMainLoop() callconv(.c) void {
    if (!abi.enter(0x08038BF4)) return;
    const saved_lr = rt.r[14];
    installStandardVBlankAndMainLoopNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Draw decimal number `val` right-aligned at `(x, y)` using OAM digit sprites (`0x08038C90`).
pub fn drawDecimalNumberOamNative(x: i16, y: i16, val: i16, pal_attr: u16) void {
    var cur_x: i16 = x;
    var cur_val: i16 = val;
    const y_hi: u32 = @as(u8, @truncate(@as(u16, @bitCast(y))));
    while (true) {
        const x_masked: u32 = @as(u32, @bitCast(@as(i32, cur_x) -% 8)) & 0x1FF;
        rt.r[0] = @as(u32, @bitCast(@as(i32, cur_val)));
        rt.r[1] = 10;
        if (!abi.call(bios.func_080796CC, 0x08038CC1)) return;
        const digit = rt.r[0];
        const attr2: u16 = @truncate((digit << 1) +% @as(u32, pal_attr) +% 0x1000);
        rt.r[0] = x_masked;
        rt.r[1] = y_hi;
        rt.r[2] = 0x0828_1AE8;
        rt.r[3] = attr2;
        if (!hw.drawDispatchCall(0x08038CDB)) return;
        cur_val = @divTrunc(cur_val, 10);
        if (cur_val == 0) break;
        cur_x -%= 8;
    }
}
/// Draw decimal number right-aligned via OAM digit sprites (`0x08038C90`).
pub fn drawDecimalNumberOam() callconv(.c) void {
    if (!abi.enter(0x08038C90)) return;
    const saved_lr = rt.r[14];
    drawDecimalNumberOamNative(
        @bitCast(@as(u16, @truncate(rt.r[0]))),
        @bitCast(@as(u16, @truncate(rt.r[1]))),
        @bitCast(@as(u16, @truncate(rt.r[2]))),
        @truncate(rt.r[3]),
    );
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Set `[tile_info_proc_ptr] = ptr` (`0x080395A8`).
pub fn setTileInfoProcPtrNative(ptr: u32) void {
    mem.writeU32(types.addr.tile_info_proc_ptr, ptr);
}
/// Set `[tile_info_proc_ptr] = r0` (`0x080395A8`).
pub fn setTileInfoProcPtr() callconv(.c) void {
    if (!abi.enter(0x080395A8)) return;
    setTileInfoProcPtrNative(rt.r[0]);
    abi.retLr();
}

/// Load battle tilemaps, menu icons, palette, and refresh map/units (`0x08039814`).
pub fn loadBattleTilemapsAndUiGfxNative() void {
    rt.r[0] = 0x082E_21D8;
    _ = abi.call(low_peel_14.func_08010D00, 0x0803981D);
    _ = abi.call(clusters_low_2.func_08010A00, 0x08039821);
    _ = abi.call(low_peel_6.func_08010974, 0x08039825);
    const mode = mem.readU8(types.addr.battle_ui_state +% 1);
    if (mode <= 4) {
        rt.r[0] = 0;
        if (mode == 0) {
            _ = abi.call(sprite_anim.func_080126CC, 0x0803985F);
        } else if (mode == 1 or mode == 2) {
            _ = abi.call(low_peel_6.func_0801272C, 0x08039867);
        }
    }
    const sz: u32 = 0x800;
    copyAutoDirect(types.addr.bg2_reach_tilemap_buf, 0x0600_7000, sz, 0x0803987D);
    copyAutoDirect(types.addr.bg_tilemap_buffer, 0x0600_F000, sz, 0x08039887);
    copyAutoDirect(0x0201_3B40, 0x0600_7800, sz, 0x08039891);
    copyAutoDirect(types.addr.ai_map_overlay_buf, 0x0600_F800, sz, 0x0803989B);
    copyAutoDirect(0x080B_C750, types.addr.vram_battle_menu_icons_dst, 0x200, 0x080398A7);
    rt.r[0] = 0x080B_C950;
    rt.r[1] = 0x20;
    rt.r[2] = 0x20;
    _ = dma.copyPaletteCall(0x080398B1);
    _ = abi.call(map.legacy_wrap.func_080204B4, 0x080398B5);
    rt.r[0] = 0;
    _ = abi.call(map.legacy_wrap.func_080199A0, 0x080398BB);
}
/// Load battle tilemaps, menu icons, palette, and refresh map/units (`0x08039814`).
pub fn loadBattleTilemapsAndUiGfx() callconv(.c) void {
    if (!abi.enter(0x08039814)) return;
    const saved_lr = rt.r[14];
    loadBattleTilemapsAndUiGfxNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Scroll BG2 diagonally (`vofs -= 1`, `hofs += 1`) on odd frames (`0x080399E0`).
pub fn scrollBg2DiagonalStepNative() void {
    if ((mem.readU32(types.addr.frame_gate_mask) & 1) == 0) return;
    mem.writeU16(types.addr.bg2_vofs_shadow, mem.readU16(types.addr.bg2_vofs_shadow) -% 1);
    mem.writeU16(types.addr.bg2_hofs_shadow, mem.readU16(types.addr.bg2_hofs_shadow) +% 1);
}
/// Scroll BG2 diagonally on odd frames (`0x080399E0`).
pub fn scrollBg2DiagonalStep() callconv(.c) void {
    if (!abi.enter(0x080399E0)) return;
    scrollBg2DiagonalStepNative();
    abi.retLr();
}

/// Resolve battle end scores, par bonuses, link phase 5, and victory/defeat outcome (`0x08039A68`).
pub fn resolveBattleEndAndRankingsNative(proc_ptr: u32) void {
    const ui_base = types.addr.battle_ui_state;
    const map_id = mem.readU8(ui_base +% 2);
    var army: u8 = 1;
    while (army <= 4) : (army += 1) {
        if (unit.records.isArmyAliveNative(army) != 0) {
            unit.actions.awardArmyParDaysBonusNative(army, @bitCast(map_id));
        }
    }
    turn.cycle.computeAllArmyScoresNative();
    const mode = mem.readU8(ui_base +% 1);
    const ent_base = mem.readU32(types.addr.entity_table_ptr);
    if (mode == 2 and mem.readU8(ent_base +% 0x83) == 1 and unit.records.isArmyAliveNative(1) != 0) {
        rt.r[0] = mem.readU8(ent_base +% 0x85);
        rt.r[1] = map_id;
        rt.r[2] = mem.readU16(ent_base +% 0x9A);
        rt.r[3] = mem.readU16(types.addr.day_counter);
        mem.writeU32(rt.r[13], 0);
        _ = abi.call(low_peel_10.func_080169E4, 0x08039AD7);
    }
    link.setLinkStateToPhase5Native();
    if (mode <= 2) {
        mem.writeU16(proc_ptr +% 0x1E, 1);
        if (unit.records.isArmyAliveNative(1) != 0) {
            rt.r[0] = 1;
            _ = abi.call(legacy_wrap.func_08039A34, 0x08039B13);
        } else {
            _ = abi.call(legacy_wrap.func_08039A54, 0x08039C23);
        }
        return;
    }
    if (mode != 3) return;
    // Check if multiple opposing teams still have alive non-eliminated armies
    var a1: u32 = 1;
    while (a1 <= 4) : (a1 += 1) {
        const e1 = ent_base +% (a1 *% shared.entity_stride);
        if (mem.readU8(e1 +% 0x1B) != 0 and mem.readU16(e1 +% 0x14) == 0) {
            var a2: u32 = 1;
            while (a2 <= 4) : (a2 += 1) {
                if (a1 == a2) continue;
                const e2 = ent_base +% (a2 *% shared.entity_stride);
                if (mem.readU8(e2 +% 0x1B) != 0 and mem.readU16(e2 +% 0x14) == 0 and mem.readU8(e1 +% 0x26) != mem.readU8(e2 +% 0x26)) {
                    _ = abi.call(legacy_wrap.func_08039A54, 0x08039C23);
                    return;
                }
            }
        }
    }
    var last_human: u8 = 0;
    var last_ai: u8 = 0;
    var last_nonhuman: u8 = 0;
    var a: u8 = 1;
    while (a <= 4) : (a += 1) {
        const kind = mem.readU8(ent_base +% (@as(u32, a) *% shared.entity_stride) +% 0x1B);
        if (kind == 1 and unit.records.isArmyAliveNative(a) != 0) {
            last_human = a;
        } else if (kind == 2 and unit.records.isArmyAliveNative(a) != 0) {
            last_ai = a;
            last_nonhuman = a;
        } else if (kind == 0 and unit.records.isArmyAliveNative(a) != 0) {
            last_nonhuman = a;
        }
    }
    const is_fog_or_link = mem.readU8(ui_base +% 0x32) != 0;
    const winner: u8 = if (is_fog_or_link) last_human else if (last_ai != 0) (if (last_human == 0) last_nonhuman else last_human) else last_nonhuman;
    if (winner != 0) {
        rt.r[0] = winner;
        _ = abi.call(legacy_wrap.func_08039A34, 0x08039C31);
    } else {
        _ = abi.call(legacy_wrap.func_08039A54, 0x08039C4F);
    }
}
/// Resolve battle end scores, par bonuses, and rankings (`0x08039A68`).
pub fn resolveBattleEndAndRankings() callconv(.c) void {
    if (!abi.enter(0x08039A68)) return;
    const saved_lr = rt.r[14];
    resolveBattleEndAndRankingsNative(rt.r[0]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Update `co_power_proc_flag_31f4` for Field Training continue (`0x08039C60`).
pub fn updateFieldTrainingContinueFlagNative() void {
    const ui_word = mem.readU32(types.addr.battle_ui_state);
    var flag: u16 = 0;
    if ((ui_word & 0xFFFF00) == 0x800000) {
        if (mem.readU8(types.addr.result_summary_buf +% 0x1D) <= 1) {
            _ = abi.call(campaign.flow.isPlayerTeamAlive, 0x08039C7F);
            if ((rt.r[0] & 0xFF) != 0) flag = 1;
        }
    }
    mem.writeU16(types.addr.co_power_proc_flag_31f4, flag);
}
/// Update `co_power_proc_flag_31f4` for Field Training continue (`0x08039C60`).
pub fn updateFieldTrainingContinueFlag() callconv(.c) void {
    if (!abi.enter(0x08039C60)) return;
    const saved_lr = rt.r[14];
    updateFieldTrainingContinueFlagNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Set `co_power_proc_flag_31f4 = 1` if in Field Training mode (`battle_ui_state[1] == 0`) (`0x08039CAC`).
pub fn setCoPowerProcFlagIfFieldTrainingNative() void {
    if (mem.readU8(types.addr.battle_ui_state +% 1) == 0) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
    }
}
/// Set `co_power_proc_flag_31f4 = 1` if in Field Training mode (`0x08039CAC`).
pub fn setCoPowerProcFlagIfFieldTraining() callconv(.c) void {
    if (!abi.enter(0x08039CAC)) return;
    setCoPowerProcFlagIfFieldTrainingNative();
    abi.retLr();
}

/// Return 1 if battle clear / Field Training medal is eligible, else 0 (`0x08039CC4`).
pub fn isBattleClearEligibleNative() u8 {
    const ui_base = types.addr.battle_ui_state;
    if (mem.readU8(ui_base +% 0x32) != 0) return 1;
    if (mem.readU8(ui_base +% 1) != 3) {
        _ = abi.call(campaign.flow.isPlayerTeamAlive, 0x08039CDF);
        return if ((rt.r[0] & 0xFF) != 0) 1 else 0;
    }
    const ent_base = mem.readU32(types.addr.entity_table_ptr);
    var humans: u8 = 0;
    var first_human: u8 = 0;
    var a: u8 = 1;
    while (a <= 4) : (a += 1) {
        if (mem.readU8(ent_base +% (@as(u32, a) *% shared.entity_stride) +% 0x1B) == 1) {
            if (humans == 0) first_human = a;
            humans += 1;
        }
    }
    if (humans == 1 and mem.readU8(ent_base +% (@as(u32, first_human) *% shared.entity_stride) +% 0x2D) == 1) return 0;
    return 1;
}
/// Return 1 if battle clear / Field Training medal is eligible (`0x08039CC4`).
pub fn isBattleClearEligible() callconv(.c) void {
    if (!abi.enter(0x08039CC4)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = isBattleClearEligibleNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Record battle result, rank, days, and score into `0x0201FDA0` (`0x08039D44`).
pub fn recordBattleResultAndRankNative() void {
    setVBlankCallbackNative(0x0803_83A1);
    setActiveSceneCallbackNative(0x0803_83F9);
    _ = abi.call(clusters_low_2.func_0800FC58, 0x08039D5D);
    if (isBattleClearEligibleNative() == 0) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        return;
    }
    const res_buf: u32 = 0x0201_FDA0;
    var i: u32 = 0;
    while (i <= 3) : (i += 1) {
        mem.writeU8(res_buf +% i, 0xFF);
        mem.writeU8(res_buf +% 4 +% i, 0xFF);
    }
    var win_idx: u8 = 0;
    var lose_idx: u8 = 0;
    var a: u8 = 1;
    const ent_base = mem.readU32(types.addr.entity_table_ptr);
    while (a <= 4) : (a += 1) {
        if (mem.readU8(ent_base +% (@as(u32, a) *% shared.entity_stride) +% 0x1B) == 0) continue;
        const co_id = mem.readU8(0x0808_1F1C +% @as(u32, a));
        if (unit.records.isArmyAliveNative(a) != 0) {
            if (win_idx <= 3) {
                mem.writeU8(res_buf +% win_idx, co_id);
                win_idx += 1;
            }
        } else {
            if (lose_idx <= 3) {
                mem.writeU8(res_buf +% 4 +% lose_idx, co_id);
                lose_idx += 1;
            }
        }
    }
    var rank_grade: u16 = 0;
    if (mem.readU8(types.addr.battle_ui_state +% 1) != 3) {
        const total_score: i16 = mem.readI16(ent_base +% 0x9A);
        rank_grade = @intCast(@divTrunc(total_score, 100));
        if (turn.cycle.scoreToRankGradeNative(total_score) == 5) rank_grade +%= 3;
        if (mem.readU8(res_buf +% 1) == 1 and mem.readU8(types.addr.result_summary_buf +% 0x21) != 0) {
            rank_grade <<= 1;
        }
    }
    mem.writeU16(res_buf +% 0xA, rank_grade);
    const sum = types.addr.result_summary_buf;
    mem.writeU16(res_buf +% 0xC, @truncate(mem.readU32(sum +% 0x10)));
    const raw_pct = mem.readU32(sum +% 0x14) / 20;
    const pct: u8 = if (raw_pct +% 1 > 0x5F) 0x60 else @truncate(raw_pct +% 1);
    mem.writeU8(res_buf +% 9, pct);
    rt.r[0] = rank_grade;
    _ = abi.call(low_peel_3.func_08016950, 0x08039EAB);
    mem.writeU8(res_buf +% 8, pct);
}
/// Record battle result, rank, days, and score (`0x08039D44`).
pub fn recordBattleResultAndRank() callconv(.c) void {
    if (!abi.enter(0x08039D44)) return;
    const saved_lr = rt.r[14];
    recordBattleResultAndRankNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Dispatch post-battle flow based on `battle_ui_state[1]` (`0x08039F00`).
pub fn dispatchPostBattleModeNative(arg: u32) void {
    const mode = mem.readU8(types.addr.battle_ui_state +% 1);
    if (mode > 4) return;
    _ = abi.call(campaign.flow.noopCampaignHook, 0x08039F2B);
    rt.r[0] = arg;
    switch (mode) {
        0 => advanceFieldTrainingNextMissionNative(),
        1 => _ = abi.call(campaign.flow.advanceCampaignAfterBattle, 0x08039F3D),
        2 => _ = abi.call(legacy_wrap.func_0803A224, 0x08039F49),
        3, 4 => _ = abi.call(campaign.flow.advanceWarRoomOrVsAfterBattle, 0x08039F55),
        else => unreachable,
    }
}
/// Dispatch post-battle flow based on `battle_ui_state[1]` (`0x08039F00`).
pub fn dispatchPostBattleMode() callconv(.c) void {
    if (!abi.enter(0x08039F00)) return;
    const saved_lr = rt.r[14];
    dispatchPostBattleModeNative(rt.r[0]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Advance Field Training mission index and transition to next mission or graduation (`0x08039F5C`).
pub fn advanceFieldTrainingNextMissionNative() void {
    var graduated = false;
    _ = abi.call(campaign.flow.isPlayerTeamAlive, 0x08039F65);
    if ((rt.r[0] & 0xFF) != 0) {
        const ui_base = types.addr.battle_ui_state;
        const ent = mem.readU32(types.addr.entity_table_ptr);
        rt.r[0] = mem.readU8(ui_base +% 2);
        rt.r[1] = mem.readU8(ent +% 0x96);
        _ = abi.call(low_peel_3.func_080169B8, 0x08039F7B);
    }
    _ = abi.call(campaign.flow.isPlayerTeamAlive, 0x08039F7F);
    const sum = types.addr.result_summary_buf;
    const ui_base = types.addr.battle_ui_state;
    const map_id = mem.readU8(ui_base +% 2);
    if ((rt.r[0] & 0xFF) == 0 or mem.readU8(sum +% 0x1D) > 1) {
        mem.writeU8(sum +% 0x1F, map_id -% 0x74);
    } else if (map_id == 0x80) {
        mem.writeU8(sum +% 0x1D, 2);
        graduated = true;
        mem.writeU8(sum +% 0x1F, 0xD);
    } else if (map_id > 0x80) {
        // leave 0x1F unchanged
    } else {
        mem.writeU8(sum +% 0x1F, map_id -% 0x73);
        mem.writeU8(ui_base +% 2, map_id +% 1);
    }
    if (mem.readU8(sum +% 0x1F) > 0xC) {
        mem.writeU8(sum +% 0x1E, mem.readU8(sum +% 0x1F));
    }
    turn.missions.initBattleUiModeAndSettingsNative();
    if (graduated) {
        _ = abi.call(ui.legacy_wrap_1.func_0803DB00, 0x08039FE1);
    } else {
        rt.r[0] = mem.readU8(ui_base +% 1);
        _ = abi.call(low_peel_6.func_08015E3C, 0x08039FF5);
        rt.r[0] = @as(u32, @bitCast(@as(i32, @as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))))));
        rt.r[1] = 0x0803_DE29;
        _ = abi.call(campaign.legacy_wrap.func_0803FB84, 0x08039FFF);
    }
}
/// Advance Field Training mission index and transition (`0x08039F5C`).
pub fn advanceFieldTrainingNextMission() callconv(.c) void {
    if (!abi.enter(0x08039F5C)) return;
    const saved_lr = rt.r[14];
    advanceFieldTrainingNextMissionNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}
