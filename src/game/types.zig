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
    pub const ai_input_state_ptr_31b4: u32 = 0x0300_31B4;
    pub const active_army_unit_base: u32 = 0x0300_41E8;
    pub const battle_ui_mode_4220: u32 = 0x0300_4220;
    pub const bfs_queue_tail_ptr: u32 = 0x0300_4224;
    pub const bfs_queue_bank_flag: u32 = 0x0300_4300;
    pub const bfs_cur_node_ptr: u32 = 0x0300_443C;
    pub const ai_army_team_snapshot: u32 = 0x0300_4480;
    pub const bfs_queue_count: u32 = 0x0300_446C;
    pub const action_cmd_packet_buf: u32 = 0x0300_48A0;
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
    pub const co_fade_level_1e60: u32 = 0x0300_1E60;
    pub const co_fade_inv_2f30: u32 = 0x0300_2F30;
    pub const co_power_proc_flag_31f4: u32 = 0x0300_31F4;
    pub const co_power_proc_table: u32 = 0x0828_58C4;
    pub const co_power_hit_proc_def: u32 = 0x0828_59B4;
    pub const co_power_wait_proc_def: u32 = 0x0828_AA74;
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
    pub const ai_combat_unit_count_500c: u32 = 0x0300_500C;
    pub const ai_action_substate_5010: u32 = 0x0300_5010;
    pub const ai_sub_target_count_5014: u32 = 0x0300_5014;
    pub const ai_unload_proc_slots: u32 = 0x0300_501C;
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
    pub const ai_cargo_unload_count_51a4: u32 = 0x0300_51A4;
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
    pub const ai_combat_unit_type_table: u32 = 0x083B_7E4F;
    pub const ai_transport_role_table: u32 = 0x083B_7E68;
    pub const ai_unload_dir_steps_table: u32 = 0x083B_7ED8;
    pub const ai_debug_overlay_fn_ptr: u32 = 0x083B_7EE0;
    pub const ai_custom_map_profile_row_table: u32 = 0x083B_7EE8;
    pub const oam_debug_count_2f60: u32 = 0x0300_2F60;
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
    pub const default_terrain_lut_rom: u32 = 0x080E_3A28;
    pub const terrain_tile_lut_ptr: u32 = 0x0828_2CC0;
    pub const unit_map_tile_base_table: u32 = 0x0828_2F2C;
    pub const vram_shoreline_anim_dst: u32 = 0x0600_3EC0;
    pub const unit_repair_terrain_table: u32 = 0x0828_2EFE;
    pub const map_effect_overlay_list: u32 = 0x0300_3400;
    pub const tile_info_proc_ptr: u32 = 0x0300_4228;
    pub const shoreline_anim_counter: u32 = 0x0300_35E0;
    pub const unit_anim_counter: u32 = 0x0300_43D4;
    pub const terrain_anim_counter: u32 = 0x0300_47E0;
    pub const unit_map_tile_palette_table: u32 = 0x0808_0D50;
    pub const unit_cargo_sub_tile_table: u32 = 0x0808_0D5A;
    pub const shoreline_anim_tiles_0: u32 = 0x0808_AE7C;
    pub const shoreline_anim_tiles_1: u32 = 0x0808_BB7C;
    pub const shoreline_anim_tiles_2: u32 = 0x0808_C87C;
    pub const bg_overlay_tilemap_buf: u32 = bg_tilemap_buffer +% 0x800; // 0x0201_3B40
    pub const reachability_visible_flag: u32 = 0x0300_0071;
    pub const cursor_snap_tile_pos: u32 = 0x0300_3574;
    pub const camera_step_pos: u32 = 0x0300_4430;
    pub const cursor_action_preview: u32 = 0x0300_4218;
    pub const bg0_hofs_shadow: u32 = 0x0300_2F40;
    pub const bg0_vofs_shadow: u32 = 0x0300_31F0;
    pub const bg1_hofs_shadow: u32 = 0x0300_3350;
    pub const bg1_vofs_shadow: u32 = 0x0300_0DA0;
    pub const bg2_hofs_shadow: u32 = 0x0300_1E50;
    pub const bg2_vofs_shadow: u32 = 0x0300_1E44;
    pub const terrain_tilemap_lut_rom: u32 = 0x080D_1FC0;
    pub const property_capture_tile_lut: u32 = 0x0828_5C00;
    pub const cursor_anim_proc_script: u32 = 0x0828_5C68;
    pub const cursor_corner_oam_tl: u32 = 0x0828_5D28;
    pub const cursor_corner_oam_tr: u32 = 0x0828_5D30;
    pub const cursor_corner_oam_bl: u32 = 0x0828_5D38;
    pub const cursor_corner_oam_br: u32 = 0x0828_5D40;
    pub const cursor_sprite_oam_base: u32 = 0x0828_5D48;
    pub const dpad_dir_delta_table: u32 = 0x0828_5E38;
    pub const cursor_vram_dst: u32 = 0x0600_2E00;
    pub const cursor_tiles_frame_a: u32 = 0x080A_4698;
    pub const cursor_tiles_frame_b: u32 = 0x080A_4A18;
    pub const cursor_pal_a: u32 = 0x080A_4ADA;
    pub const cursor_pal_b: u32 = 0x080A_4B1A;
    pub const cursor_oam_offset_table: u32 = 0x0808_0D74;
    pub const cursor_action_icon_oam_a: u32 = 0x0828_2518;
    pub const cursor_action_icon_oam_b: u32 = 0x0828_27BC;
    pub const bg0_cnt_shadow: u32 = 0x0300_3364;
    pub const bg1_cnt_shadow: u32 = 0x0300_1D3C;
    pub const bg2_cnt_shadow: u32 = 0x0300_2F78;
    pub const bg3_cnt_shadow: u32 = 0x0300_2F2C;
    pub const pal_ram_slot14: u32 = pal_ram +% 0x01C0; // 0x0500_01C0
    pub const vram_capture_flag_dst: u32 = 0x0601_13C0;
    pub const army_status_blink_pal: u32 = 0x0808_511C;
    pub const blink_pal_slot14_a: u32 = 0x0808_513C;
    pub const blink_pal_slot14_b: u32 = 0x0808_517C;
    pub const capture_flag_tiles: u32 = 0x080A_4314;
    pub const capture_flag_pal_a: u32 = 0x080A_4514;
    pub const capture_flag_pal_b: u32 = 0x080A_4516;
    pub const map_effect_oam_city: u32 = 0x0828_5FB8;
    pub const map_effect_oam_port: u32 = 0x0828_5FCC;
    pub const map_effect_oam_base: u32 = 0x0828_5FE0;
    pub const map_effect_oam_airport: u32 = 0x0828_5FF4;
    pub const map_effect_oam_hq: u32 = 0x0828_6008;
    pub const capture_flag_anim_frames: u32 = 0x0828_6060;
    pub const backup_unit_list_buf: u32 = 0x0201_9F34;
    pub const camera_pan_ramp_buf: u32 = 0x0201_B15C;
    pub const allowed_co_list_buf: u32 = 0x0201_FD08;
    pub const action_cursor_slot_0070: u32 = 0x0300_0070;
    pub const move_range_oam_buf_ptr: u32 = 0x0300_0074;
    pub const ui_blend_step_1e40: u32 = 0x0300_1E40;
    pub const hud_win_x_lo: u32 = 0x0300_2F48;
    pub const hud_win_y_hi: u32 = 0x0300_2F4C;
    pub const hud_win_x_hi: u32 = 0x0300_2F58;
    pub const hud_win_y_lo: u32 = 0x0300_31D0;
    pub const battle_split_mode_3280: u32 = 0x0300_3280;
    pub const hud_split_y_off_334c: u32 = 0x0300_334C;
    pub const defeat_vip_army_flag: u32 = 0x0300_33A4;
    pub const hud_panel_state: u32 = 0x0300_33E0;
    pub const battle_preview_slide_state: u32 = hud_panel_state;
    pub const action_menu_done_flag: u32 = 0x0300_35E4;
    pub const battle_preview_army_slot: u32 = 0x0300_35E8;
    pub const action_selected_dir_pair: u32 = 0x0300_36A8;
    pub const free_target_cursor_tile: u32 = 0x0300_36B4;
    pub const capture_anim_state_ptr: u32 = 0x0828_A6B4;
    pub const capture_anim_table_a73c: u32 = 0x0828_A73C;
    pub const capture_anim_proc_def: u32 = 0x0828_A754;
    pub const day_banner_fade_proc_def: u32 = 0x0828_A7F8;
    pub const day_banner_shrink_proc_def: u32 = 0x0828_A850;
    pub const co_status_proc_def: u32 = 0x0828_A910;
    pub const co_portrait_idx_table: u32 = 0x0808_183E;
    pub const co_status_bar_oam_coords: u32 = 0x0808_1848;
    pub const capture_lower_scale_table: u32 = 0x0808_185C;
    pub const capture_flash_offset_table: u32 = 0x0808_1880;
    pub const capture_flip_scale_table: u32 = 0x0808_189A;
    pub const day_banner_zoom_scale_table: u32 = 0x0808_18C4;
    pub const debug_settings_label_ptrs: u32 = 0x0808_18D8;
    pub const debug_settings_bounds_table: u32 = 0x0808_18E8;
    pub const co_status_portrait_oam_left: u32 = 0x0828_9EF8;
    pub const co_status_portrait_oam_right: u32 = 0x0828_9F36;
    pub const army_hud_card_oam_table: u32 = 0x0828_9F74;
    pub const co_star_segment_table: u32 = 0x0828_9FC0;
    pub const co_star_fill_pattern_table: u32 = 0x0828_A030;
    pub const co_portrait_entry_table: u32 = 0x083A_156C;
    pub const army_defeat_proc_def: u32 = 0x0828_AA14;
    pub const defeat_unit_destroy_proc_def: u32 = 0x0828_AA34;
    pub const move_range_oam_proc_def: u32 = 0x0828_AA54;
    pub const attack_target_cursor_proc_def: u32 = 0x0828_AA94;
    pub const unload_dir_table_aad4: u32 = 0x0828_AAD4;
    pub const cargo_unload_dir_proc_def: u32 = 0x0828_AAE8;
    pub const funds_delta_tick_proc_def: u32 = 0x0828_AB10;
    pub const apc_supply_targets_proc_def: u32 = 0x0828_AB40;
    pub const unit_destroy_anim_proc_def: u32 = 0x0828_AC00;
    pub const daily_fuel_crash_proc_def: u32 = 0x0828_AC28;
    pub const vram_obj_base: u32 = 0x0601_0000;
    pub const vram_hud_terrain_dst: u32 = 0x0601_29A0;
    pub const vram_hud_unit_dst: u32 = 0x0601_2A60;
    pub const vram_hud_minicard_dst: u32 = 0x0601_2B60;
    pub const vram_hud_defense_dst: u32 = 0x0601_2CE0;
    pub const hud_badge_cargo_tiles: u32 = 0x0808_AD1C;
    pub const hud_badge_hp_tiles: u32 = 0x0808_AD3C;
    pub const hud_badge_sub_tiles: u32 = 0x0808_AD5C;
    pub const hud_badge_transport_tiles: u32 = 0x0808_AD7C;
    pub const hud_terrain_tiles_rom: u32 = 0x0809_156C;
    pub const hud_defense_tiles_rom: u32 = 0x0809_340C;
    pub const hud_terrain_pal_rom: u32 = 0x0809_4C0C;
    pub const hud_summary_icon_oam: u32 = 0x0828_1AA8;
    pub const hud_summary_header_oam: u32 = 0x0828_1AD0;
    pub const hud_terrain_box_oam: u32 = 0x0828_AC98;
    pub const hud_minicard_oam_badge: u32 = 0x0828_ACC0;
    pub const hud_minicard_oam_plain: u32 = 0x0828_ACD4;
    pub const hud_terrain_card_oam: u32 = 0x0828_ACE8;
    pub const hud_unit_card_oam: u32 = 0x0828_ACF6;
    pub const hud_cap_slash_oam: u32 = 0x0828_ACFE;
    pub const hud_def_icon_oam: u32 = 0x0828_AD12;
    pub const hud_cap_icon_oam: u32 = 0x0828_AD1A;
    pub const hud_layout_offsets_table: u32 = 0x0828_AD30;
    pub const hud_panel_widths_table: u32 = 0x0828_AD4C;
    pub const hud_card_x_offsets_table: u32 = 0x0828_AD52;
    pub const hud_win_x_offsets_table: u32 = 0x0828_AD5E;
    pub const hud_panel_y_bounds_table: u32 = 0x0828_AD6A;
    pub const hud_terrain_gfx_index_table: u32 = 0x0828_AD74;
    pub const hud_unit_gfx_index_table: u32 = 0x0828_ADD0;
    pub const hud_digit_oam_table: u32 = 0x0828_AE34;
    pub const combat_left_slot: u32 = 0x0300_4210;
    pub const combat_right_slot: u32 = 0x0300_4874;
    pub const saved_unit_move_origin: u32 = 0x0300_4894;
    pub const combat_side_active_flag: u32 = 0x0300_4A08;
    pub const combat_scene_weather: u32 = 0x0300_4BB0;
    pub const combat_side_unit_ptrs: u32 = 0x0300_4BD8;
    pub const combat_side_summary_buf: u32 = 0x0300_4F10;
    pub const vram_battle_curtain_dst: u32 = 0x0600_4E40;
    pub const battle_preview_corner_x_table: u32 = 0x0808_1850;
    pub const combat_scene_weapon_gfx_table: u32 = 0x0808_1A11;
    pub const combat_scene_unit_gfx_table: u32 = 0x0808_1A17;
    pub const battle_curtain_tiles_rom: u32 = 0x080C_617C;
    pub const map_battle_outcome_pal_rom: u32 = 0x080C_6F1C;
    pub const free_target_cursor_proc_def: u32 = 0x0828_AAB4;
    pub const map_battle_outcome_oam_meta: u32 = 0x0828_AEFC;
    pub const map_battle_outcome_sfx_table: u32 = 0x0828_AF14;
    pub const map_battle_outcome_anim_ptrs: u32 = 0x0828_AF1C;
    pub const map_battle_outcome_tiles_ptrs: u32 = 0x0828_AF28;
    pub const combat_menu_root_proc_def: u32 = 0x0828_B384;
    pub const anim_battle_proc_def: u32 = 0x0828_B48C;
    pub const map_battle_proc_def: u32 = 0x0828_B504;
    pub const map_battle_attack_anim_down: u32 = 0x0828_B52C;
    pub const map_battle_attack_anim_left: u32 = 0x0828_B52E;
    pub const map_battle_attack_anim_up: u32 = 0x0828_B530;
    pub const map_battle_attack_anim_right: u32 = 0x0828_B532;
    pub const map_battle_unit_anim_proc_def: u32 = 0x0828_CB04;
    pub const battle_anim_mode_preview_fns: u32 = 0x0808_1A34;
    pub const buy_menu_unit_count: u32 = 0x0300_0078;
    pub const buy_menu_unit_list: u32 = 0x0300_43E0;
    pub const co_command_menu_cursor: u32 = 0x0300_447C;
    pub const field_options_menu_cursor: u32 = 0x0300_4890;
    pub const vram_battle_menu_icons_dst: u32 = 0x0600_2EA0;
    pub const production_unit_order_table: u32 = 0x0808_0D14;
    pub const battle_menu_icon_tiles_rom: u32 = 0x080E_3F48;
    pub const buy_menu_affordable_text_style: u32 = 0x0828_10C0;
    pub const buy_menu_dimmed_text_style: u32 = 0x0828_112C;
    pub const battle_popup_window_proc_def: u32 = 0x0828_1D60;
    pub const attack_target_select_menu_def: u32 = 0x0828_B56C;
    pub const battle_menu_icon_id_list: u32 = 0x0828_B71B;
    pub const map_action_menu_def: u32 = 0x0828_B734;
    pub const co_command_menu_def: u32 = 0x0828_B814;
    pub const field_options_menu_def: u32 = 0x0828_B8B4;
    pub const unit_action_menu_def: u32 = 0x0828_BA7C;
    pub const production_buy_menu_proc_def: u32 = 0x0828_BC1C;
    pub const battle_menu_icon_gfx_table: u32 = 0x0828_BC4C;
    pub const link_sio_active_flag: u32 = 0x0201_B1DC;
    pub const link_sio_status: u32 = 0x0300_007C;
    pub const link_sio_baud_bits: u32 = 0x0300_0080;
    pub const link_sio_flags: u32 = 0x0300_0084;
    pub const link_sio_state_88: u32 = 0x0300_0088;
    pub const link_sio_siocnt_shadow: u32 = 0x0300_008C;
    pub const link_sio_state_90: u32 = 0x0300_0090;
    pub const link_sio_phase: u32 = 0x0300_0094;
    pub const link_sio_state_98: u32 = 0x0300_0098;
    pub const link_sio_cfg_ptr: u32 = 0x0300_422C;
    pub const link_ring_buf_ptr: u32 = 0x0828_C000;
    pub const link_wait_proc_def: u32 = 0x0828_C004;
    pub const link_merged_save_buf: u32 = 0x0201_CEAC;
    pub const link_pkt_scratch_buf: u32 = 0x0201_D0D4;
    pub const link_lobby_player_names: u32 = 0x0201_D15C;
    pub const link_send_ring_buf: u32 = 0x0201_D190;
    pub const link_recv_ring_buf: u32 = 0x0201_D590;
    pub const link_recv_read_idx: u32 = 0x0300_33D8;
    pub const link_tx_active_flag: u32 = 0x0300_35F4;
    pub const link_player_ack_mask: u32 = 0x0300_41D4;
    pub const link_recv_write_idx: u32 = 0x0300_4208;
    pub const link_send_head_idx: u32 = 0x0300_445C;
    pub const link_send_tail_idx: u32 = 0x0300_449C;
    pub const link_recv_staging_buf: u32 = 0x0300_47F0;
    pub const link_player_ready_counts: u32 = 0x0300_488C;
    pub const link_player_ready_mask: u32 = 0x0300_48B4;
    pub const link_timeout_table: u32 = 0x0808_1A50;
    pub const reg_tm3cnt_l: u32 = 0x0400_010C;
    pub const reg_tm3cnt_h: u32 = 0x0400_010E;
    pub const reg_siomlt_recv: u32 = 0x0400_0120;
    pub const reg_siocnt: u32 = 0x0400_0128;
    pub const reg_siomlt_send: u32 = 0x0400_012A;
    pub const reg_rcnt: u32 = 0x0400_0134;
    pub const reg_ime: u32 = 0x0400_0208;
    pub const link_sio_irq_handler: u32 = 0x0803_00AD;
    pub const link_tm3_irq_handler: u32 = 0x0803_00ED;
    pub const link_cancel_proc_def: u32 = 0x0828_C044;
    pub const link_lobby_panel_tiles: u32 = 0x0828_C07C;
    pub const link_lobby_panel_pal_b: u32 = 0x0828_C09C;
    pub const link_lobby_dot_anim_table: u32 = 0x0828_C0C0;
    pub const turn_banner_proc_table: u32 = 0x0828_C0E0;
    pub const link_lobby_bg_tiles_a: u32 = 0x0828_C120;
    pub const link_lobby_save_buf: u32 = 0x0201_D0DC;
    pub const link_result_pkt_buf: u32 = 0x0201_D04C;
    pub const link_sio_timer_state: u32 = 0x0300_4450;
    pub const link_lobby_icon_oam_table: u32 = 0x0808_1A7C;
    pub const link_lobby_dot_tiles: u32 = 0x0811_6B28;
    pub const link_lobby_slot_oam_table: u32 = 0x0828_1AB0;
    pub const link_lobby_bg_overlay_buf: u32 = bg_overlay_tilemap_buf;
    pub const link_player_name_buf: u32 = 0x0201_F5A4;
    pub const link_map_preview_buf: u32 = 0x0202_D000;
    pub const multiboot_loader_ewram_dst: u32 = 0x0203_C800;
    pub const multiboot_send_start_ptr: u32 = 0x0300_3588;
    pub const multiboot_send_end_ptr: u32 = 0x0300_41E4;
    pub const multiboot_sio_state: u32 = 0x0300_4230;
    pub const reg_dispcnt: u32 = 0x0400_0000;
    pub const reg_dma3_sad: u32 = 0x0400_00D4;
    pub const reg_if: u32 = 0x0400_0202;
    pub const link_slot_label_oam_table: u32 = 0x0808_1AA0;
    pub const link_slot_arrow_left_oam: u32 = 0x0828_C060;
    pub const link_slot_arrow_right_oam: u32 = 0x0828_C068;
    pub const link_progress_spinner_oam: u32 = 0x0828_C070;
    pub const link_slot_arrow_osc_table: u32 = 0x0828_C0BC;
    pub const link_slide_ramp_table: u32 = 0x0828_C564;
    pub const link_slot_slide_in_proc_def: u32 = 0x0828_C584;
    pub const link_slot_slide_out_proc_def: u32 = 0x0828_C59C;
    pub const link_map_select_host_proc_def: u32 = 0x0828_C694;
    pub const link_map_select_client_proc_def: u32 = 0x0828_C734;
    pub const link_transfer_proc_def: u32 = 0x0828_C9DC;
    pub const link_progress_bar_left_oam: u32 = 0x082E_B18A;
    pub const link_progress_bar_right_oam: u32 = 0x082E_B192;
    pub const link_progress_bar_fill_oam_table: u32 = 0x082E_B438;
    pub const link_progress_bar_empty_oam_table: u32 = 0x082E_B4B8;
    pub const link_empty_slot_name_str: u32 = 0x083B_7F1C;
    pub const link_confirm_prompt_oam_a: u32 = 0x083B_8168;
    pub const link_confirm_prompt_oam_b: u32 = 0x083B_8178;
    pub const multiboot_loader_stub_rom: u32 = 0x083B_B078;
    pub const multiboot_payload_start: u32 = 0x083B_D0E0;
    pub const multiboot_payload_end: u32 = 0x083F_7220;
    pub const vram_weather_tiles_dst: u32 = 0x0601_06C0;
    pub const vram_rain_dst: u32 = 0x0601_14C0;
    pub const vram_snow_dst: u32 = 0x0601_1520;
    pub const rain_particle_buf: u32 = 0x0201_F5E0;
    pub const snow_particle_buf: u32 = 0x0201_F760;
    pub const map_anim_slot_pool: u32 = 0x0300_44A0;
    pub const m4a_player_sfx_a: u32 = 0x0300_6470;
    pub const m4a_player_sfx_b: u32 = 0x0300_6330;
    pub const turn_prompt_bob_table: u32 = 0x0808_1AAC;
    pub const turn_next_phase_str: u32 = 0x0808_1AC0;
    pub const turn_press_a_str: u32 = 0x0808_1ACC;
    pub const rain_particle_oam: u32 = 0x0808_1ADC;
    pub const snow_particle_oam_table: u32 = 0x0808_1AE4;
    pub const weather_particle_table: u32 = 0x0808_1AFC;
    pub const unit_anim_desc_table: u32 = 0x0808_1B5C;
    pub const unit_anim_flag_table: u32 = 0x0808_1EE0;
    pub const weather_tiles_rom: u32 = 0x080A_2714;
    pub const rain_tiles_rom: u32 = 0x080A_4518;
    pub const snow_tiles_rom: u32 = 0x080A_4578;
    pub const turn_banner_pal_rom: u32 = 0x080E_9328;
    pub const co_name_ptr_table: u32 = 0x0828_9E0C;
    pub const weather_pal_table: u32 = 0x0828_CA1C;
    pub const weather_transition_proc_def: u32 = 0x0828_CA34;
    pub const map_anim_slot_proc_def: u32 = 0x0828_CA94;
    pub const map_effect_marker_oam: u32 = 0x0828_CABC;
    pub const unit_loop_sfx_proc_def: u32 = 0x0828_CAC4;
    pub const map_effect_marker_anim: u32 = 0x0828_CCA4;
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
pub const tile_info_param_1e_off: u32 = 0x1E;
pub const tile_info_par_days_off: u32 = 0x20;
pub const result_summary_adv_campaign_off: u32 = 0x21;
pub const max_day_counter: u16 = 999;
pub const max_rank_score: u32 = 999;
pub const map_anim_slot_stride: u32 = 0x20;
pub const unit_anim_desc_stride: u32 = 36;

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
    pub const power_proc_stride: u32 = 12;
    pub const mod_range_bonus_off: u32 = 0x09;
    pub const unit_mod_daily_fuel_off: u32 = 0x0A;
    pub const mod_defense_stars_off: u32 = 0x0B;
    pub const mod_attack_pct_off: u32 = 0x05;
    pub const mod_defense_pct_off: u32 = 0x06;
    pub const mod_move_bonus_off: u32 = 0x07;
    pub const mod_repair_cost_delta_off: u32 = 0x02;
    pub const mod_vision_bonus_off: u32 = 0x08;
    pub const ai_power_check_fn_off: u32 = 0x14;
    pub const show_enemy_hp_off: u32 = 0x24;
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

pub const CoData = CoPower;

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
    pub const repair_terrain_mask_off: u32 = 0x24;
    pub const daily_fuel_table_off: u32 = 0x38;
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
    pub const victory_rules_mask_off: u32 = 0x04;
    pub const info_hud_enabled_off: u32 = 0x05;
    pub const fixed_luck_off: u32 = 0x06;
    pub const co_powers_enabled_off: u32 = 0x07;
    pub const co_enabled_off: u32 = 0x08;
    pub const mode_flag_09_off: u32 = 0x09;
    pub const sound_flag_off: u32 = 0x0C;
    pub const transport_enabled_off: u32 = 0x0D;
    pub const fog_enabled_off: u32 = 0x0D;
    pub const funds_per_property_off: u32 = 0x28;
    pub const weather_off: u32 = 0x2C;
    pub const weather_mode_off: u32 = 0x2D;
    pub const pending_weather_off: u32 = 0x2E;
    pub const base_weather_off: u32 = 0x2F;
    pub const hud_info_flag_30_off: u32 = 0x30;
    pub const rout_prop_target_off: u32 = 0x31;
    pub const skip_fuel_off: u32 = 0x32;
    pub const army_ids_base_off: u32 = 0x33;
    pub const controllers_base_off: u32 = 0x38;
    pub const debug_flag_39_off: u32 = 0x39;
    pub const debug_flag_3a_off: u32 = 0x3A;
    pub const co_ids_base_off: u32 = 0x3D;
    pub const team_ids_base_off: u32 = 0x42;
    pub const neutral_hq_flag_off: u32 = 0x47;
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

    pub const data_18_off: u32 = 0x18;
    pub const timer_1e_off: u32 = 0x1E;
    pub const param_20_off: u32 = 0x20;
    pub const param_22_off: u32 = 0x22;
    pub const param_24_off: u32 = 0x24;
    pub const delta_x_26_off: u32 = 0x26;
    pub const delta_y_28_off: u32 = 0x28;
    pub const step_2a_off: u32 = 0x2A;
    pub const accum_2c_off: u32 = 0x2C;
    pub const flag_30_off: u32 = 0x30;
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
    width: u16,
    height: u16,
    cam_px_x: i16,
    cam_px_y: i16,
    prev_cam_px_x: i16,
    prev_cam_px_y: i16,
    cam_x: u16,
    cam_y: u16,

    pub const width_off: u32 = 0x00;
    pub const height_off: u32 = 0x02;
    pub const cam_px_x_off: u32 = 0x04;
    pub const cam_px_y_off: u32 = 0x06;
    pub const prev_cam_px_x_off: u32 = 0x08;
    pub const prev_cam_px_y_off: u32 = 0x0A;
    pub const flags_10_off: u32 = 0x10;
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
    pub const flags_1c_off: u32 = 0x1C;
    pub const co_id_off: u32 = 0x1D;
    pub const active_flag_off: u32 = 0x1E;
    pub const co_power_used_off: u32 = 0x24;
    pub const team_id_off: u32 = 0x26;
    pub const ally_mask_off: u32 = 0x27;
    pub const team_bit_off: u32 = 0x28;
    pub const hq_x_off: u32 = 0x29;
    pub const hq_y_off: u32 = 0x2A;
    pub const saved_cursor_x_off: u32 = 0x2B;
    pub const saved_cursor_y_off: u32 = 0x2C;
    pub const defeat_check_2d_off: u32 = 0x2D;
    pub const defeated_flag_off: u32 = 0x14;
    pub const flag12_off: u32 = 0x12;
    pub const rank_grade_off: u32 = 0x2E;
    pub const speed_score_off: u32 = 0x2F;
    pub const power_score_off: u32 = 0x30;
    pub const technique_score_off: u32 = 0x31;
    pub const total_score_off: u32 = 0x32;
    pub const bonus_score_off: u32 = 0x34;
    pub const zone_prop_count_10_off: u32 = 0x10;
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
    try std.testing.expectEqual(@as(usize, 0x00), @offsetOf(CameraState, "width"));
    try std.testing.expectEqual(@as(usize, 0x02), @offsetOf(CameraState, "height"));
    try std.testing.expectEqual(@as(usize, 0x04), @offsetOf(CameraState, "cam_px_x"));
    try std.testing.expectEqual(@as(usize, 0x06), @offsetOf(CameraState, "cam_px_y"));
    try std.testing.expectEqual(@as(usize, 0x08), @offsetOf(CameraState, "prev_cam_px_x"));
    try std.testing.expectEqual(@as(usize, 0x0A), @offsetOf(CameraState, "prev_cam_px_y"));
    try std.testing.expectEqual(@as(usize, 0x0C), @offsetOf(CameraState, "cam_x"));
    try std.testing.expectEqual(@as(usize, 0x0E), @offsetOf(CameraState, "cam_y"));
    try std.testing.expectEqual(@as(u32, 0x00), CameraState.width_off);
    try std.testing.expectEqual(@as(u32, 0x02), CameraState.height_off);
    try std.testing.expectEqual(@as(u32, 0x04), CameraState.cam_px_x_off);
    try std.testing.expectEqual(@as(u32, 0x06), CameraState.cam_px_y_off);
    try std.testing.expectEqual(@as(u32, 0x08), CameraState.prev_cam_px_x_off);
    try std.testing.expectEqual(@as(u32, 0x0A), CameraState.prev_cam_px_y_off);
    try std.testing.expectEqual(@as(u32, 0x10), CameraState.flags_10_off);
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
    try std.testing.expectEqual(@as(u32, 0x14), CoPower.ai_power_check_fn_off);
    try std.testing.expectEqual(@as(u32, 0x2E), BattleUiState.pending_weather_off);
    try std.testing.expectEqual(@as(u32, 0x0300_48A0), addr.action_cmd_packet_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_51A4), addr.ai_cargo_unload_count_51a4);
    try std.testing.expectEqual(@as(u32, 0x0300_31B4), addr.ai_input_state_ptr_31b4);
    try std.testing.expectEqual(@as(u32, 0x0300_501C), addr.ai_unload_proc_slots);
    try std.testing.expectEqual(@as(u32, 0x083B_7ED8), addr.ai_unload_dir_steps_table);
    try std.testing.expectEqual(@as(u32, 0x0300_4220), addr.battle_ui_mode_4220);
    try std.testing.expectEqual(@as(u32, 0x0300_500C), addr.ai_combat_unit_count_500c);
    try std.testing.expectEqual(@as(u32, 0x083B_7E4F), addr.ai_combat_unit_type_table);
    try std.testing.expectEqual(@as(u32, 0x083B_7E68), addr.ai_transport_role_table);
    try std.testing.expectEqual(@as(u32, 0x083B_7EE0), addr.ai_debug_overlay_fn_ptr);
    try std.testing.expectEqual(@as(u32, 0x0300_2F60), addr.oam_debug_count_2f60);
    try std.testing.expectEqual(@as(u32, 0x0828_58C4), addr.co_power_proc_table);
    try std.testing.expectEqual(@as(u32, 0x0828_AA74), addr.co_power_wait_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_59B4), addr.co_power_hit_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0300_31F4), addr.co_power_proc_flag_31f4);
    try std.testing.expectEqual(@as(u32, 0x0300_1E60), addr.co_fade_level_1e60);
    try std.testing.expectEqual(@as(u32, 0x0300_2F30), addr.co_fade_inv_2f30);
    try std.testing.expectEqual(@as(u32, 0x1E), ProcSlot.timer_1e_off);
    try std.testing.expectEqual(@as(u32, 0x20), ProcSlot.param_20_off);
    try std.testing.expectEqual(@as(u32, 0x22), ProcSlot.param_22_off);
    try std.testing.expectEqual(@as(u32, 0x080E_3A28), addr.default_terrain_lut_rom);
    try std.testing.expectEqual(@as(u32, 0x0828_2CC0), addr.terrain_tile_lut_ptr);
    try std.testing.expectEqual(@as(u32, 0x0828_2F2C), addr.unit_map_tile_base_table);
    try std.testing.expectEqual(@as(u32, 0x0600_3EC0), addr.vram_shoreline_anim_dst);
    try std.testing.expectEqual(@as(u32, 0x0828_2EFE), addr.unit_repair_terrain_table);
    try std.testing.expectEqual(@as(u32, 0x0300_3400), addr.map_effect_overlay_list);
    try std.testing.expectEqual(@as(u32, 0x0300_4228), addr.tile_info_proc_ptr);
    try std.testing.expectEqual(@as(u32, 0x0300_35E0), addr.shoreline_anim_counter);
    try std.testing.expectEqual(@as(u32, 0x0300_43D4), addr.unit_anim_counter);
    try std.testing.expectEqual(@as(u32, 0x0300_47E0), addr.terrain_anim_counter);
    try std.testing.expectEqual(@as(u32, 0x0808_0D50), addr.unit_map_tile_palette_table);
    try std.testing.expectEqual(@as(u32, 0x0808_0D5A), addr.unit_cargo_sub_tile_table);
    try std.testing.expectEqual(@as(u32, 0x0808_AE7C), addr.shoreline_anim_tiles_0);
    try std.testing.expectEqual(@as(u32, 0x0808_BB7C), addr.shoreline_anim_tiles_1);
    try std.testing.expectEqual(@as(u32, 0x0808_C87C), addr.shoreline_anim_tiles_2);
    try std.testing.expectEqual(@as(u32, 0x10), UnitEntity.zone_prop_count_10_off);
    try std.testing.expectEqual(@as(u32, 0x47), BattleUiState.neutral_hq_flag_off);
    try std.testing.expectEqual(@as(u32, 0x24), CoPower.show_enemy_hp_off);
    try std.testing.expectEqual(@as(u32, 0x38), UnitStats.daily_fuel_table_off);
    try std.testing.expectEqual(@as(u32, 0x0A), CoData.unit_mod_daily_fuel_off);
    try std.testing.expectEqual(@as(u32, 0x0201_3B40), addr.bg_overlay_tilemap_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_0071), addr.reachability_visible_flag);
    try std.testing.expectEqual(@as(u32, 0x0300_3574), addr.cursor_snap_tile_pos);
    try std.testing.expectEqual(@as(u32, 0x0300_4430), addr.camera_step_pos);
    try std.testing.expectEqual(@as(u32, 0x0300_4218), addr.cursor_action_preview);
    try std.testing.expectEqual(@as(u32, 0x0300_2F40), addr.bg0_hofs_shadow);
    try std.testing.expectEqual(@as(u32, 0x0300_31F0), addr.bg0_vofs_shadow);
    try std.testing.expectEqual(@as(u32, 0x0300_3350), addr.bg1_hofs_shadow);
    try std.testing.expectEqual(@as(u32, 0x0300_0DA0), addr.bg1_vofs_shadow);
    try std.testing.expectEqual(@as(u32, 0x0300_1E50), addr.bg2_hofs_shadow);
    try std.testing.expectEqual(@as(u32, 0x0300_1E44), addr.bg2_vofs_shadow);
    try std.testing.expectEqual(@as(u32, 0x080D_1FC0), addr.terrain_tilemap_lut_rom);
    try std.testing.expectEqual(@as(u32, 0x0828_5C00), addr.property_capture_tile_lut);
    try std.testing.expectEqual(@as(u32, 0x0828_5C68), addr.cursor_anim_proc_script);
    try std.testing.expectEqual(@as(u32, 0x0828_5D28), addr.cursor_corner_oam_tl);
    try std.testing.expectEqual(@as(u32, 0x0828_5D48), addr.cursor_sprite_oam_base);
    try std.testing.expectEqual(@as(u32, 0x0828_5E38), addr.dpad_dir_delta_table);
    try std.testing.expectEqual(@as(u32, 0x0600_2E00), addr.cursor_vram_dst);
    try std.testing.expectEqual(@as(u32, 0x080A_4698), addr.cursor_tiles_frame_a);
    try std.testing.expectEqual(@as(u32, 0x080A_4A18), addr.cursor_tiles_frame_b);
    try std.testing.expectEqual(@as(u32, 0x080A_4ADA), addr.cursor_pal_a);
    try std.testing.expectEqual(@as(u32, 0x080A_4B1A), addr.cursor_pal_b);
    try std.testing.expectEqual(@as(u32, 0x0808_0D74), addr.cursor_oam_offset_table);
    try std.testing.expectEqual(@as(u32, 0x0828_2518), addr.cursor_action_icon_oam_a);
    try std.testing.expectEqual(@as(u32, 0x0828_27BC), addr.cursor_action_icon_oam_b);
    try std.testing.expectEqual(@as(u32, 0x0300_3364), addr.bg0_cnt_shadow);
    try std.testing.expectEqual(@as(u32, 0x0300_1D3C), addr.bg1_cnt_shadow);
    try std.testing.expectEqual(@as(u32, 0x0300_2F78), addr.bg2_cnt_shadow);
    try std.testing.expectEqual(@as(u32, 0x0300_2F2C), addr.bg3_cnt_shadow);
    try std.testing.expectEqual(@as(u32, 0x0500_01C0), addr.pal_ram_slot14);
    try std.testing.expectEqual(@as(u32, 0x0601_13C0), addr.vram_capture_flag_dst);
    try std.testing.expectEqual(@as(u32, 0x0808_511C), addr.army_status_blink_pal);
    try std.testing.expectEqual(@as(u32, 0x0808_513C), addr.blink_pal_slot14_a);
    try std.testing.expectEqual(@as(u32, 0x0808_517C), addr.blink_pal_slot14_b);
    try std.testing.expectEqual(@as(u32, 0x080A_4314), addr.capture_flag_tiles);
    try std.testing.expectEqual(@as(u32, 0x080A_4514), addr.capture_flag_pal_a);
    try std.testing.expectEqual(@as(u32, 0x080A_4516), addr.capture_flag_pal_b);
    try std.testing.expectEqual(@as(u32, 0x0828_5FB8), addr.map_effect_oam_city);
    try std.testing.expectEqual(@as(u32, 0x0828_5FCC), addr.map_effect_oam_port);
    try std.testing.expectEqual(@as(u32, 0x0828_5FE0), addr.map_effect_oam_base);
    try std.testing.expectEqual(@as(u32, 0x0828_5FF4), addr.map_effect_oam_airport);
    try std.testing.expectEqual(@as(u32, 0x0828_6008), addr.map_effect_oam_hq);
    try std.testing.expectEqual(@as(u32, 0x0828_6060), addr.capture_flag_anim_frames);
    try std.testing.expectEqual(@as(u32, 0x0201_9F34), addr.backup_unit_list_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_B15C), addr.camera_pan_ramp_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_FD08), addr.allowed_co_list_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_33A4), addr.defeat_vip_army_flag);
    try std.testing.expectEqual(@as(u32, 0x0300_33E0), addr.hud_panel_state);
    try std.testing.expectEqual(@as(u32, 0x0300_33E0), addr.battle_preview_slide_state);
    try std.testing.expectEqual(@as(u32, 0x0300_35E8), addr.battle_preview_army_slot);
    try std.testing.expectEqual(@as(u32, 0x0828_A6B4), addr.capture_anim_state_ptr);
    try std.testing.expectEqual(@as(u32, 0x0828_A73C), addr.capture_anim_table_a73c);
    try std.testing.expectEqual(@as(u32, 0x0808_185C), addr.capture_lower_scale_table);
    try std.testing.expectEqual(@as(u32, 0x0808_18C4), addr.day_banner_zoom_scale_table);
    try std.testing.expectEqual(@as(u32, 0x083A_156C), addr.co_portrait_entry_table);
    try std.testing.expectEqual(@as(u32, 0x24), UnitStats.repair_terrain_mask_off);
    try std.testing.expectEqual(@as(u32, 0x04), BattleUiState.victory_rules_mask_off);
    try std.testing.expectEqual(@as(u32, 0x05), BattleUiState.info_hud_enabled_off);
    try std.testing.expectEqual(@as(u32, 0x09), BattleUiState.mode_flag_09_off);
    try std.testing.expectEqual(@as(u32, 0x33), BattleUiState.army_ids_base_off);
    try std.testing.expectEqual(@as(u32, 0x38), BattleUiState.controllers_base_off);
    try std.testing.expectEqual(@as(u32, 0x3D), BattleUiState.co_ids_base_off);
    try std.testing.expectEqual(@as(u32, 0x42), BattleUiState.team_ids_base_off);
    try std.testing.expectEqual(@as(u32, 0x18), ProcSlot.data_18_off);
    try std.testing.expectEqual(@as(u32, 0x24), ProcSlot.param_24_off);
    try std.testing.expectEqual(@as(u32, 0x30), ProcSlot.flag_30_off);
    try std.testing.expectEqual(@as(u32, 0x2B), UnitEntity.saved_cursor_x_off);
    try std.testing.expectEqual(@as(u32, 0x2C), UnitEntity.saved_cursor_y_off);
    try std.testing.expectEqual(@as(u32, 0x2D), UnitEntity.defeat_check_2d_off);
    try std.testing.expectEqual(@as(u32, 0x0601_0000), addr.vram_obj_base);
    try std.testing.expectEqual(@as(u32, 0x0828_AD4C), addr.hud_panel_widths_table);
    try std.testing.expectEqual(@as(u32, 0x0828_AE34), addr.hud_digit_oam_table);
    try std.testing.expectEqual(@as(u32, 0x0300_4210), addr.combat_left_slot);
    try std.testing.expectEqual(@as(u32, 0x0300_4874), addr.combat_right_slot);
    try std.testing.expectEqual(@as(u32, 0x0300_4894), addr.saved_unit_move_origin);
    try std.testing.expectEqual(@as(u32, 0x0300_4A08), addr.combat_side_active_flag);
    try std.testing.expectEqual(@as(u32, 0x0300_4BB0), addr.combat_scene_weather);
    try std.testing.expectEqual(@as(u32, 0x0300_4BD8), addr.combat_side_unit_ptrs);
    try std.testing.expectEqual(@as(u32, 0x0300_4F10), addr.combat_side_summary_buf);
    try std.testing.expectEqual(@as(u32, 0x0600_4E40), addr.vram_battle_curtain_dst);
    try std.testing.expectEqual(@as(u32, 0x0808_1850), addr.battle_preview_corner_x_table);
    try std.testing.expectEqual(@as(u32, 0x0808_1A11), addr.combat_scene_weapon_gfx_table);
    try std.testing.expectEqual(@as(u32, 0x0808_1A17), addr.combat_scene_unit_gfx_table);
    try std.testing.expectEqual(@as(u32, 0x080C_617C), addr.battle_curtain_tiles_rom);
    try std.testing.expectEqual(@as(u32, 0x080C_6F1C), addr.map_battle_outcome_pal_rom);
    try std.testing.expectEqual(@as(u32, 0x0828_AAB4), addr.free_target_cursor_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_AEFC), addr.map_battle_outcome_oam_meta);
    try std.testing.expectEqual(@as(u32, 0x0828_AF14), addr.map_battle_outcome_sfx_table);
    try std.testing.expectEqual(@as(u32, 0x0828_AF1C), addr.map_battle_outcome_anim_ptrs);
    try std.testing.expectEqual(@as(u32, 0x0828_AF28), addr.map_battle_outcome_tiles_ptrs);
    try std.testing.expectEqual(@as(u32, 0x0828_B384), addr.combat_menu_root_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_B48C), addr.anim_battle_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_B504), addr.map_battle_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_B52C), addr.map_battle_attack_anim_down);
    try std.testing.expectEqual(@as(u32, 0x0828_B52E), addr.map_battle_attack_anim_left);
    try std.testing.expectEqual(@as(u32, 0x0828_B530), addr.map_battle_attack_anim_up);
    try std.testing.expectEqual(@as(u32, 0x0828_B532), addr.map_battle_attack_anim_right);
    try std.testing.expectEqual(@as(u32, 0x0828_CB04), addr.map_battle_unit_anim_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0808_1A34), addr.battle_anim_mode_preview_fns);
    try std.testing.expectEqual(@as(u32, 0x1E), tile_info_param_1e_off);
    try std.testing.expectEqual(@as(u32, 0x0C), BattleUiState.sound_flag_off);
    try std.testing.expectEqual(@as(u32, 0x0300_0078), addr.buy_menu_unit_count);
    try std.testing.expectEqual(@as(u32, 0x0300_43E0), addr.buy_menu_unit_list);
    try std.testing.expectEqual(@as(u32, 0x0300_447C), addr.co_command_menu_cursor);
    try std.testing.expectEqual(@as(u32, 0x0300_4890), addr.field_options_menu_cursor);
    try std.testing.expectEqual(@as(u32, 0x0600_2EA0), addr.vram_battle_menu_icons_dst);
    try std.testing.expectEqual(@as(u32, 0x0808_0D14), addr.production_unit_order_table);
    try std.testing.expectEqual(@as(u32, 0x080E_3F48), addr.battle_menu_icon_tiles_rom);
    try std.testing.expectEqual(@as(u32, 0x0828_10C0), addr.buy_menu_affordable_text_style);
    try std.testing.expectEqual(@as(u32, 0x0828_112C), addr.buy_menu_dimmed_text_style);
    try std.testing.expectEqual(@as(u32, 0x0828_1D60), addr.battle_popup_window_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_B56C), addr.attack_target_select_menu_def);
    try std.testing.expectEqual(@as(u32, 0x0828_B71B), addr.battle_menu_icon_id_list);
    try std.testing.expectEqual(@as(u32, 0x0828_B734), addr.map_action_menu_def);
    try std.testing.expectEqual(@as(u32, 0x0828_B814), addr.co_command_menu_def);
    try std.testing.expectEqual(@as(u32, 0x0828_B8B4), addr.field_options_menu_def);
    try std.testing.expectEqual(@as(u32, 0x0828_BA7C), addr.unit_action_menu_def);
    try std.testing.expectEqual(@as(u32, 0x0828_BC1C), addr.production_buy_menu_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_BC4C), addr.battle_menu_icon_gfx_table);
    try std.testing.expectEqual(@as(u32, 0x0201_B1DC), addr.link_sio_active_flag);
    try std.testing.expectEqual(@as(u32, 0x0300_007C), addr.link_sio_status);
    try std.testing.expectEqual(@as(u32, 0x0300_0080), addr.link_sio_baud_bits);
    try std.testing.expectEqual(@as(u32, 0x0300_0084), addr.link_sio_flags);
    try std.testing.expectEqual(@as(u32, 0x0300_0088), addr.link_sio_state_88);
    try std.testing.expectEqual(@as(u32, 0x0300_0090), addr.link_sio_state_90);
    try std.testing.expectEqual(@as(u32, 0x0300_0094), addr.link_sio_phase);
    try std.testing.expectEqual(@as(u32, 0x0300_0098), addr.link_sio_state_98);
    try std.testing.expectEqual(@as(u32, 0x0300_422C), addr.link_sio_cfg_ptr);
    try std.testing.expectEqual(@as(u32, 0x0300_008C), addr.link_sio_siocnt_shadow);
    try std.testing.expectEqual(@as(u32, 0x0828_C000), addr.link_ring_buf_ptr);
    try std.testing.expectEqual(@as(u32, 0x0828_C004), addr.link_wait_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0201_CEAC), addr.link_merged_save_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_D0D4), addr.link_pkt_scratch_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_D15C), addr.link_lobby_player_names);
    try std.testing.expectEqual(@as(u32, 0x0201_D190), addr.link_send_ring_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_D590), addr.link_recv_ring_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_33D8), addr.link_recv_read_idx);
    try std.testing.expectEqual(@as(u32, 0x0300_35F4), addr.link_tx_active_flag);
    try std.testing.expectEqual(@as(u32, 0x0300_41D4), addr.link_player_ack_mask);
    try std.testing.expectEqual(@as(u32, 0x0300_4208), addr.link_recv_write_idx);
    try std.testing.expectEqual(@as(u32, 0x0300_445C), addr.link_send_head_idx);
    try std.testing.expectEqual(@as(u32, 0x0300_449C), addr.link_send_tail_idx);
    try std.testing.expectEqual(@as(u32, 0x0300_47F0), addr.link_recv_staging_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_488C), addr.link_player_ready_counts);
    try std.testing.expectEqual(@as(u32, 0x0300_48B4), addr.link_player_ready_mask);
    try std.testing.expectEqual(@as(u32, 0x0808_1A50), addr.link_timeout_table);
    try std.testing.expectEqual(@as(u32, 0x0400_010C), addr.reg_tm3cnt_l);
    try std.testing.expectEqual(@as(u32, 0x0400_010E), addr.reg_tm3cnt_h);
    try std.testing.expectEqual(@as(u32, 0x0400_0120), addr.reg_siomlt_recv);
    try std.testing.expectEqual(@as(u32, 0x0400_0128), addr.reg_siocnt);
    try std.testing.expectEqual(@as(u32, 0x0400_012A), addr.reg_siomlt_send);
    try std.testing.expectEqual(@as(u32, 0x0400_0134), addr.reg_rcnt);
    try std.testing.expectEqual(@as(u32, 0x0400_0208), addr.reg_ime);
    try std.testing.expectEqual(@as(u32, 0x0803_00AD), addr.link_sio_irq_handler);
    try std.testing.expectEqual(@as(u32, 0x0803_00ED), addr.link_tm3_irq_handler);
    try std.testing.expectEqual(@as(u32, 0x0828_C044), addr.link_cancel_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_C07C), addr.link_lobby_panel_tiles);
    try std.testing.expectEqual(@as(u32, 0x0828_C09C), addr.link_lobby_panel_pal_b);
    try std.testing.expectEqual(@as(u32, 0x0828_C0C0), addr.link_lobby_dot_anim_table);
    try std.testing.expectEqual(@as(u32, 0x0828_C0E0), addr.turn_banner_proc_table);
    try std.testing.expectEqual(@as(u32, 0x0828_C120), addr.link_lobby_bg_tiles_a);
    try std.testing.expectEqual(@as(u32, 0x0201_D0DC), addr.link_lobby_save_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_D04C), addr.link_result_pkt_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_4450), addr.link_sio_timer_state);
    try std.testing.expectEqual(@as(u32, 0x0808_1A7C), addr.link_lobby_icon_oam_table);
    try std.testing.expectEqual(@as(u32, 0x0811_6B28), addr.link_lobby_dot_tiles);
    try std.testing.expectEqual(@as(u32, 0x0828_1AB0), addr.link_lobby_slot_oam_table);
    try std.testing.expectEqual(@as(u32, 0x0201_3B40), addr.link_lobby_bg_overlay_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_F5A4), addr.link_player_name_buf);
    try std.testing.expectEqual(@as(u32, 0x0202_D000), addr.link_map_preview_buf);
    try std.testing.expectEqual(@as(u32, 0x0203_C800), addr.multiboot_loader_ewram_dst);
    try std.testing.expectEqual(@as(u32, 0x0300_3588), addr.multiboot_send_start_ptr);
    try std.testing.expectEqual(@as(u32, 0x0300_41E4), addr.multiboot_send_end_ptr);
    try std.testing.expectEqual(@as(u32, 0x0300_4230), addr.multiboot_sio_state);
    try std.testing.expectEqual(@as(u32, 0x0400_0000), addr.reg_dispcnt);
    try std.testing.expectEqual(@as(u32, 0x0400_00D4), addr.reg_dma3_sad);
    try std.testing.expectEqual(@as(u32, 0x0400_0202), addr.reg_if);
    try std.testing.expectEqual(@as(u32, 0x0808_1AA0), addr.link_slot_label_oam_table);
    try std.testing.expectEqual(@as(u32, 0x0828_C060), addr.link_slot_arrow_left_oam);
    try std.testing.expectEqual(@as(u32, 0x0828_C068), addr.link_slot_arrow_right_oam);
    try std.testing.expectEqual(@as(u32, 0x0828_C070), addr.link_progress_spinner_oam);
    try std.testing.expectEqual(@as(u32, 0x0828_C0BC), addr.link_slot_arrow_osc_table);
    try std.testing.expectEqual(@as(u32, 0x0828_C564), addr.link_slide_ramp_table);
    try std.testing.expectEqual(@as(u32, 0x0828_C584), addr.link_slot_slide_in_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_C59C), addr.link_slot_slide_out_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_C694), addr.link_map_select_host_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_C734), addr.link_map_select_client_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_C9DC), addr.link_transfer_proc_def);
    try std.testing.expectEqual(@as(u32, 0x082E_B18A), addr.link_progress_bar_left_oam);
    try std.testing.expectEqual(@as(u32, 0x082E_B192), addr.link_progress_bar_right_oam);
    try std.testing.expectEqual(@as(u32, 0x082E_B438), addr.link_progress_bar_fill_oam_table);
    try std.testing.expectEqual(@as(u32, 0x082E_B4B8), addr.link_progress_bar_empty_oam_table);
    try std.testing.expectEqual(@as(u32, 0x083B_7F1C), addr.link_empty_slot_name_str);
    try std.testing.expectEqual(@as(u32, 0x083B_8168), addr.link_confirm_prompt_oam_a);
    try std.testing.expectEqual(@as(u32, 0x083B_8178), addr.link_confirm_prompt_oam_b);
    try std.testing.expectEqual(@as(u32, 0x083B_B078), addr.multiboot_loader_stub_rom);
    try std.testing.expectEqual(@as(u32, 0x083B_D0E0), addr.multiboot_payload_start);
    try std.testing.expectEqual(@as(u32, 0x083F_7220), addr.multiboot_payload_end);
    try std.testing.expectEqual(@as(u32, 0x0601_06C0), addr.vram_weather_tiles_dst);
    try std.testing.expectEqual(@as(u32, 0x0601_14C0), addr.vram_rain_dst);
    try std.testing.expectEqual(@as(u32, 0x0601_1520), addr.vram_snow_dst);
    try std.testing.expectEqual(@as(u32, 0x0201_F5E0), addr.rain_particle_buf);
    try std.testing.expectEqual(@as(u32, 0x0201_F760), addr.snow_particle_buf);
    try std.testing.expectEqual(@as(u32, 0x0300_44A0), addr.map_anim_slot_pool);
    try std.testing.expectEqual(@as(u32, 0x0300_6470), addr.m4a_player_sfx_a);
    try std.testing.expectEqual(@as(u32, 0x0300_6330), addr.m4a_player_sfx_b);
    try std.testing.expectEqual(@as(u32, 0x0808_1AAC), addr.turn_prompt_bob_table);
    try std.testing.expectEqual(@as(u32, 0x0808_1AC0), addr.turn_next_phase_str);
    try std.testing.expectEqual(@as(u32, 0x0808_1ACC), addr.turn_press_a_str);
    try std.testing.expectEqual(@as(u32, 0x0808_1ADC), addr.rain_particle_oam);
    try std.testing.expectEqual(@as(u32, 0x0808_1AE4), addr.snow_particle_oam_table);
    try std.testing.expectEqual(@as(u32, 0x0808_1AFC), addr.weather_particle_table);
    try std.testing.expectEqual(@as(u32, 0x0808_1B5C), addr.unit_anim_desc_table);
    try std.testing.expectEqual(@as(u32, 0x0808_1EE0), addr.unit_anim_flag_table);
    try std.testing.expectEqual(@as(u32, 0x080A_2714), addr.weather_tiles_rom);
    try std.testing.expectEqual(@as(u32, 0x080A_4518), addr.rain_tiles_rom);
    try std.testing.expectEqual(@as(u32, 0x080A_4578), addr.snow_tiles_rom);
    try std.testing.expectEqual(@as(u32, 0x080E_9328), addr.turn_banner_pal_rom);
    try std.testing.expectEqual(@as(u32, 0x0828_9E0C), addr.co_name_ptr_table);
    try std.testing.expectEqual(@as(u32, 0x0828_CA1C), addr.weather_pal_table);
    try std.testing.expectEqual(@as(u32, 0x0828_CA34), addr.weather_transition_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_CA94), addr.map_anim_slot_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_CABC), addr.map_effect_marker_oam);
    try std.testing.expectEqual(@as(u32, 0x0828_CAC4), addr.unit_loop_sfx_proc_def);
    try std.testing.expectEqual(@as(u32, 0x0828_CCA4), addr.map_effect_marker_anim);
    try std.testing.expectEqual(@as(u32, 0x20), map_anim_slot_stride);
    try std.testing.expectEqual(@as(u32, 36), unit_anim_desc_stride);
}
