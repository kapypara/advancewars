//! Shared Advance Wars GBA memory addresses and core game structs verified
//! against live EWRAM/IWRAM and ROM disassembly inspection.

const std = @import("std");

/// Verified RAM addresses in Advance Wars (USA Rev 1).
pub const addr = struct {
    pub const vs_player_select_state: u32 = 0x0200_0036;
    pub const sys_state_ptr: u32 = 0x0201_00B0;
    pub const palette_dirty_flags: u32 = 0x0201_04B4;
    pub const oam_attr_table: u32 = 0x0201_1924;
    pub const oam_queue: u32 = 0x0201_1D24;
    pub const bg2_reach_tilemap_buf: u32 = 0x0201_2B40;
    pub const bg_tilemap_buffer: u32 = 0x0201_3340;
    pub const ai_map_overlay_buf: u32 = 0x0201_4340;
    pub const map_workspace: u32 = 0x0201_57F8;
    pub const save_flags: u32 = 0x0201_F9A8;
    pub const save_records: u32 = 0x0201_F9F0;
    pub const ui_cursor_src_byte: u32 = 0x0201_FD1D;
    pub const camera_state_ptr: u32 = 0x0828_2CB4;
    pub const entity_table_ptr: u32 = 0x0828_2CBC;
    pub const unit_list_ptr: u32 = 0x0828_2CB8;
    pub const unit_stats_table: u32 = 0x0828_3058;
    pub const terrain_stats_table: u32 = 0x0828_4170;
    pub const co_data_table: u32 = 0x0828_4A0C;
    pub const pathfinder_state_ptr: u32 = 0x0828_5ABC;
    pub const tile_info_table: u32 = 0x0828_7478;
    pub const unit_data_table_9e88: u32 = 0x0828_9E88;
    pub const unit_cap_table_2ee5: u32 = 0x0828_2EE5;
    pub const supply_eligible_table: u32 = 0x0828_2ECC;
    pub const turn_mode_ptr: u32 = 0x0828_BFFC;
    pub const map_overlay_ptr: u32 = 0x0828_C05C;
    pub const active_army_unit_base: u32 = 0x0300_41E8;
    pub const bfs_queue_tail_ptr: u32 = 0x0300_4224;
    pub const bfs_queue_bank_flag: u32 = 0x0300_4300;
    pub const bfs_cur_node_ptr: u32 = 0x0300_443C;
    pub const ai_army_team_snapshot: u32 = 0x0300_4480;
    pub const bfs_queue_count: u32 = 0x0300_446C;
    pub const pending_turn_phase: u32 = 0x0300_48C8;
    pub const active_army_slot_4870: u32 = 0x0300_4870;

    pub const main_callback_slot: u32 = 0x0300_0D8C;
    pub const script_flag_0da4: u32 = 0x0300_0DA4;
    pub const camera_scroll_y_off: u32 = 0x0300_0DBC;
    pub const proc_table: u32 = 0x0300_0E10;
    pub const active_proc_idx: u32 = 0x0300_1D18;
    pub const camera_scroll_x_off: u32 = 0x0300_1D48;
    pub const script_pool: u32 = 0x0300_1D50;
    pub const anim_pool: u32 = 0x0300_2320;
    pub const oam_queue_used: u32 = 0x0300_2F00;
    pub const hw_init_flag_2f24: u32 = 0x0300_2F24;
    pub const script_flag_2f44: u32 = 0x0300_2F44;
    pub const script_var_31f8: u32 = 0x0300_31F8;
    pub const script_var_31fc: u32 = 0x0300_31FC;
    pub const battle_cmd_flag: u32 = 0x0300_3200;
    pub const battle_ctx_defender: u32 = 0x0300_0D50;
    pub const battle_ctx_attacker: u32 = 0x0300_0D70;
    pub const rng_seed: u32 = 0x0300_1D30;
    pub const primary_damage_table: u32 = 0x0828_3B48;
    pub const secondary_damage_table: u32 = 0x0828_3D88;
    pub const submerged_damage_table: u32 = 0x0828_3FC8;
    pub const unit_active_count: u32 = 0x0300_3570;
    pub const turn_phase: u32 = 0x0300_357C;
    pub const menu_selection: u32 = 0x0300_3580;
    pub const battle_substate: u32 = 0x0300_35EC;
    pub const ai_attack_candidates_ptr: u32 = 0x0300_35F0;
    pub const reachability_rows: u32 = 0x0300_3600;
    pub const cursor_x_px: u32 = 0x0300_36A0;
    pub const cursor_y_px: u32 = 0x0300_36A2;
    pub const cursor_tile_x: u32 = 0x0300_36A4;
    pub const cursor_tile_y: u32 = 0x0300_36A6;
    pub const active_cursor_state: u32 = 0x0300_36AC;
    pub const menu_guard: u32 = 0x0300_4280;
    pub const ai_node_list_ptr: u32 = 0x0300_41D8;
    pub const selected_unit_idx: u32 = 0x0300_41F8;
    pub const unload_dir_idx: u32 = 0x0300_4200;
    pub const battle_ui_state: u32 = 0x0300_4310;
    pub const army_alive_table: u32 = 0x0300_4348;
    pub const battle_lock_a: u32 = 0x0300_43C8;
    pub const fog_layer_primary_idx: u32 = 0x0300_43CC;
    pub const move_fuel_cost: u32 = 0x0300_43D0;
    pub const day_counter: u32 = 0x0300_4420;
    pub const active_army_owner_mask: u32 = 0x0300_4424;
    pub const fog_layer_secondary_idx: u32 = 0x0300_4428;
    pub const unload_dir_delta_table: u32 = 0x0828_9EA0;
    pub const battle_lock_b: u32 = 0x0300_4470;
    pub const battle_turn_counter: u32 = 0x0300_4474;
    pub const ai_turn_active_flag: u32 = 0x0300_4468;
    pub const ai_turn_flag_48c4: u32 = 0x0300_48C4;
    pub const weather_turn_state: u32 = 0x0300_4880;
    pub const ai_profile_base_buf: u32 = 0x0202_35DC;
    pub const ai_profile_active_buf: u32 = 0x0202_370C;
    pub const ai_strategic_route_table: u32 = 0x0202_383C;
    pub const ai_battle_sector_grid: u32 = 0x0202_743C;
    pub const ai_build_cursor_5004: u32 = 0x0300_5004;
    pub const ai_flags_5008: u32 = 0x0300_5008;
    pub const ai_action_substate_5010: u32 = 0x0300_5010;
    pub const ai_sub_target_count_5014: u32 = 0x0300_5014;
    pub const ai_unit_queue_buf: u32 = 0x0300_5020;
    pub const ai_ratio_table: u32 = 0x0300_5070;
    pub const ai_total_units: u32 = 0x0300_50A4;
    pub const ai_active_unit_role_50dc: u32 = 0x0300_50DC;
    pub const ai_unit_queue_cursor: u32 = 0x0300_50E0;
    pub const ai_flags_50e4: u32 = 0x0300_50E4;
    pub const ai_scratch_50f0: u32 = 0x0300_50F0;
    pub const ai_prod_denom_5104: u32 = 0x0300_5104;
    pub const ai_tie_buf_5110: u32 = 0x0300_5110;
    pub const ai_unit_assigned_flags: u32 = 0x0300_5160;
    pub const ai_co_power_counter: u32 = 0x0300_51A0;
    pub const ai_phase_handler_ptr: u32 = 0x0300_51A8;
    pub const ai_queue_sort_order: u32 = 0x0300_51AC;
    pub const ai_state_51b0: u32 = 0x0300_51B0;
    pub const ai_max_counter_loss_ptr: u32 = 0x0300_51B4;
    pub const ai_zone_quota_cap: u32 = 0x0300_51B8;
    pub const saved_cursor_tile: u32 = 0x0300_4444;
    pub const irq_handler_table: u32 = 0x0300_6630;
    pub const ai_zone_table_ptr: u32 = 0x0828_2CC4;
    pub const ai_terrain_defense_bonus_table: u32 = 0x0828_4314;
    pub const army_tile_owner_mask_table: u32 = 0x0828_2F18;
    pub const army_unit_base_idx_table: u32 = 0x0828_2F22;
    pub const army_enemy_bit_table: u32 = 0x0808_1839;
    pub const controller_fog_mask_table: u32 = 0x0808_0D42;
    pub const ai_trade_cost_weights_table: u32 = 0x0811_A8E8;
    pub const ai_funds_tier_dmg_scale_table: u32 = 0x0811_A900;
    pub const ai_funds_tier_thresholds: u32 = 0x0811_A906;
    pub const ai_pickup_role_matrix: u32 = 0x0811_A910;
    pub const ai_profile_table: u32 = 0x0811_A97C;
    pub const ai_co_profile_map: u32 = 0x0828_72C8;
    pub const adv_campaign_par_days_table: u32 = 0x082E_A3D0;
    pub const ai_profile_ptr: u32 = 0x083B_7CE4;
    pub const ai_build_queue_ptr: u32 = 0x083B_7CE8;
    pub const ai_ground_transportable_table: u32 = 0x083B_7D9C;
    pub const ai_production_terrain_table: u32 = 0x083B_7DB4;
    pub const ai_capture_terrain_table: u32 = 0x083B_7DC8;
    pub const ai_facility_queue_type_table: u32 = 0x083B_7DDC;
    pub const ai_unit_role_table: u32 = 0x083B_7DF0;
    pub const ai_resupply_priority_table: u32 = 0x083B_7E09;
    pub const ai_repair_unit_domain_table: u32 = 0x083B_7E22;
    pub const ai_repair_terrain_domain_table: u32 = 0x083B_7E3B;
    pub const ai_custom_map_profile_row_table: u32 = 0x083B_7EE8;
    pub const dispcnt_shadow: u32 = 0x0300_337C;
    pub const bldcnt_shadow: u32 = 0x0300_3354;
    pub const bldalpha_shadow: u32 = 0x0300_3384;
    pub const ui_blend_ctrl: u32 = 0x0300_3388;
    pub const ui_panel_mgr_ptr: u32 = 0x083B_918C;
    pub const save_flags_shadow: u32 = 0x0201_F9CC;
    pub const result_summary_buf: u32 = 0x0201_226C;
    pub const reg_keyinput: u32 = 0x0400_0130;
    pub const frame_tick_done: u32 = 0x0300_4434;
    pub const palette_synced_flag: u32 = 0x0300_0048;
    pub const pending_bgm_id: u32 = 0x0300_00E4;
    pub const active_bgm_id: u32 = 0x0300_00E6;
    pub const palette_shadow_buf: u32 = 0x0300_1EF0;
    pub const pal_ram: u32 = 0x0500_0000;
    pub const frame_gate_mask: u32 = 0x0300_4358;
    pub const frame_gate_flags: u32 = 0x0300_47E4;
    pub const frame_submode: u32 = 0x0300_41FC;
    pub const unit_move_origin: u32 = 0x0300_41DC;
    pub const unit_move_target: u32 = 0x0300_33AC;
    pub const path_step_buf: u32 = 0x0300_33C0;
    pub const ai_jmp_buf: u32 = 0x0300_50B0;
    pub const active_unit_ptr: u32 = 0x0300_4464;
    pub const task_queue_anchor: u32 = 0x0300_1ED8;
    pub const frame_input_state: u32 = 0x0300_1E70;
    pub const key_state: u32 = 0x0300_1EC0;
    pub const frame_input_shadow_a: u32 = 0x0300_4BF0;
    pub const frame_input_shadow_b: u32 = 0x0300_4B54;
    pub const sin_table_q12: u32 = 0x0827_D3A8;
    pub const dma_immediate_flag: u32 = 0x0300_48C0;
    pub const ui_dialog_state_ptr: u32 = 0x0300_48D4;
    pub const dma_queue_count: u32 = 0x0300_322C;
    pub const dma_queue_buf: u32 = 0x0201_0274;
};

pub const key_mask_all: u32 = 0x0000_03FF;
pub const key_mask_soft_reset: u32 = 0x0000_000F; // A | B | Select | Start
pub const pal_ram_size: u32 = 0x0400;
pub const bgm_none: u16 = 0xFFFF;
pub const palette_dirty_count: usize = 32;
pub const dispcnt_forced_blank: u8 = 0x80;
pub const dma_queue_cap: usize = 0x30;
pub const reach_tile_tl: u16 = 0x8170;
pub const reach_tile_tr: u16 = 0x8171;
pub const reach_tile_bl: u16 = 0x8172;
pub const reach_tile_br: u16 = 0x8173;
pub const max_army_funds: u32 = 999_999;
pub const unit_record_count: usize = 256;
pub const unit_record_stride: usize = 12;
pub const army_unit_slot_count: u32 = 50;
pub const unit_stats_stride: u32 = 0x70;
pub const terrain_stats_stride: u32 = 20;
pub const terrain_defense_stars_off: u32 = 0x08;
pub const terrain_move_cost_count: usize = 20;
pub const co_data_stride: u32 = 292;
pub const damage_table_stride: u32 = 24;
pub const tile_info_stride: u32 = 60;
pub const tile_info_par_days_off: u32 = 0x20;
pub const result_summary_adv_campaign_off: u32 = 0x21;
pub const max_day_counter: u16 = 999;
pub const max_rank_score: u32 = 999;

/// Deferred VBlank DMA queue entry at `addr.dma_queue_buf` (`0x0201_0274`, stride 12 bytes).
pub const DmaQueueEntry = extern struct {
    src: u32,
    dst: u32,
    size: u16,
    mode: u8,
    _pad: u8,
};

/// Map workspace header at `addr.map_workspace` (`0x0201_57F8`).
pub const MapWorkspace = extern struct {
    width: u16,
    height: u16,
    cam_x: i16,
    cam_y: i16,

    pub const unit_layer_off: u32 = 0x0012;
    pub const unit_occupancy_layer_off: u32 = 0x051A;
    pub const terrain_layer_off: u32 = 0x0A22;
    pub const fog_overlay_layer_off: u32 = 0x1432;
    pub const ai_zone_layer_off: u32 = 0x193A;
    pub const fog_visibility_layer_off: u32 = 0x1E42;
    pub const fog_layer_stride: u32 = 0x0508;
    pub const ai_reach_layer_off: u32 = 0x2852;
    pub const ai_target_dist_layer_off: u32 = 0x2D5A;
    pub const ai_threat_layer_off: u32 = 0x3262;
    pub const ai_supply_layer_off: u32 = 0x376A;
    pub const ai_dropoff_layer_off: u32 = 0x3C72;
    pub const path_scratch_layer_off: u32 = 0x417A;
    pub const row_table_off: u32 = 0x4682;
    pub const terrain_id_mask: u16 = 0x01FF;
    pub const viewport_tiles: u16 = 16;

    pub inline fn rowEntryAddr(base: u32, y: u32) u32 {
        return base +% row_table_off +% (y << 1);
    }

    pub inline fn fogLayerAddr(base: u32, layer_idx: u32) u32 {
        return base +% fog_visibility_layer_off +% layer_idx *% fog_layer_stride;
    }

    pub inline fn tileAddrU16(base: u32, layer_off: u32, cell_idx: u32) u32 {
        return base +% layer_off +% (cell_idx << 1);
    }

    pub inline fn tileAddrU8(base: u32, layer_off: u32, cell_idx: u32) u32 {
        return base +% layer_off +% cell_idx;
    }

    pub inline fn viewportOriginTile(cam_px: i16) i32 {
        return @as(i32, cam_px) >> 4;
    }
};

/// CO Power cost scaling and descriptor table helpers (`addr.co_data_table`, `0x0828_4A0C`).
pub const CoPower = struct {
    pub const base_cost_off: u32 = 8;
    pub const move_cost_table_off: u32 = 0x34;
    pub const unit_mod_table_off: u32 = 0x40;
    pub const power_active_stride: u32 = 0x80;
    pub const mod_range_bonus_off: u32 = 0x09;
    pub const mod_defense_stars_off: u32 = 0x0B;
    pub const mod_attack_pct_off: u32 = 0x05;
    pub const mod_defense_pct_off: u32 = 0x06;
    pub const mod_move_bonus_off: u32 = 0x07;
    pub const mod_repair_cost_delta_off: u32 = 0x02;
    pub const mod_vision_bonus_off: u32 = 0x08;
    pub const pierce_hiding_off: u32 = 0x25;
    pub const day1_income_bonus_off: u32 = 0x26;
    pub const daily_income_bonus_off: u32 = 0x28;
    pub const luck_bonus_off: u32 = 0x2A;
    pub const bad_luck_off: u32 = 0x2B;
    pub const deploy_cost_scale_pct_off: u32 = 0x2C;
    pub const cost_scale_pct_off: u32 = 0x2D;
    pub const heal_bonus_off: u32 = 0x2E;
    pub const global_attack_off: u32 = 0x2F;
    pub const global_defense_off: u32 = 0x30;
    pub const capture_speed_shift_off: u32 = 0x31;

    pub inline fn entryAddr(co_id: u8) u32 {
        return addr.co_data_table +% @as(u32, co_id) *% co_data_stride;
    }

    pub inline fn coOffset(co_id: u8, co_enabled: bool) u32 {
        return if (co_enabled) @as(u32, co_id) *% co_data_stride else co_data_stride;
    }

    pub inline fn costScalePct(uses: u8) u32 {
        return if (uses <= 9) 100 + @as(u32, uses) * 20 else 200;
    }

    pub inline fn powerCost(base_cost: u32, uses: u8) u32 {
        return (base_cost *% costScalePct(uses)) / 100;
    }
};

/// Unit stats descriptor offsets (`addr.unit_stats_table`, `0x0828_3058`, stride `0x70`).
pub const UnitStats = struct {
    pub const move_range_off: u32 = 0x0C;
    pub const max_ammo_off: u32 = 0x0D;
    pub const base_vision_off: u32 = 0x0E;
    pub const cost_tier_off: u32 = 0x0F;
    pub const min_range_off: u32 = 0x10;
    pub const max_range_off: u32 = 0x11;
    pub const max_fuel_off: u32 = 0x12;
    pub const has_secondary_weapon_off: u32 = 0x13;
    pub const move_domain_off: u32 = 0x14;
    pub const unit_class_off: u32 = 0x15;
    pub const attack_target_mask_off: u32 = 0x16;
    pub const threat_mask_off: u32 = 0x17;
    pub const repair_cost_1hp_off: u32 = 0x18;
    pub const ammo_cost_off: u32 = 0x1A;
    pub const transport_table_ptr_off: u32 = 0x20;
    pub const move_cost_table_ptr_off: u32 = 0x20;
    pub const terrain_move_cost_off: u32 = 0x4C;
    pub const move_type_off: u32 = 0x60;

    pub inline fn entryAddr(unit_type: u8) u32 {
        return addr.unit_stats_table +% @as(u32, unit_type) *% unit_stats_stride;
    }
};

/// Pathfinder buffer offsets (`*addr.pathfinder_state_ptr`, `0x0300_36C0`).
pub const PathfinderState = struct {
    pub const max_move_off: u32 = 0x18;
    pub const check_units_off: u32 = 0x1A;
    pub const team_mask_table_off: u32 = 0x1C;
    pub const width_off: u32 = 0x20;
    pub const height_off: u32 = 0x21;
    pub const active_team_mask_off: u32 = 0x22;
    pub const max_bfs_queue_len: i32 = 0x15C;
    pub const bfs_bank_a_off: u32 = 0x0024;
    pub const bfs_bank_b_off: u32 = 0x059C;
};

pub const terrain_id_mountain: u8 = 0x03;
pub const terrain_id_forest: u8 = 0x04;
pub const terrain_id_reef: u8 = 0x13;
pub const unit_type_air_min: u8 = 0x10;
pub const unit_type_air_max: u8 = 0x14;

pub inline fn isAirUnitType(unit_type: u8) bool {
    return unit_type >= unit_type_air_min and unit_type <= unit_type_air_max;
}

pub inline fn isFogHidingTerrain(terrain_id: u8) bool {
    return terrain_id == terrain_id_forest or terrain_id == terrain_id_reef;
}

/// Battle UI / global match settings struct offsets at `addr.battle_ui_state` (`0x0300_4310`).
pub const BattleUiState = struct {
    pub const game_mode_off: u32 = 0x01;
    pub const map_id_off: u32 = 0x02;
    pub const fixed_luck_off: u32 = 0x06;
    pub const co_powers_enabled_off: u32 = 0x07;
    pub const co_enabled_off: u32 = 0x08;
    pub const transport_enabled_off: u32 = 0x0D;
    pub const fog_enabled_off: u32 = 0x0D;
    pub const funds_per_property_off: u32 = 0x28;
    pub const weather_off: u32 = 0x2C;
    pub const weather_mode_off: u32 = 0x2D;
    pub const base_weather_off: u32 = 0x2F;
    pub const skip_fuel_off: u32 = 0x32;
};

/// Pathfinding step direction opcodes terminated by `end = 4`.
pub const PathDir = enum(u8) {
    right = 0,
    left = 1,
    down = 2,
    up = 3,
    end = 4,
};

pub const map_meta_4722_off: u32 = 0x4722;
pub const map_meta_473b_off: u32 = 0x473B;

/// 40-slot GBA proc entry in `addr.proc_table` (`0x0300_0E10`, stride `0x60` bytes).
pub const proc_slot_count: usize = 40;
pub const proc_slot_stride: usize = 0x60;

pub const ProcSlot = extern struct {
    script_start: u32,
    script_cursor: u32,
    on_idle: u32,
    on_cycle: u32,
    sleep_timer: u16,
    flags: u16,
    _pad14: [0x12]u8,
    anim_slot: u16,
    card_x: i16,
    card_y: i16,
    _pad2c: [0x0C]u8,
    state38: u16,
    _pad3a: [0x26]u8,
};

/// Secondary cutscene/script pool at `addr.script_pool` (`0x0300_1D50`, stride `0x18` bytes).
pub const script_slot_stride: usize = 0x18;

pub const ScriptSlot = extern struct {
    script_start: u32,
    script_cursor: u32,
    _raw08: [0x10]u8,
};

/// Sprite/animator entry pool at `addr.anim_pool` (`0x0300_2320`, stride `0x4C` bytes).
pub const anim_slot_stride: usize = 0x4C;

pub const AnimSlot = extern struct {
    head: u32,
    script_start: u32,
    script_cursor: u32,
    _pad0c: [0x10]u8,
    timer: u16,
    _pad1e: u16,
    param0: u32,
    _pad24: [0x0C]u8,
    x_vec: u32,
    y_vec: u32,
    _pad38: [0x10]u8,
    script_table: u32,
};

/// Hardware-format OAM attribute entry at `addr.oam_attr_table` (`0x0201_1924`, stride 8 bytes).
pub const oam_attr_stride: usize = 8;

pub const OamAttr = extern struct {
    attr0: u16,
    attr1: u16,
    attr2: u16,
    affine_pad: u16,
};

/// OAM queue entry stride at `addr.oam_queue` (`0x0201_1D24`, stride `0x10` bytes).
pub const oam_queue_count: usize = 32;
pub const oam_queue_stride: usize = 0x10;

pub const OamQueueEntry = extern struct {
    raw: [0x10]u8,
};

/// Pixel and tile map cursor state at `addr.cursor_x_px` (`0x0300_36A0`).
pub const CursorState = extern struct {
    x_px: u16,
    y_px: u16,
    tile_x: u16,
    tile_y: u16,
};

/// Camera state pointed to by `addr.camera_state_ptr` (`0x0828_2CB4`).
pub const CameraState = extern struct {
    _pad00: [0x0C]u8,
    cam_x: u16,
    cam_y: u16,
};

/// Map entity table slot pointed to by `addr.entity_table_ptr` (`0x0828_2CBC`, stride `0x68`).
pub const entity_stride: usize = 0x68;

pub const UnitEntity = extern struct {
    gold: u32,
    total_spent: u32,
    daily_income: u32,
    port_count: u8,
    city_count: u8,
    base_count: u8,
    airport_count: u8,
    _pad10: [4]u8,
    defeated_flag: u16,
    kill_count: u16,
    max_kill_count: u16,
    army_id: u8,
    controller_type: u8,
    flags_1c: u8,
    co_id: u8,
    active_flag: u8,
    _pad1f: u8,
    funds: u32,
    _pad24: u8,
    counter25: u8,
    team_id: u8,
    ally_mask: u8,
    team_bit: u8,
    hq_x: u8,
    hq_y: u8,
    _pad2b: [0x3D]u8,

    pub const prod_flags_base_off: u32 = 0x4F;
    pub const units_built_base_off: u32 = 0x36;
    pub const units_lost_base_off: u32 = 0x4F;
    pub const co_power_used_off: u32 = 0x24;
    pub const defeated_flag_off: u32 = 0x14;
    pub const flag12_off: u32 = 0x12;
    pub const rank_grade_off: u32 = 0x2E;
    pub const speed_score_off: u32 = 0x2F;
    pub const power_score_off: u32 = 0x30;
    pub const technique_score_off: u32 = 0x31;
    pub const total_score_off: u32 = 0x32;
    pub const bonus_score_off: u32 = 0x34;
};

/// Map unit entry addressed by `addr.unit_list_ptr` (`0x0828_2CB8`, stride 12 bytes) and `BattleSideCtx.unit_ptr`.
pub const UnitRecord = extern struct {
    unit_type: u8,
    status: u8,
    tile_x: u8,
    tile_y: u8,
    hp_flags: u8,
    state_flags: u8,
    fuel: u8,
    cargo_a: u8,
    cargo_b: u8,
    capture_pts: u8,
    flags_a: u8,
    action_state: u8,

    pub const status_acted_mask: u8 = 0x01;
    pub const status_hidden_mask: u8 = 0x02;
    pub const status_spotted_mask: u8 = 0x04;
    pub const status_carried_mask: u8 = 0x08;
    pub const status_submerged_mask: u8 = 0x20;

    pub inline fn hp(self: UnitRecord) u8 {
        return self.hp_flags & 0x7F;
    }

    pub inline fn primaryAmmo(hp_and_state_u16: u16) u8 {
        return @truncate((@as(u32, hp_and_state_u16) << 21) >> 28);
    }

    pub inline fn hasPrimaryAmmo(hp_and_state_u16: u16) bool {
        return (hp_and_state_u16 & 0x0780) != 0;
    }

    pub inline fn fuelValue(fuel_byte: u8) u8 {
        return fuel_byte & 0x7F;
    }

    pub inline fn unitIndexFromOffset(byte_off: u32) u32 {
        const neg_prod = 0 -% (byte_off *% 0x5555_5555);
        return @as(u32, @bitCast(@as(i32, @bitCast(neg_prod)) >> 2));
    }

    pub inline fn armySlotFromUnitOffset(byte_off: u32) u32 {
        const neg_prod = 0 -% (byte_off *% 0x5555_5555);
        return @as(u32, @bitCast(@as(i32, @bitCast(neg_prod)) >> 8)) +% 1;
    }
};

/// Battle combatant context used by scaled damage helpers (`0x0802_2B6C..0x0802_37C0`).
pub const BattleSideCtx = extern struct {
    unit_ptr: u32,
    terrain_id: u16,
    terrain_stars: i16,
    remaining_hp: i16,
    ammo: u16,
    attack_power: i16,
    defense_pct: i16,
    counter_power: i16,
    dealt_damage: i16,
    preview_damage: i16,
    max_attack_power: i16,
    weapon_used: u16,
};

/// 8-byte menu guard table entry at `addr.menu_guard` (`0x0300_4280`).
pub const MenuGuardEntry = extern struct {
    value: u8,
    key: u8,
    _pad02: [6]u8,
};

test "Advance Wars core extern struct sizes match GBA memory layout" {
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(MapWorkspace));
    try std.testing.expectEqual(@as(usize, proc_slot_stride), @sizeOf(ProcSlot));
    try std.testing.expectEqual(@as(usize, 0x12), @offsetOf(ProcSlot, "flags"));
    try std.testing.expectEqual(@as(usize, 0x26), @offsetOf(ProcSlot, "anim_slot"));
    try std.testing.expectEqual(@as(usize, 0x38), @offsetOf(ProcSlot, "state38"));
    try std.testing.expectEqual(@as(usize, script_slot_stride), @sizeOf(ScriptSlot));
    try std.testing.expectEqual(@as(usize, anim_slot_stride), @sizeOf(AnimSlot));
    try std.testing.expectEqual(@as(usize, 0x1C), @offsetOf(AnimSlot, "timer"));
    try std.testing.expectEqual(@as(usize, 0x30), @offsetOf(AnimSlot, "x_vec"));
    try std.testing.expectEqual(@as(usize, 0x48), @offsetOf(AnimSlot, "script_table"));
    try std.testing.expectEqual(@as(usize, oam_attr_stride), @sizeOf(OamAttr));
    try std.testing.expectEqual(@as(usize, oam_queue_stride), @sizeOf(OamQueueEntry));
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(CursorState));
    try std.testing.expectEqual(@as(usize, 0x10), @sizeOf(CameraState));
    try std.testing.expectEqual(@as(usize, 0x0C), @offsetOf(CameraState, "cam_x"));
    try std.testing.expectEqual(@as(usize, entity_stride), @sizeOf(UnitEntity));
    try std.testing.expectEqual(@as(usize, 0x00), @offsetOf(UnitEntity, "gold"));
    try std.testing.expectEqual(@as(usize, 0x04), @offsetOf(UnitEntity, "total_spent"));
    try std.testing.expectEqual(@as(usize, 0x08), @offsetOf(UnitEntity, "daily_income"));
    try std.testing.expectEqual(@as(usize, 0x0C), @offsetOf(UnitEntity, "port_count"));
    try std.testing.expectEqual(@as(usize, 0x0D), @offsetOf(UnitEntity, "city_count"));
    try std.testing.expectEqual(@as(usize, 0x0E), @offsetOf(UnitEntity, "base_count"));
    try std.testing.expectEqual(@as(usize, 0x0F), @offsetOf(UnitEntity, "airport_count"));
    try std.testing.expectEqual(@as(usize, 0x14), @offsetOf(UnitEntity, "defeated_flag"));
    try std.testing.expectEqual(@as(usize, 0x16), @offsetOf(UnitEntity, "kill_count"));
    try std.testing.expectEqual(@as(usize, 0x18), @offsetOf(UnitEntity, "max_kill_count"));
    try std.testing.expectEqual(@as(usize, 0x1A), @offsetOf(UnitEntity, "army_id"));
    try std.testing.expectEqual(@as(usize, 0x1B), @offsetOf(UnitEntity, "controller_type"));
    try std.testing.expectEqual(@as(usize, 0x1C), @offsetOf(UnitEntity, "flags_1c"));
    try std.testing.expectEqual(@as(usize, 0x1D), @offsetOf(UnitEntity, "co_id"));
    try std.testing.expectEqual(@as(usize, 0x1E), @offsetOf(UnitEntity, "active_flag"));
    try std.testing.expectEqual(@as(usize, 0x20), @offsetOf(UnitEntity, "funds"));
    try std.testing.expectEqual(@as(usize, 0x25), @offsetOf(UnitEntity, "counter25"));
    try std.testing.expectEqual(@as(usize, 0x26), @offsetOf(UnitEntity, "team_id"));
    try std.testing.expectEqual(@as(usize, 0x27), @offsetOf(UnitEntity, "ally_mask"));
    try std.testing.expectEqual(@as(usize, 0x28), @offsetOf(UnitEntity, "team_bit"));
    try std.testing.expectEqual(@as(usize, 0x29), @offsetOf(UnitEntity, "hq_x"));
    try std.testing.expectEqual(@as(usize, 0x2A), @offsetOf(UnitEntity, "hq_y"));
    try std.testing.expectEqual(@as(usize, unit_record_stride), @sizeOf(UnitRecord));
    try std.testing.expectEqual(@as(usize, 0), @offsetOf(UnitRecord, "unit_type"));
    try std.testing.expectEqual(@as(usize, 2), @offsetOf(UnitRecord, "tile_x"));
    try std.testing.expectEqual(@as(usize, 3), @offsetOf(UnitRecord, "tile_y"));
    try std.testing.expectEqual(@as(usize, 4), @offsetOf(UnitRecord, "hp_flags"));
    try std.testing.expectEqual(@as(usize, 5), @offsetOf(UnitRecord, "state_flags"));
    try std.testing.expectEqual(@as(usize, 0x1C), @sizeOf(BattleSideCtx));
    try std.testing.expectEqual(@as(usize, 0x04), @offsetOf(BattleSideCtx, "terrain_id"));
    try std.testing.expectEqual(@as(usize, 0x06), @offsetOf(BattleSideCtx, "terrain_stars"));
    try std.testing.expectEqual(@as(usize, 0x0A), @offsetOf(BattleSideCtx, "ammo"));
    try std.testing.expectEqual(@as(usize, 0x0E), @offsetOf(BattleSideCtx, "defense_pct"));
    try std.testing.expectEqual(@as(usize, 0x10), @offsetOf(BattleSideCtx, "counter_power"));
    try std.testing.expectEqual(@as(usize, 0x12), @offsetOf(BattleSideCtx, "dealt_damage"));
    try std.testing.expectEqual(@as(usize, 0x14), @offsetOf(BattleSideCtx, "preview_damage"));
    try std.testing.expectEqual(@as(usize, 0x16), @offsetOf(BattleSideCtx, "max_attack_power"));
    try std.testing.expectEqual(@as(usize, 0x18), @offsetOf(BattleSideCtx, "weapon_used"));
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(MenuGuardEntry));
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(DmaQueueEntry));
    try std.testing.expectEqual(@as(usize, 0), @offsetOf(DmaQueueEntry, "src"));
    try std.testing.expectEqual(@as(usize, 4), @offsetOf(DmaQueueEntry, "dst"));
    try std.testing.expectEqual(@as(usize, 8), @offsetOf(DmaQueueEntry, "size"));
    try std.testing.expectEqual(@as(usize, 10), @offsetOf(DmaQueueEntry, "mode"));
    try std.testing.expectEqual(@as(usize, 0x0201_57F8), addr.map_workspace);
    try std.testing.expectEqual(@as(usize, 0x0300_0E10), addr.proc_table);
    try std.testing.expectEqual(@as(u32, 0x1000_468A), MapWorkspace.rowEntryAddr(0x1000_0000, 4));
    try std.testing.expectEqual(@as(u32, 0x1000_0A36), MapWorkspace.tileAddrU16(0x1000_0000, MapWorkspace.terrain_layer_off, 10));
    try std.testing.expectEqual(@as(u32, 0x1000_143C), MapWorkspace.tileAddrU8(0x1000_0000, MapWorkspace.fog_overlay_layer_off, 10));
    try std.testing.expectEqual(@as(i32, -1), MapWorkspace.viewportOriginTile(-16));
    try std.testing.expectEqual(@as(u32, 100), CoPower.costScalePct(0));
    try std.testing.expectEqual(@as(u32, 120), CoPower.costScalePct(1));
    try std.testing.expectEqual(@as(u32, 200), CoPower.costScalePct(5));
    try std.testing.expectEqual(@as(u32, 280), CoPower.costScalePct(9));
    try std.testing.expectEqual(@as(u32, 200), CoPower.costScalePct(10));
    try std.testing.expectEqual(@as(u32, 1400), CoPower.powerCost(1000, 2));
    try std.testing.expectEqual(@as(u8, 4), @intFromEnum(PathDir.end));
    try std.testing.expectEqual(@as(u32, 0x0828_5ABC), addr.pathfinder_state_ptr);
    try std.testing.expectEqual(@as(u32, 0x0828_7478), addr.tile_info_table);
    try std.testing.expectEqual(@as(u32, 0x0828_4170), addr.terrain_stats_table);
    try std.testing.expectEqual(@as(u32, co_data_stride), CoPower.coOffset(5, false));
    try std.testing.expectEqual(@as(u32, 292), CoPower.coOffset(3, true) - CoPower.coOffset(2, true));
    try std.testing.expectEqual(@as(u32, 0x0828_3058 +% 0x70), UnitStats.entryAddr(1));
    try std.testing.expect(!UnitRecord.hasPrimaryAmmo(0x0064));
    try std.testing.expect(UnitRecord.hasPrimaryAmmo(0x0080));
    try std.testing.expectEqual(@as(u32, 1), UnitRecord.armySlotFromUnitOffset(0));
    try std.testing.expectEqual(@as(u32, 2), UnitRecord.armySlotFromUnitOffset(64 * 12));
    try std.testing.expectEqual(@as(u32, 0), UnitRecord.unitIndexFromOffset(0));
    try std.testing.expectEqual(@as(u32, 65), UnitRecord.unitIndexFromOffset(65 * 12));
    try std.testing.expectEqual(@as(u8, 9), UnitRecord.primaryAmmo(0x04E4));
    try std.testing.expectEqual(@as(u8, 42), UnitRecord.fuelValue(0x80 | 42));
    try std.testing.expect(isAirUnitType(unit_type_air_min));
    try std.testing.expect(!isAirUnitType(0));
    try std.testing.expect(isFogHidingTerrain(terrain_id_forest));
    try std.testing.expect(isFogHidingTerrain(terrain_id_reef));
    try std.testing.expect(!isFogHidingTerrain(1));
    try std.testing.expectEqual(@as(u32, 0x051A), MapWorkspace.unit_occupancy_layer_off);
    try std.testing.expectEqual(@as(u32, 0x1E42), MapWorkspace.fog_visibility_layer_off);
    try std.testing.expectEqual(@as(u32, 0x0828_2ECC), addr.supply_eligible_table);
    try std.testing.expectEqual(@as(u32, 0x0300_4224), addr.bfs_queue_tail_ptr);
    try std.testing.expectEqual(@as(u32, 0x0300_443C), addr.bfs_cur_node_ptr);
    try std.testing.expectEqual(@as(u32, 0x0300_446C), addr.bfs_queue_count);
    try std.testing.expectEqual(@as(u32, 0x10), UnitStats.min_range_off);
    try std.testing.expectEqual(@as(i32, 0x15C), PathfinderState.max_bfs_queue_len);
    try std.testing.expectEqual(@as(u32, 0x0300_0D50), addr.battle_ctx_defender);
    try std.testing.expectEqual(@as(u32, 0x0300_0D70), addr.battle_ctx_attacker);
    try std.testing.expectEqual(@as(u32, 0x0300_1D30), addr.rng_seed);
    try std.testing.expectEqual(@as(u32, 0x0828_3B48), addr.primary_damage_table);
    try std.testing.expectEqual(@as(u32, 0x0828_3D88), addr.secondary_damage_table);
    try std.testing.expectEqual(@as(u32, 0x0828_3FC8), addr.submerged_damage_table);
    try std.testing.expectEqual(@as(u32, 0x2F), CoPower.global_attack_off);
    try std.testing.expectEqual(@as(u32, 0x30), CoPower.global_defense_off);
    try std.testing.expectEqual(@as(u32, 0x0300_4420), addr.day_counter);
    try std.testing.expectEqual(@as(u32, 0x28), BattleUiState.funds_per_property_off);
    try std.testing.expectEqual(@as(u32, 0x18), UnitStats.repair_cost_1hp_off);
    try std.testing.expectEqual(@as(u32, 0x1A), UnitStats.ammo_cost_off);
    try std.testing.expectEqual(@as(u32, 0x2D), CoPower.cost_scale_pct_off);
    try std.testing.expectEqual(@as(u32, 0x31), CoPower.capture_speed_shift_off);
    try std.testing.expectEqual(@as(u32, 0x0300_43CC), addr.fog_layer_primary_idx);
    try std.testing.expectEqual(@as(u32, 0x0300_4428), addr.fog_layer_secondary_idx);
    try std.testing.expectEqual(@as(u32, 0x0828_2F18), addr.army_tile_owner_mask_table);
    try std.testing.expectEqual(@as(u32, 0x0828_2F22), addr.army_unit_base_idx_table);
    try std.testing.expectEqual(@as(u32, 0x0808_0D42), addr.controller_fog_mask_table);
    try std.testing.expectEqual(@as(u32, 0x1000_234A), MapWorkspace.fogLayerAddr(0x1000_0000, 1));
    try std.testing.expectEqual(@as(u32, 0x25), CoPower.pierce_hiding_off);
    try std.testing.expectEqual(@as(u32, 0x08), CoPower.mod_vision_bonus_off);
    try std.testing.expectEqual(@as(u32, 0x0E), UnitStats.base_vision_off);
    try std.testing.expectEqual(@as(u32, 0x0D), BattleUiState.fog_enabled_off);
    try std.testing.expectEqual(@as(u8, 0x03), terrain_id_mountain);
    try std.testing.expectEqual(@as(u8, 0x02), UnitRecord.status_hidden_mask);
    try std.testing.expectEqual(@as(u8, 0x04), UnitRecord.status_spotted_mask);
    try std.testing.expectEqual(@as(u32, 0x0202_383C), addr.ai_strategic_route_table);
    try std.testing.expectEqual(@as(u32, 0x0300_4468), addr.ai_turn_active_flag);
    try std.testing.expectEqual(@as(u32, 0x083B_7E22), addr.ai_repair_unit_domain_table);
    try std.testing.expectEqual(@as(u32, 0x083B_7E3B), addr.ai_repair_terrain_domain_table);
    try std.testing.expectEqual(@as(u32, 0x3C72), MapWorkspace.ai_dropoff_layer_off);
    try std.testing.expectEqual(@as(u32, 0x0300_5020), addr.ai_unit_queue_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_50E0), addr.ai_unit_queue_cursor);
    try std.testing.expectEqual(@as(u32, 0x0300_51A8), addr.ai_phase_handler_ptr);
    try std.testing.expectEqual(@as(u32, 0x0300_51AC), addr.ai_queue_sort_order);
    try std.testing.expectEqual(@as(u32, 0x0300_5010), addr.ai_action_substate_5010);
    try std.testing.expectEqual(@as(u32, 0x0300_51A0), addr.ai_co_power_counter);
    try std.testing.expectEqual(@as(u32, 0x0811_A900), addr.ai_funds_tier_dmg_scale_table);
    try std.testing.expectEqual(@as(u32, 0x0300_4300), addr.bfs_queue_bank_flag);
    try std.testing.expectEqual(@as(u32, 0x2852), MapWorkspace.ai_reach_layer_off);
    try std.testing.expectEqual(@as(u32, 0x2D5A), MapWorkspace.ai_target_dist_layer_off);
    try std.testing.expectEqual(@as(u32, 0x07), CoPower.mod_move_bonus_off);
    try std.testing.expectEqual(@as(u32, 0x0024), PathfinderState.bfs_bank_a_off);
    try std.testing.expectEqual(@as(u32, 0x059C), PathfinderState.bfs_bank_b_off);
    try std.testing.expectEqual(@as(u32, 0x0811_A910), addr.ai_pickup_role_matrix);
    try std.testing.expectEqual(@as(u32, 0x083B_7D9C), addr.ai_ground_transportable_table);
    try std.testing.expectEqual(@as(u32, 0x16), UnitStats.attack_target_mask_off);
    try std.testing.expectEqual(@as(u32, 0x0202_35DC), addr.ai_profile_base_buf);
    try std.testing.expectEqual(@as(u32, 0x0202_370C), addr.ai_profile_active_buf);
    try std.testing.expectEqual(@as(u32, 0x0202_743C), addr.ai_battle_sector_grid);
    try std.testing.expectEqual(@as(u32, 0x0300_48C4), addr.ai_turn_flag_48c4);
    try std.testing.expectEqual(@as(u32, 0x0811_A97C), addr.ai_profile_table);
    try std.testing.expectEqual(@as(u32, 0x0828_72C8), addr.ai_co_profile_map);
    try std.testing.expectEqual(@as(u32, 0x083B_7EE8), addr.ai_custom_map_profile_row_table);
    try std.testing.expectEqual(@as(u32, 0x0300_33C0), addr.path_step_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_50B0), addr.ai_jmp_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_4340), addr.ai_map_overlay_buf);
}
