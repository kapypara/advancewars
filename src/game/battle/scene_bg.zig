//! Battle scene terrain, sky, ground/midground/foreground backdrops, and parallax.

const rt = @import("runtime");
const ai = @import("../ai.zig");
const scene_ui = @import("scene_ui.zig");
const clusters = @import("../clusters.zig");
const crt = @import("../crt.zig");
const abi = @import("../abi.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");
const scene_anim = @import("scene_anim.zig");
const scene_hud = @import("scene_hud.zig");

pub fn sceneSpawnTerrainFxAndFastSetAbi() callconv(.c) void {
    if (!abi.enter(0x08056ED8)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    if (side != abi.read16(abi.read32(0x08056F64))) {
        rt.recompReturn(lr);
        return;
    }

    const tbl_terrain = abi.read32(0x08056F68);
    const tbl_side = abi.read32(0x08056F6C);
    const side_off = side << 4;
    const terrain_id = abi.read16(tbl_side +% side_off +% 2);
    const kind = abi.read16(tbl_terrain +% (terrain_id *% 20));
    if (((kind -% 9) & 0xFFFF) > 1) {
        rt.recompReturn(lr);
        return;
    }

    const pal_tbl = abi.read32(0x08056F70);
    const idx_tbl = abi.read32(0x08056F74);
    const sub_id = abi.read16(tbl_side +% side_off +% 8);
    const pal_idx = abi.read8(idx_tbl +% sub_id);
    const src = abi.read32(pal_tbl +% (pal_idx << 2));
    const dst_off = ((side << 13) +% (0xF0 << 5)) & 0xFFFF;

    rt.r[0] = src;
    rt.r[1] = dst_off +% abi.read32(0x08056F78);
    rt.r[2] = 0x80;
    if (!abi.call(bios.cpuFastSetAbi, 0x08056F37)) return;

    abi.write16(abi.read32(0x08056F7C), @truncate(side));
    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], 0x3C);
    rt.r[0] = abi.read32(0x08056F80);
    rt.r[1] = 0x1;
    rt.r[2] = abi.read32(0x08056F84);
    rt.r[3] = abi.read32(0x08056F88);
    const ok = abi.call(proc.procAnimSlotSpawnAbi, 0x08056F4B);
    rt.r[13] +%= 0x4;
    if (!ok) return;

    const spawned: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
    abi.write16(abi.read32(0x08056F8C) +% (side *% 10), @truncate(@as(u32, @bitCast(spawned))));
    rt.recompReturn(lr);
}

fn handleGret643CF() bool {
    if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) != 0) return false;
    rt.g_ret = 0;
    while (true) {
        if (rt.r[0] == 0) {
            const p4444 = abi.read32(abi.read32(0x08064444));
            if (abi.read8(p4444) != 0x40) {
                rt.r[14] = 0x080643E1;
                rt.g_ret = 0;
                ai.actions.dispatchAiUnitByRole();
                if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                    rt.g_ret = 0;
                    continue;
                }
                if (!rt.recompCalled(0x080643E1)) return true;
            }
            const p4448 = abi.read32(0x08064448);
            abi.write8(p4448, abi.read8(p4448) & ~@as(u8, 3));
            rt.r[0] = abi.read32(abi.read32(0x0806444C));
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0;
            math.callViaR0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                rt.g_ret = 0;
                continue;
            }
            if (!rt.recompCalled(0x080643F5)) return true;
        }
        if (abi.read8(abi.read32(0x0806443C) +% 0x13) != 0) {
            const p4474 = abi.read32(0x08064474);
            abi.write32(p4474, abi.read32(p4474) +% 1);
            abi.write16(abi.read32(0x08064478), 3);
        } else {
            const p4444_ptr = abi.read32(0x08064444);
            const p4444 = abi.read32(p4444_ptr);
            if (abi.read8(p4444) != 0x40) {
                const base = abi.read32(abi.read32(0x08064450));
                const s = abi.read32(abi.read32(0x08064454));
                const off = abi.read8(s +% 2) +% abi.read16(base +% abi.read32(0x08064458) +% (abi.read8(s +% 3) << 1));
                abi.write8(base +% 0x12 +% off, abi.read8(abi.read32(0x0806445C)));
            }
            const s = abi.read32(abi.read32(0x08064454));
            abi.write8(s +% 1, abi.read8(s +% 1) & 0xFB);
            abi.write32(p4444_ptr, p4444 +% 1);
        }
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        abi.popRegsSeq(&.{0});
        rt.r[15] = rt.r[0];
        rt.recompReturn(rt.r[0]);
        return true;
    }
}

pub fn call643CF(comptime callee: fn () callconv(.c) void, comptime ret_addr: u32) bool {
    rt.r[14] = ret_addr;
    rt.g_ret = 0;
    callee();
    if (handleGret643CF()) return false;
    return rt.recompCalled(ret_addr);
}

pub fn sceneLoadBackdropTilemapsAbi() callconv(.c) void {
    if (!abi.enter(0x0805BAC0)) return;
    const lr = rt.r[14];
    const hdr = abi.read32(0x0805BAEC);
    rt.r[0] = abi.read16(hdr +% 0x6);
    rt.r[1] = abi.read16(hdr +% 0x16);
    if (!abi.call(scene_anim.sceneLoadSideGraphicsAndPalAbi, 0x0805BACD)) return;
    if (!abi.call(unit.overlay.unitResetPreviewPanelsAndOamAbi, 0x0805BAD1)) return;

    const flags = abi.read8(abi.read32(0x0805BAF0));
    if ((flags & 1) == 0) {
        if (!abi.call(ui.design_maps.uiDlgDesignCardStep68Abi, 0x0805BAF9)) return;
    } else if ((flags & 2) != 0) {
        if (!call643CF(ui.design_maps.uiDlgDesignCardStep68Abi, 0x0805BAE9)) return;
    }

    const words: u32 = 0x80 << 2;
    rt.r[0] = abi.read32(0x0805BB1C);
    rt.r[1] = abi.read32(0x0805BB20);
    rt.r[2] = words;
    if (!call643CF(bios.cpuFastSetAbi, 0x0805BB07)) return;

    rt.r[0] = abi.read32(0x0805BB24);
    rt.r[1] = abi.read32(0x0805BB28);
    rt.r[2] = words;
    if (!call643CF(bios.cpuFastSetAbi, 0x0805BB11)) return;

    if (!call643CF(sceneUploadTerrainBackdropLayersAbi, 0x0805BB15)) return;
    rt.recompReturn(lr);
}

pub fn sceneCopyTerrainLayerSetAbi() callconv(.c) void {
    if (!abi.enter(0x0805BD50)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2] & 0xFFFF;
    var res = rt.r[3] & 0xFFFF;

    if (arg1 == 1) {
        if (arg2 == 1) {
            rt.r[0] = arg0;
            if (!abi.call(sceneFastSetTerrainTilesBAbi, 0x0805BD83)) return;
            res = 1;
        } else {
            rt.r[0] = arg0;
            if (!abi.call(sceneFastSetTerrainTilesAAbi, 0x0805BD8D)) return;
            res = 2;
        }
    } else if (@as(i32, @bitCast(arg1)) > 1) {
        if (arg1 == 0x12 and arg2 == 1) {
            rt.r[0] = arg0;
            if (!call643CF(sceneFastSetTerrainTilesCAbi, 0x0805BD9B)) return;
            res = 3;
        }
    } else if (arg1 == 0) {
        rt.r[0] = arg0;
        if (!abi.call(sceneFastSetTerrainTilesAAbi, 0x0805BD8D)) return;
        res = 2;
    }

    rt.r[0] = res;
    rt.recompReturn(lr);
}

pub fn sceneFastSetTerrainTilesBAbi() callconv(.c) void {
    if (!abi.enter(0x0805BE14)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const mode = rt.r[1] & 0xFFFF;
    var val: u32 = 0x50;
    if (mode != 1) {
        const unit_id = abi.read16(abi.read32(0x0805BE6C) +% (side << 4));
        const dst_off = ((side << 13) +% 0xA00) & 0xFFFF;
        val = ((side << 8) +% 0x50) & 0xFFFF;
        rt.r[0] = abi.read32(0x0805BE70);
        rt.r[1] = dst_off +% abi.read32(0x0805BE74);
        rt.r[2] = 0xD2 << 2;
        if (!abi.call(bios.cpuFastSetAbi, 0x0805BE4F)) return;

        const pal_tbl = abi.read32(0x0805BE78) +% 0x54;
        rt.r[0] = abi.read32(pal_tbl +% (unit_id *% 20));
        rt.r[1] = dst_off +% abi.read32(0x0805BE7C);
        rt.r[2] = 0x88;
        if (!abi.call(bios.cpuFastSetAbi, 0x0805BE69)) return;
    }
    abi.write16(abi.read32(0x0805BEB8) +% (side *% 36), @truncate(val));
    abi.write16(abi.read32(0x0805BEBC) +% (side *% 40), @truncate(val));
    abi.write16(abi.read32(0x0805BEC0) +% (side *% 144), @truncate(val));
    abi.write16(abi.read32(0x0805BEC4) +% (side *% 0x58), @truncate(val +% 0x6A));
    rt.recompReturn(lr);
}

pub fn scenePrepForegroundStripParamsAbi() callconv(.c) void {
    if (!abi.enter(0x0805CE30)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const side_tbl = abi.read32(0x0805CE88);
    const terrain_tbl = abi.read32(0x0805CE8C);
    const other = side ^ 1;

    const readOtherAt8 = struct {
        fn call(st: u32, tt: u32, o: u32) u32 {
            const tid = abi.read16(st +% (o << 4) +% 2);
            return abi.read16(tt +% (tid *% 20) +% 8);
        }
    }.call;

    if (abi.read16(side_tbl +% (side << 4) +% 4) != 1) {
        rt.r[0] = readOtherAt8(side_tbl, terrain_tbl, other) & 0xFFFF;
        rt.recompReturn(lr);
        return;
    }

    const tid = abi.read16(side_tbl +% (side << 4) +% 2);
    if (abi.read16(terrain_tbl +% (tid *% 20) +% 6) == 0) {
        rt.r[0] = readOtherAt8(side_tbl, terrain_tbl, other) & 0xFFFF;
        rt.recompReturn(lr);
        return;
    }

    const other_off = other << 4;
    const other_tid = abi.read16(side_tbl +% other_off +% 2);
    const bias: u32 = if (abi.read16(side_tbl +% other_off +% 6) == 2 or abi.read16(terrain_tbl +% (other_tid *% 20) +% 2) == 2)
        0xC
    else
        0x4;
    rt.r[0] = (abi.read16(terrain_tbl +% (tid *% 20) +% 6) +% bias) & 0xFFFF;
    rt.recompReturn(lr);
}

pub fn sceneSetColumnDrawBoundsAAbi() callconv(.c) void {
    if (!abi.enter(0x0805D36C)) return;
    const lr = rt.r[14];
    const min_x = rt.r[0] & 0xFFFF;
    const row = rt.r[1] & 0xFFFF;
    const max_x = rt.r[2] & 0xFFFF;
    const row_off = row *% 0x6C;

    if (max_x <= min_x) {
        if (max_x != 0) {
            const base = abi.read32(0x0805D3F0) +% row_off;
            var i: u32 = 0;
            while (i < max_x) : (i += 1) {
                abi.write16(base +% (i << 1), 1);
            }
        }
        rt.recompReturn(lr);
        return;
    }

    const tbl = abi.read32(0x0805D3C4) +% 0xE;
    const diff = max_x -% min_x;
    if (min_x != 0) {
        var i: u32 = 0;
        while (i < min_x) : (i += 1) {
            abi.write16(tbl +% row_off +% (i << 1), 1);
        }
    }
    const last_ptr = tbl +% row_off +% (((min_x -% 1) & 0xFFFF) << 1);
    abi.write16(last_ptr, @truncate(abi.read16(last_ptr) +% diff));
    rt.recompReturn(lr);
}

pub fn sceneSetColumnDrawBoundsBAbi() callconv(.c) void {
    if (!abi.enter(0x0805D3F4)) return;
    const lr = rt.r[14];
    const limit = rt.r[0] & 0xFFFF;
    const side = rt.r[1] & 0xFFFF;
    const side_tbl = abi.read32(0x0805D460);
    const terrain_tbl = abi.read32(0x0805D45C);
    const tid = abi.read16(side_tbl +% (side << 4) +% 2);
    if (abi.read16(terrain_tbl +% (tid *% 20) +% 4) == 1) {
        const idx = abi.read16(abi.read32(0x0805D464) +% (side << 1));
        const desc = abi.read32(0x0805D468) +% (idx *% 36) +% (side *% 0xB4);
        if (abi.read8(desc +% 1) == 0 and abi.read8(desc) != 0) {
            abi.write16(abi.read32(0x0805D46C) +% (side *% 0x6C) +% 2, idx);
            rt.r[0] = 1;
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    var count: u32 = 0;
    if (limit == 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    const r8 = side *% 20;
    const r10 = abi.read32(0x0805D4E4);
    const r9 = abi.read32(0x0805D4E8);
    const r12 = side *% 0xB4;
    const row_off = side *% 0x6C;
    const tbl_idx = abi.read32(0x0805D4EC);

    var j: u32 = 0;
    while (count != limit) {
        const slot = abi.read16((j << 2) +% r8 +% tbl_idx);
        const entry = (slot *% 36) +% r12 +% r10;
        if (abi.read8(entry +% 1) == 0 and abi.read8(entry) != 0) {
            abi.write16((count << 1) +% row_off +% r9, slot);
            count = (count +% 1) & 0xFFFF;
        }
        j = (j +% 1) & 0xFFFF;
        if (j == 5) {
            j = count;
            if (j == limit) break;
        }
    }
    rt.r[0] = count;
    rt.recompReturn(lr);
}

pub fn sceneWriteColumnTileEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0805D4F0)) return;
    const lr = rt.r[14];
    const row = rt.r[0] & 0xFFFF;
    const row_off = row *% 0x6C;
    const tbl1 = abi.read32(0x0805D578);
    const tbl2 = abi.read32(0x0805D57C);

    var outer: u32 = 0;
    while (outer <= 3) : (outer += 1) {
        var inner: u32 = 0;
        while (inner <= 3) : (inner += 1) {
            const off0 = (inner << 1) +% row_off;
            const p0 = off0 +% tbl1;
            const v0 = abi.read16(p0);
            const off1 = ((inner +% 1) << 1) +% row_off;
            const p1 = off1 +% tbl1;
            var v1 = abi.read16(p1);
            if (v0 == 0xFF or v1 == 0xFF) continue;
            if (v0 == v1) {
                abi.write16(p1, @truncate(v1 +% 1));
                v1 = abi.read16(p1);
            }
            if (v0 > v1) {
                abi.write16(p1, v0);
                abi.write16(p0, v1);
                const q0 = off0 +% tbl2;
                const q1 = off1 +% tbl2;
                const t0 = abi.read16(q0);
                const t1 = abi.read16(q1);
                abi.write16(q1, t0);
                abi.write16(q0, t1);
            }
        }
    }
    rt.recompReturn(lr);
}

pub fn sceneSetupSideBackdropAndVramAbi() callconv(.c) void {
    if (!abi.enter(0x08053E54)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;

    abi.write16(abi.read32(0x08053F14), @truncate(side));
    abi.write16(abi.read32(0x08053F18), abi.read16(abi.read32(0x08053F1C) +% (side << 1)));

    const side_tbl = abi.read32(0x08053F20);
    const side_off = side << 4;
    const unit_id = abi.read16(side_tbl +% side_off);
    const sub_id = abi.read16(side_tbl +% side_off +% 8);

    rt.r[0] = side;
    if (!abi.call(sceneSpawnSideCoBackdropAbi, 0x08053E8F)) return;

    const is_high = abi.read16(side_tbl +% side_off +% 4) > 1;
    const vram_off = ((side << 13) +% (if (is_high) @as(u32, 0x200) else @as(u32, 0x800))) & 0xFFFF;
    const p_anim_id = abi.read32(if (is_high) 0x08054020 else 0x08053F24);
    const p_proc_def = abi.read32(if (is_high) 0x08054024 else 0x08053F28);
    const p_unit_tbl = abi.read32(if (is_high) 0x08054028 else 0x08053F2C);
    const p_slot_out = abi.read32(if (is_high) 0x0805402C else 0x08053F30);
    const p_pal_idx = abi.read32(if (is_high) 0x08054030 else 0x08053F34);
    const p_pal_vram = abi.read32(if (is_high) 0x08054034 else 0x08053F38);
    const fastset_words: u32 = if (is_high) (0xA0 << 2) else (0x80 << 1);

    const slot_off = (side *% 5) << 1;
    const anim_val = abi.read16(p_anim_id +% slot_off +% 4);
    const frame_arg = (anim_val *% 7) & 0xFF;
    const unit_off = unit_id *% 12;

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], frame_arg);
    rt.r[0] = p_proc_def;
    rt.r[1] = 0x1;
    rt.r[2] = abi.read32(p_unit_tbl +% unit_off +% 8);
    rt.r[3] = abi.read32(p_unit_tbl +% unit_off +% 4);
    const ok1 = if (is_high)
        abi.call(proc.procAnimSlotSpawnAbi, 0x08053F8B)
    else
        abi.call(proc.procAnimSlotSpawnAbi, 0x08053EE7);
    rt.r[13] +%= 0x4;
    if (!ok1) return;

    const spawned1: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
    abi.write16(p_slot_out +% slot_off +% 4, @truncate(@as(u32, @bitCast(spawned1))));

    const pal_idx = abi.read8(p_pal_idx +% sub_id);
    rt.r[0] = abi.read32(p_unit_tbl +% (pal_idx *% 12));
    rt.r[1] = vram_off +% p_pal_vram;
    rt.r[2] = fastset_words;
    const ok2 = if (is_high)
        abi.call(bios.cpuFastSetAbi, 0x08053FB7)
    else
        abi.call(bios.cpuFastSetAbi, 0x08053F13);
    if (!ok2) return;

    const unit_slot_off = (side << 2) +% side +% unit_id;
    const gfx_src = abi.read32(abi.read32(0x08054038) +% (unit_slot_off << 2));
    const gfx_dst = abi.read32(abi.read32(0x0805403C) +% (side << 2));
    rt.r[0] = gfx_src;
    rt.r[1] = gfx_dst;
    if (!dma.copyVramCheckedCall(0x08053FCF)) return;

    const pair_off = ((side << 2) +% side) << 1;
    const anim_val2 = abi.read16(abi.read32(0x08054020) +% pair_off +% 6);
    const frame_arg2 = (anim_val2 *% 7) & 0xFF;

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], frame_arg2);
    rt.r[0] = abi.read32(0x08054040);
    rt.r[1] = 0x1;
    rt.r[2] = abi.read32(p_unit_tbl +% (unit_slot_off << 2) +% 8);
    rt.r[3] = abi.read32(p_unit_tbl +% (unit_slot_off << 2) +% 4);
    const ok3 = abi.call(proc.procAnimSlotSpawnAbi, 0x08054001);
    rt.r[13] +%= 0x4;
    if (!ok3) return;

    const spawned2: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
    abi.write16(abi.read32(0x0805402C) +% pair_off +% 6, @truncate(@as(u32, @bitCast(spawned2))));
    rt.recompReturn(lr);
}

pub fn sceneTickTerrainBackdropStepAbi() callconv(.c) void {
    if (!abi.enter(0x08056C3C)) return;
    const lr = rt.r[14];
    const side_tbl = abi.read32(0x08056D88);
    const slot_ptr = abi.read32(0x08056D8C);
    const slot_idx: i32 = @as(i16, @bitCast(abi.read16(slot_ptr)));
    const side_off: u32 = @bitCast(slot_idx *% 96);
    const anim_id = abi.read16(side_tbl +% side_off +% 0x30);
    const sub_idx = abi.read16(side_tbl +% side_off +% 0x34);

    if (!abi.call(sprite_anim.animConsumeProcSlotStateAbi, 0x08056C6F)) return;
    const state_val = rt.r[0] & 0xFFFF;

    rt.r[13] -%= 0xC;
    const sp = rt.r[13];
    const x_ptr = abi.read32(abi.read32(0x08056D90) +% (anim_id << 2));
    const y_ptr = abi.read32(abi.read32(0x08056D94) +% (anim_id << 2));
    abi.write32(sp +% 0x4, x_ptr);
    abi.write32(sp +% 0x8, y_ptr);
    rt.r[0] = anim_id;
    rt.r[1] = sub_idx;
    if (!abi.call(scene_hud.sceneClearBattleWindowTileRowAbi, 0x08056C8F)) {
        rt.r[13] +%= 0xC;
        return;
    }

    const slot_idx2: i32 = @as(i16, @bitCast(abi.read16(slot_ptr)));
    rt.r[0] = anim_id;
    rt.r[1] = sub_idx;
    rt.r[2] = @bitCast(slot_idx2);
    if (!abi.call(scene_anim.sceneSyncSideOamPositionAbi, 0x08056C9D)) {
        rt.r[13] +%= 0xC;
        return;
    }
    const sync_val = rt.r[0] & 0xFFFF;

    if (state_val == 0x1B or state_val == 0x1C) {
        const bgm_tbl = abi.read32(0x08056D98);
        const unit_entry = abi.read32(0x08056D9C) +% ((anim_id *% 5) << 3);
        const bit0 = abi.read8(unit_entry +% 0x1A) & 1;
        const side_hdr = abi.read32(0x08056DA0) +% (anim_id << 4);
        const unit_kind = abi.read16(side_hdr +% 2);
        if (state_val == 0x1B) {
            const bgm_addr = bgm_tbl +% 0x10 +% (unit_kind *% 24) +% (bit0 << 1);
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(bgm_addr)))));
            if (!abi.call(sound.playBgmOrSpawnWait, 0x08056CDB)) {
                rt.r[13] +%= 0xC;
                return;
            }
            abi.write8(unit_entry +% 0x1A, abi.read8(unit_entry +% 0x1A) +% 1);
        } else {
            const mode_off = (abi.read16(side_hdr +% 4) -% 1) << 2;
            const bgm_addr = bgm_tbl +% 0xC +% (unit_kind *% 24) +% mode_off +% (bit0 << 1);
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(bgm_addr)))));
            if (!call643CF(sound.playBgmOrSpawnWait, 0x08056D21)) {
                rt.r[13] +%= 0xC;
                return;
            }
            abi.write8(unit_entry +% 0x1A, abi.read8(unit_entry +% 0x1A) +% 1);
        }
    }

    const pos_addr = abi.read32(0x08056DA4) +% (sub_idx *% 36) +% (anim_id *% 0xB4);
    const delta_addr = abi.read32(0x08056DA8) +% (sync_val << 1) +% (anim_id *% 12);
    const new_x = (abi.read16(pos_addr +% 0x8) +% abi.read16(delta_addr)) & 0xFFFF;
    abi.write16(pos_addr +% 0x8, @truncate(new_x));
    const slot_idx3: i32 = @as(i16, @bitCast(abi.read16(slot_ptr)));
    const dx: i32 = @as(i16, @bitCast(new_x)) - @as(i16, @bitCast(abi.read16(x_ptr)));
    const dy: i32 = @as(i16, @bitCast(abi.read16(pos_addr +% 0xA))) - @as(i16, @bitCast(abi.read16(y_ptr)));

    rt.r[0] = @bitCast(slot_idx3);
    rt.r[1] = @bitCast(dx);
    rt.r[2] = @bitCast(dy);
    const ok = call643CF(sprite_anim.animSetProcSlotPosAbi, 0x08056D77);
    rt.r[13] +%= 0xC;
    if (!ok) return;
    rt.recompReturn(lr);
}

pub fn sceneUploadTerrainBadgeTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08056DAC)) return;
    const lr = rt.r[14];
    const arg0_u16 = rt.r[0] & 0xFFFF;
    const arg0_s32: i32 = @as(i16, @truncate(@as(i32, @bitCast(arg0_u16))));
    const arg1_ptr = rt.r[1];

    rt.r[13] -%= 0x10;
    const sp = rt.r[13];
    rt.r[0] = @bitCast(arg0_s32);
    rt.r[1] = sp;
    if (!abi.call(sprite_anim.animReadVecPairAbi, 0x08056DCD)) {
        rt.r[13] +%= 0x10;
        return;
    }

    const r9 = @as(u32, abi.read16(sp +% 0x4)) << 22;
    const vec_x = r9 >> 22;
    const r12 = abi.read16(arg1_ptr +% 0x4);
    const idx = (r12 -% vec_x) & abi.read32(0x08056EC0);
    const idx_off = idx << 1;
    const lut_entry = abi.read16(abi.read32(0x08056EC4) +% idx_off);
    if (lut_entry == abi.read32(0x08056EC8)) {
        rt.r[13] +%= 0x10;
        rt.recompReturn(lr);
        return;
    }

    const side_base = abi.read32(0x08056ECC);
    const side_off: u32 = @bitCast(arg0_s32 *% 96);
    const anim_id = abi.read16(side_base +% side_off +% 0x30);
    const sub_idx = abi.read16(side_base +% side_off +% 0x34);
    abi.write16(arg1_ptr +% 0x4, @truncate((r9 >> 22) +% ((r12 & 0xFC00) +% lut_entry)));

    const badge_tbl = abi.read32(0x08056ED0);
    const tile_tbl = abi.read32(0x08056ED4);
    const desc_val: i32 = @as(i16, @bitCast(abi.read16(badge_tbl +% (sub_idx *% 36) +% (anim_id *% 0xB4) +% 0x18)));

    if (lut_entry == 0) {
        const slot_ptr = side_base +% side_off +% 0x28;
        if (abi.read32(slot_ptr) != idx and arg0_s32 == desc_val) {
            abi.write32(slot_ptr, idx);
            rt.r[0] = anim_id;
            rt.r[1] = sub_idx;
            rt.r[2] = abi.read16(tile_tbl +% idx_off);
            if (!call643CF(unit.overlay.unitUploadFullCardTilesetAbi, 0x08056E67)) {
                rt.r[13] +%= 0x10;
                return;
            }
        }
    }

    if (lut_entry == 0x28) {
        const slot_ptr = side_base +% @as(u32, @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(arg0_u16))))) *% 96)) +% 0x2C;
        if (abi.read32(slot_ptr) != idx and arg0_s32 == desc_val) {
            abi.write32(slot_ptr, idx);
            rt.r[0] = anim_id;
            rt.r[1] = sub_idx;
            rt.r[2] = abi.read16(tile_tbl +% idx_off);
            if (!call643CF(unit.overlay.unitUploadBadgeCardTilesetAbi, 0x08056EB1)) {
                rt.r[13] +%= 0x10;
                return;
            }
        }
    }

    rt.r[13] +%= 0x10;
    rt.recompReturn(lr);
}

pub fn sceneUploadTerrainBackdropLayersAbi() callconv(.c) void {
    if (!abi.enter(0x0805BB2C)) return;
    const lr = rt.r[14];
    const active = abi.read16(abi.read32(0x0805BD28));
    const other = active ^ 1;

    var arr4: [2]u16 = undefined;
    var arr8: [2]u16 = undefined;
    var arrC: [2]u16 = undefined;
    var arr10: [2]u16 = undefined;
    var arr14: [2]u16 = undefined;

    const side_tbl = abi.read32(0x0805BD2C);
    const terrain_tbl = abi.read32(0x0805BD30);
    const tbl_bd34 = abi.read32(0x0805BD34);
    const tbl_bd38 = abi.read32(0x0805BD38);

    var i: u32 = 0;
    while (i <= 1) : (i += 1) {
        const s_off = i << 4;
        arr8[i] = abi.read16(side_tbl +% s_off +% 4);
        arr14[i] = abi.read16(side_tbl +% s_off);
        const tid = abi.read16(tbl_bd38 +% s_off);
        arr4[i] = abi.read16(terrain_tbl +% (tid *% 20));
        arr10[i] = abi.read16(tbl_bd34 +% (i *% 0x6C) +% 0x30);
        arrC[i] = abi.read16(terrain_tbl +% 0xA +% (arr4[i] << 1) +% (tid *% 20));
    }

    rt.r[0] = abi.read32(0x0805BD40);
    rt.r[1] = abi.read32(0x0805BD3C);
    rt.r[2] = 0x10;
    if (!abi.call(bios.cpuFastSetAbi, 0x0805BBD7)) return;

    rt.r[0] = arr4[active];
    rt.r[1] = arr8[active];
    rt.r[2] = arrC[active];
    rt.r[3] = arr10[other];
    if (!abi.call(sceneFastSetTerrainPaletteAbi, 0x0805BC0D)) return;

    rt.r[0] = arr4[active];
    rt.r[1] = rt.r[0] & 0xFFFF;
    if (!abi.call(sceneFastSetSkyBackdropDAbi, 0x0805BC19)) return;

    rt.r[0] = active;
    rt.r[1] = arr4[active];
    rt.r[2] = arr8[active];
    rt.r[3] = rt.r[0] & 0xFFFF;
    if (!abi.call(sceneFastSetSkyBackdropAAbi, 0x0805BC29)) return;

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], rt.r[0] & 0xFFFF);
    rt.r[0] = active;
    rt.r[1] = arr4[active];
    rt.r[2] = arr14[active];
    rt.r[3] = arr8[active];
    const ok_b1 = abi.call(sceneFastSetSkyBackdropBAbi, 0x0805BC3F);
    rt.r[13] +%= 0x4;
    if (!ok_b1) return;

    rt.r[0] = active;
    rt.r[1] = arr4[active];
    rt.r[2] = arr8[active];
    rt.r[3] = rt.r[0] & 0xFFFF;
    if (!abi.call(sceneFastSetSkyBackdropCAbi, 0x0805BC4F)) return;
    var tile_cursor = rt.r[0] & 0xFFFF;

    const tbl_bd44 = abi.read32(0x0805BD44);
    abi.write16(tbl_bd44 +% (other *% 40), abi.read16(tbl_bd44 +% (active *% 40)));
    const tbl_bd48 = abi.read32(0x0805BD48);
    abi.write16(tbl_bd48 +% (other *% 144), abi.read16(tbl_bd48 +% (active *% 144)));
    const tbl_bd4c = abi.read32(0x0805BD4C);
    abi.write16(tbl_bd4c +% (other *% 0x58), abi.read16(tbl_bd4c +% (active *% 0x58)));

    if (arrC[active] != 2 and (arr4[0] != arr4[1] or arrC[0] != arrC[1])) {
        rt.r[0] = other;
        rt.r[1] = arr4[other];
        rt.r[2] = arr8[other];
        rt.r[3] = tile_cursor;
        if (!abi.call(sceneFastSetSkyBackdropAAbi, 0x0805BCCF)) return;
        tile_cursor = rt.r[0] & 0xFFFF;

        rt.r[13] -%= 0x4;
        abi.write32(rt.r[13], tile_cursor);
        rt.r[0] = other;
        rt.r[1] = arr4[other];
        rt.r[2] = arr14[other];
        rt.r[3] = arr8[other];
        const ok_b2 = abi.call(sceneFastSetSkyBackdropBAbi, 0x0805BCE7);
        rt.r[13] +%= 0x4;
        if (!ok_b2) return;
        tile_cursor = rt.r[0] & 0xFFFF;

        rt.r[0] = other;
        rt.r[1] = arr4[other];
        rt.r[2] = arr8[other];
        rt.r[3] = tile_cursor;
        if (!abi.call(sceneFastSetSkyBackdropCAbi, 0x0805BCF7)) return;
    }

    rt.r[0] = 0;
    rt.r[1] = arr4[0];
    rt.r[2] = arr8[0];
    rt.r[3] = 0;
    if (!abi.call(sceneCopyTerrainLayerSetAbi, 0x0805BD07)) return;

    rt.r[3] = rt.r[0] & 0xFFFF;
    rt.r[0] = 1;
    rt.r[1] = arr4[1];
    rt.r[2] = arr8[1];
    if (!abi.call(sceneCopyTerrainLayerSetAbi, 0x0805BD19)) return;
    rt.recompReturn(lr);
}

pub fn sceneFastSetTerrainPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x0805BF1C)) return;
    const lr = rt.r[14];
    const arg2 = rt.r[2] & 0xFFFF;
    const arg3 = rt.r[3] & 0xFFFF;
    const side = abi.read16(abi.read32(0x0805C028));
    const other = side ^ 1;
    const base_c = abi.read32(0x0805C02C);
    const sp: [2]u16 = .{
        abi.read16(base_c +% 0x30),
        abi.read16(base_c +% 0x9C),
    };
    const pal_tbl = abi.read32(0x0805C030);
    const r5 = base_c +% 0x3A;
    const row_side = side *% 0x6C;
    const row_other = other *% 0x6C;

    var i: u32 = 0;
    while (i <= 4) : (i += 1) {
        abi.write16(r5 +% row_side +% (i << 1), 0x200);
        abi.write16(r5 +% row_other +% (i << 1), 0x200);
    }

    const r1_off = @as(u32, sp[other]) *% 28;
    const size0 = abi.read16(r1_off +% pal_tbl);
    if (size0 != 0) {
        rt.r[0] = abi.read32(r1_off +% pal_tbl +% 8);
        rt.r[1] = abi.read32(0x0805C034);
        rt.r[2] = size0 >> 2;
        if (!abi.call(bios.cpuFastSetAbi, 0x0805BFB7)) return;
    }

    var res = (size0 >> 5) +% 0x200;
    if (arg2 == 2) {
        const r8_off = (size0 +% 0x4000) & 0xFFFF;
        res = r8_off >> 5;
        const r3_off = arg3 *% 28;
        const size1 = abi.read16(r3_off +% pal_tbl);
        if (size1 != 0) {
            rt.r[0] = abi.read32(r3_off +% pal_tbl +% 8);
            rt.r[1] = abi.read32(0x0805C038) +% r8_off;
            rt.r[2] = size1 >> 2;
            if (!call643CF(bios.cpuFastSetAbi, 0x0805BFF5)) return;
        }
        const size1_blocks = size1 >> 5;
        const tbl_c03c = abi.read32(0x0805C03C) +% 0xA;
        var row: u32 = 0;
        while (row <= 1) : (row += 1) {
            var col: u32 = 0;
            while (col <= 4) : (col += 1) {
                const cell = tbl_c03c +% (row *% 0x6C) +% (col << 1);
                const val: u16 = if (abi.read16(cell) == 2) 0x200 else @truncate(res);
                abi.write16(cell, val);
            }
        }
        res = (res +% size1_blocks) & 0xFFFF;
    } else if (sp[side] != sp[other]) {
        const r12_off = (size0 +% 0x4000) & 0xFFFF;
        const r1_off2 = @as(u32, sp[side]) *% 28;
        const size2 = abi.read16(r1_off2 +% pal_tbl);
        if (size2 != 0) {
            rt.r[0] = abi.read32(r1_off2 +% pal_tbl +% 8);
            rt.r[1] = abi.read32(0x0805C0D4) +% r12_off;
            rt.r[2] = size2 >> 2;
            if (!call643CF(bios.cpuFastSetAbi, 0x0805C097)) return;
        }
        const dst = abi.read32(0x0805C0D8) +% row_side;
        var col: u32 = 0;
        while (col <= 4) : (col += 1) {
            abi.write16(dst +% (col << 1), @truncate(res));
        }
        res = ((r12_off >> 5) +% (size2 >> 5)) & 0xFFFF;
    }

    rt.r[0] = res;
    rt.recompReturn(lr);
}

pub fn sceneBuildGroundTileStripAbi() callconv(.c) void {
    if (!abi.enter(0x0805C548)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    var counts: [2]u16 = .{ 0, 0 };
    const ptr_c5a0 = abi.read32(0x0805C5A0);
    const active = abi.read16(ptr_c5a0);
    const tbl_c5a4 = abi.read32(0x0805C5A4);
    const tbl_c5a8 = abi.read32(0x0805C5A8);

    var side: u32 = 0;
    while (side <= 1) : (side += 1) {
        const side_off = side *% 0xB4;
        const cond_ptr = (side << 4) +% tbl_c5a8;
        var j: u32 = 0;
        while (j <= 4) : (j += 1) {
            const cell = (j *% 36) +% side_off +% tbl_c5a4;
            const flag = if (active == side) abi.read8(cell) else abi.read8(cell +% 1);
            if (flag != 0 and abi.read16(cond_ptr) != 0) {
                counts[side] +%= 1;
            }
        }
    }

    const active_now = abi.read16(ptr_c5a0);
    if (arg0 == 2 and active_now == 0) counts[1] = 0;
    if (arg1 == 2 and active_now == 1) counts[0] = 0;
    if (arg0 == 2 and active_now == 1) counts[0] = 0;
    if (arg1 == 2 and active_now == 0) counts[1] = 0;

    rt.r[0] = 0;
    rt.r[1] = counts[0];
    if (!call643CF(sceneWriteGroundTilePatternAbi, 0x0805C631)) return;

    rt.r[0] = 1;
    rt.r[1] = counts[1];
    if (!call643CF(sceneWriteGroundTilePatternAbi, 0x0805C63B)) return;
    rt.recompReturn(lr);
}

pub fn sceneWriteGroundTilePatternAbi() callconv(.c) void {
    if (!abi.enter(0x0805C64C)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const count = rt.r[1] & 0xFFFF;
    if (count == 0) {
        rt.recompReturn(lr);
        return;
    }

    const terrain_tbl = abi.read32(0x0805C6EC);
    const side_tbl = abi.read32(0x0805C6F0);
    const tid = abi.read16(side_tbl +% (side << 4) +% 2);
    const kind = abi.read16(terrain_tbl +% (tid *% 20) +% 4);

    var out_count: u32 = 0;
    if (kind == 1) {
        const tbl_f4 = abi.read32(0x0805C6F4);
        const r9 = side *% 0xB4;
        const r8 = (side *% 5) << 3;
        const r10 = abi.read32(0x0805C6F8);
        const tbl_fc = abi.read32(0x0805C6FC);
        const tbl_700 = abi.read32(0x0805C700);
        const sp0 = tbl_fc +% (side << 1);
        const side_x5 = side *% 5;
        var j: u32 = 0;
        while (out_count != count) {
            const slot = abi.read16(((side_x5 +% j) << 2) +% tbl_700);
            if (abi.read8((slot *% 36) +% r9 +% tbl_f4) != 0) {
                abi.write16((out_count << 1) +% r8 +% r10, abi.read16(sp0));
                out_count = (out_count +% 1) & 0xFFFF;
            }
            j = (j +% 1) & 0xFFFF;
            if (j == 5) {
                j = count;
                if (j == count) break;
            }
        }
    } else {
        const r8 = side *% 5;
        const r10 = abi.read32(0x0805C748);
        const r12 = side *% 0xB4;
        const r9 = abi.read32(0x0805C74C);
        const sp0 = r8 << 3;
        const tbl_750 = abi.read32(0x0805C750);
        const active = abi.read16(abi.read32(0x0805C754));
        var j: u32 = 0;
        while (out_count != count) {
            const val = abi.read16(((r8 +% j) << 2) +% tbl_750);
            const cell = (val *% 36) +% r12 +% r10;
            const flag = if (side == active) abi.read8(cell) else abi.read8(cell +% 1);
            if (flag != 0) {
                abi.write16((out_count << 1) +% sp0 +% r9, @truncate(val));
                out_count = (out_count +% 1) & 0xFFFF;
            }
            j = (j +% 1) & 0xFFFF;
            if (j == 5) {
                j = count;
                if (j == count) break;
            }
        }
    }

    if (out_count != 0) {
        const tbl_814 = abi.read32(0x0805C814);
        const tbl_818 = abi.read32(0x0805C818);
        const tbl_81c = abi.read32(0x0805C81C);
        const base_idx = abi.read16(tbl_814);
        const r8 = abi.read32((abi.read16((base_idx << 1) +% tbl_818) << 2) +% tbl_81c);
        const sp0 = (side *% 5) << 3;
        const tbl_820 = abi.read32(0x0805C820);
        const tbl_824 = abi.read32(0x0805C824);
        const tbl_828 = abi.read32(0x0805C828);
        const p3 = (side << 1) +% tbl_818;

        var idx: u32 = 0;
        while (idx < count) : (idx += 1) {
            const slot_off = abi.read16(((base_idx +% (side << 1)) << 1) +% tbl_824);
            const v1 = abi.read16((((slot_off *% 5) +% idx) << 1) +% r8);
            const v0 = abi.read16((abi.read16(p3) *% 10) +% tbl_828);
            abi.write16((idx << 1) +% sp0 +% tbl_820, @truncate(v1 +% v0));
        }
    }
    rt.recompReturn(lr);
}

pub fn sceneBuildMidgroundTileStripAbi() callconv(.c) void {
    if (!abi.enter(0x0805C82C)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    var counts: [2]u16 = .{ 0, 0 };
    const tbl_fc = abi.read32(0x0805C8FC);
    const tbl_900 = abi.read32(0x0805C900);
    const tbl_900_prev = tbl_900 -% 0x28;

    var i: u32 = 0;
    while (i <= 4) : (i += 1) {
        const off = i << 1;
        if (abi.read16(off +% tbl_900_prev) != 0xFF) counts[0] +%= 1;
        if (abi.read16(off +% tbl_900) != 0xFF) counts[1] +%= 1;
    }

    const active = abi.read16(abi.read32(0x0805C904));
    if (arg0 == 2 and active == 0) counts[1] = 0;
    if (arg1 == 2 and active == 1) counts[0] = 0;
    if (arg0 == 2 and active == 1) counts[0] = 0;
    if (arg1 == 2 and active == 0) counts[1] = 0;

    const v2 = abi.read16(tbl_fc +% 0x2);
    if (v2 == 9 or v2 == 0x14) counts[0] = 0;
    const v12 = abi.read16(tbl_fc +% 0x12);
    if (v12 == 9 or v12 == 0x14) counts[1] = 0;

    rt.r[0] = counts[0];
    rt.r[1] = 1;
    if (!call643CF(sceneWriteMidgroundTilePatternAbi, 0x0805C8EB)) return;

    rt.r[0] = counts[1];
    rt.r[1] = 0;
    if (!call643CF(sceneWriteMidgroundTilePatternAbi, 0x0805C8F5)) return;
    rt.recompReturn(lr);
}

fn fgBackdropFinish(sp: u32, sp_4: u32, sp_8: u32, sp_c: u32, sp_10: u32, sp_18: u32, sp_1c: u32) bool {
    const tbl_e24 = abi.read32(0x0805CE24);
    const tbl_e28 = abi.read32(0x0805CE28);
    const tbl_e2c = abi.read32(0x0805CE2C);

    var side: u32 = 0;
    while (side <= 1) : (side += 1) {
        const row_off = side *% 0x6C;
        const val = abi.read16(sp_4 +% (side << 1));
        const val_x28 = (val *% 7) << 2;
        const side_x4 = side << 2;
        var k: u32 = 0;
        var off = row_off;
        while (k <= 4) : (k += 1) {
            abi.write32(off +% tbl_e24 +% 0x44, abi.read32(side_x4 +% val_x28 +% tbl_e28 +% 0xC));
            abi.write32(off +% tbl_e24 +% 0x58, abi.read32(side_x4 +% val_x28 +% tbl_e2c));
            off +%= 4;
        }
    }

    var flag: u32 = 0;
    const p5 = sp_10 +% sp_1c;
    if (abi.read16(p5) == 2) {
        flag = 1;
        abi.write16(sp_8 +% sp_1c, 0);
        const r1 = sp_18 ^ 1;
        const r2 = abi.read16(sp_8 +% (r1 << 1));
        const r3 = abi.read16(sp_4 +% sp_1c);
        abi.write32(sp, r3);
        rt.r[0] = abi.read16(sp_c +% sp_1c);
        rt.r[1] = r1;
        rt.r[2] = r2;
        rt.r[3] = 2;
        if (!call643CF(sceneEmitForegroundTileSpanAbi, 0x0805CDB3)) return false;
    }

    if (flag == 0) {
        rt.r[0] = 0;
        rt.r[1] = abi.read16(sp_c);
        rt.r[2] = abi.read16(sp_8 +% 2);
        rt.r[3] = abi.read16(sp_4 +% 2);
        if (!call643CF(sceneEmitForegroundColumnsAbi, 0x0805CDCB)) return false;

        rt.r[0] = 1;
        rt.r[1] = abi.read16(sp_c +% 2);
        rt.r[2] = abi.read16(sp_8);
        rt.r[3] = abi.read16(sp_4);
        if (!call643CF(sceneEmitForegroundColumnsAbi, 0x0805CDDB)) return false;
    }

    if (abi.read16(p5) == 2) {
        abi.write16(sp_8 +% sp_1c, 0);
    }
    const other_off = (sp_18 ^ 1) << 1;
    if (abi.read16(sp_10 +% other_off) == 2) {
        abi.write16(sp_8 +% sp_1c, 0);
    }
    return true;
}

pub fn sceneDrawForegroundBackdropAAbi() callconv(.c) void {
    if (!abi.enter(0x0805CC24)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;

    rt.r[13] -%= 0x38;
    const sp = rt.r[13];
    const sp_4 = sp +% 0x4;
    const sp_8 = sp +% 0x8;
    const sp_c = sp +% 0xC;
    const sp_10 = sp +% 0x10;
    abi.write16(sp_10, @truncate(arg0));
    abi.write16(sp_10 +% 2, @truncate(arg1));
    const sp_18: u32 = abi.read16(abi.read32(0x0805CE14));
    const sp_1c: u32 = sp_18 << 1;

    var idx: u32 = 0;
    while (idx <= 1) : (idx += 1) {
        abi.write16(sp_8 +% (idx << 1), 0);
        abi.write16(sp_c +% (idx << 1), 0);
    }

    rt.r[0] = 0;
    if (!abi.call(scenePrepForegroundStripParamsAbi, 0x0805CC6B)) {
        rt.r[13] +%= 0x38;
        return;
    }
    abi.write16(sp_4 +% 2, @truncate(rt.r[0]));

    rt.r[0] = 1;
    if (!abi.call(scenePrepForegroundStripParamsAbi, 0x0805CC75)) {
        rt.r[13] +%= 0x38;
        return;
    }
    abi.write16(sp_4, @truncate(rt.r[0]));

    const tbl_e18 = abi.read32(0x0805CE18);
    const tbl_e1c = abi.read32(0x0805CE1C);
    const tbl_e20 = abi.read32(0x0805CE20);

    var side: u32 = 0;
    while (side <= 1) : (side += 1) {
        const p_arr8 = sp_8 +% (side << 1);
        const p_arrC = sp_c +% (side << 1);
        const val_4 = abi.read16(sp_4 +% (side << 1));
        const row_off = side *% 0x6C;
        var unit_ptr = (side *% 0xB4) +% tbl_e18;
        var slot_ptr = (side *% 40) +% tbl_e1c;
        var j: u32 = 0;
        while (j <= 4) : (j += 1) {
            if (abi.read8(unit_ptr) != 0 and abi.read8(unit_ptr +% 1) == 0) {
                abi.write16(p_arr8, abi.read16(p_arr8) +% 1);
            }
            if (abi.read16(slot_ptr) != 0xFF) {
                abi.write16(p_arrC, abi.read16(p_arrC) +% 1);
            }
            abi.write16((j << 1) +% row_off +% tbl_e20, val_4);
            unit_ptr +%= 0x24;
            slot_ptr +%= 2;
        }
    }

    const ok = fgBackdropFinish(sp, sp_4, sp_8, sp_c, sp_10, sp_18, sp_1c);
    rt.r[13] +%= 0x38;
    if (!ok) return;
    rt.recompReturn(lr);
}

pub fn sceneDrawForegroundBackdropBAbi() callconv(.c) void {
    if (!abi.enter(0x0805CCD6)) return;
    const sp = rt.r[13];
    const r1 = rt.r[1];
    var r2 = rt.r[2];
    var r3 = rt.r[3];
    var r4 = rt.r[4];
    var r5 = rt.r[5];
    var r6 = rt.r[6];
    const r7_in = rt.r[7];
    var r8 = rt.r[8];
    var r9 = rt.r[9];
    var r10 = rt.r[10];
    var r12 = rt.r[12];
    const tbl_e18 = abi.read32(0x0805CE18);
    const tbl_e1c = abi.read32(0x0805CE1C);
    const tbl_e20 = abi.read32(0x0805CE20);

    // Complete remaining iteration from mid-loop entry
    abi.write16(r1 +% r12 +% tbl_e20, abi.read16(r9));
    r2 +%= 0x24;
    r3 +%= 2;
    r6 +%= 1;

    while (true) {
        while (@as(i32, @bitCast(r6)) <= 4) : ({
            r2 +%= 0x24;
            r3 +%= 2;
            r6 +%= 1;
        }) {
            if (abi.read8(r2) != 0 and abi.read8(r2 +% 1) == 0) {
                const p34 = abi.read32(sp +% 0x34);
                abi.write16(p34, abi.read16(p34) +% 1);
            }
            const b1 = r6 << 1;
            if (abi.read16(r3) != 0xFF) {
                abi.write16(r5, abi.read16(r5) +% 1);
            }
            abi.write16(b1 +% r12 +% tbl_e20, abi.read16(r9));
        }

        const sp28 = abi.read32(sp +% 0x28) +% 0x28;
        abi.write32(sp +% 0x28, sp28);
        const sp2c = abi.read32(sp +% 0x2C) +% 2;
        abi.write32(sp +% 0x2C, sp2c);
        r10 +%= 2;
        const sp30 = abi.read32(sp +% 0x30) +% 0x6C;
        abi.write32(sp +% 0x30, sp30);
        r8 +%= 2;
        r4 +%= 1;
        if (@as(i32, @bitCast(r4)) > 1) break;

        r6 = 0;
        abi.write32(sp +% 0x34, r10);
        r9 = sp2c;
        r2 = (r4 *% 0xB4) +% tbl_e18;
        r5 = r8;
        r12 = sp30;
        r3 = sp28 +% tbl_e1c;
    }

    _ = r7_in;
    const sp_4 = sp +% 0x4;
    const sp_8 = abi.read32(sp +% 0x20);
    const sp_c = abi.read32(sp +% 0x24);
    const sp_10 = sp +% 0x10;
    const sp_18 = abi.read32(sp +% 0x18);
    const sp_1c = abi.read32(sp +% 0x1C);
    const ok = fgBackdropFinish(sp, sp_4, sp_8, sp_c, sp_10, sp_18, sp_1c);
    rt.r[13] +%= 0x38;
    if (!ok) return;

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn sceneEmitForegroundColumnsAbi() callconv(.c) void {
    if (!abi.enter(0x0805CECC)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2] & 0xFFFF;
    const arg3 = rt.r[3] & 0xFFFF;
    const side_tbl = abi.read32(0x0805CF24);
    const side_off = arg0 << 4;

    if (abi.read16(side_tbl +% side_off +% 4) != 1) {
        rt.r[0] = arg1;
        rt.r[1] = arg0 ^ 1;
        rt.r[2] = arg2;
        if (!abi.call(sceneDrawOverlayColumnPassAAbi, 0x0805CF4B)) return;
        rt.recompReturn(lr);
        return;
    }

    const tid = abi.read16(side_tbl +% side_off +% 2);
    const kind = abi.read16(abi.read32(0x0805CF28) +% (tid *% 20) +% 6);
    if (kind == 4 or kind == 6 or kind == 1 or kind == 7) {
        rt.r[13] -%= 0x4;
        abi.write32(rt.r[13], arg3);
        rt.r[0] = arg1;
        rt.r[1] = arg0 ^ 1;
        rt.r[2] = arg2;
        rt.r[3] = 2;
        const ok = if (kind == 7)
            call643CF(sceneEmitForegroundTileSpanAbi, 0x0805CF23)
        else
            abi.call(sceneEmitForegroundTileSpanAbi, 0x0805CF23);
        rt.r[13] +%= 0x4;
        if (!ok) return;
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = arg1;
    rt.r[1] = arg0 ^ 1;
    rt.r[2] = arg2;
    if (!call643CF(sceneDrawOverlayColumnPassAAbi, 0x0805CF3B)) return;
    rt.recompReturn(lr);
}

pub fn sceneDrawOverlayColumnPassAAbi() callconv(.c) void {
    if (!abi.enter(0x0805D200)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const row = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2] & 0xFFFF;
    if (arg2 == 0) {
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = arg2;
    if (!abi.call(sceneSetColumnDrawBoundsBAbi, 0x0805D227)) return;
    const count = rt.r[0] & 0xFFFF;

    rt.r[0] = arg0;
    rt.r[1] = row;
    rt.r[2] = count;
    if (!abi.call(sceneSetColumnDrawBoundsAAbi, 0x0805D233)) return;

    const tbl_d344 = abi.read32(0x0805D344);
    const tbl_d348 = abi.read32(0x0805D348);
    const tbl_d34c = abi.read32(0x0805D34C);
    const r9 = abi.read32(tbl_d344 +% (abi.read16(tbl_d348 +% (abi.read16(tbl_d34c) << 1)) << 2));

    if (count != 0) {
        const sp8 = row *% 0x6C;
        const tbl_d350 = abi.read32(0x0805D350);
        const tbl_d354 = abi.read32(0x0805D354);
        const tbl_d358 = abi.read32(0x0805D358);
        const row_x2 = row << 1;
        const other_x2 = (row ^ 1) << 1;
        const p4 = tbl_d348 +% other_x2;
        const t1_base = abi.read16(tbl_d34c);
        const slot_off = abi.read16(((t1_base +% row_x2) << 1) +% tbl_d358);
        const v0 = abi.read16((abi.read16(p4) *% 10) +% tbl_d350);

        var idx: u32 = 0;
        while (idx < count) : (idx += 1) {
            const v1 = abi.read16((((slot_off *% 5) +% idx) << 1) +% r9);
            abi.write16((idx << 1) +% sp8 +% tbl_d354, @truncate(v1 +% v0));
        }

        const r10 = (row *% 9) << 4;
        const tbl_d35c = abi.read32(0x0805D35C);
        const tbl_d360 = abi.read32(0x0805D360);
        const tbl_d364 = abi.read32(0x0805D364);
        const tbl_d368 = abi.read32(0x0805D368) +% 6;
        const p3 = other_x2 +% tbl_d348;

        idx = 0;
        while (idx < count) : (idx += 1) {
            const off0 = (idx << 1) +% sp8;
            const p6 = off0 +% tbl_d35c;
            const p5 = off0 +% tbl_d354;
            var j: u32 = 0;
            while (j <= 4) : (j += 1) {
                const off2 = (j << 1) +% r10;
                if (abi.read16(p6) == abi.read16(off2 +% tbl_d360)) {
                    const v2 = abi.read16(off2 +% tbl_d364);
                    const u0_val = abi.read16((abi.read16(p3) *% 10) +% tbl_d368);
                    const u1_val = abi.read16((abi.read16(p3) *% 10) +% tbl_d350);
                    abi.write16(p5, @truncate(u1_val +% (v2 -% u0_val)));
                }
            }
        }
    }

    rt.r[0] = row;
    if (!call643CF(sceneWriteColumnTileEntryAbi, 0x0805D335)) return;
    rt.recompReturn(lr);
}

pub fn sceneDrawOverlayColumnPassBAbi() callconv(.c) void {
    if (!abi.enter(0x0805D2A6)) return;
    var r3 = rt.r[3];
    const r4 = rt.r[4];
    const r5 = rt.r[5];
    const r7 = rt.r[7];
    const r8 = rt.r[8];
    const r9 = rt.r[9];
    var r10 = rt.r[10];
    const r12 = rt.r[12];
    const sp8 = abi.read32(rt.r[13] +% 0x8);
    const tbl_d354 = abi.read32(0x0805D354);
    const tbl_d358 = abi.read32(0x0805D358);

    if (!rt.CPU_C) {
        while (true) {
            const dst = (r3 << 1) +% sp8 +% tbl_d354;
            const t1 = abi.read16(r10) +% r5;
            const base = abi.read16((t1 << 1) +% tbl_d358);
            const v1 = abi.read16((((base *% 5) +% r3) << 1) +% r9);
            const v0 = abi.read16((abi.read16(r4) *% 10) +% r12);
            abi.write16(dst, @truncate(v1 +% v0));
            r3 = (r3 +% 1) & 0xFFFF;
            if (r3 >= r7) break;
        }
    }

    if (r7 != 0) {
        const sp0 = r8 *% 0x6C;
        r10 = (r8 *% 9) << 4;
        const sp4 = (r8 ^ 1) << 1;
        const tbl_d35c = abi.read32(0x0805D35C);
        const tbl_d348 = abi.read32(0x0805D348);
        const tbl_d350 = abi.read32(0x0805D350);
        const tbl_d360 = abi.read32(0x0805D360);
        const tbl_d364 = abi.read32(0x0805D364);
        const tbl_d368 = abi.read32(0x0805D368) +% 6;
        const p3 = sp4 +% tbl_d348;

        var idx: u32 = 0;
        while (idx < r7) : (idx += 1) {
            const off0 = (idx << 1) +% sp0;
            const p6 = off0 +% tbl_d35c;
            const p5 = off0 +% tbl_d354;
            var j: u32 = 0;
            while (j <= 4) : (j += 1) {
                const off2 = (j << 1) +% r10;
                if (abi.read16(p6) == abi.read16(off2 +% tbl_d360)) {
                    const v2 = abi.read16(off2 +% tbl_d364);
                    const v0 = abi.read16((abi.read16(p3) *% 10) +% tbl_d368);
                    const v1 = abi.read16((abi.read16(p3) *% 10) +% tbl_d350);
                    abi.write16(p5, @truncate(v1 +% (v2 -% v0)));
                }
            }
        }
    }

    rt.r[0] = r8;
    const ok = call643CF(sceneWriteColumnTileEntryAbi, 0x0805D335);
    rt.r[13] +%= 0xC;
    if (!ok) return;

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn divStepA43CF(val: u16, comptime ret_addr: u32) ?u16 {
    if (val == 0) return 0;
    rt.r[0] = val -% 1;
    rt.r[1] = 0xA;
    if (!call643CF(bios.divAbi, ret_addr)) return null;
    return @truncate(rt.r[0] +% 1);
}

pub fn sceneBuildTerrainHorizonBgAbi() callconv(.c) void {
    if (!abi.enter(0x0805C284)) return;
    const lr = rt.r[14];
    const p_bc = abi.read32(0x0805C2BC);
    const v6 = abi.read16(p_bc +% 0x6);
    const v16 = abi.read16(p_bc +% 0x16);
    abi.write16(p_bc +% 0x6, v6 & 0x1F);
    abi.write16(p_bc +% 0x16, v16 & 0x1F);

    const p_c0 = abi.read32(0x0805C2C0);
    const hi0: u32 = (v6 & 0xE0) >> 5;
    const val0: u8 = if (hi0 == 0) 0 else abi.read8(abi.read32(abi.read32(0x0805C2C4)) +% (hi0 *% 0x68) +% 0x1A);
    abi.write16(p_c0, val0);

    const hi1: u32 = (v16 & 0xE0) >> 5;
    const val1: u8 = if (hi1 == 0) 0 else abi.read8(abi.read32(abi.read32(0x0805C2E8)) +% (hi1 *% 0x68) +% 0x1A);
    abi.write16(p_c0 +% 2, val1);

    const p_c8 = abi.read32(0x0805C3C8);
    abi.write8(p_c8, @truncate(abi.read16(p_bc)));
    abi.write8(p_c8 +% 1, @truncate(abi.read16(p_bc +% 0x10)));

    const p_cc = abi.read32(0x0805C3CC);
    abi.write16(p_bc, abi.read16(p_cc +% (abi.read16(p_bc) << 1)));
    abi.write16(p_bc +% 0x10, abi.read16(p_cc +% (abi.read16(p_bc +% 0x10) << 1)));

    const flag_d0 = abi.read8(abi.read32(0x0805C3D0));
    if ((flag_d0 & 1) != 0) {
        if (abi.read16(p_bc +% 2) == 0x12) abi.write16(p_bc +% 2, 3);
        if (abi.read16(p_bc +% 0x12) == 0x12) abi.write16(p_bc +% 0x12, 3);
    }
    const p_d4 = abi.read32(0x0805C3D4);
    if (abi.read16(p_bc +% 2) == 0x17 and (abi.read8(abi.read32(p_d4) +% 1) & 0x20) != 0) {
        abi.write16(p_bc +% 2, 0x11);
    }
    if (abi.read16(p_bc +% 0x12) == 0x17 and (abi.read8(abi.read32(p_d4 +% 4) +% 1) & 0x20) != 0) {
        abi.write16(p_bc +% 0x12, 0x11);
    }

    const p_d8 = abi.read32(0x0805C3D8);
    const p_dc = abi.read32(0x0805C3DC);
    if (abi.read16(p_d8 +% 0xA) != abi.read16(p_d8 +% 0xC)) {
        abi.write8(p_dc +% 5, 0);
    }
    const a1a = abi.read16(p_d8 +% 0x1A);
    if (a1a != abi.read16(p_d8 +% 0x1C)) {
        abi.write8(p_dc +% 0xD, 0);
    }

    const p_e0 = abi.read32(0x0805C3E0);
    const p_e4 = abi.read32(0x0805C3E4) +% 0xA;
    abi.write16(p_e0, abi.read16(p_e4 +% (abi.read16(p_d8 +% 4) << 1) +% (abi.read16(p_d8 +% 2) *% 20)));
    abi.write16(p_e0 +% 2, abi.read16(p_e4 +% (abi.read16(p_d8 +% 0x14) << 1) +% (abi.read16(p_d8 +% 0x12) *% 20)));

    const p_e8 = abi.read32(0x0805C3E8);
    const a0a = abi.read16(p_d8 +% 0xA);
    abi.write16(p_e8, a0a);
    abi.write16(p_e8 +% 2, a1a);

    abi.write16(p_d8 +% 0xA, divStepA43CF(a0a, 0x0805C3C5) orelse return);
    const p_408 = abi.read32(0x0805C408);
    abi.write16(p_408 +% 0x1A, divStepA43CF(abi.read16(p_408 +% 0x1A), 0x0805C403) orelse return);

    const p_34 = abi.read32(0x0805C434);
    const p_38 = abi.read32(0x0805C438);
    const c_val = abi.read16(p_38 +% 0xC);
    abi.write16(p_34, c_val);
    abi.write16(p_34 +% 2, abi.read16(p_38 +% 0x1C));
    abi.write16(p_38 +% 0xC, divStepA43CF(c_val, 0x0805C42F) orelse return);

    const p_58 = abi.read32(0x0805C458);
    abi.write16(p_58 +% 0x1C, divStepA43CF(abi.read16(p_58 +% 0x1C), 0x0805C453) orelse return);

    const p_d4b = abi.read32(0x0805C4D4);
    rt.r[0] = abi.read16(p_d4b +% 0xA);
    rt.r[1] = abi.read16(p_d4b +% 0xC);
    rt.r[2] = 0;
    if (!call643CF(scene_hud.sceneResetPreviewPanelStateAbi, 0x0805C46D)) return;

    rt.r[0] = abi.read16(p_d4b +% 0x1A);
    rt.r[1] = abi.read16(p_d4b +% 0x1C);
    rt.r[2] = 1;
    if (!call643CF(scene_hud.sceneResetPreviewPanelStateAbi, 0x0805C477)) return;

    const p_d8b = abi.read32(0x0805C4D8);
    rt.r[0] = 0;
    rt.r[1] = abi.read16(p_d8b);
    if (!call643CF(sceneCalcTerrainParallaxOffsetAbi, 0x0805C481)) return;

    rt.r[0] = 1;
    rt.r[1] = abi.read16(p_d8b);
    if (!call643CF(sceneCalcTerrainParallaxOffsetAbi, 0x0805C489)) return;

    const p_dc_b = abi.read32(0x0805C4DC);
    rt.r[0] = abi.read16(p_dc_b);
    rt.r[1] = abi.read16(p_dc_b +% 2);
    if (!call643CF(sceneBuildGroundTileStripAbi, 0x0805C493)) return;

    rt.r[0] = abi.read16(p_dc_b);
    rt.r[1] = abi.read16(p_dc_b +% 2);
    if (!call643CF(sceneBuildMidgroundTileStripAbi, 0x0805C49B)) return;

    rt.r[0] = abi.read16(p_dc_b);
    rt.r[1] = abi.read16(p_dc_b +% 2);
    if (!call643CF(sceneDrawForegroundBackdropAAbi, 0x0805C4A3)) return;

    const other = abi.read16(p_d8b) ^ 1;
    const other_off = other << 4;
    if (abi.read16(other_off +% p_c0 +% 2) == 0x15 and abi.read16(other_off +% p_c0 +% 4) == 1) {
        const ptr = (other *% 40) +% abi.read32(0x0805C4E0) +% 0x1E;
        abi.write16(ptr, abi.read16(ptr) +% 0x20);
    }
    rt.recompReturn(lr);
}

pub fn sceneWriteMidgroundTilePatternAbi() callconv(.c) void {
    if (!abi.enter(0x0805C908)) return;
    const lr = rt.r[14];
    const count = rt.r[0] & 0xFFFF;
    const side = rt.r[1] & 0xFFFF;

    if (count == 0) {
        const dst = (side *% 144) +% abi.read32(0x0805C934) +% 0x1A;
        abi.write16(dst, 0xFF);
        rt.recompReturn(lr);
        return;
    }

    const terrain_tbl = abi.read32(0x0805C998);
    const side_tbl = abi.read32(0x0805C99C) +% 2;
    const tid = abi.read16((side << 4) +% side_tbl);
    const r9 = abi.read32(0x0805C9A0);
    const side_x144 = side *% 144;
    const tbl_a0 = abi.read32(0x0805CBA0);
    const tbl_a4 = abi.read32(0x0805CBA4);
    const tbl_a8 = abi.read32(0x0805CBA8);
    const side_x180 = side *% 0xB4;

    var out: u32 = 0;
    if (abi.read16((tid *% 20) +% terrain_tbl +% 4) == 1) {
        const tbl_a4_1 = abi.read32(0x0805C9A4);
        const r2 = side *% 20;
        const r8 = r9 +% 0x1A;
        var j: u32 = 0;
        while (j <= 4) : (j += 1) {
            const val = abi.read16((j << 2) +% r2 +% tbl_a4_1);
            abi.write16((out << 1) +% side_x144 +% r8, val);
            out = (out +% 1) & 0xFFFF;
            if (out == count) {
                const v = abi.read16((side << 1) +% abi.read32(0x0805C9C8));
                abi.write16(((count -% 1) << 1) +% side_x144 +% r8, v);
                abi.write16((count << 1) +% side_x144 +% r8, 0xFF);
                break;
            }
        }
    } else {
        const r12 = side *% 20;
        const tbl_9c = abi.read32(0x0805CB9C);
        var j: u32 = 0;
        while (j <= 4) : (j += 1) {
            const slot = abi.read16((j << 2) +% r12 +% tbl_9c);
            if (abi.read8((slot *% 36) +% side_x180 +% tbl_a0) != 0) {
                abi.write16((out << 1) +% side_x144 +% tbl_a4, slot);
                out = (out +% 1) & 0xFFFF;
                abi.write16((out << 1) +% side_x144 +% tbl_a4, 0xFF);
                if (out == count) break;
            }
        }
    }

    var active_cnt: u32 = 0;
    var j: u32 = 0;
    while (j <= 4) : (j += 1) {
        if (abi.read8((j *% 36) +% side_x180 +% tbl_a0) != 0) {
            active_cnt = (active_cnt +% 1) & 0xFFFF;
        }
    }
    if (count > active_cnt) {
        const dst = side_x144 +% tbl_a8 +% 0x1A;
        var k: u32 = 0;
        while (k <= 4) : (k += 1) {
            if (abi.read8((k *% 36) +% side_x180 +% tbl_a0 +% 1) == 1) {
                abi.write16(dst, @truncate(k));
            }
        }
    }

    const tbl_ac = abi.read32(0x0805CBAC);
    const tbl_b0 = abi.read32(0x0805CBB0);
    const tbl_b4 = abi.read32(0x0805CBB4);
    const tbl_b8 = abi.read32(0x0805CBB8);
    const tbl_bc = abi.read32(0x0805CBBC);
    const tbl_c0 = abi.read32(0x0805CBC0);
    const sp0 = abi.read32((abi.read16((abi.read16(tbl_ac) << 1) +% tbl_b0) << 2) +% tbl_b4);
    const side_x2 = side << 1;
    const other_x2 = (side ^ 1) << 1;

    if (abi.read16(side_x144 +% r9 +% 0x1A) != 0xFF) {
        var k: u32 = 0;
        while (true) {
            const base_idx = abi.read16(tbl_ac);
            const slot_off = abi.read16(((base_idx +% side_x2) << 1) +% tbl_b8);
            const v1 = abi.read16((((slot_off *% 5) +% k) << 1) +% sp0);
            const v0 = abi.read16((abi.read16(other_x2 +% r9) *% 5) *% 2 +% tbl_bc);
            const off = (k << 1) +% side_x144;
            abi.write16(off +% r9 +% 0xC, @truncate(v1 +% v0));
            const p_3a = off +% r9 +% 0x3A;
            abi.write16(p_3a, abi.read16(p_3a) +% 1);
            k = (k +% 1) & 0xFFFF;
            if (abi.read16((k << 1) +% side_x144 +% tbl_a4) == 0xFF) break;
        }
    }

    if (abi.read16(side_x144 +% r9 +% 0x1A) != 0xFF) {
        const is_one = (abi.read16(other_x2 +% tbl_c0) == 1);
        const r8 = r9 +% 0x3A;
        var k: u32 = 0;
        while (true) {
            const cell_val = abi.read16((k << 1) +% side_x144 +% r9 +% 0x1A);
            var m: u32 = 0;
            while (m <= 4) : (m += 1) {
                if (cell_val == m) {
                    const cell_3a = (m << 1) +% side_x144 +% r8;
                    if (is_one) {
                        abi.write16(cell_3a, 0xC);
                    } else {
                        abi.write16(cell_3a, abi.read16(cell_3a) +% 1);
                    }
                }
            }
            k = (k +% 1) & 0xFFFF;
            if (abi.read16((k << 1) +% side_x144 +% r9 +% 0x1A) == 0xFF) break;
        }
    }

    rt.recompReturn(lr);
}

pub fn sceneEmitForegroundTileSpanAbi() callconv(.c) void {
    if (!abi.enter(0x0805CF54)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    if (arg0 == 0) {
        rt.recompReturn(lr);
        return;
    }

    const terrain_tbl = abi.read32(0x0805CFCC);
    const side_tbl = abi.read32(0x0805CFD0) +% 2;
    const tid = abi.read16((arg1 << 4) +% side_tbl);
    const kind = abi.read16((tid *% 20) +% terrain_tbl +% 4);
    var count: u32 = 0;

    if (kind == 1) {
        const tbl_d4 = abi.read32(0x0805CFD4);
        const tbl_d8 = abi.read32(0x0805CFD8);
        const r8 = (arg1 *% 5) << 2;
        const row_off = arg1 *% 0x6C;
        const r4 = tbl_d4 +% 2;
        var j: u32 = 0;
        while (j <= 4) : (j += 1) {
            const val = abi.read16((j << 2) +% r8 +% tbl_d8);
            abi.write16((count << 1) +% row_off +% r4, val);
            count = (count +% 1) & 0xFFFF;
            if (count == arg0) {
                const v = abi.read16((arg1 << 1) +% abi.read32(0x0805CFF0));
                abi.write16(((arg0 -% 1) << 1) +% row_off +% r4, v);
                break;
            }
        }
    } else {
        const arg1_x4 = arg1 << 2;
        const r9 = (arg1 *% 5) << 2;
        const r12 = abi.read32(0x0805D11C);
        const r8 = arg1 *% 0xB4;
        const r10 = abi.read32(0x0805D120);
        const sp8 = arg1 *% 0x6C;
        const tbl_124 = abi.read32(0x0805D124);
        const tbl_12c = abi.read32(0x0805D12C);

        var j: u32 = 0;
        while (j <= 4) : (j += 1) {
            const slot = abi.read16((j << 2) +% r9 +% tbl_124);
            const cell = (slot *% 36) +% r8 +% r12;
            if (abi.read8(cell +% 1) != abi.read8(cell)) {
                abi.write16((count << 1) +% sp8 +% r10, slot);
                count = (count +% 1) & 0xFFFF;
            }
        }

        if (count < arg0) {
            const r10_b = abi.read32(0x0805D128) +% 2;
            const r8_b = arg1_x4 +% arg1;
            const sp4 = r8_b << 1;
            const sp0 = arg1 *% 0xB4;
            var idx: u32 = 0;
            while (idx <= 4) : (idx += 1) {
                const slot = abi.read16(((r8_b +% idx) << 2) +% tbl_124);
                if (abi.read16((slot << 1) +% sp0 +% r10_b) != 0xFF) {
                    const off = (slot *% 36) +% sp0 +% r12;
                    const idx2 = sp4 +% idx;
                    abi.write16(off +% 8, abi.read16((idx2 << 1) +% tbl_12c));
                    abi.write16(off +% 0xA, abi.read16(((idx2 +% 1) << 1) +% tbl_12c));
                    abi.write16((count << 1) +% sp8 +% r10, slot);
                    count = (count +% 1) & 0xFFFF;
                    if (count == arg0) break;
                }
            }
        }
    }

    if (count > arg0) {
        const r10 = abi.read32(0x0805D128);
        const diff = count -% arg0;
        const row_off = arg1 *% 0x6C;
        if (arg0 == 0) {
            const dst = r10 +% 0xE;
            var i: u32 = 0;
            while (i < arg0) : (i += 1) {
                abi.write16((i << 1) +% row_off +% dst, 1);
            }
        } else {
            const p = ((@as(u32, 0) -% 1) << 16 >> 15) +% row_off +% r10 +% 0xE;
            abi.write16(p, @truncate(abi.read16(p) +% diff));
        }
    } else if (arg0 != 0) {
        const row_off = arg1 *% 0x6C;
        const tbl_e4 = abi.read32(0x0805D1E4);
        var i: u32 = 0;
        while (i < arg0) : (i += 1) {
            abi.write16((i << 1) +% row_off +% tbl_e4, 1);
        }
    }

    const tbl_e8 = abi.read32(0x0805D1E8);
    const tbl_ec = abi.read32(0x0805D1EC);
    const tbl_f0 = abi.read32(0x0805D1F0);
    const r9 = abi.read32((abi.read16((abi.read16(tbl_e8) << 1) +% tbl_ec) << 2) +% tbl_f0);
    if (arg0 != 0) {
        const row_off = arg1 *% 0x6C;
        const r12 = abi.read32(0x0805D1F4);
        const r10 = abi.read32(0x0805D1F8);
        const tbl_fc = abi.read32(0x0805D1FC);
        const p3 = ((arg1 ^ 1) << 1) +% tbl_ec;
        const arg1_x2 = arg1 << 1;
        var i: u32 = 0;
        while (i < arg0) : (i += 1) {
            const dst = (i << 1) +% row_off +% tbl_fc;
            const slot_off = abi.read16(((abi.read16(tbl_e8) +% arg1_x2) << 1) +% r12);
            const v1 = abi.read16((((slot_off *% 5) +% i) << 1) +% r9);
            const v0 = abi.read16((abi.read16(p3) *% 10) +% r10);
            abi.write16(dst, @truncate(v1 +% v0));
        }
    }

    rt.r[0] = arg1;
    if (!call643CF(sceneWriteColumnTileEntryAbi, 0x0805D1D5)) return;
    rt.recompReturn(lr);
}

pub fn sceneSpawnBackdropProcAbi() callconv(.c) void {
    if (!abi.enter(0x0805237C)) return;
    const lr = rt.r[14];
    const side: u32 = rt.r[0] & 0xFFFF;
    const slot: u32 = rt.r[1] & 0xFFFF;

    const tbl0 = abi.read32(0x080523F0) +% 6;
    const tbl1 = abi.read32(0x080523F4);
    const kind = abi.read16(tbl0 +% (side << 4));
    const entry_off = kind *% 20;
    if (abi.read16(tbl1 +% entry_off) == abi.read32(0x080523F8)) {
        rt.recompReturn(lr);
        return;
    }

    abi.write16(abi.read32(0x080523FC), @truncate(side));
    abi.write16(abi.read32(0x08052400), @truncate(slot));
    const idx_off = ((side *% 5) +% slot) << 1;
    const tile_idx = abi.read16(abi.read32(0x08052404) +% idx_off);
    const frame_arg = (tile_idx *% 7) & 0xFF;

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], frame_arg);
    rt.r[0] = abi.read32(0x08052408);
    rt.r[1] = 0x1;
    rt.r[2] = abi.read32(tbl1 +% entry_off +% 0xC);
    rt.r[3] = abi.read32(tbl1 +% entry_off +% 0x10);
    const ok = abi.call(proc.procAnimSlotSpawnAbi, 0x080523DD);
    rt.r[13] +%= 0x4;
    if (!ok) return;

    const spawned: i32 = @as(i8, @truncate(@as(i32, @bitCast(rt.r[0]))));
    abi.write16(abi.read32(0x0805240C) +% idx_off, @truncate(@as(u32, @bitCast(spawned))));
    rt.recompReturn(lr);
}

pub fn sceneStepBackdropAnimAbi() callconv(.c) void {
    if (!abi.enter(0x0805253C)) return;
    const lr = rt.r[14];
    const side_base = abi.read32(0x080525AC);
    const slot_idx: i32 = @as(i16, @bitCast(abi.read16(abi.read32(0x080525B0))));
    const side_off: u32 = @bitCast(slot_idx *% 96);
    const anim_id = abi.read16(side_base +% 0x30 +% side_off);
    const sub_idx = abi.read16(side_base +% 0x34 +% side_off);
    const desc_addr = abi.read32(0x080525B4) +% (anim_id << 4);
    if (abi.read16(desc_addr +% 0x8) == 1 or abi.read16(desc_addr) == 0) {
        rt.recompReturn(lr);
        return;
    }

    const pos_addr = abi.read32(0x080525B8) +% (sub_idx *% 36) +% (anim_id *% 0xB4);
    const x_ptr = abi.read32(abi.read32(0x080525BC) +% (anim_id << 2));
    const y_ptr = abi.read32(abi.read32(0x080525C0) +% (anim_id << 2));
    const dx: i32 = @as(i16, @bitCast(abi.read16(pos_addr +% 0x8))) - @as(i16, @bitCast(abi.read16(x_ptr)));
    const dy: i32 = @as(i16, @bitCast(abi.read16(pos_addr +% 0xA))) - @as(i16, @bitCast(abi.read16(y_ptr)));

    rt.r[0] = @bitCast(slot_idx);
    rt.r[1] = @bitCast(dx);
    rt.r[2] = @bitCast(dy);
    if (!sprite_anim.updateSpriteAnimCall(0x080525A5)) return;
    rt.recompReturn(lr);
}

pub fn sceneCopySideTileBufferAbi() callconv(.c) void {
    if (!abi.enter(0x080529D4)) return;
    const lr = rt.r[14];
    const side: u32 = rt.r[0] & 0xFFFF;
    const mode: u32 = rt.r[1] & 0xFFFF;

    rt.r[13] -%= 0x4;
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x08052A04);
    rt.r[2] = 0x4;
    const ok = abi.call(crt.cMemcpy, 0x080529EB);
    if (!ok) {
        rt.r[13] +%= 0x4;
        return;
    }

    const tile = abi.read16(rt.r[13] +% (side << 1));
    rt.r[13] +%= 0x4;

    if (mode == 1) {
        const dst = abi.read32(0x08052A28) +% (side << 4);
        abi.write16(dst +% 0xA, tile);
        abi.write16(dst, 2);
    } else if (mode == 2) {
        const dst = abi.read32(0x08052A08) +% (side << 4);
        abi.write16(dst +% 0xA, tile);
        abi.write16(dst, 2);
    }
    rt.recompReturn(lr);
}

pub fn sceneZeroTilemapFastSetAbi() callconv(.c) void {
    if (!abi.enter(0x08052CD0)) return;
    const lr = rt.r[14];
    var src = rt.r[0];
    const dst_vram = rt.r[1];
    const tmp_buf = abi.read32(0x08052D44);
    const mask_g: u32 = 0xF8 << 2;
    const mask_b: u32 = 0xF8 << 7;

    var i: u32 = 0;
    while (i <= 0x3F) : (i += 1) {
        const c = abi.read16(src);
        const r = ((c & 0x1F) +% 0x1F) >> 1;
        const g = (((c & mask_g) +% mask_g) >> 1) & mask_g;
        const b = (((c & mask_b) +% mask_b) >> 1) & mask_b;
        abi.write16(tmp_buf +% (i << 1), @truncate(r +% g +% b));
        src +%= 2;
    }

    rt.r[0] = tmp_buf;
    rt.r[1] = dst_vram;
    rt.r[2] = 0x10;
    if (!abi.call(bios.cpuFastSetAbi, 0x08052D37)) return;
    rt.recompReturn(lr);
}

pub fn sceneSpawnSideCoBackdropAbi() callconv(.c) void {
    if (!abi.enter(0x08053368)) return;
    const lr = rt.r[14];
    const side: u32 = rt.r[0] & 0xFFFF;

    rt.r[0] = side;
    rt.r[1] = abi.read16(abi.read32(0x080533EC) +% (side << 1));
    if (!abi.call(scene_ui.battleSceneBackdropFxSpawnAbi, 0x0805337F)) return;

    const tbl_pal = abi.read32(0x080533F0);
    const tbl_side = abi.read32(0x080533F4);
    const tbl_unit = abi.read32(0x080533F8);
    const terrain_id = abi.read16(tbl_side +% (side << 4) +% 6);
    const unit_id = abi.read16(tbl_side +% (side << 4) +% 2);
    const pal_idx = (terrain_id *% 24) +% abi.read16(tbl_unit +% (unit_id *% 20));
    const src_pal = abi.read32(tbl_pal +% (pal_idx << 2));
    const dst_base = abi.read32(0x080533FC) +% (side *% 0xB4);
    const src_off_base = side *% 10;

    var idx: u32 = 0;
    while (idx <= 4) : (idx += 1) {
        const dst = dst_base +% (idx *% 36);
        const s = src_pal +% (((idx << 1) +% src_off_base) << 1);
        const v0 = abi.read16(s);
        const v1 = abi.read16(s +% 2);
        abi.write16(dst +% 0x8, v0);
        abi.write16(dst +% 0x4, v0);
        abi.write16(dst +% 0xA, v1);
        abi.write16(dst +% 0x6, v1);
    }
    rt.recompReturn(lr);
}

fn fastSetSkyBackdropCommon(
    tbl: u32,
    vram_base: u32,
    arg1: u32,
    arg2: u32,
    arg3: u32,
    dst_ptr: u32,
    comptime ret_addr: u32,
) ?u32 {
    const off = ((arg1 *% 9) +% (arg2 *% 3)) << 3;
    const size = abi.read16(off +% tbl);
    const src = abi.read32(off +% tbl +% 4);
    if (size == 0) {
        abi.write16(dst_ptr, 0);
        return arg3 & 0xFFFF;
    }
    const vram_off = (arg3 & 0x7FF) << 5;
    rt.r[0] = src;
    rt.r[1] = vram_base +% vram_off;
    rt.r[2] = size >> 2;
    if (!abi.call(bios.cpuFastSetAbi, ret_addr)) return null;
    return (arg3 +% (size >> 5)) & 0xFFFF;
}

pub fn sceneFastSetTerrainTilesAAbi() callconv(.c) void {
    if (!abi.enter(0x0805BDA4)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const mode = rt.r[1] & 0xFFFF;
    var val: u32 = 0x50;
    if (mode != 2) {
        const dst_off = ((side << 13) +% 0xA00) & 0xFFFF;
        val = ((side << 8) +% 0x50) & 0xFFFF;
        rt.r[0] = abi.read32(0x0805BDD8);
        rt.r[1] = dst_off +% abi.read32(0x0805BDDC);
        rt.r[2] = 0xA2 << 2;
        if (!abi.call(bios.cpuFastSetAbi, 0x0805BDD7)) return;
    }
    abi.write16(abi.read32(0x0805BE08) +% (side *% 36), @truncate(val));
    abi.write16(abi.read32(0x0805BE0C) +% (side *% 40), @truncate(val));
    abi.write16(abi.read32(0x0805BE10) +% (side *% 144), @truncate(val));
    rt.recompReturn(lr);
}

pub fn sceneFastSetTerrainTilesCAbi() callconv(.c) void {
    if (!abi.enter(0x0805BEC8)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const mode = rt.r[1] & 0xFFFF;
    var val: u32 = 0x80;
    if (mode != 3) {
        const dst_off = ((side << 13) +% (0xA0 << 5)) & 0xFFFF;
        val = ((side << 8) +% 0xA0) & 0xFFFF;
        rt.r[0] = abi.read32(0x0805BEFC);
        rt.r[1] = dst_off +% abi.read32(0x0805BF00);
        rt.r[2] = 0xB2 << 2;
        if (!abi.call(bios.cpuFastSetAbi, 0x0805BEFB)) return;
    }
    abi.write16(abi.read32(0x0805BF18) +% (side *% 40), @truncate(val));
    rt.recompReturn(lr);
}

pub fn sceneFastSetSkyBackdropAAbi() callconv(.c) void {
    if (!abi.enter(0x0805C0DC)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2] & 0xFFFF;
    const arg3 = rt.r[3] & 0xFFFF;
    const dst_ptr = abi.read32(0x0805C128) +% (arg0 *% 40);
    abi.write16(dst_ptr, @truncate(arg3));
    const res = fastSetSkyBackdropCommon(abi.read32(0x0805C12C), abi.read32(0x0805C130), arg1, arg2, arg3, dst_ptr, 0x0805C127) orelse return;
    rt.r[0] = res;
    rt.recompReturn(lr);
}

pub fn sceneFastSetSkyBackdropBAbi() callconv(.c) void {
    if (!abi.enter(0x0805C148)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2] & 0xFFFF;
    const arg3 = rt.r[3] & 0xFFFF;
    var arg4 = abi.read32(rt.r[13]) & 0xFFFF;

    const val = abi.read16(abi.read32(0x0805C1B8) +% (arg1 << 1));
    if (val != 0 and arg3 == 1) {
        abi.write16(abi.read32(0x0805C1BC) +% (arg0 *% 0x58), @truncate(arg4));
        const vram_off = (arg4 & 0x7FF) << 5;
        const tbl = abi.read32(0x0805C1C0);
        const off = (arg2 *% 20) +% (val *% 80);
        const size = abi.read16(off +% tbl);
        const src = abi.read32(off +% tbl +% 4);
        if (size != 0) {
            rt.r[0] = src;
            rt.r[1] = vram_off +% abi.read32(0x0805C1C4);
            rt.r[2] = size >> 2;
            if (!abi.call(bios.cpuFastSetAbi, 0x0805C1A7)) return;
        }
        arg4 = (arg4 +% (size >> 5)) & 0xFFFF;
    }
    rt.r[0] = arg4;
    rt.recompReturn(lr);
}

pub fn sceneFastSetSkyBackdropCAbi() callconv(.c) void {
    if (!abi.enter(0x0805C1C8)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2] & 0xFFFF;
    const arg3 = rt.r[3] & 0xFFFF;
    const dst_ptr = abi.read32(0x0805C224) +% (arg0 *% 144);
    abi.write16(dst_ptr, @truncate(arg3));
    const tbl = abi.read32(0x0805C228);
    const off = ((arg1 *% 9) +% (arg2 *% 3)) << 3;
    const size = abi.read16(off +% tbl);
    const src = abi.read32(off +% tbl +% 4);
    if (size != 0) {
        rt.r[0] = src;
        rt.r[1] = ((arg3 & 0x7FF) << 5) +% abi.read32(0x0805C22C);
        rt.r[2] = size >> 2;
        if (!abi.call(bios.cpuFastSetAbi, 0x0805C213)) return;
    }
    rt.r[0] = (arg3 +% (size >> 5)) & 0xFFFF;
    rt.recompReturn(lr);
}

pub fn sceneFastSetSkyBackdropDAbi() callconv(.c) void {
    if (!abi.enter(0x0805C230)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const dst = abi.read32(0x0805C278);
    abi.write16(dst, @truncate(arg1));
    abi.write16(dst +% 0x24, @truncate(arg1));
    const tbl = abi.read32(0x0805C27C);
    const off = arg0 *% 20;
    const size = abi.read16(off +% tbl);
    if (size != 0) {
        rt.r[0] = abi.read32(off +% tbl +% 4);
        rt.r[1] = ((arg1 & 0x7FF) << 5) +% abi.read32(0x0805C280);
        rt.r[2] = size >> 2;
        if (!abi.call(bios.cpuFastSetAbi, 0x0805C269)) return;
    }
    rt.r[0] = (arg1 +% (size >> 5)) & 0xFFFF;
    rt.recompReturn(lr);
}

pub fn sceneCalcTerrainParallaxOffsetAbi() callconv(.c) void {
    if (!abi.enter(0x0805C4E4)) return;
    const lr = rt.r[14];
    const side = rt.r[0] & 0xFFFF;
    const other_side = rt.r[1] & 0xFFFF;

    const out_ptr = abi.read32(0x0805C538) +% (side << 1);
    abi.write16(out_ptr, 0);

    const terrain_tbl = abi.read32(0x0805C53C);
    const side_tbl = abi.read32(0x0805C540) +% 2;
    const terrain_id = abi.read16(side_tbl +% (side << 4));
    if (abi.read16(terrain_tbl +% (terrain_id *% 20) +% 0x10) == 1) {
        abi.write16(out_ptr, 3);
    }

    const flag_ptr = abi.read32(0x0805C544) +% (side << 1);
    const flag = abi.read16(flag_ptr);
    if (flag == 1) {
        abi.write16(out_ptr, 1);
    }
    if (abi.read16(flag_ptr) == 2 and other_side == side) {
        abi.write16(out_ptr, 2);
    }
    rt.recompReturn(lr);
}

pub fn sceneWriteColumnTileBlankAbi() callconv(.c) void {
    if (!abi.enter(0x0805D52E)) return;
    var skip_compare = rt.CPU_Z;
    var r2 = rt.r[2];
    var r3 = rt.r[3];
    var r4 = rt.r[4];
    var r5 = rt.r[5];
    var r6 = rt.r[6];
    var r7 = rt.r[7];
    const tbl2 = abi.read32(0x0805D57C);

    while (true) {
        if (!skip_compare and r2 != 0xFF) {
            if (r3 == r2) {
                abi.write16(r4, @truncate(r2 +% 1));
                r2 = abi.read16(r4);
            }
            if (r3 > r2) {
                abi.write16(r4, @truncate(r3));
                abi.write16(r6, @truncate(r2));
                const p1 = r7 +% tbl2;
                const p0 = r5 +% tbl2;
                const v1 = abi.read16(p1);
                const v0 = abi.read16(p0);
                abi.write16(p0, v1);
                abi.write16(p1, v0);
            }
        }

        var idx1 = rt.r[12] & 0xFFFF;
        if (idx1 > 3) {
            const idx0 = rt.r[10] & 0xFFFF;
            if (idx0 > 3) break;
            idx1 = 0;
            rt.r[10] = idx0 +% 1;
        }

        const off0 = (idx1 << 1) +% rt.r[8];
        r7 = off0;
        r6 = off0 +% rt.r[9];
        r3 = abi.read16(r6);
        idx1 +%= 1;
        const off1 = (idx1 << 1) +% rt.r[8];
        r5 = off1;
        r4 = off1 +% rt.r[9];
        r2 = abi.read16(r4);
        rt.r[12] = idx1;
        skip_compare = (r3 == 0xFF);
    }

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}
