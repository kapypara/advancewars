//! Lifted Advance Wars UI, menus, result screens, BG tilemaps & fade transitions (`0x0803D038..0x0807660C`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const link = @import("../link.zig");
const save_flash = @import("../save_flash.zig");
const proc = @import("../proc.zig");
const crt = @import("../crt.zig");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const proc_mod = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const unit = @import("../unit.zig");

const facade = @import("../ui.zig");
const shared = @import("shared.zig");


/// Update and render the terrain/unit battle-info HUD panel overlay (`0x0802AD80`).
pub fn renderBattleInfoHudNative() void {
    facade.hud.updateHudPanelSideNative();

    const hud_tx = mem.readU8(types.addr.hud_panel_state +% 0x10);
    const hud_ty = mem.readU8(types.addr.hud_panel_state +% 0x11);
    const mode = facade.hud.getHudUnitPanelModeAtTileNative(hud_tx, hud_ty);

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const row_off = mem.readU16(cam +% 0x4682 +% (@as(u32, hud_ty) << 1));
    const unit_idx = mem.readU8(cam +% 0x12 +% row_off +% hud_tx);
    const unit_list_base = mem.unitListBase();
    const urec = mem.unitRecordAddr(unit_list_base, unit_idx);
    const diff: i32 = @bitCast(urec -% unit_list_base);
    const div12_hi: i32 = -%(diff *% @as(i32, 0x5555_5555));
    const unit_army_1based: u8 = @truncate(@as(u32, @bitCast((div12_hi >> 8) +% 1)));

    const hud_px_x = mem.readI16(types.addr.hud_panel_state +% 0xC);
    const y_bounds = types.addr.hud_panel_y_bounds_table;
    const is_top = hud_px_x > mem.readI16(y_bounds);
    const side: i16 = @intFromBool(is_top);
    var panel_y: u16 = if (is_top) mem.readU16(y_bounds +% 6) else mem.readU16(y_bounds +% 2);
    if (mem.readU16(types.addr.battle_split_mode_3280) == 1) {
        panel_y = panel_y -% (mem.readU16(types.addr.hud_split_y_off_334c) +% 0xA0);
    }

    const tile_off: u32 = @as(u32, row_off) +% hud_tx;
    const raw_terrain = mem.readU8(cam +% 0x1432 +% tile_off);
    const terrain_id: u8 = raw_terrain & 0x1F;
    const terrain_gfx_idx = mem.readU16(types.addr.hud_terrain_gfx_index_table +% (@as(u32, terrain_id) << 2));
    rt.r[0] = types.addr.hud_terrain_tiles_rom +% (@as(u32, terrain_gfx_idx) << 5);
    rt.r[1] = types.addr.vram_hud_terrain_dst;
    rt.r[2] = 0xC0;
    _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802AE7D);

    const layout = types.addr.hud_layout_offsets_table;
    const card_x_tbl = types.addr.hud_card_x_offsets_table;
    const side_x_off_main = mem.readU16(card_x_tbl +% @as(u32, @bitCast(@as(i32, side) *% 6)));
    const side_x_off_unit = mem.readU16(card_x_tbl +% 2 +% @as(u32, @bitCast(@as(i32, side) *% 6)));
    const side_x_off_cargo = mem.readU16(card_x_tbl +% 4 +% @as(u32, @bitCast(@as(i32, side) *% 6)));

    rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x14)) +% @as(i32, side_x_off_main) +% @as(i32, hud_px_x))) & 0x1FF;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast((mem.readU8(layout +% 0x15) +% panel_y) | 0x400))));
    rt.r[2] = types.addr.hud_terrain_card_oam;
    rt.r[3] = 0x1000;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802AEBF);

    const owner_raw: u8 = (raw_terrain & 0xE0) >> 5;
    var owner_co_id: u16 = if (owner_raw != 0)
        mem.readU8(mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, owner_raw) *% 0x68) +% 0x1A)
    else
        0;
    if (mem.readU8(cam +% 0x234A +% tile_off) == 0 and terrain_id != 8) {
        owner_co_id = 0;
    }

    const pal_src = if (owner_co_id != 0)
        types.addr.hud_terrain_pal_rom +% (@as(u32, @bitCast(@as(i32, @as(i16, @bitCast(owner_co_id))) +% 4)) << 5)
    else
        types.addr.hud_terrain_pal_rom +% mem.readU16(types.addr.hud_terrain_gfx_index_table +% (@as(u32, terrain_id) << 2) +% 2);
    rt.r[0] = pal_src;
    rt.r[1] = 0xB0 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0802AFBB);

    rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x12)) +% @as(i32, side_x_off_main) +% @as(i32, hud_px_x))) & 0x1FF;
    rt.r[1] = ((@as(u32, mem.readU8(layout +% 0x13)) +% panel_y) & 0xFF) | 0x400;
    rt.r[2] = types.addr.hud_terrain_box_oam;
    rt.r[3] = 0x6000;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802AFF9);

    const def_src = if (terrain_id == 8)
        types.addr.hud_defense_tiles_rom +% @as(u32, @bitCast((@as(i32, @as(i16, @bitCast(owner_co_id))) << 8) +% 0x1200))
    else
        types.addr.hud_defense_tiles_rom +% ((@as(u32, terrain_id) -% 1) << 8);
    rt.r[0] = def_src;
    rt.r[1] = types.addr.vram_hud_defense_dst;
    rt.r[2] = 0x100;
    _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, if (terrain_id == 8) @as(u32, 0x0802B019) else @as(u32, 0x0802B04F));

    const def_stars: i16 = @truncate(math.divSigned32(@as(i8, @bitCast(mem.readU8(types.addr.ai_terrain_defense_bonus_table +% terrain_id))), 10));
    const def_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x18)) +% @as(i32, side_x_off_main) +% @as(i32, hud_px_x))));
    const def_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0x19)) +% panel_y);
    facade.hud.drawHudTwoDigitNumberNative(def_x, def_y, def_stars);

    var cap_pts: i16 = switch (terrain_id) {
        6, 8, 10, 11, 14, 17, 18 => 0x14,
        else => 0,
    };

    if (mode != 0) {
        const unit_gfx_idx = mem.readU16(types.addr.hud_unit_gfx_index_table +% (@as(u32, mem.readU8(urec)) << 2));
        rt.r[0] = types.addr.hud_terrain_tiles_rom +% (@as(u32, unit_gfx_idx) << 5);
        rt.r[1] = types.addr.vram_hud_unit_dst;
        rt.r[2] = 0x100;
        _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802B16D);

        rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 2)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))) & 0x1FF;
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast((mem.readU8(layout +% 3) +% panel_y) | 0x400))));
        rt.r[2] = types.addr.hud_unit_card_oam;
        rt.r[3] = 0x1000;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802B1B1);

        const entity_base = mem.readU32(types.addr.entity_table_ptr);
        const unit_co_id = mem.readU8(entity_base +% (@as(u32, unit_army_1based) *% 0x68) +% 0x1A);
        rt.r[0] = types.addr.blink_pal_slot14_a +% ((@as(u32, unit_co_id) -% 1) << 5);
        rt.r[1] = 0xF8 << 2;
        rt.r[2] = 0x20;
        _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0802B1D7);

        const mini0_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))) & 0x1FF);
        const mini0_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 1)) +% panel_y);
        const has_cargo = mem.readU8(urec +% 8) | mem.readU8(urec +% 7);
        const hp_raw = mem.readU8(urec +% 5) >> 3;
        facade.hud.drawHudUnitMiniCardNative(mini0_x, mini0_y, mem.readU8(urec), unit_army_1based, has_cargo, hp_raw, mem.readU8(urec +% 1), 0);

        rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 4)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))) & 0x1FF;
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast((mem.readU8(layout +% 5) +% panel_y) | 0x400))));
        rt.r[2] = types.addr.hud_cap_slash_oam;
        rt.r[3] = 0x2000;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802B23B);

        const show_unit_stats: bool = if (!unit.records.areArmiesHostileNative(mem.readU16(types.addr.active_cursor_state), unit_army_1based)) blk: {
            const army_next_ptr = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, unit_army_1based) *% 0x68);
            const fog_bit = mem.readU8(army_next_ptr +% 0x1E);
            const co_off: u32 = (@as(u32, fog_bit) << 7) +% if (mem.readU8(types.addr.battle_ui_state +% 8) != 0)
                @as(u32, mem.readU8(army_next_ptr +% 0x1D)) *% types.co_data_stride
            else
                types.co_data_stride;
            if (mem.readU8(types.addr.co_data_table +% co_off +% 0x24) == 0) {
                rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 6)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))) & 0xFFFF;
                rt.r[1] = (@as(u32, mem.readU8(layout +% 7)) +% panel_y) & 0xFFFF;
                _ = shared.callAbiPreservingLr(battle.scene_ui.battleDrawOverlayTableAbi, 0x0802B329);
                break :blk false;
            }
            break :blk true;
        } else true;

        if (show_unit_stats) {
            const hp_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 6)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))));
            const hp_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 7)) +% panel_y);
            const raw_hp7 = mem.readU8(urec +% 4) & 0x7F;
            const disp_hp: i16 = if (raw_hp7 != 0)
                @truncate(bios.div(@as(i32, raw_hp7) -% 1, 10) +% 1)
            else
                0;
            facade.hud.drawHudTwoDigitNumberNative(hp_x, hp_y, disp_hp);
        }

        const ammo_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 8)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))));
        const ammo_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 9)) +% panel_y);
        const ammo_val: i16 = @intCast((mem.readU16(urec +% 4) & 0x0780) >> 7);
        facade.hud.drawHudTwoDigitNumberNative(ammo_x, ammo_y, ammo_val);

        const fuel_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xA)) +% @as(i32, side_x_off_unit) +% @as(i32, hud_px_x))));
        const fuel_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0xB)) +% panel_y);
        const fuel_val: i16 = @intCast(mem.readU8(urec +% 6) & 0x7F);
        facade.hud.drawHudTwoDigitNumberNative(fuel_x, fuel_y, fuel_val);

        const utype = mem.readU8(urec);
        if (unit.records.canArmyTransportUnitNative(utype, unit_army_1based)) {
            const icon_ptr = mem.readU32(types.addr.unit_stats_table +% (@as(u32, utype) *% types.unit_stats_stride) +% 0x20);
            if (mem.readU8(icon_ptr) == 1) {
                rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xC)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF;
                rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, mem.readU8(layout +% 0xD)) +% panel_y))))));
                rt.r[2] = 1;
                _ = shared.callAbiPreservingLr(facade.dialogs.uiDlgDmaPaletteUpload2Abi, 0x0802B4B7);
            } else {
                rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xE)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF;
                rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, mem.readU8(layout +% 0xF)) +% panel_y))))));
                rt.r[2] = 2;
                _ = shared.callAbiPreservingLr(facade.dialogs.uiDlgDmaPaletteUpload2Abi, 0x0802B49D);

                rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x10)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF;
                rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, mem.readU8(layout +% 0x11)) +% panel_y))))));
                rt.r[2] = 1;
                _ = shared.callAbiPreservingLr(facade.dialogs.uiDlgDmaPaletteUpload2Abi, 0x0802B4B7);
            }
        } else {
            const cargo0_idx = mem.readU8(urec +% 7);
            const cargo1_idx = mem.readU8(urec +% 8);
            if (cargo1_idx != 0) {
                const c0 = mem.unitRecordAddr(unit_list_base, cargo0_idx);
                const c0_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xE)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF);
                const c0_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0xF)) +% panel_y);
                facade.hud.drawHudUnitMiniCardNative(c0_x, c0_y, mem.readU8(c0), unit_army_1based, mem.readU8(c0 +% 8) | mem.readU8(c0 +% 7), 0, 0, 1);

                const c1 = mem.unitRecordAddr(unit_list_base, cargo1_idx);
                const c1_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x10)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF);
                const c1_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0x11)) +% panel_y);
                facade.hud.drawHudUnitMiniCardNative(c1_x, c1_y, mem.readU8(c1), unit_army_1based, mem.readU8(c1 +% 8) | mem.readU8(c1 +% 7), 0, 0, 2);
            } else if (cargo0_idx != 0) {
                const c0 = mem.unitRecordAddr(unit_list_base, cargo0_idx);
                const c0_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0xC)) +% @as(i32, side_x_off_cargo) +% @as(i32, hud_px_x))) & 0x1FF);
                const c0_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0xD)) +% panel_y);
                facade.hud.drawHudUnitMiniCardNative(c0_x, c0_y, mem.readU8(c0), unit_army_1based, mem.readU8(c0 +% 8) | mem.readU8(c0 +% 7), 0, 0, 1);
            }
        }

        cap_pts = @bitCast(@as(u16, @bitCast(cap_pts)) -% @as(u16, hp_raw));
    }

    facade.hud.drawHudArmySummaryNative(hud_px_x, @bitCast(panel_y), side);
    facade.hud.drawHudUnitPreviewTextNative(hud_px_x, @bitCast(panel_y), side);

    mem.writeU8(types.addr.dispcnt_shadow +% 1, mem.readU8(types.addr.dispcnt_shadow +% 1) | 0x20);
    mem.writeU8(types.addr.hud_win_x_lo, 0);
    mem.writeU8(types.addr.hud_win_x_hi, 0);

    const win_tbl = types.addr.hud_win_x_offsets_table;
    const win_off = mem.readU16(win_tbl +% (@as(u32, mode) << 1) +% @as(u32, @bitCast(@as(i32, side) *% 6)));
    const win_x: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(@as(i32, hud_px_x) +% @as(i32, win_off) +% 1))))));
    if (win_x >= 0xEF) {
        mem.writeU8(types.addr.hud_win_x_lo, 0xEF);
    } else if (win_x > 0) {
        mem.writeU8(types.addr.hud_win_x_lo, @truncate(@as(u32, @bitCast(win_x))));
    }

    const panel_w = mem.readU16(types.addr.hud_panel_widths_table +% (@as(u32, mode) << 1));
    const win_right: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(@as(i32, hud_px_x) +% @as(i32, win_off) +% @as(i32, panel_w) +% 1))))));
    if (win_right >= 0xEF) {
        mem.writeU8(types.addr.hud_win_x_hi, 0xEF);
    } else if (win_right > 0) {
        mem.writeU8(types.addr.hud_win_x_hi, @truncate(@as(u32, @bitCast(win_right))));
    }

    mem.writeU8(types.addr.hud_win_y_lo, @truncate(panel_y));
    mem.writeU8(types.addr.hud_win_y_hi, @truncate(panel_y +% 0x38));
    mem.writeU8(types.addr.bldcnt_shadow, mem.readU8(types.addr.bldcnt_shadow) | 0x3F);
    mem.writeU8(types.addr.bldalpha_shadow, (mem.readU8(types.addr.bldalpha_shadow) | 0x1F) & 0xDF);

    const cap_x_base: i32 = @as(i32, side_x_off_main) +% @as(i32, hud_px_x);
    const cap_y_raw: i32 = @as(i32, @as(i16, @bitCast(@as(u16, @truncate((@as(u32, mem.readU8(layout +% 0x17)) +% panel_y) | 0x400)))));
    if (cap_pts == 0) {
        rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x16)) +% cap_x_base)) & 0x1FF;
        rt.r[1] = @bitCast(cap_y_raw);
        rt.r[2] = types.addr.hud_def_icon_oam;
        rt.r[3] = 0x2000;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802B717);
    } else {
        rt.r[0] = @as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x16)) +% cap_x_base)) & 0x1FF;
        rt.r[1] = @bitCast(cap_y_raw);
        rt.r[2] = types.addr.hud_cap_icon_oam;
        rt.r[3] = 0x2000;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802B77B);

        const cap_u16: u16 = @truncate(@as(u32, @bitCast(@as(i32, cap_pts) -% 1)));
        const blink_show = cap_u16 > 0x12 or math.modUnsigned32(mem.readU32(types.addr.frame_gate_mask), 0x1E) > 9;
        if (blink_show) {
            const num_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, mem.readU8(layout +% 0x1A)) +% cap_x_base)));
            const num_y: u16 = @truncate(@as(u32, mem.readU8(layout +% 0x1B)) +% panel_y);
            facade.hud.drawHudTwoDigitNumberNative(num_x, num_y, cap_pts);
        }
    }
}


/// Render battle info HUD (`0x0802AD80`).
pub fn renderBattleInfoHud() callconv(.c) void {
    if (!abi.enter(0x0802AD80)) return;
    renderBattleInfoHudNative();
    abi.retLr();
    return;
}


/// Enable battle-info HUD overlay callback and configure blend/window state (`0x0802AD0C`).
pub fn enableBattleInfoOverlayNative() void {
    if (mem.readU8(types.addr.battle_ui_state +% 5) == 0) return;

    rt.r[0] = 0x0802_AD81;
    rt.r[1] = 1;
    _ = shared.callAbiPreservingLr(sprite_anim.oamQueuePushIndexedAbi, 0x0802AD1F);
    _ = shared.callAbiPreservingLr(hw.clearWindowShadows, 0x0802AD23);

    mem.writeU8(types.addr.ui_blend_ctrl, mem.readU8(types.addr.ui_blend_ctrl) | 0xDF);
    mem.writeU8(types.addr.ui_blend_ctrl +% 1, mem.readU8(types.addr.ui_blend_ctrl +% 1) | 0x1F);
    mem.writeU16(types.addr.ui_blend_step_1e40, 8);
    mem.writeU16(types.addr.co_fade_level_1e60, 0x10);
    mem.writeU16(types.addr.co_fade_inv_2f30, 0);
}


/// Enable battle info overlay (`0x0802AD0C`).
pub fn enableBattleInfoOverlay() callconv(.c) void {
    if (!abi.enter(0x0802AD0C)) return;
    enableBattleInfoOverlayNative();
    abi.retLr();
    return;
}


// ---------------------------------------------------------------------------
// 9I.4 (B2) — Link Lobby & Sync Debug UI (0x08031E70..0x080329F8)
// ---------------------------------------------------------------------------

/// Draw 4 link player sync counters (`turn_mode_ptr+0x16..0x19`) and desync counter (`+0x1B`) (`0x08031E70`).
pub fn drawLinkSyncDebugCountersNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    for (0..4) |i| {
        const y: u8 = @intCast((i +% 10) << 3);
        const val = mem.readU8(tm +% 0x16 +% @as(u32, @intCast(i)));
        battle.combat_flow.drawHudAltDecimalDigitsNative(0xA0, y, val);
    }
    battle.combat_flow.drawHudAltDecimalDigitsNative(0xA0, 0x78, mem.readU8(tm +% 0x1B));
}


/// Draw link sync debug counters (`0x08031E70`).
pub fn drawLinkSyncDebugCounters() callconv(.c) void {
    if (!abi.enter(0x08031E70)) return;
    drawLinkSyncDebugCountersNative();
    abi.retLr();
    return;
}


/// Fill 32x32 `ai_map_overlay_buf` with checkerboard tiles from `link_lobby_bg_tiles_a` offset by `tile_base` (`0x08032130`).
pub fn initLinkLobbyCheckerboardBgNative(tile_base: u16) void {
    const buf = types.addr.ai_map_overlay_buf;
    const tbl = types.addr.link_lobby_bg_tiles_a;
    var row: u32 = 0;
    while (row <= 0x1F) : (row += 2) {
        const row_off = row << 5;
        const dst0 = buf +% (row << 6);
        const dst1 = dst0 +% 0x40;
        var col: u32 = 0;
        while (col <= 0x1F) : (col += 1) {
            const idx = (col -% row) & 7;
            const t0 = mem.readU16(tbl +% (idx << 1)) +% tile_base;
            const t1 = mem.readU16(tbl +% 0x10 +% (idx << 1)) +% tile_base;
            mem.writeU16(dst0 +% (col << 1), t0);
            mem.writeU16(dst1 +% (col << 1), t1);
        }
        if ((row & 3) == 0) {
            const parity = (row >> 2) & 1;
            const x_base = mem.readU8(tbl +% 0x40 +% parity);
            for (0..8) |k| {
                const pos = x_base +% row_off +% @as(u32, @intCast(k));
                const t_top = mem.readU16(tbl +% 0x20 +% (@as(u32, @intCast(k)) << 1)) +% tile_base;
                const t_bot = mem.readU16(tbl +% 0x30 +% (@as(u32, @intCast(k)) << 1)) +% tile_base;
                mem.writeU16(buf +% (pos << 1), t_top);
                mem.writeU16(buf +% (pos << 1) +% 0x40, t_bot);
            }
        }
    }
    _ = shared.callAbiPreservingLr(proc.bg3OffsetShadowSetAbi, 0x080321D9);
}


/// Initialize link lobby checkerboard BG (`0x08032130`).
pub fn initLinkLobbyCheckerboardBg() callconv(.c) void {
    if (!abi.enter(0x08032130)) return;
    initLinkLobbyCheckerboardBgNative(@truncate(rt.r[0]));
    abi.retLr();
    return;
}


/// Initialize the full Link Lobby UI graphics, palettes, tilemaps, and overlay state (`0x080322EC`).
pub fn initLinkLobbyUiScreenNative() void {
    rt.r[0] = 0x082E_21D8;
    _ = shared.callAbiPreservingLr(proc.fadeBgResetAndStartAbi, 0x080322FD);
    rt.r[0] = 0x70;
    _ = shared.callAbiPreservingLr(unit.overlay.unitBgVramTilesUploadAbi, 0x08032303);
    _ = shared.callAbiPreservingLr(proc.winBoxStyleInitAAbi, 0x08032307);
    _ = shared.callAbiPreservingLr(proc.winBoxStyleInitBAbi, 0x0803230B);
    _ = shared.callAbiPreservingLr(proc.winBoxStyleInitCAbi, 0x0803230F);
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x08032313);
    _ = shared.callAbiPreservingLr(proc.bg1OffsetShadowSetAbi, 0x08032317);
    _ = shared.callAbiPreservingLr(proc.bg2OffsetShadowSetAbi, 0x0803231B);
    _ = shared.callAbiPreservingLr(proc.bg3OffsetShadowSetAbi, 0x0803231F);
    _ = shared.callAbiPreservingLr(dma.copyBgTilemapBlockA, 0x08032323);
    _ = shared.callAbiPreservingLr(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x08032327);

    rt.r[0] = 0;
    rt.r[1] = 0x21A;
    _ = shared.callAbiPreservingLr(facade.dialogs.uiDlgBgTileSetup9Abi, 0x0803232F);

    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(co.coUnitPalettePtrAbi, 0x08032335);
    rt.r[1] = 0xB8 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803233F);

    rt.r[0] = 0x080E_B5F0;
    rt.r[1] = 0x0601_2BA0;
    rt.r[2] = 0xC0 << 1;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x0803234B);

    rt.r[0] = 0x080E_B770;
    rt.r[1] = 0x0601_2D20;
    rt.r[2] = 0xE0;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08032355);

    rt.r[0] = 0x080E_B850;
    rt.r[1] = 0x0601_2E00;
    rt.r[2] = 0x90 << 1;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08032361);

    rt.r[0] = 0x0809_4E8C;
    rt.r[1] = 0xA8 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803236D);

    var tile_idx: u16 = 0x179;
    var pal_dst: u32 = 0x300;
    var vram_slot: u32 = 0x62;
    for (0..4) |slot| {
        rt.r[0] = tile_idx;
        rt.r[1] = vram_slot;
        _ = shared.callAbiPreservingLr(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, 0x0803238B);
        tile_idx +%= @truncate(rt.r[0]);

        const pal_idx = mem.readU8(types.addr.battle_menu_icon_gfx_table +% (0xD2 << 2) +% (@as(u32, @intCast(slot)) *% 8) +% 4);
        rt.r[0] = 0x080E_9328 +% (@as(u32, pal_idx) << 5);
        rt.r[1] = pal_dst;
        rt.r[2] = 0x20;
        _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080323A3);

        pal_dst +%= 0x20;
        vram_slot +%= 1;
    }

    rt.r[0] = types.addr.link_lobby_panel_tiles;
    rt.r[1] = 0xE8 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080323C7);

    const local_slot: i8 = @bitCast(mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
    const local_slot_arg: u32 = @as(u32, @bitCast((@as(i32, local_slot) << 16) +% (0xD2 << 15))) >> 16;
    rt.r[0] = 0x14D;
    rt.r[1] = local_slot_arg;
    _ = shared.callAbiPreservingLr(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, 0x080323DF);

    const local_gfx_off: u32 = @bitCast((@as(i32, local_slot) << 3) +% (0xD2 << 2));
    const local_pal_idx = mem.readU8(types.addr.battle_menu_icon_gfx_table +% local_gfx_off +% 4);
    rt.r[0] = 0x080E_9328 +% (@as(u32, local_pal_idx) << 5);
    rt.r[1] = (0xD2 << 2) -% 0x88;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080323FF);

    var banner_tile: u16 = 0x1B1;
    inline for (.{ .{ @as(u32, 0x43), @as(u32, 0x08032409) }, .{ @as(u32, 0x44), @as(u32, 0x08032417) }, .{ @as(u32, 0x45), @as(u32, 0x08032425) } }) |step| {
        rt.r[0] = banner_tile;
        rt.r[1] = step[0];
        _ = shared.callAbiPreservingLr(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, step[1]);
        banner_tile +%= @truncate(rt.r[0]);
    }

    const tail_pal_idx = mem.readU8(types.addr.battle_menu_icon_gfx_table +% (0xCA << 1));
    rt.r[0] = 0x080E_9328 +% (@as(u32, tail_pal_idx) << 5);
    rt.r[1] = 0xE0 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803243B);

    rt.r[0] = 0x0808_D57C;
    rt.r[1] = 0x0601_3920;
    _ = shared.callAbiPreservingLr(hw.dispatchDmaCallbackAbi, 0x08032443);

    rt.r[0] = types.addr.blink_pal_slot14_a;
    rt.r[1] = 0xA0 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08032451);

    rt.r[0] = 0x127;
    _ = shared.callAbiPreservingLr(map.overlay.mapClearPaletteStagingRowAbi, 0x08032457);

    rt.r[0] = 0x0811_6AE8;
    rt.r[1] = 0x60;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08032461);

    rt.r[0] = types.addr.link_lobby_panel_pal_b;
    rt.r[1] = 0xE0;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803246B);

    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(map.overlay.mapDecompressTilesetAndApplyAbi, 0x08032471);

    rt.r[0] = types.addr.blink_pal_slot14_a;
    rt.r[1] = 0xC0 << 1;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803247D);

    rt.r[0] = 0x080E_9E48;
    rt.r[1] = 0x0600_8000;
    rt.r[2] = 0x80 << 1;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x0803248B);

    rt.r[0] = 0x080E_A148;
    rt.r[1] = types.addr.vram_obj_base;
    rt.r[2] = 0x80 << 1;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08032495);

    rt.r[0] = 0x0811_6BA8;
    rt.r[1] = 0x20;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0803249F);

    {
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        abi.write32(rt.r[13], 0x80 << 5);
        rt.r[0] = types.addr.link_lobby_bg_overlay_buf;
        rt.r[1] = 0x0810_2E48;
        rt.r[2] = 0;
        rt.r[3] = 1;
        _ = shared.callAbiPreservingLr(proc.fadeWindowRangeConfigAbi, 0x080324B3);

        abi.write32(rt.r[13], 0x80 << 5);
        rt.r[0] = types.addr.link_lobby_bg_overlay_buf;
        rt.r[1] = 0x0812_C1F8;
        rt.r[2] = 1;
        rt.r[3] = 0x10;
        _ = shared.callAbiPreservingLr(proc.fadeWindowRangeConfigAbi, 0x080324C1);
    }

    rt.r[0] = 0x080F_0DE0;
    rt.r[1] = 0x0601_36A0;
    _ = shared.callAbiPreservingLr(hw.clearHwBuffersAbi, 0x080324C9);

    rt.r[0] = 0x0812_82CC;
    rt.r[1] = 0x0600_8100;
    _ = shared.callAbiPreservingLr(hw.dispatchDmaCallbackAbi, 0x080324D1);

    rt.r[0] = 0x0812_8CA4;
    rt.r[1] = 0xE0 << 1;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080324DD);

    initLinkLobbyCheckerboardBgNative(8);

    mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1E, 0x10);
    mem.writeU16(mem.readU32(types.addr.map_overlay_ptr), 0x10);
}


/// Initialize Link Lobby UI screen (`0x080322EC`).
pub fn initLinkLobbyUiScreen() callconv(.c) void {
    if (!abi.enter(0x080322EC)) return;
    initLinkLobbyUiScreenNative();
    abi.retLr();
    return;
}


/// Step Link Lobby status badge animations and player status icon updates (`0x0803269C`).
pub fn stepLinkLobbyStatusUiProcNative(proc_ptr: u32) void {
    const frame: u32 = mem.readU32(types.addr.frame_gate_mask) & 0x3F;
    const cur_y: i16 = @bitCast(mem.readU16(proc_ptr +% 0x1C));
    const banner_y: i16 = @truncate(@as(i32, cur_y) +% 0x174);
    rt.r[0] = @bitCast(@as(i32, banner_y));
    rt.r[1] = 0x20;
    rt.r[2] = 0x082E_B08A;
    rt.r[3] = 0x7E1A;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x080326CD);

    const ov_ptr = mem.readU32(types.addr.map_overlay_ptr);
    const ov_mode = mem.readU16(ov_ptr +% 2);
    if (ov_mode != 3) {
        var slot: i32 = 0;
        while (slot <= 3) : (slot += 1) {
            const cur_ov_mode = mem.readU16(mem.readU32(types.addr.map_overlay_ptr) +% 2);
            if (cur_ov_mode == 1) {
                if (!state_mod.link.isLinkPlayerConnectedNative(@intCast(slot))) continue;
            }
            const tm = mem.readU32(types.addr.turn_mode_ptr);
            const local_slot: i8 = @bitCast(mem.readU8(tm +% 6));
            const s_u32: u32 = @intCast(slot);
            const tile_attr: u16 = @truncate((s_u32 *% 4 +% 0x179) | ((s_u32 +% 8) << 12));

            if (slot == @as(i32, local_slot)) {
                const slot_y: i16 = if (mem.readU8(tm) == 2)
                    @truncate((slot *% 16) +% 0x30)
                else blk: {
                    const dot_idx = @mod(frame, 30);
                    const dot_off = @as(i32, mem.readU8(types.addr.link_lobby_dot_anim_table +% dot_idx)) -% 8;
                    break :blk @truncate(((slot *% 16) +% 0x28) -% dot_off);
                };
                rt.r[0] = 0x54;
                rt.r[1] = @bitCast(@as(i32, slot_y));
                rt.r[2] = types.addr.link_lobby_slot_oam_table;
                rt.r[3] = tile_attr;
                _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, if (mem.readU8(tm) == 2) @as(u32, 0x0803272F) else @as(u32, 0x08032787));

                const src = types.addr.link_lobby_dot_tiles +% (s_u32 << 5) +% ((frame >> 2) << 1);
                const dst_base: u16 = @truncate((s_u32 +% 0x18) << 5);
                rt.r[0] = src;
                rt.r[1] = dst_base +% 2;
                rt.r[2] = 2;
                _ = shared.callAbiPreservingLr(dma.copyMaskedVramHalfwordsB, 0x08032827);
                rt.r[0] = src;
                rt.r[1] = dst_base +% 4;
                rt.r[2] = 2;
                _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08032837);
            } else {
                const slot_y: i16 = @truncate((slot *% 16) +% 0x30);
                rt.r[0] = 0x54;
                rt.r[1] = @bitCast(@as(i32, slot_y));
                rt.r[2] = types.addr.link_lobby_slot_oam_table;
                rt.r[3] = tile_attr;
                _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x080327C9);

                const status = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 0xA +% s_u32);
                const dst_base: u16 = @truncate((s_u32 +% 0x18) << 5);
                switch (status) {
                    0 => {
                        const src = types.addr.link_lobby_panel_tiles +% ((s_u32 +% 9) << 1);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 2;
                        rt.r[2] = 2;
                        _ = shared.callAbiPreservingLr(dma.copyMaskedVramHalfwordsB, 0x08032827);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 4;
                        rt.r[2] = 2;
                        _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08032837);
                    },
                    1, 2 => {
                        const src = types.addr.link_lobby_panel_tiles +% ((s_u32 +% 5) << 1);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 2;
                        rt.r[2] = 2;
                        _ = shared.callAbiPreservingLr(dma.copyMaskedVramHalfwordsB, 0x08032827);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 4;
                        rt.r[2] = 2;
                        _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08032837);
                    },
                    3, 5 => {
                        const src = types.addr.link_lobby_panel_tiles +% ((s_u32 +% 1) << 1);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 2;
                        rt.r[2] = 2;
                        _ = shared.callAbiPreservingLr(dma.copyMaskedVramHalfwordsB, 0x0803285D);
                        rt.r[0] = src;
                        rt.r[1] = dst_base +% 4;
                        rt.r[2] = 2;
                        _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x0803286D);
                    },
                    else => {},
                }
            }
        }
        const final_mode: i16 = @bitCast(mem.readU16(mem.readU32(types.addr.map_overlay_ptr) +% 2));
        drawLinkLobbyPlayerStatusIconsNative(final_mode);
    }

    const after_y = mem.readU16(proc_ptr +% 0x1C);
    if (after_y <= 0x7F) {
        mem.writeU16(proc_ptr +% 0x1C, after_y +% 4);
    }
}


/// Step Link Lobby status UI proc (`0x0803269C`).
pub fn stepLinkLobbyStatusUiProc() callconv(.c) void {
    if (!abi.enter(0x0803269C)) return;
    stepLinkLobbyStatusUiProcNative(rt.r[0]);
    abi.retLr();
    return;
}


/// Draw Link Lobby player status icons and names onto `bg2_reach_tilemap_buf` (`0x080329F8`).
pub fn drawLinkLobbyPlayerStatusIconsNative(mode: i16) void {
    if (mode == 2) return;
    const tilemap = types.addr.bg2_reach_tilemap_buf;
    var y_pos: u32 = 6;
    var slot: i32 = 0;
    while (slot <= 3) : ({
        slot += 1;
        y_pos +%= 2;
    }) {
        {
            rt.r[13] -%= 8;
            defer rt.r[13] +%= 8;
            abi.write32(rt.r[13], 2);
            abi.write32(rt.r[13] +% 4, 0xBA << 1);
            rt.r[0] = tilemap;
            rt.r[1] = 0xE;
            rt.r[2] = y_pos;
            rt.r[3] = 8;
            _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08032A41);
        }
        if (mode != 0) {
            if (!state_mod.link.isLinkPlayerConnectedNative(@intCast(slot))) continue;
        }
        const status = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 0xA +% @as(u32, @intCast(slot)));
        if (status <= 4) {
            const icon_ptr = mem.readU32(types.addr.link_lobby_icon_oam_table +% (@as(u32, status) << 2));
            rt.r[13] -%= 8;
            defer rt.r[13] +%= 8;
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, 0);
            rt.r[0] = 0xE;
            rt.r[1] = y_pos;
            rt.r[2] = tilemap;
            rt.r[3] = icon_ptr;
            _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x08032A87);
        } else {
            const name_ptr = types.addr.link_lobby_player_names +% (@as(u32, @intCast(slot)) *% 13);
            {
                rt.r[13] -%= 8;
                defer rt.r[13] +%= 8;
                abi.write32(rt.r[13], 0x8000);
                abi.write32(rt.r[13] +% 4, 0);
                rt.r[0] = 0xE;
                rt.r[1] = y_pos;
                rt.r[2] = tilemap;
                rt.r[3] = name_ptr;
                _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x08032AB9);
            }
            if (mode == 1) {
                const ready_cnt = mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @intCast(slot)));
                rt.r[13] -%= 8;
                defer rt.r[13] +%= 8;
                if (ready_cnt != 0) {
                    abi.write32(rt.r[13], 0x8000);
                    abi.write32(rt.r[13] +% 4, 0);
                    rt.r[0] = 0xE;
                    rt.r[1] = y_pos;
                    rt.r[2] = tilemap;
                    rt.r[3] = name_ptr;
                    _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x08032ADB);
                } else {
                    abi.write32(rt.r[13], 0xE0 << 7);
                    abi.write32(rt.r[13] +% 4, 0);
                    rt.r[0] = 0xE;
                    rt.r[1] = y_pos;
                    rt.r[2] = tilemap;
                    rt.r[3] = name_ptr;
                    _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x08032AF9);
                }
            }
        }
    }
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x08032B0D);
}


/// Draw Link Lobby player status icons (`0x080329F8`).
pub fn drawLinkLobbyPlayerStatusIcons() callconv(.c) void {
    if (!abi.enter(0x080329F8)) return;
    drawLinkLobbyPlayerStatusIconsNative(@truncate(@as(i32, @bitCast(rt.r[0]))));
    abi.retLr();
    return;
}


/// Copy 16 bytes from `src` to `dst` and write a NUL byte at `dst + 16` (`0x08033094`).
pub fn copyFixed16NullTerminatedNative(dst: u32, src: u32) void {
    for (0..16) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(dst +% off, mem.readU8(src +% off));
    }
    mem.writeU8(dst +% 16, 0);
}


/// Copy 16 bytes from `r1` to `r0` and NUL-terminate at `+16` (`0x08033094`).
pub fn copyFixed16NullTerminated() callconv(.c) void {
    if (!abi.enter(0x08033094)) return;
    copyFixed16NullTerminatedNative(rt.r[0], rt.r[1]);
    abi.retLr();
    return;
}


/// Draw 10-segment map loading progress bar and percentage from `map_overlay_ptr->+0xA` (`0x08033188`).
pub fn drawMapLoadingProgressBarProcNative() void {
    const pct: u16 = mem.readU16(mem.readU32(types.addr.map_overlay_ptr) +% 0xA);
    const segs: u32 = pct / 10;
    {
        rt.r[0] = 0x66;
        rt.r[1] = 0x38;
        rt.r[2] = types.addr.link_progress_bar_left_oam;
        rt.r[3] = 0x515D;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x080331A9);
    }
    if (segs != 0) {
        rt.r[0] = 0x6E;
        rt.r[1] = 0x38;
        rt.r[2] = mem.readU32(types.addr.link_progress_bar_fill_oam_table +% (segs << 2));
        rt.r[3] = 0x515D;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x080331BF);
    }
    if (segs != 10) {
        const x_i32: i32 = @as(i32, @bitCast((segs << 19) +% (0xDC << 15))) >> 16;
        rt.r[0] = @bitCast(x_i32);
        rt.r[1] = 0x38;
        rt.r[2] = mem.readU32(types.addr.link_progress_bar_empty_oam_table +% ((10 -% segs) << 2));
        rt.r[3] = 0x515D;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x080331E1);
    }
    {
        rt.r[0] = 0xBE;
        rt.r[1] = 0x38;
        rt.r[2] = types.addr.link_progress_bar_right_oam;
        rt.r[3] = 0x515D;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x080331ED);
    }
    {
        rt.r[0] = 0xA0;
        rt.r[1] = 0x20;
        rt.r[2] = pct;
        rt.r[3] = 0x127;
        _ = shared.callAbiPreservingLr(campaign.briefings.campaignDrawMaskedIconAndStepAbi, 0x080331FB);
    }
}


/// Draw map loading progress bar (`0x08033188`).
pub fn drawMapLoadingProgressBarProc() callconv(.c) void {
    if (!abi.enter(0x08033188)) return;
    drawMapLoadingProgressBarProcNative();
    abi.retLr();
    return;
}


/// Advance save progress bar X toward `map_overlay_ptr->+0xA + 100` and draw spinner (`0x0803329C`).
pub fn tickSaveProgressBarProcNative(proc_ptr: u32) void {
    const target: u16 = mem.readU16(mem.readU32(types.addr.map_overlay_ptr) +% 0xA) +% 100;
    mem.writeU16(proc_ptr +% 0x22, target);
    var cur_x: u16 = mem.readU16(proc_ptr +% 0x1E);
    const frame_mask = mem.readU32(types.addr.frame_gate_mask);
    if (cur_x != target and (frame_mask & 1) == 0) {
        cur_x +%= 1;
        mem.writeU16(proc_ptr +% 0x1E, cur_x);
    }
    const x: i32 = mem.readI16(proc_ptr +% 0x1E);
    const y: i32 = mem.readI16(proc_ptr +% 0x20);
    const frame_idx: u32 = (frame_mask >> 3) % 3;
    const oam_ptr = mem.readU32(types.addr.link_progress_spinner_oam +% (frame_idx << 2));
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    rt.r[2] = oam_ptr;
    rt.r[3] = 0x41C9;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x080332E9);
}


/// Tick save progress bar proc (`0x0803329C`).
pub fn tickSaveProgressBarProc() callconv(.c) void {
    if (!abi.enter(0x0803329C)) return;
    tickSaveProgressBarProcNative(rt.r[0]);
    abi.retLr();
    return;
}


/// Step link palette fade every 4th frame, decrementing `proc->+0x1C` and clearing proc at `0` (`0x080333D0`).
pub fn tickLinkPaletteFadeOutProcNative(proc_ptr: u32) void {
    if ((mem.readU32(types.addr.frame_gate_mask) & 3) == 0) {
        _ = shared.callAbiPreservingLr(hw.fadePaletteChannels, 0x080333E5);
        _ = shared.callAbiPreservingLr(hw.flushShadowPalette, 0x080333E9);
        mem.writeU16(proc_ptr +% 0x1C, mem.readU16(proc_ptr +% 0x1C) -% 1);
    }
    if (mem.readU16(proc_ptr +% 0x1C) == 0) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080333FD);
    }
}


/// Tick link palette fade out proc (`0x080333D0`).
pub fn tickLinkPaletteFadeOutProc() callconv(.c) void {
    if (!abi.enter(0x080333D0)) return;
    tickLinkPaletteFadeOutProcNative(rt.r[0]);
    abi.retLr();
    return;
}


/// Step link palette fade every frame, decrementing `i16(proc->+0x1E)` and clearing proc when `< 0` (`0x08033420`).
pub fn tickLinkPaletteFadeStepProcNative(proc_ptr: u32) void {
    _ = shared.callAbiPreservingLr(hw.fadePaletteChannels, 0x08033429);
    _ = shared.callAbiPreservingLr(hw.flushShadowPalette, 0x0803342D);
    const next_t: i16 = @bitCast(mem.readU16(proc_ptr +% 0x1E) -% 1);
    mem.writeU16(proc_ptr +% 0x1E, @bitCast(next_t));
    if (next_t < 0) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08033441);
    }
}


/// Tick link palette fade step proc (`0x08033420`).
pub fn tickLinkPaletteFadeStepProc() callconv(.c) void {
    if (!abi.enter(0x08033420)) return;
    tickLinkPaletteFadeStepProcNative(rt.r[0]);
    abi.retLr();
    return;
}


/// Open Link Map Select confirmation screen and spawn host or client confirm proc (`0x08033918`).
pub fn openLinkMapSelectConfirmScreenProcNative() void {
    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;

    const bg2 = types.addr.bg2_reach_tilemap_buf;
    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = bg2;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x20;
    _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08033935);

    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = types.addr.bg_tilemap_buffer;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x20;
    _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08033945);

    abi.write32(rt.r[13], 4);
    abi.write32(rt.r[13] +% 4, 0x33F);
    rt.r[0] = types.addr.bg_overlay_tilemap_buf;
    rt.r[1] = 0xD;
    rt.r[2] = 1;
    rt.r[3] = 0xD;
    _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08033959);

    rt.r[0] = 0xB;
    rt.r[1] = 5;
    rt.r[2] = 0xE;
    rt.r[3] = 7;
    _ = shared.callAbiPreservingLr(state.init.stateDrawFramedWindowBoxAAbi, 0x08033965);

    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0xC;
    rt.r[1] = 6;
    rt.r[2] = bg2;
    rt.r[3] = types.addr.link_confirm_prompt_oam_a;
    _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x0803397B);

    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0xC;
    rt.r[1] = 8;
    rt.r[2] = bg2;
    rt.r[3] = types.addr.link_confirm_prompt_oam_b;
    _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x0803398B);

    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x0803398F);
    _ = shared.callAbiPreservingLr(proc.bg1OffsetShadowSetAbi, 0x08033993);
    _ = shared.callAbiPreservingLr(proc.bg2OffsetShadowSetAbi, 0x08033997);

    rt.r[0] = 2;
    _ = shared.callAbiPreservingLr(turn.phase_ui.turnConfigFactionBlendRegsAbi, 0x0803399D);

    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov, turn.cycle.switchTurnOverlayStageNative(mem.readU16(ov), 8, 2));
    mem.writeU8(types.addr.link_player_ack_mask, 0);

    const ov_slot: u32 = mem.readU8(ov +% 9);
    const local_slot: u32 = @bitCast(@as(i32, mem.readI8(mem.readU32(types.addr.turn_mode_ptr) +% 6)));
    const proc_def: u32 = if (ov_slot != local_slot)
        types.addr.link_map_select_host_proc_def
    else blk: {
        rt.r[0] = @as(u8, mem.readU8(ov +% 8) +% 5);
        rt.r[1] = types.addr.link_map_preview_buf;
        _ = shared.callAbiPreservingLr(state.init.stateSaveSlotLoadAndVerifyAbi, 0x080339D3);
        break :blk types.addr.link_map_select_client_proc_def;
    };
    rt.r[0] = proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08033A0D);
    mem.writeU16(rt.r[0] +% 0x1C, mem.readU8(mem.readU32(types.addr.map_overlay_ptr) +% 8));
}


/// Open Link Map Select confirmation screen (`0x08033918`).
pub fn openLinkMapSelectConfirmScreenProc() callconv(.c) void {
    if (!abi.enter(0x08033918)) return;
    openLinkMapSelectConfirmScreenProcNative();
    abi.retLr();
    return;
}


/// Initialize link slot slide-in proc (`0x08033A60`).
pub fn initLinkSlotSlideInProcNative() void {
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov +% 0xA, 15);
    const dir = mem.readU8(ov +% 0x10);
    if (dir == 1) {
        mem.writeU16(ov +% 0xE, 0 -% mem.readU16(types.addr.link_slide_ramp_table +% 0x1E));
    } else if (dir == 2) {
        mem.writeU16(ov +% 0xE, mem.readU16(types.addr.link_slide_ramp_table +% (15 << 1)));
    }
    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(ov +% 0xE) -% 0x60);
}


/// Init link slot slide-in proc (`0x08033A60`).
pub fn initLinkSlotSlideInProc() callconv(.c) void {
    if (!abi.enter(0x08033A60)) return;
    initLinkSlotSlideInProcNative();
    abi.retLr();
    return;
}


/// Step link slot slide-in proc (`0x08033AB8`).
pub fn stepLinkSlotSlideInProcNative() void {
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    const step: u16 = mem.readU16(ov +% 0xA) -% 1;
    mem.writeU16(ov +% 0xA, step);
    const dir = mem.readU8(ov +% 0x10);
    if (dir == 1) {
        mem.writeU16(ov +% 0xE, 0 -% mem.readU16(types.addr.link_slide_ramp_table +% (@as(u32, step) << 1)));
    } else if (dir == 2) {
        mem.writeU16(ov +% 0xE, mem.readU16(types.addr.link_slide_ramp_table +% (@as(u32, step) << 1)));
    }
    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(ov +% 0xE) -% 0x60);
    if (step == 0) {
        rt.r[0] = 0x76;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08033B0B);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08033B13);
    }
}


/// Step link slot slide-in proc (`0x08033AB8`).
pub fn stepLinkSlotSlideInProc() callconv(.c) void {
    if (!abi.enter(0x08033AB8)) return;
    stepLinkSlotSlideInProcNative();
    abi.retLr();
    return;
}


/// Initialize link slot slide-out proc (`0x08033B30`).
pub fn initLinkSlotSlideOutProcNative() void {
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov +% 0xA, 0);
    const dir = mem.readU8(ov +% 0x10);
    if (dir == 1) {
        mem.writeU16(ov +% 0xE, mem.readU16(types.addr.link_slide_ramp_table));
    } else if (dir == 2) {
        mem.writeU16(ov +% 0xE, 0 -% mem.readU16(types.addr.link_slide_ramp_table));
    }
    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(ov +% 0xE) -% 0x60);
}


/// Init link slot slide-out proc (`0x08033B30`).
pub fn initLinkSlotSlideOutProc() callconv(.c) void {
    if (!abi.enter(0x08033B30)) return;
    initLinkSlotSlideOutProcNative();
    abi.retLr();
    return;
}


/// Step link slot slide-out proc (`0x08033B88`).
pub fn stepLinkSlotSlideOutProcNative() void {
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    const step: u16 = mem.readU16(ov +% 0xA) +% 1;
    mem.writeU16(ov +% 0xA, step);
    const dir = mem.readU8(ov +% 0x10);
    if (dir == 1) {
        mem.writeU16(ov +% 0xE, mem.readU16(types.addr.link_slide_ramp_table +% (@as(u32, step) << 1)));
    } else if (dir == 2) {
        mem.writeU16(ov +% 0xE, 0 -% mem.readU16(types.addr.link_slide_ramp_table +% (@as(u32, step) << 1)));
    }
    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(ov +% 0xE) -% 0x60);
    if (step == 15) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08033BDD);
    }
}


/// Step link slot slide-out proc (`0x08033B88`).
pub fn stepLinkSlotSlideOutProc() callconv(.c) void {
    if (!abi.enter(0x08033B88)) return;
    stepLinkSlotSlideOutProcNative();
    abi.retLr();
    return;
}


/// Clear BG1 header and draw link player name from `link_player_name_buf + slot * 19` (`0x08033BFC`).
pub fn drawLinkPlayerNameHeaderNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    rt.r[0] = mem.readU8(mem.readU32(ov_ptr) +% 4);
    _ = shared.callAbiPreservingLr(campaign.world_map.campaignMapOverviewDrawAAbi, 0x08033C0B);
    const ok: u8 = @truncate(rt.r[0]);
    if (ok != 0) return;

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const bg1 = types.addr.bg_tilemap_buffer;
    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = bg1;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x20;
    _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08033C2B);

    const ov = mem.readU32(ov_ptr);
    const ov_slot: u32 = mem.readU8(ov +% 9);
    const local_slot: u32 = @bitCast(@as(i32, mem.readI8(mem.readU32(types.addr.turn_mode_ptr) +% 6)));
    if (ov_slot != local_slot) {
        abi.write32(rt.r[13], 2);
        abi.write32(rt.r[13] +% 4, 0xBA << 1);
        rt.r[0] = bg1;
        rt.r[1] = 3;
        rt.r[2] = 4;
        rt.r[3] = 9;
        _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08033C4F);

        const slot: i32 = mem.readI16(mem.readU32(ov_ptr) +% 4);
        const name_ptr = types.addr.link_player_name_buf +% @as(u32, @bitCast(slot *% 19));
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[0] = 3;
        rt.r[1] = 4;
        rt.r[2] = bg1;
        rt.r[3] = name_ptr;
        _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x08033C73);
    }
    _ = shared.callAbiPreservingLr(proc.bg1OffsetShadowSetAbi, 0x08033C77);
}


/// Draw link player name header (`0x08033BFC`).
pub fn drawLinkPlayerNameHeader() callconv(.c) void {
    if (!abi.enter(0x08033BFC)) return;
    drawLinkPlayerNameHeaderNative();
    abi.retLr();
    return;
}


/// Handle Left/Right slot page switch in Link Player List screen (`0x08033C90`).
pub fn stepLinkSlotPageSwitchNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    var slot: u32 = mem.readU16(mem.readU32(ov_ptr) +% 4);
    rt.r[0] = types.addr.link_slot_slide_out_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x08033C9F);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 0x20) != 0) {
        while (true) {
            slot = (slot -% 1) & 3;
            if (mem.readU8(types.addr.link_player_ready_counts +% slot) != 0) break;
        }
        mem.writeU8(mem.readU32(ov_ptr) +% 0x10, 1);
    }
    if ((keys & 0x10) != 0) {
        while (true) {
            slot = (slot +% 1) & 3;
            if (mem.readU8(types.addr.link_player_ready_counts +% slot) != 0) break;
        }
        mem.writeU8(mem.readU32(ov_ptr) +% 0x10, 2);
    }
    const ov = mem.readU32(ov_ptr);
    const prev = mem.readU16(ov +% 4);
    mem.writeU16(ov +% 6, prev);
    mem.writeU16(ov +% 4, @truncate(slot));
    if (prev != @as(u16, @truncate(slot))) {
        rt.r[0] = types.addr.link_slot_slide_out_proc_def;
        _ = shared.callAbiPreservingLr(proc.procKillByScriptDefAbi, 0x08033D09);
        rt.r[0] = types.addr.link_slot_slide_in_proc_def;
        _ = shared.callAbiPreservingLr(proc.procKillByScriptDefAbi, 0x08033D0F);
        rt.r[0] = types.addr.link_slot_slide_out_proc_def;
        rt.r[1] = 0;
        _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08033D17);
        rt.r[0] = 0x67;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08033D1D);
    }
}


/// Step link slot page switch (`0x08033C90`).
pub fn stepLinkSlotPageSwitch() callconv(.c) void {
    if (!abi.enter(0x08033C90)) return;
    stepLinkSlotPageSwitchNative();
    abi.retLr();
    return;
}


/// Render Link Slot Panel (L/R arrows, slot label, player name, and BG0 scroll) (`0x08033D38`).
pub fn renderLinkSlotPanelNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    const ov = mem.readU32(ov_ptr);
    if (mem.readU8(ov +% 0xC) > 1) {
        const osc_idx = (mem.readU32(types.addr.frame_gate_mask) >> 3) & 3;
        const osc = mem.readU8(types.addr.link_slot_arrow_osc_table +% osc_idx);
        rt.r[0] = 0x58 -% osc;
        rt.r[1] = 0x4C;
        rt.r[2] = types.addr.link_slot_arrow_right_oam;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08033D6D);

        const osc2 = mem.readU8(types.addr.link_slot_arrow_osc_table +% ((mem.readU32(types.addr.frame_gate_mask) >> 3) & 3));
        rt.r[0] = 0xD8 +% osc2;
        rt.r[1] = 0x4C;
        rt.r[2] = types.addr.link_slot_arrow_left_oam;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08033D83);
    }

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const bg2 = types.addr.bg2_reach_tilemap_buf;
    abi.write32(rt.r[13], 2);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = bg2;
    rt.r[1] = 0xE;
    rt.r[2] = 2;
    rt.r[3] = 0xC;
    _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08033D9B);

    const slot0: i32 = mem.readI16(mem.readU32(ov_ptr) +% 4);
    const label_oam = mem.readU32(types.addr.link_slot_label_oam_table +% @as(u32, @bitCast(slot0 << 2)));
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0xE;
    rt.r[1] = 2;
    rt.r[2] = bg2;
    rt.r[3] = label_oam;
    _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x08033DBD);

    const slot1: i32 = mem.readI16(mem.readU32(ov_ptr) +% 4);
    const name_ptr = types.addr.link_player_name_buf +% @as(u32, @bitCast(slot1 *% 19));
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = 0x10;
    rt.r[1] = 2;
    rt.r[2] = bg2;
    rt.r[3] = name_ptr;
    _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x08033DDD);

    mem.writeU16(types.addr.bg0_vofs_shadow, 0xFFD8);
    mem.writeU16(types.addr.bg0_hofs_shadow, mem.readU16(mem.readU32(ov_ptr) +% 0xE) -% 0x60);
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x08033DF3);
}


/// Render Link Slot Panel (`0x08033D38`).
pub fn renderLinkSlotPanel() callconv(.c) void {
    if (!abi.enter(0x08033D38)) return;
    renderLinkSlotPanelNative();
    abi.retLr();
    return;
}


/// Initialize link player list screen, load 3 player names, and spawn slide-in proc (`0x08033EB4`).
pub fn openLinkPlayerListScreenProcNative() void {
    rt.r[13] -%= 0x3C;
    defer rt.r[13] +%= 0x3C;

    for (0..4) |i| {
        mem.writeU8(types.addr.link_player_ready_counts +% @as(u32, @intCast(i)), 0);
    }
    const ov_ptr = types.addr.map_overlay_ptr;
    mem.writeU8(mem.readU32(ov_ptr) +% 0xC, 0);

    abi.write32(rt.r[13], 0xA);
    abi.write32(rt.r[13] +% 4, 0x33F);
    rt.r[0] = types.addr.bg_overlay_tilemap_buf;
    rt.r[1] = 0xA;
    rt.r[2] = 5;
    rt.r[3] = 0xC;
    _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08033EE9);

    abi.write32(rt.r[13], 0xA);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    rt.r[0] = types.addr.bg2_reach_tilemap_buf;
    rt.r[1] = 0xA;
    rt.r[2] = 5;
    rt.r[3] = 0xC;
    _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08033EFD);

    rt.r[0] = 0xD;
    rt.r[1] = 1;
    rt.r[2] = 0xD;
    rt.r[3] = 4;
    _ = shared.callAbiPreservingLr(state.init.stateDrawFramedWindowBoxAAbi, 0x08033F09);

    rt.r[0] = 1;
    _ = shared.callAbiPreservingLr(turn.phase_ui.turnConfigFactionBlendRegsAbi, 0x08033F0F);
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x08033F13);
    _ = shared.callAbiPreservingLr(proc.bg2OffsetShadowSetAbi, 0x08033F17);

    const tmp_buf = rt.r[13] +% 8;
    var name_off: u32 = 0;
    for (0..3) |slot| {
        const s_u32: u32 = @intCast(slot);
        rt.r[0] = @as(u8, @truncate(s_u32));
        rt.r[1] = tmp_buf;
        _ = shared.callAbiPreservingLr(campaign.world_map.campaignMapWorkspaceInitWrapAbi, 0x08033F25);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            copyFixed16NullTerminatedNative(types.addr.link_player_name_buf +% name_off, tmp_buf);
            const cnt_addr = types.addr.link_player_ready_counts +% s_u32;
            mem.writeU8(cnt_addr, mem.readU8(cnt_addr) +% 1);
            const ov = mem.readU32(ov_ptr);
            mem.writeU8(ov +% 0xC, mem.readU8(ov +% 0xC) +% 1);
        } else {
            const ov = mem.readU32(ov_ptr);
            const ov_slot: u32 = mem.readU8(ov +% 9);
            const local_slot: u32 = @bitCast(@as(i32, mem.readI8(mem.readU32(types.addr.turn_mode_ptr) +% 6)));
            if (ov_slot != local_slot) {
                rt.r[0] = types.addr.link_player_name_buf +% name_off;
                rt.r[1] = types.addr.link_empty_slot_name_str;
                _ = shared.callAbiPreservingLr(crt.cStrcpy, 0x08033F81);
                const cnt_addr = types.addr.link_player_ready_counts +% s_u32;
                mem.writeU8(cnt_addr, mem.readU8(cnt_addr) +% 1);
                const ov2 = mem.readU32(ov_ptr);
                mem.writeU8(ov2 +% 0xC, mem.readU8(ov2 +% 0xC) +% 1);
            }
        }
        name_off +%= 19;
    }

    var s: i32 = 2;
    while (s >= 0) : (s -= 1) {
        if (mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @intCast(s))) != 0) {
            const ov = mem.readU32(ov_ptr);
            mem.writeU16(ov +% 4, @intCast(s));
            mem.writeU16(ov +% 6, @intCast(s));
        }
    }

    const ov = mem.readU32(ov_ptr);
    mem.writeU8(ov +% 0x10, 0);
    mem.writeU16(mem.readU32(ov_ptr) +% 0xE, 0);
    _ = shared.callAbiPreservingLr(map.overlay.mapConfigDisplayControlBlendAbi, 0x08033FC7);
    drawLinkPlayerNameHeaderNative();
    mem.writeU16(mem.readU32(ov_ptr) +% 0xA, 0);
    rt.r[0] = types.addr.link_slot_slide_in_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08033FD7);
}


/// Open link player list screen (`0x08033EB4`).
pub fn openLinkPlayerListScreenProc() callconv(.c) void {
    if (!abi.enter(0x08033EB4)) return;
    openLinkPlayerListScreenProcNative();
    abi.retLr();
    return;
}


/// Handle link slot confirmation input (`0x0803402C`).
pub fn handleLinkSlotConfirmProcNative() void {
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x68;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08034043);
    }
    if ((keys & 9) == 0) return;

    rt.r[0] = types.addr.link_slot_slide_out_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x08034057);
    const out_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (out_slot != -1) return;

    rt.r[0] = types.addr.link_slot_slide_in_proc_def;
    _ = shared.callAbiPreservingLr(proc_mod.procFindSlotByScriptDefAbi, 0x0803406B);
    const in_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (in_slot != out_slot) return;

    _ = shared.callAbiPreservingLr(facade.screens.uiEndProcC5C4Abi, 0x08034077);
    rt.r[0] = types.addr.link_slot_slide_out_proc_def;
    _ = shared.callAbiPreservingLr(proc.procKillByScriptDefAbi, 0x0803407D);
    rt.r[0] = types.addr.link_slot_slide_in_proc_def;
    _ = shared.callAbiPreservingLr(proc.procKillByScriptDefAbi, 0x08034083);

    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU8(ov +% 8, @truncate(mem.readU16(ov +% 4)));
    mem.writeU8(types.addr.link_player_ready_mask, 0);
    mem.writeU8(types.addr.link_player_ack_mask, mem.readU8(types.addr.link_player_ready_mask));
    rt.r[0] = 0x71;
    _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0803409D);
    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080340A5);
}


/// Handle link slot confirm proc (`0x0803402C`).
pub fn handleLinkSlotConfirmProc() callconv(.c) void {
    if (!abi.enter(0x0803402C)) return;
    handleLinkSlotConfirmProcNative();
    abi.retLr();
    return;
}


/// Load rain OBJ tiles to VRAM and seed 32 rain particles (`0x08035488`).
pub fn initRainWeatherParticlesNative() void {
    rt.r[0] = types.addr.rain_tiles_rom;
    rt.r[1] = types.addr.vram_rain_dst;
    rt.r[2] = 0x60;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08035495);

    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const slot = types.addr.rain_particle_buf +% (i *% 12);
        const rx: u16 = @truncate((math.nextRngNative() % 255) << 8);
        mem.writeU16(slot +% 0x0, rx);
        const ry: u16 = @truncate((math.nextRngNative() % 255) << 8);
        mem.writeU16(slot +% 0x2, ry);
        const tbl_off = (i & 0xF) *% 6;
        mem.writeU16(slot +% 0x4, mem.readU16(types.addr.weather_particle_table +% tbl_off +% 0));
        mem.writeU16(slot +% 0x6, mem.readU16(types.addr.weather_particle_table +% tbl_off +% 2));
        mem.writeU16(slot +% 0x8, mem.readU16(types.addr.weather_particle_table +% tbl_off +% 4));
    }
}


/// Initialize rain weather particles (`0x08035488`).
pub fn initRainWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x08035488)) return;
    initRainWeatherParticlesNative();
    abi.retLr();
    return;
}


/// Advance 32 rain particles and emit 16 OAM sprites per frame (`0x08035518`).
pub fn stepRainWeatherParticlesNative() void {
    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const slot = types.addr.rain_particle_buf +% (i *% 12);
        mem.writeU16(slot +% 0x0, mem.readU16(slot +% 0x0) +% mem.readU16(slot +% 0x4));
        mem.writeU16(slot +% 0x2, mem.readU16(slot +% 0x2) +% mem.readU16(slot +% 0x6));
    }

    const half = mem.readU32(types.addr.frame_gate_mask) & 1;
    const start = half << 4;
    const end = start +% 16;
    var j: u32 = start;
    while (j < end) : (j += 1) {
        const slot = types.addr.rain_particle_buf +% (j *% 12);
        const cam = mem.readU32(types.addr.camera_state_ptr);
        const sx = ((mem.readU16(slot +% 0x0) >> 8) -% mem.readU16(cam +% types.CameraState.cam_px_x_off)) & 0xFF;
        const sy = ((mem.readU16(slot +% 0x2) >> 8) -% mem.readU16(cam +% types.CameraState.cam_px_y_off)) & 0xFF;
        const attr = mem.readU16(slot +% 0x8);
        rt.r[0] = sx;
        rt.r[1] = sy;
        rt.r[2] = types.addr.rain_particle_oam;
        rt.r[3] = attr;
        _ = shared.callAbiPreservingLr(sprite_anim.oamWindowMaskBuildAbi, 0x08035591);
    }
}


/// Step rain weather particles (`0x08035518`).
pub fn stepRainWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x08035518)) return;
    stepRainWeatherParticlesNative();
    abi.retLr();
    return;
}


/// Load snow OBJ tiles to VRAM and seed 32 snow particles (`0x080355B4`).
pub fn initSnowWeatherParticlesNative() void {
    rt.r[0] = types.addr.snow_tiles_rom;
    rt.r[1] = types.addr.vram_snow_dst;
    rt.r[2] = 0x60;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x080355C1);

    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const slot = types.addr.snow_particle_buf +% (i *% 12);
        const rx: u16 = @truncate((math.nextRngNative() % 255) << 8);
        mem.writeU16(slot +% 0x0, rx);
        const ry: u16 = @truncate((math.nextRngNative() % 255) << 8);
        mem.writeU16(slot +% 0x2, ry);
        const tbl_off = (i & 0xF) *% 6;
        const vx = mem.readU16(types.addr.weather_particle_table +% tbl_off +% 0);
        mem.writeU16(slot +% 0x4, vx *% 3);
        const vy = mem.readU16(types.addr.weather_particle_table +% tbl_off +% 2);
        mem.writeU16(slot +% 0x6, vy << 3);
        mem.writeU16(slot +% 0x8, mem.readU16(types.addr.weather_particle_table +% tbl_off +% 4));
    }
}


/// Initialize snow weather particles (`0x080355B4`).
pub fn initSnowWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x080355B4)) return;
    initSnowWeatherParticlesNative();
    abi.retLr();
    return;
}


/// Advance 32 snow particles and emit 16 OAM sprites per frame (`0x08035648`).
pub fn stepSnowWeatherParticlesNative() void {
    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const slot = types.addr.snow_particle_buf +% (i *% 12);
        mem.writeU16(slot +% 0x0, mem.readU16(slot +% 0x0) +% mem.readU16(slot +% 0x4));
        mem.writeU16(slot +% 0x2, mem.readU16(slot +% 0x2) +% mem.readU16(slot +% 0x6));
    }

    const half = mem.readU32(types.addr.frame_gate_mask) & 1;
    const start = half << 4;
    const end = start +% 16;
    var j: u32 = start;
    while (j < end) : (j += 1) {
        const slot = types.addr.snow_particle_buf +% (j *% 12);
        const cam = mem.readU32(types.addr.camera_state_ptr);
        const sx = ((mem.readU16(slot +% 0x0) >> 8) -% mem.readU16(cam +% types.CameraState.cam_px_x_off)) & 0xFF;
        const sy = ((mem.readU16(slot +% 0x2) >> 8) -% mem.readU16(cam +% types.CameraState.cam_px_y_off)) & 0xFF;
        const oam_idx = mem.readU16(slot +% 0x8);
        rt.r[0] = sx;
        rt.r[1] = sy;
        rt.r[2] = types.addr.snow_particle_oam_table +% (@as(u32, oam_idx) << 3);
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(sprite_anim.oamWindowMaskBuildAbi, 0x080356C7);
    }
}


/// Step snow weather particles (`0x08035648`).
pub fn stepSnowWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x08035648)) return;
    stepSnowWeatherParticlesNative();
    abi.retLr();
    return;
}


/// Step active weather particles (rain if weather==1, snow if weather==2) (`0x080357D8`).
pub fn stepActiveWeatherParticlesNative() void {
    const w = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    if (w == 1) {
        stepRainWeatherParticlesNative();
    } else if (w == 2) {
        stepSnowWeatherParticlesNative();
    }
}


/// Step active weather particles (`0x080357D8`).
pub fn stepActiveWeatherParticles() callconv(.c) void {
    if (!abi.enter(0x080357D8)) return;
    stepActiveWeatherParticlesNative();
    abi.retLr();
    return;
}


/// Allocate free map anim slot (`0..2`) in `map_anim_slot_pool` and spawn `map_anim_slot_proc_def` (`0x08035834`).
pub fn spawnMapAnimSlotProcNative(tx: u16, ty: u16, anim_type: u8) void {
    var i: u32 = 0;
    while (i < 3) : (i += 1) {
        const slot = types.addr.map_anim_slot_pool +% (i *% types.map_anim_slot_stride);
        if (mem.readU8(slot +% 8) == 0) {
            mem.writeU16(slot +% 0x14, tx << 4);
            mem.writeU16(slot +% 0x16, ty << 4);
            mem.writeU8(slot +% 8, 2);
            mem.writeU8(slot +% 9, anim_type);
            rt.r[0] = types.addr.map_anim_slot_proc_def;
            rt.r[1] = 0;
            _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08035875);
            mem.writeU16(rt.r[0] +% 0x1E, @truncate(i));
            return;
        }
    }
}


/// Spawn map anim slot proc (`0x08035834`).
pub fn spawnMapAnimSlotProc() callconv(.c) void {
    if (!abi.enter(0x08035834)) return;
    spawnMapAnimSlotProcNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
    abi.retLr();
    return;
}


/// Clamp and pan camera target if `(px_x, px_y)` lies outside viewport deadzone (`0x080358C0`).
pub fn panCameraToPixelPosNative(px_x: i16, px_y: i16) void {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const cur_x: i32 = mem.readI16(cam +% types.CameraState.cam_px_x_off);
    const cur_y: i32 = mem.readI16(cam +% types.CameraState.cam_px_y_off);
    const px_x32: i32 = px_x;
    const px_y32: i32 = px_y;

    var target_x: i32 = 10000;
    const dx: i32 = px_x32 -% cur_x;
    if (dx <= 31) {
        target_x = @as(i16, @truncate(px_x32 -% 32));
    } else if (dx > 192) {
        target_x = @as(i16, @truncate(px_x32 -% 192));
    }

    var target_y: i32 = 10000;
    const dy: i32 = px_y32 -% cur_y;
    if (dy <= 31) {
        target_y = @as(i16, @truncate(px_y32 -% 32));
    } else if (dy > 112) {
        target_y = @as(i16, @truncate(px_y32 -% 112));
    }

    if (target_x == 10000 and target_y == 10000) return;

    var out_x: i16 = undefined;
    if (target_x == 10000) {
        out_x = @truncate(cur_x);
    } else if (target_x < 0) {
        out_x = 0;
    } else {
        const max_tx: i32 = @as(i32, mem.readU16(cam +% types.CameraState.width_off)) -% 15;
        const max_px_x: i32 = max_tx << 4;
        out_x = if (target_x > max_px_x) @truncate(max_px_x) else @truncate(target_x);
    }

    var out_y: i16 = undefined;
    if (target_y == 10000) {
        out_y = @truncate(cur_y);
    } else if (target_y < 0) {
        out_y = 0;
    } else {
        const max_ty: i32 = @as(i32, mem.readU16(cam +% types.CameraState.height_off)) -% 10;
        const max_px_y: i32 = max_ty << 4;
        out_y = if (target_y > max_px_y) @truncate(max_px_y) else @truncate(target_y);
    }

    mem.writeU16(cam +% types.CameraState.cam_px_x_off, @bitCast(out_x));
    mem.writeU16(cam +% types.CameraState.cam_px_y_off, @bitCast(out_y));
    map.cursor_fog.syncCameraScrollRegistersNative();
}


/// Pan camera to pixel position (`0x080358C0`).
pub fn panCameraToPixelPos() callconv(.c) void {
    if (!abi.enter(0x080358C0)) return;
    panCameraToPixelPosNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
    abi.retLr();
    return;
}


/// Update unit anim slot sprite visibility and pan camera if active (`0x08035990`).
pub fn updateUnitAnimSlotVisibilityNative(slot_idx: i16) void {
    const slot_off: u32 = @bitCast(@as(i32, slot_idx) *% @as(i32, types.proc_slot_stride));
    const slot_ptr = mem.readU32(types.addr.proc_table +% slot_off +% 0x18);
    var cam = mem.readU32(types.addr.camera_state_ptr);
    const py: i32 = mem.readI16(slot_ptr +% 0x16);
    const cy: i32 = mem.readI16(cam +% types.CameraState.cam_px_y_off);
    const rel_y: u32 = @bitCast((py -% cy) +% 8);
    if (rel_y > 0xA8) {
        rt.r[0] = @bitCast(@as(i32, slot_idx));
        rt.r[1] = 0;
        rt.r[2] = 0xF0;
        _ = shared.callAbiPreservingLr(sprite_anim.animSetProcSlotPosAbi, 0x080359DD);
        return;
    }
    const px: i32 = mem.readI16(slot_ptr +% 0x14);
    const cx: i32 = mem.readI16(cam +% types.CameraState.cam_px_x_off);
    const rel_x: i32 = px -% cx;
    if (rel_x < -8 or rel_x > 0xF0) {
        rt.r[0] = @bitCast(@as(i32, slot_idx));
        rt.r[1] = 0;
        rt.r[2] = 0xF0;
        _ = shared.callAbiPreservingLr(sprite_anim.animSetProcSlotPosAbi, 0x080359DD);
        return;
    }
    if (mem.readU8(slot_ptr +% 8) == 2) {
        if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) == 0 or
            mem.readU16(types.addr.turn_phase) != 0x10)
        {
            panCameraToPixelPosNative(@truncate(px), @truncate(py));
        }
    }
    cam = mem.readU32(types.addr.camera_state_ptr);
    const sx: i16 = @truncate((mem.readI16(slot_ptr +% 0x14) -% mem.readI16(cam +% types.CameraState.cam_px_x_off)) +% 8);
    const sy: i16 = @truncate((mem.readI16(slot_ptr +% 0x16) -% mem.readI16(cam +% types.CameraState.cam_px_y_off)) +% 5);
    rt.r[0] = @bitCast(@as(i32, slot_idx));
    rt.r[1] = @bitCast(@as(i32, sx));
    rt.r[2] = @bitCast(@as(i32, sy));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetProcSlotPosAbi, 0x08035A2B);
}


/// Update unit anim slot visibility (`0x08035990`).
pub fn updateUnitAnimSlotVisibility() callconv(.c) void {
    if (!abi.enter(0x08035990)) return;
    updateUnitAnimSlotVisibilityNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
    abi.retLr();
    return;
}


/// Spawn map effect marker sprite at `(px_x, px_y)` if inside visible viewport (`0x08035B18`).
pub fn spawnMapEffectMarkerNative(px_x: i16, px_y: i16, unk: u16) void {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const cam_x = mem.readI16(cam +% types.CameraState.cam_px_x_off);
    const cam_y = mem.readI16(cam +% types.CameraState.cam_px_y_off);
    const dx: u32 = @bitCast(@as(i32, px_x) -% @as(i32, cam_x));
    if (dx > 0xEF) return;
    const dy: i32 = @as(i32, px_y) -% @as(i32, cam_y);
    if (dy < 0 or dy > 0x9F) return;

    rt.r[13] -%= 12;
    defer rt.r[13] +%= 12;
    mem.writeU32(rt.r[13], 2);
    rt.r[0] = types.addr.map_effect_marker_oam;
    rt.r[1] = 0xFF;
    rt.r[2] = types.addr.map_effect_marker_anim;
    rt.r[3] = unk;
    _ = shared.callAbiPreservingLr(proc.procEntitySlotSpawnAbi, 0x08035B63);

    const slot_idx: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(slot_idx *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(proc_ptr +% 0x1E, @bitCast(px_x));
    mem.writeU16(proc_ptr +% 0x20, @bitCast(px_y));

    const cam2 = mem.readU32(types.addr.camera_state_ptr);
    const sx: i32 = @as(i16, @truncate(@as(i32, px_x) -% @as(i32, mem.readI16(cam2 +% types.CameraState.cam_px_x_off))));
    const sy: i32 = @as(i16, @truncate(@as(i32, px_y) -% @as(i32, mem.readI16(cam2 +% types.CameraState.cam_px_y_off))));
    rt.r[0] = @bitCast(slot_idx);
    rt.r[1] = @bitCast(sx);
    rt.r[2] = @bitCast(sy);
    _ = shared.callAbiPreservingLr(sprite_anim.animSetProcSlotPosAbi, 0x08035B93);

    rt.r[0] = rt.r[13] +% 4;
    rt.r[1] = @bitCast(slot_idx);
    _ = shared.callAbiPreservingLr(sprite_anim.animCopyVecPairToPtrAbi, 0x08035B9B);

    const v0 = mem.readU32(rt.r[13] +% 4);
    const v1 = mem.readU32(rt.r[13] +% 8);
    const patched_v1 = (v1 & 0xFFFF_0C00) | 0x80EC;
    rt.r[0] = @bitCast(slot_idx);
    rt.r[1] = v0;
    rt.r[2] = patched_v1;
    _ = shared.callAbiPreservingLr(sprite_anim.animSetVecPairAbi, 0x08035BB9);
}


/// Spawn map effect marker (`0x08035B18`).
pub fn spawnMapEffectMarker() callconv(.c) void {
    if (!abi.enter(0x08035B18)) return;
    spawnMapEffectMarkerNative(
        @bitCast(@as(u16, @truncate(rt.r[0]))),
        @bitCast(@as(u16, @truncate(rt.r[1]))),
        @truncate(rt.r[2]),
    );
    abi.retLr();
    return;
}


test "encodeScreenEntry packs tile, palette bank, and flip flags" {
    try std.testing.expectEqual(@as(u16, 0x2015), facade.hud.encodeScreenEntry(0x15, 2, 0));
    try std.testing.expectEqual(@as(u16, 0x2415), facade.hud.encodeScreenEntry(0x15, 2, 1));
    try std.testing.expectEqual(@as(u32, 0x0300_48D4), types.addr.ui_dialog_state_ptr);
    try std.testing.expect(@TypeOf(facade.hud.stepBannerBounceInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepBannerBounceOutProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepDayBannerZoomProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepDayBannerFadeInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepCoFadeOutProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepCoFadeInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepDayBannerShrinkProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepDayBannerExpandProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepDayBannerSequenceProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.hud.drawDayBannerDigitsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.hud.destroyProcChild18IfSetNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.hud.isCoStatusProcActiveNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.hud.stepDebugBattleSettingsProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.tickFogDebugMenuProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.tickUnitDebugStatusProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.initMoveRangeArrowOamProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepMoveRangeArrowOamProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.initCameraPanProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.hud.stepCameraPanProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.hud.focusCursorAndPanCameraNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(facade.hud.initAttackTargetCursorProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepAttackTargetSelectProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepFreeTargetSelectProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.isTileInViewportNative) == fn (i32, i32) bool);
    try std.testing.expect(@TypeOf(facade.hud.cycleUnloadDirNextNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.cycleUnloadDirPrevNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.initCargoUnloadDirProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.stepCargoUnloadDirProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.initFundsDeltaTickProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.hud.stepFundsDeltaTickProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.hud.spawnFundsDeltaTickProcNative) == fn (u16, u16, u32, u8) void);
    try std.testing.expect(@TypeOf(facade.hud.getHudUnitPanelModeAtTileNative) == fn (u8, u8) u8);
    try std.testing.expect(@TypeOf(facade.hud.syncHudCursorTileNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.slideHudPanelLeftNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.slideHudPanelRightNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.updateHudPanelSideNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.drawHudTwoDigitNumberNative) == fn (u16, u16, i16) void);
    try std.testing.expect(@TypeOf(facade.hud.drawHudUnitMiniCardNative) == fn (u16, u16, u16, u16, u8, u8, u8, u16) void);
    try std.testing.expect(@TypeOf(facade.hud.initHudPanelStateNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.hud.drawHudUnitPreviewTextNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(facade.hud.drawHudArmySummaryNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(renderBattleInfoHudNative) == fn () void);
    try std.testing.expect(@TypeOf(enableBattleInfoOverlayNative) == fn () void);
    try std.testing.expect(@TypeOf(drawLinkSyncDebugCountersNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkLobbyCheckerboardBgNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(initLinkLobbyUiScreenNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkLobbyStatusUiProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(drawLinkLobbyPlayerStatusIconsNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(copyFixed16NullTerminatedNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(drawMapLoadingProgressBarProcNative) == fn () void);
    try std.testing.expect(@TypeOf(tickSaveProgressBarProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(tickLinkPaletteFadeOutProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(tickLinkPaletteFadeStepProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(openLinkMapSelectConfirmScreenProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkSlotSlideInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkSlotSlideInProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkSlotSlideOutProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkSlotSlideOutProcNative) == fn () void);
    try std.testing.expect(@TypeOf(drawLinkPlayerNameHeaderNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkSlotPageSwitchNative) == fn () void);
    try std.testing.expect(@TypeOf(renderLinkSlotPanelNative) == fn () void);
    try std.testing.expect(@TypeOf(openLinkPlayerListScreenProcNative) == fn () void);
    try std.testing.expect(@TypeOf(handleLinkSlotConfirmProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initRainWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(stepRainWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(initSnowWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(stepSnowWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(stepActiveWeatherParticlesNative) == fn () void);
    try std.testing.expect(@TypeOf(spawnMapAnimSlotProcNative) == fn (u16, u16, u8) void);
    try std.testing.expect(@TypeOf(panCameraToPixelPosNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(updateUnitAnimSlotVisibilityNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(spawnMapEffectMarkerNative) == fn (i16, i16, u16) void);
}
