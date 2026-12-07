//! Lifted Advance Wars Design Maps UI & card selection (`0x0804DF34..0x08051FFF`).

const std = @import("std");
const rt = @import("runtime");
const link = @import("../link.zig");
const save_flash = @import("../save_flash.zig");
const proc = @import("../proc.zig");
const cutscene = @import("../cutscene.zig");
const intel = @import("intel.zig");
const screens = @import("screens.zig");
const shop = @import("shop.zig");
const clusters = @import("../clusters.zig");
const text = @import("text.zig");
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


const dialogs = @import("dialogs.zig");
const world_map = @import("world_map.zig");


/// Focus proc `[0x080502DC]` twice via `0x0801329C` (`0x080502C4`).
pub fn uiDlgDesignCardStep14Abi() callconv(.c) void {
    if (!abi.enter(0x080502C4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const proc_desc = abi.read32(0x080502DC);
    rt.r[4] = proc_desc;
    abi.copyRegFlags(&rt.r[0], proc_desc);
    if (!proc_mod.killProcByCallbackCall(0x080502CF)) return;

    abi.fetches(5);
    abi.copyRegFlags(&rt.r[0], proc_desc);
    if (!proc_mod.killProcByCallbackCall(0x080502D5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Run `0x0805266C` for indices `0` and `1` (`0x08052658`).
pub fn uiDlgDesignCardStep61Abi() callconv(.c) void {
    if (!abi.enter(0x08052658)) return;
    shared.callFn0And1(battle.scene_hud.sceneGetSideFlagPtrAbi, 0x08052661, 0x08052667);
}


/// Copy `0x10` words via `0x080796C0` from table `[0x08052CCC][r0][r1]` to `r2` and call `0x08052CD0(*entry, r3)` (`0x08052C98`).
pub fn uiDlgDesignCardStep62Abi() callconv(.c) void {
    if (!abi.enter(0x08052C98)) return;
    abi.fetches(20);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const col = rt.r[0] & 0xFFFF;
    const row = rt.r[1] & 0xFFFF;
    const entry = (col << 2) +% (row *% 20) +% abi.read32(0x08052CCC);
    const aux = rt.r[3];
    rt.r[4] = entry;
    rt.r[5] = aux;
    rt.r[0] = abi.read32(entry);
    rt.r[1] = rt.r[2];
    abi.setRegNz(&rt.r[2], 0x10);
    if (!abi.call(bios.cpuFastSetAbi, 0x08052CBD)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(entry);
    rt.r[1] = aux;
    if (!abi.call(battle.scene_bg.sceneZeroTilemapFastSetAbi, 0x08052CC5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Run `0x08056ED8` for indices `0` and `1` (`0x08053054`).
pub fn uiDlgDesignCardStep63Abi() callconv(.c) void {
    if (!abi.enter(0x08053054)) return;
    shared.callFn0And1(battle.scene_bg.sceneSpawnTerrainFxAndFastSetAbi, 0x0805305D, 0x08053063);
}


/// Forward entry coords from `[0x08054BF0][r0][r1]` relative to `*[0x08054BEC][r0]` into `0x08013550` (`0x08054BA8`).
pub fn uiDlgDesignCardStep64Abi() callconv(.c) void {
    if (!abi.enter(0x08054BA8)) return;
    abi.fetches(32);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const grp = rt.r[0] & 0xFFFF;
    const slot = rt.r[1] & 0xFFFF;
    const val: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[2])));
    const ref_ptr = abi.read32(abi.read32(0x08054BEC) +% (grp << 2));
    const ent = (slot *% 36) +% (grp *% 0xB4) +% abi.read32(0x08054BF0);
    rt.r[4] = val;
    rt.r[5] = abi.read16(ref_ptr);
    rt.r[0] = val;
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(ent +% 8)));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(ent +% 0xA) -% abi.read16(ref_ptr)));
    if (!sprite_anim.updateSpriteAnimCall(0x08054BE5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Forward `(u16(r0), u16(r1), u16(r2))` to `0x080559B8` then `0x08055A50` (`0x08055988`).
pub fn uiDlgDesignCardStep65Abi() callconv(.c) void {
    if (!abi.enter(0x08055988)) return;
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    rt.r[4] = a0;
    rt.r[5] = a1;
    rt.r[6] = a2;
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.updateNz(a2);
    if (!abi.call(unit.overlay.unitUploadFullCardTilesetAbi, 0x080559A7)) return;

    abi.fetches(7);
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    if (!abi.call(unit.overlay.unitUploadBadgeCardTilesetAbi, 0x080559B1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Compute delta `(x, y)` for slot `i16([0x080570B0])` in `[0x080570AC]` and forward to `0x08013550` (`0x08057060`).
pub fn uiDlgDesignCardStep66Abi() callconv(.c) void {
    if (!abi.enter(0x08057060)) return;
    abi.fetches(37);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot_idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x080570B0))));
    const ent = ((slot_idx *% 3) << 5) +% (abi.read32(0x080570AC) +% 0x30);
    const id = abi.read16(ent);
    const ptr_x = abi.read32((@as(u32, id) << 2) +% abi.read32(0x080570B4));
    const ptr_y = abi.read32((@as(u32, id) << 2) +% abi.read32(0x080570B8));
    const target_x = abi.read16((@as(u32, id) << 1) +% abi.read32(0x080570BC));
    const target_y = abi.read16((@as(u32, id) << 1) +% abi.read32(0x080570C0));
    rt.r[4] = abi.read16(ptr_x);
    rt.r[5] = abi.read16(ptr_y);
    rt.r[0] = slot_idx;
    rt.r[1] = @bitCast(abi.signExtend16(target_x -% abi.read16(ptr_x)));
    rt.r[2] = @bitCast(abi.signExtend16(target_y -% abi.read16(ptr_y)));
    rt.updateNz(rt.r[2]);
    if (!sprite_anim.updateSpriteAnimCall(0x080570A7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Update overlay step `0x0805C284` then `0x0805BAC0` (`0x0805A008`).
pub fn uiDlgDesignCardStep67Abi() callconv(.c) void {
    if (!abi.enter(0x0805A008)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(battle.scene_bg.sceneBuildTerrainHorizonBgAbi, 0x0805A00F)) return;
    abi.fetches(4);
    if (!abi.call(battle.scene_bg.sceneLoadBackdropTilemapsAbi, 0x0805A013)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Run overlay trio `0x0805DD64`, `0x0805E414`, `0x0805E808` (`0x0805DD50`).
pub fn uiDlgDesignCardStep68Abi() callconv(.c) void {
    if (!abi.enter(0x0805DD50)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload31Abi, 0x0805DD57)) return;
    abi.fetches(4);
    if (!abi.call(battle.scene_hud.sceneLz77UploadUnitCardGfxAbi, 0x0805DD5B)) return;
    abi.fetches(4);
    if (!abi.call(unit.overlay.unitUploadOverlayPalAndBadgesAbi, 0x0805DD5F)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Run `0x0805E7B4` for indices `0` and `1` (`0x0805E7A0`).
pub fn uiDlgDesignCardStep70Abi() callconv(.c) void {
    if (!abi.enter(0x0805E7A0)) return;
    shared.callFn0And1(battle.scene_hud.sceneDrawUnitInfoBadgeAbi, 0x0805E7A9, 0x0805E7AF);
}


/// Query two UI metric slots via `0x0802FC70` and chain total with slot `0x57` (`0x080501DC`).
pub fn uiDlgDesignCardStep8Abi() callconv(.c) void {
    if (!abi.enter(0x080501DC)) return;
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(4);
    const base_val = abi.arg(0) & 0xFFFF;
    const raw_b = abi.arg(1);
    rt.r[4] = base_val;
    rt.r[0] = base_val;
    rt.r[1] = ((raw_b << 16) +% (0x9C << 15)) >> 16;
    rt.updateNz(rt.r[1]);
    if (!battle.damage.resolveCombatStateCall(0x080501F5)) return;

    abi.fetches(3 + 6);
    const sum = (base_val +% rt.r[0]) & 0xFFFF;
    rt.r[4] = sum;
    rt.r[0] = sum;
    abi.setRegNz(&rt.r[1], 0x57);
    abi.fetches(3);
    if (!battle.damage.resolveCombatStateCall(0x08050203)) return;

    abi.fetches(3 + 3 + 4);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}


/// Emit two status glyphs/cards via `0x0805E5F0` and flag `[0x0805E3A4] = 1` (`0x0805E2DC`).
pub fn uiDlgDesignCardStep69Abi() callconv(.c) void {
    if (!abi.enter(0x0805E2DC)) return;
    abi.fetches(54);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 0x10;
    const idx = abi.arg(0) & 0xFFFF;
    const base_x = abi.arg(1) & 0xFFFF;

    const tbl_pal = abi.read32(0x0805E394);
    const tbl_grp = abi.read32(0x0805E398);
    const tbl_ent = abi.read32(0x0805E39C);
    const tbl_aux = abi.read32(0x0805E3A0);

    const ent_ptr = (idx << 4) +% tbl_ent +% 2;
    const ent_id: u32 = abi.read16(ent_ptr);
    const grp_id: u32 = abi.read16(tbl_grp +% (ent_id *% 20) +% 2);
    const tile0 = abi.read16(tbl_pal +% ((grp_id *% 2 +% idx) << 1));
    const aux_ptr = (idx << 1) +% tbl_aux;
    const aux_val = abi.read16(aux_ptr);

    abi.write16(rt.r[13] +% 0x0, @truncate(base_x));
    abi.write16(rt.r[13] +% 0x2, 8);
    abi.write16(rt.r[13] +% 0x4, 3);
    abi.write16(rt.r[13] +% 0x6, tile0);
    abi.write16(rt.r[13] +% 0x8, aux_val);
    abi.write16(rt.r[13] +% 0xA, 0);
    abi.write32(rt.r[13] +% 0xC, aux_ptr);
    if (!abi.call(battle.scene_hud.sceneDrawBadgeBarAndCommitAbi, 0x0805E345)) return;

    abi.fetches(32);
    const grp1: u32 = abi.read16(tbl_grp +% (@as(u32, abi.read16(ent_ptr)) *% 20) +% 2);
    const tile1 = abi.read16(tbl_pal +% ((grp1 *% 2 +% idx) << 1)) +% 0x44;
    abi.write16(rt.r[13] +% 0x0, @truncate(base_x +% 0x10));
    abi.write16(rt.r[13] +% 0x2, 4);
    abi.write16(rt.r[13] +% 0x4, 1);
    abi.write16(rt.r[13] +% 0x6, @truncate(tile1));
    abi.write16(rt.r[13] +% 0x8, abi.read16(abi.read32(rt.r[13] +% 0xC)));
    abi.write16(rt.r[13] +% 0xA, 0);
    if (!abi.call(battle.scene_hud.sceneDrawBadgeBarAndCommitAbi, 0x0805E381)) return;

    abi.fetches(12);
    abi.write16(abi.read32(0x0805E3A4), 1);
    rt.r[13] +%= 0x10;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


pub fn uiDlgDesignCardStep12Abi() callconv(.c) void { abi.popReturnFetches4Legacy(0x08050204); }

pub fn uiDlgDesignCardStep9Abi() callconv(.c) void {
    if (!abi.enter(0x080501F6)) return;
    runDlgMetricSlotsQueryBody(2);
}

pub fn uiDlgDesignCardStep10Abi() callconv(.c) void {
    if (!abi.enter(0x080501FE)) return;
    runDlgMetricSlotsQueryBody(3);
}

pub fn uiDlgDesignCardStep11Abi() callconv(.c) void {
    if (!abi.enter(0x08050200)) return;
    runDlgMetricSlotsQueryBody(4);
}

fn finishDesignCardStep2() void {
    if (@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[6] +% rt.r[3])))) < @as(i32, @bitCast(rt.r[5]))) {
        const cur = abi.read16(rt.r[6] +% 0x20) +% @as(u16, @truncate(rt.r[4]));
        abi.write16(rt.r[6] +% 0x20, cur);
        const r1_s: i32 = @bitCast(rt.sext16(cur));
        const lim_ptr = (rt.r[10] *% @as(u32, abi.read8(rt.r[8]))) +% rt.r[7];
        const lim: i32 = @as(i32, abi.read16(lim_ptr +% 0x32));
        if (r1_s >= lim) {
            abi.write16(rt.r[6] +% 0x20, @truncate(@as(u32, @bitCast(lim))));
            const p = rt.r[9] +% 0x2F;
            abi.write8(p, abi.read8(p) +% 1);
        }
        if ((abi.read32(abi.read32(0x08050124)) & 7) == 0) {
            if (!sound.playSfxCall(0x77, 0x08050043)) return;
        }
    }

    const r5_1000: u32 = @as(u32, 0xFA) << 2;
    rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% 0x20));
    rt.r[1] = r5_1000;
    if (!math.divSigned32Call(0x08050051)) return;
    const d1000 = (rt.r[0] << 16) >> 16;
    if (d1000 != 0) {
        rt.r[2] = abi.read32(0x08050128);
        rt.r[3] = (((d1000 << 2) +% abi.read32(0x0805012C)) | abi.read32(0x08050130)) & 0xFFFF;
        rt.r[0] = 0x33;
        rt.r[1] = 0x59;
        if (!hw.drawDispatchCall(0x08050073)) return;
    }

    rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% 0x20));
    rt.r[1] = r5_1000;
    if (!math.modSigned32Call(0x0805007D)) return;
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 16);
    rt.r[1] = 0x64;
    if (!math.divSigned32Call(0x08050087)) return;
    const d100 = (rt.r[0] << 16) >> 16;
    var r5_nz = d100 | d1000;
    if (r5_nz != 0) {
        rt.r[2] = abi.read32(0x08050128);
        rt.r[3] = (((d100 << 2) +% abi.read32(0x0805012C)) | abi.read32(0x08050130)) & 0xFFFF;
        rt.r[0] = 0x40;
        rt.r[1] = 0x59;
        if (!hw.drawDispatchCall(0x080500AD)) return;
    }

    rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% 0x20));
    rt.r[1] = 0x64;
    if (!math.modSigned32Call(0x080500B7)) return;
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 16);
    rt.r[1] = 0xA;
    if (!math.divSigned32Call(0x080500C1)) return;
    const d10 = (rt.r[0] << 16) >> 16;
    r5_nz |= d10;
    if (r5_nz != 0) {
        rt.r[2] = abi.read32(0x08050128);
        rt.r[3] = (((d10 << 2) +% abi.read32(0x0805012C)) | abi.read32(0x08050130)) & 0xFFFF;
        rt.r[0] = 0x4D;
        rt.r[1] = 0x59;
        if (!hw.drawDispatchCall(0x080500E5)) return;
    }

    rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% 0x20));
    rt.r[1] = 0xA;
    if (!math.modSigned32Call(0x080500EF)) return;
    rt.r[3] = rt.r[0] << 16;
    finishDrawDispatch010D(0);
}

pub fn uiDlgDesignCardStep2Abi() callconv(.c) void {
    if (!abi.enter(0x08050004)) return;
    finishDesignCardStep2();
}

pub fn uiDlgDesignCardStep13Abi() callconv(.c) void {
    if (!abi.enter(0x08050208)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[13] -%= 0x4;
    rt.r[4] = rt.r[0];

    const ready = abi.read8(abi.read32(0x08050228) +% 1) == 2 or
        @as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x20)))) > 0x1D;
    if (!ready) {
        abi.write16(rt.r[4] +% 0x20, abi.read16(rt.r[4] +% 0x20) +% 1);
        rt.r[13] +%= 0x4;
        abi.popRegsSeq(&.{ 4 });
        abi.popReturnTo(0);
        return;
    }

    const step: i32 = @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)));
    switch (step) {
        0x0 => {
            const p = abi.read8(abi.read32(0x08050264) +% (@as(u32, 0x9F) << 2));
            rt.r[0] = (@as(u32, p) << 5) +% abi.read32(0x08050268);
            rt.r[1] = @as(u32, 0xF0) << 2;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x08050263)) return;
        },
        0x1E => {
            abi.write32(rt.r[13], abi.read32(0x08050284));
            rt.r[0] = 0x70;
            rt.r[1] = 0x48;
            rt.r[2] = abi.read32(0x08050280);
            rt.r[3] = 0xE;
            if (!abi.call(dialogs.uiDlgAnimSlotSpawn8Abi, 0x0805027D)) return;
        },
        0x23 => {
            if (!sound.playSfxCall(0x79, 0x0805028F)) return;
        },
        0x28 => {
            abi.write32(rt.r[13], abi.read32(0x080502BC));
            rt.r[0] = 0x70;
            rt.r[1] = 0x50;
            rt.r[2] = abi.read32(0x080502B8);
            rt.r[3] = 0xE;
            if (!abi.call(dialogs.uiDlgAnimSlotSpawn8Abi, 0x080502A1)) return;
            rt.r[0] = abi.read8(abi.read32(0x080502C0));
            if (!proc.clearProcSlotCall(0x080502A9)) return;
        },
        else => {},
    }

    abi.write16(rt.r[4] +% 0x1E, abi.read16(rt.r[4] +% 0x1E) +% 1);
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep28Abi() callconv(.c) void {
    if (!abi.enter(0x08050458)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r2_ptr = abi.read32(0x0805047C);
    const idx_s: i32 = @bitCast(rt.sext16(abi.read16(r2_ptr)));
    const idx_u: u32 = @bitCast(idx_s);
    rt.r[4] = ((idx_u *% 3) << 5) +% abi.read32(0x08050480);

    const step_u: u32 = rt.sext16(abi.read16(rt.r[4] +% 0x1E));
    if (step_u <= 0x15) {
        const target = abi.read32((step_u << 2) +% abi.read32(0x08050484));
        switch (target & ~@as(u32, 1)) {
            0x080504E0 => {
                rt.r[0] = 0xCD;
                if (!abi.call(sound.switchBgmAndSyncVolume, 0x080504E7)) return;
                abi.write8(abi.read32(abi.read32(0x0805052C)) +% 0x40, 0);
                rt.r[0] = abi.read32(0x08050530);
                rt.r[1] = @as(u32, 0x98) << 2;
                rt.r[2] = 0x20;
                if (!dma.copyPaletteCall(0x080504FD)) return;
                rt.r[0] = abi.read32(0x08050534);
                rt.r[1] = abi.read32(0x08050538);
                if (!dma.copyVramCheckedCall(0x08050505)) return;
                finishDesignCardAnimSlot7(1);
                return;
            },
            0x08050504 => {
                finishDesignCardAnimSlot7(1);
                return;
            },
            0x08050546 => {},
            0x08050540 => {
                rt.r[0] = abi.read8(r2_ptr);
                if (!proc.clearProcSlotCall(0x08050547)) return;
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }

    abi.write16(rt.r[4] +% 0x1E, abi.read16(rt.r[4] +% 0x1E) +% 1);
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep40Abi() callconv(.c) void {
    if (!abi.enter(0x0805070A)) return;
    const base = rt.r[2];
    const col_vram: u16 = @truncate(rt.r[3]);
    const s0: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)))));
    const pos0 = (rt.r[6] -% s0) +% rt.r[5];
    abi.write16(((pos0 +% 0x60) << 1) +% base, col_vram);
    abi.write16(((pos0 +% 0x80) << 1) +% base, @truncate(abi.read32(0x08050810)));

    const lim = ((s0 << 1) +% 1) & 0xFFFF;
    var r5_i: u32 = 0;
    if (r5_i < lim) {
        const v8: u16 = @truncate(abi.read32(0x08050814));
        const v12: u16 = @truncate(abi.read32(0x08050818));
        while (r5_i < lim) : (r5_i += 1) {
            const cur_s: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)))));
            const p = (rt.r[6] -% cur_s) +% r5_i;
            abi.write16((p << 1) +% base, v8);
            abi.write16(((p +% 0x20) << 1) +% base, col_vram);
            abi.write16(((p +% 0x40) << 1) +% base, col_vram);
            abi.write16(((p +% 0x60) << 1) +% base, col_vram);
            abi.write16(((p +% 0x80) << 1) +% base, v12);
        }
    }

    const cur_s2: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)))));
    const p_end = (rt.r[6] -% cur_s2) +% r5_i;
    const t_end: u16 = @truncate(abi.read32(0x0805081C));
    abi.write16((p_end << 1) +% base, t_end);
    abi.write16(((p_end +% 0x20) << 1) +% base, t_end -% 3);
    abi.write16(((p_end +% 0x40) << 1) +% base, t_end -% 3);
    abi.write16(((p_end +% 0x60) << 1) +% base, t_end -% 3);
    abi.write16(((p_end +% 0x80) << 1) +% base, t_end +% 1);
    if (!hw.markBgDirtyCall(0x080507FF)) return;

    const r1_cur = abi.read16(rt.r[4] +% 0x1E);
    if (@as(i32, @bitCast(rt.sext16(r1_cur))) <= 0x60) {
        abi.write16(rt.r[4] +% 0x1E, r1_cur +% 1);
    }
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep46Abi() callconv(.c) void {
    if (!abi.enter(0x08050A74)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[8];
    abi.pushRegs(&.{ 7 });
    rt.r[13] -%= 0x4;
    rt.r[4] = rt.r[0];
    const r5_off: u32 = @as(u32, 0xC4) << 1;

    if (abi.read8(abi.read32(0x08050A9C) +% 1) != 2) {
        if (!abi.call(screens.uiSpawnProc50C80Abi, 0x08050A91)) return;
        rt.r[0] = abi.read8(abi.read32(0x08050AA0));
        if (!proc.clearProcSlotCall(0x08050A99)) return;
        rt.r[13] +%= 0x4;
        abi.popRegsSeq(&.{ 3 });
        rt.r[8] = rt.r[3];
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        abi.popReturnTo(0);
        return;
    }

    const step_u: u32 = rt.sext16(abi.read16(rt.r[4] +% 0x1E));
    var inc = true;
    if (step_u <= 0x19) {
        const target = abi.read32((step_u << 2) +% abi.read32(0x08050AB8));
        switch (target & ~@as(u32, 1)) {
            0x08050B24 => {
                const r2_base = abi.read32(0x08050BB8);
                const s1: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)))));
                const pos0 = r5_off -% s1;
                abi.write16((pos0 << 1) +% r2_base, @truncate(abi.read32(0x08050BBC)));
                abi.write16(((pos0 +% 0x20) << 1) +% r2_base, @truncate(abi.read32(0x08050BC0)));

                const lim = ((s1 << 1) +% 1) & 0xFFFF;
                var r3_i: u32 = 1;
                if (r3_i < lim) {
                    const v12: u16 = @truncate(abi.read32(0x08050BC4));
                    const v8: u16 = @truncate(abi.read32(0x08050BC8));
                    while (r3_i < lim) : (r3_i += 1) {
                        const cur_s: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)))));
                        const p_row = (r5_off -% cur_s) +% r3_i;
                        abi.write16((p_row << 1) +% r2_base, v12);
                        abi.write16(((p_row +% 0x20) << 1) +% r2_base, v8);
                    }
                }

                const cur_s2: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)))));
                const p_end = (r5_off -% cur_s2) +% r3_i;
                const end_tile: u16 = @truncate(abi.read32(0x08050BCC));
                abi.write16((p_end << 1) +% r2_base, end_tile);
                abi.write16(((p_end +% 0x20) << 1) +% r2_base, end_tile +% 1);
                if (!hw.markBgDirtyCall(0x08050BB7)) return;
            },
            0x08050C0C => {},
            0x08050C12 => inc = false,
            0x08050BD0, 0x08050BFC => {
                if ((target & ~@as(u32, 1)) == 0x08050BD0) {
                    abi.write8(abi.read32(abi.read32(0x08050C20)) +% 0x2F, 0);
                    rt.r[0] = abi.read32(0x08050C24);
                    rt.r[1] = @as(u32, 0xF8) << 2;
                    rt.r[2] = 0x20;
                    if (!dma.copyPaletteCall(0x08050BE7)) return;

                    abi.write32(rt.r[13], abi.read32(0x08050C2C));
                    rt.r[0] = 0x73;
                    rt.r[1] = 0x61;
                    rt.r[2] = abi.read32(0x08050C28);
                    rt.r[3] = 0xF;
                    if (!abi.call(dialogs.uiDlgAnimSlotSpawn10Abi, 0x08050BF7)) return;
                    abi.write16(rt.r[4] +% 0x1E, abi.read16(rt.r[4] +% 0x1E) +% 1);
                }
                if (abi.read8(abi.read32(abi.read32(0x08050C20)) +% 0x2F) == 0) {
                    inc = false;
                } else {
                    if (!abi.call(screens.uiSpawnProc50C80Abi, 0x08050C0D)) return;
                }
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }

    if (inc) {
        abi.write16(rt.r[4] +% 0x1E, abi.read16(rt.r[4] +% 0x1E) +% 1);
    }
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep48Abi() callconv(.c) void {
    if (!abi.enter(0x08050C84)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[4] = rt.r[0];
    const r5_p = abi.read32(0x08050D00);
    const r6_p = abi.read32(0x08050D04);
    const r7_s: u32 = 0x68;

    const getCardId = struct {
        fn get(p5: u32, p6: u32, stride: u32) u32 {
            const idx = abi.read8(abi.read32(p5) +% 0x2E);
            return abi.read8((@as(u32, idx) *% stride) +% abi.read32(p6) +% 0x1D);
        }
    }.get;

    rt.r[0] = getCardId(r5_p, r6_p, r7_s);
    rt.r[1] = abi.read32(0x08050D08);
    if (!abi.call(dialogs.uiDlgBgTileSetup9Abi, 0x08050CA3)) return;

    rt.r[0] = getCardId(r5_p, r6_p, r7_s);
    if (!abi.call(co.coUnitPalettePtrAbi, 0x08050CB5)) return;
    rt.r[1] = @as(u32, 0xD0) << 2;
    rt.r[2] = 0x20;
    if (!abi.call(dma.copyMaskedVramHalfwordsA, 0x08050CBF)) return;

    abi.write16(rt.r[4] +% 0x1E, 0x50);
    rt.r[0] = abi.read32(0x08050D0C);
    rt.r[1] = @as(u32, 0xA0) << 1;
    rt.r[2] = 0x20;
    if (!abi.call(dma.copyMaskedVramHalfwordsA, 0x08050CCF)) return;

    const r1_p = abi.read32(0x08050D10);
    const mode = abi.read8(r1_p +% 1);
    if (mode == 0) {
        const idx = abi.read8(r1_p +% 2) -% 0x74;
        rt.r[0] = abi.read32((@as(u32, idx) << 2) +% abi.read32(0x08050D2C));
        if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08050D29)) return;
    } else if (mode == 1) {
        const card_id = getCardId(r5_p, r6_p, r7_s);
        const co_base = (@as(u32, card_id) *% 9) << 2;
        const co_ptr = abi.read32(0x08050D70) +% co_base;
        const row = @as(u32, abi.read8(abi.read32(0x08050D74) +% 0x20));
        const off = (@as(u32, abi.read8(co_ptr +% 0xB)) +% ((row << 3) -% row)) << 2;
        rt.r[0] = abi.read32(off +% (abi.read32(0x08050D6C) +% 0x10));
        if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08050D65)) return;
    } else {
        const card_id = getCardId(r5_p, r6_p, r7_s);
        const off = ((@as(u32, card_id) *% 9) << 2) +% (abi.read32(0x08050D14) +% 0x10);
        rt.r[0] = abi.read32(off);
        if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08050CFD)) return;
    }

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep55Abi() callconv(.c) void {
    if (!abi.enter(0x080519B8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[4] = rt.r[0];
    const step: i32 = @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x24)));
    const r6_p: u32 = rt.r[4] +% 0x26;
    var r7_ptr: u32 = abi.read32(0x08051A30);

    switch (step) {
        0 => {
            const half = abi.read8(r6_p) >> 1;
            abi.write8(r6_p, half);
            r7_ptr = abi.read32(0x080519F8);
            if (half == 0) {
                abi.write8(rt.r[4] +% 0x27, 0x28);
                abi.write16(rt.r[4] +% 0x24, abi.read16(rt.r[4] +% 0x24) +% 1);
            }
        },
        1 => {
            const p27 = rt.r[4] +% 0x27;
            const v27 = abi.read8(p27);
            if (v27 == 0) {
                abi.write16(rt.r[4] +% 0x24, abi.read16(rt.r[4] +% 0x24) +% 1);
            } else {
                const half = v27 >> 1;
                abi.write8(p27, half);
                abi.write8(r6_p, abi.read8(r6_p) +% half);
                r7_ptr = abi.read32(0x08051A1C);
            }
        },
        2 => {
            const half = abi.read8(r6_p) >> 1;
            abi.write8(r6_p, half);
            r7_ptr = abi.read32(0x08051A6C);
            if (half == 0) {
                const p28 = rt.r[4] +% 0x28;
                rt.r[0] = 0x50;
                rt.r[1] = @as(u32, abi.read8(p28)) +% 3;
                if (!math.divSigned32Call(0x08051A55)) return;
                abi.write8(rt.r[4] +% 0x27, @truncate(rt.r[0]));
                const c28 = abi.read8(p28);
                if (c28 > 9) {
                    abi.write8(rt.r[4] +% 0x29, @truncate((@as(u32, c28) *% 3) << 2));
                    abi.write16(rt.r[4] +% 0x24, abi.read16(rt.r[4] +% 0x24) +% 1);
                } else {
                    abi.write8(p28, c28 +% 1);
                    abi.write16(rt.r[4] +% 0x24, abi.read16(rt.r[4] +% 0x24) -% 1);
                }
            }
        },
        3 => {
            r7_ptr = abi.read32(0x08051AF0);
            const p2a = abi.read32(r7_ptr) +% 0x2A;
            if (abi.read8(p2a) == 0 and abi.read16(rt.r[4] +% 0x22) == 3) {
                const f4 = abi.read32(0x08051AF4);
                abi.write8(f4, abi.read8(f4) +% 1);
                abi.write8(p2a, abi.read8(p2a) +% 1);
            }
            const p29 = rt.r[4] +% 0x29;
            const dec = abi.read8(p29) -% 1;
            abi.write8(p29, dec);
            if (dec == 0) {
                abi.write8(rt.r[4] +% 0x28, 0);
                abi.write16(rt.r[4] +% 0x24, abi.read16(rt.r[4] +% 0x24) -% 2);
            }
        },
        else => {
            abi.write16(rt.r[4] +% 0x24, abi.read16(rt.r[4] +% 0x24) +% 1);
        },
    }

    rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% 0x1E));
    rt.r[1] = (abi.read16(abi.read32(r7_ptr) +% 0x20) -% abi.read8(r6_p)) & 0xFF;
    rt.r[2] = abi.read32(0x08051AF8);
    rt.r[3] = ((@as(u32, abi.read16(rt.r[4] +% 0x22)) << 20) +% abi.read32(0x08051AFC)) >> 16;
    if (!hw.drawDispatchCall(0x08051AEB)) return;

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep58Abi() callconv(.c) void {
    if (!abi.enter(0x08051D2C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r6_p = abi.read32(0x08051D88);
    const r4_st = abi.read32(r6_p);
    abi.write16(r4_st +% 0x24, abi.read16(r4_st +% 0x24) -% 1);
    rt.r[0] = rt.sext16(abi.read16(r4_st +% 0x24));
    rt.r[1] = 0x28;
    if (!math.divSigned32Call(0x08051D43)) return;

    const q_s: i32 = @bitCast(rt.r[0] << 16);
    var step_y: u32 = (rt.r[0] << 16) >> 16;
    if (q_s <= 0) {
        abi.write16(r4_st +% 0x24, 1);
        step_y = 1;
    }

    rt.r[0] = rt.sext16(abi.read16(abi.read32(0x08051D8C)));
    if (!abi.call(proc.procAnimPosYSetAbi, 0x08051D5B)) return;

    var cur_y: u32 = (rt.r[0] << 16) >> 16;
    const st2 = abi.read32(r6_p);
    const r4_cnt = abi.read16(st2 +% 0x26);
    const cur_s: i32 = @bitCast(rt.asrConst(cur_y << 16, 16));
    const dy_s: i32 = @bitCast(rt.asrConst(step_y << 16, 16));

    var r3_lim: i32 = undefined;
    var next_s: i32 = undefined;
    if ((r4_cnt & 1) == 0) {
        next_s = @as(i16, @truncate(cur_s -% dy_s));
        r3_lim = @bitCast(abi.read32(0x08051D90));
        if (next_s < r3_lim) {
            cur_y = @as(u32, 0xFF) << 8;
        } else {
            cur_y = @as(u32, @bitCast(next_s)) & 0xFFFF;
        }
    } else {
        next_s = @as(i16, @truncate(cur_s +% dy_s));
        r3_lim = @as(u32, 0x80) << 1;
        if (next_s > r3_lim) {
            cur_y = @bitCast(r3_lim);
        } else {
            cur_y = @as(u32, @bitCast(next_s)) & 0xFFFF;
        }
    }

    const r1_chk: i32 = @bitCast(rt.asrConst(cur_y << 16, 16));
    if (r1_chk == r3_lim) {
        abi.write16(st2 +% 0x26, r4_cnt +% 1);
    }

    const r4_obj = abi.read32(0x08051DE0);
    rt.r[0] = rt.sext16(abi.read16(r4_obj));
    rt.r[1] = @bitCast(r1_chk);
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x08051DC9)) return;

    if (abi.read16(abi.read32(abi.read32(0x08051DE4)) +% 0x26) == 0xA) {
        rt.r[0] = abi.read8(r4_obj);
        if (!proc.clearProcSlotCall(0x08051DD9)) return;
    }

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep1Abi() callconv(.c) void {
    if (!abi.enter(0x08050000)) return;
    rt.r[4] = 2;
    rt.r[3] = 0x20;
    finishDesignCardStep2();
}

fn runDesignCardTileSweep(r4_ptr: u32, r5_start: u32, r6_base: u32, base_addr: u32, col_vram: u16) void {
    const s0: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(r4_ptr +% 0x1E)))));
    const pos0 = (r6_base -% s0) +% r5_start;
    abi.write16(((pos0 +% 0x60) << 1) +% base_addr, col_vram);
    abi.write16(((pos0 +% 0x80) << 1) +% base_addr, @truncate(abi.read32(0x08050810)));

    const lim = ((s0 << 1) +% 1) & 0xFFFF;
    var r5_i: u32 = 0;
    if (r5_i < lim) {
        const v8: u16 = @truncate(abi.read32(0x08050814));
        const v12: u16 = @truncate(abi.read32(0x08050818));
        while (r5_i < lim) : (r5_i += 1) {
            const cur_s: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(r4_ptr +% 0x1E)))));
            const p = (r6_base -% cur_s) +% r5_i;
            abi.write16((p << 1) +% base_addr, v8);
            abi.write16(((p +% 0x20) << 1) +% base_addr, col_vram);
            abi.write16(((p +% 0x40) << 1) +% base_addr, col_vram);
            abi.write16(((p +% 0x60) << 1) +% base_addr, col_vram);
            abi.write16(((p +% 0x80) << 1) +% base_addr, v12);
        }
    }

    const cur_s2: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(r4_ptr +% 0x1E)))));
    const p_end = (r6_base -% cur_s2) +% r5_i;
    const t_end: u16 = @truncate(abi.read32(0x0805081C));
    abi.write16((p_end << 1) +% base_addr, t_end);
    abi.write16(((p_end +% 0x20) << 1) +% base_addr, t_end -% 3);
    abi.write16(((p_end +% 0x40) << 1) +% base_addr, t_end -% 3);
    abi.write16(((p_end +% 0x60) << 1) +% base_addr, t_end -% 3);
    abi.write16(((p_end +% 0x80) << 1) +% base_addr, t_end +% 1);
    _ = hw.markBgDirtyCall(0x080507FF);
}

pub fn uiDlgDesignCardStep39Abi() callconv(.c) void {
    if (!abi.enter(0x08050670)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    rt.r[13] -%= 0x4;
    rt.r[4] = rt.r[0];

    const step_s: i32 = @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)));
    if (step_s >= 0 and step_s <= 7) {
        if (step_s == 0) {
            const p = abi.read8(abi.read32(0x08050800) +% (@as(u32, 0xA9) << 2));
            rt.r[0] = (@as(u32, p) << 5) +% abi.read32(0x08050804);
            rt.r[1] = @as(u32, 0xC0) << 2;
            rt.r[2] = 0x20;
            if (!dma.copyPaletteCall(0x080506D5)) return;
        }
        const base = abi.read32(0x08050808);
        const s_u: u32 = @bitCast(step_s);
        const pos = 0xE8 -% s_u;
        const col_vram: u16 = @as(u16, 0x80) << 7;
        abi.write16((pos << 1) +% base, @truncate(abi.read32(0x0805080C)));
        abi.write16(((pos +% 0x20) << 1) +% base, col_vram);
        abi.write16(((pos +% 0x40) << 1) +% base, col_vram);
        runDesignCardTileSweep(rt.r[4], 0, 0xE8, base, col_vram);
    } else if (step_s == 8) {
        if (!abi.call(screens.uiSpawnProc50630Abi, 0x08050825)) return;
    } else if (step_s == 0x30 or step_s == 0x40 or step_s == 0x50) {
        const y: u32 = switch (step_s) {
            0x30 => 0x41,
            0x40 => 0x49,
            else => 0x51,
        };
        const a2: u32 = switch (step_s) {
            0x30 => 0x08050834,
            0x40 => 0x08050848,
            else => 0x08050864,
        };
        const sp0: u32 = switch (step_s) {
            0x30 => 0x08050838,
            0x40 => 0x0805084C,
            else => 0x08050868,
        };
        abi.write32(rt.r[13], abi.read32(sp0));
        rt.r[0] = 0x20;
        rt.r[1] = y;
        rt.r[2] = abi.read32(a2);
        rt.r[3] = 0x8;
        if (!abi.call(dialogs.uiDlgAnimSlotSpawn8Abi, 0x08050861)) return;
    } else if (step_s == 0x60) {
        rt.r[0] = abi.read32(0x08050890);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08050875)) return;
    }

    const r1_cur = abi.read16(rt.r[4] +% 0x1E);
    if (@as(i32, @bitCast(rt.sext16(r1_cur))) <= 0x60) {
        abi.write16(rt.r[4] +% 0x1E, r1_cur +% 1);
    }
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

fn finishDesignCardStep43From(stage: u2) void {
    var r1_p: u32 = rt.r[1];
    var r2_stride: u32 = rt.r[2];
    var r3_base: u32 = rt.r[3];
    if (stage == 0) {
        abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
        rt.r[7] = rt.r[10];
        rt.r[6] = rt.r[9];
        rt.r[5] = rt.r[8];
        abi.pushRegs(&.{ 5, 6, 7 });
        rt.r[13] -%= 0x14;
        rt.r[9] = rt.r[0];
        abi.write32(rt.r[13] +% 0x8, 0x3E);
        rt.r[4] = rt.r[13];

        r1_p = abi.read32(abi.read32(0x08050948)) +% 0x2E;
        r3_base = abi.read32(abi.read32(0x0805094C));
        r2_stride = 0x68;
        const card_off0 = @as(u32, abi.read8(r1_p)) *% r2_stride +% r3_base;
        abi.write16(rt.r[4] +% 0x0, abi.read8(card_off0 +% 0x2F));
    } else if (stage == 1) {
        abi.write16(rt.r[4] +% 0x0, abi.read8(rt.r[0]));
    }

    if (stage <= 1) {
        const card_off1 = @as(u32, abi.read8(r1_p)) *% r2_stride +% r3_base;
        rt.r[0] = abi.read8(card_off1 +% 0x30);
    }

    abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[0]));
    const card_off2 = @as(u32, abi.read8(r1_p)) *% r2_stride +% r3_base;
    abi.write16(rt.r[4] +% 0x4, abi.read8(card_off2 +% 0x31));

    const r0_lim = (@as(u32, abi.read16(rt.r[9] +% 0x1E)) << 17) >> 16;
    abi.write32(rt.r[13] +% 0x10, r0_lim);

    if (r0_lim > 0x64) {
        abi.write32(rt.r[13] +% 0x10, 0x65);
    } else {
        const v0 = abi.read16(rt.r[13]);
        const v2 = abi.read16(rt.r[13] +% 2);
        const v4 = abi.read16(rt.r[13] +% 4);
        if (v0 != 0 or v2 != 0 or v4 != 0) {
            if ((abi.read32(abi.read32(0x08050950)) & 3) == 0) {
                if (!sound.playSfxCall(0x7C, 0x0805093F)) return;
            }
            abi.write16(rt.r[9] +% 0x1E, abi.read16(rt.r[9] +% 0x1E) +% 1);
        }
    }

    abi.write32(rt.r[13] +% 0xC, 0);
    var r10_i: u32 = 0;
    while (r10_i <= 2) {
        var r4_val: u32 = abi.read16((r10_i << 1) +% rt.r[13]);
        if (abi.read16(rt.r[9] +% 0x20) == 0) {
            const cap = abi.read32(rt.r[13] +% 0x10);
            if (r4_val < cap) {
                const c = (abi.read32(rt.r[13] +% 0xC) +% 1) & 0xFFFF;
                abi.write32(rt.r[13] +% 0xC, c);
                if (c == 3) {
                    abi.write16(rt.r[9] +% 0x20, 1);
                    rt.r[0] = abi.read32(0x08050994);
                    rt.r[1] = 0;
                    if (!proc.spawnProcCall(0x08050991)) return;
                }
            } else {
                r4_val = cap;
            }
        }

        if (r4_val != 0) {
            const r7_p = abi.read32(0x08050A40);
            const r5_y: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(@truncate(abi.read32(rt.r[13] +% 0x8))))));
            const r8_cb = abi.read32(0x08050A44);
            rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(r7_p) +% 0x30))));
            rt.r[1] = r5_y;
            rt.r[2] = abi.read32(0x08050A48);
            rt.r[3] = r8_cb;
            if (!hw.drawDispatchCall(0x080509BB)) return;

            rt.r[0] = r4_val;
            rt.r[1] = 0x18;
            if (!math.divUnsigned32Call(0x080509C3)) return;
            const q24 = (rt.r[0] << 16) >> 16;
            if (q24 != 0) {
                rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(r7_p) +% 0x38))));
                rt.r[1] = r5_y;
                rt.r[2] = abi.read32((q24 << 2) +% abi.read32(0x08050A4C));
                rt.r[3] = r8_cb;
                if (!hw.drawDispatchCall(0x080509E5)) return;
            }

            rt.r[0] = r4_val;
            rt.r[1] = 0x18;
            if (!math.modUnsigned32Call(0x080509ED)) return;
            rt.r[0] = (rt.r[0] << 16) >> 16;
            rt.r[1] = 3;
            if (!math.divUnsigned32Call(0x080509F7)) return;
            const rem_idx = (rt.r[0] << 16) >> 16;
            rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(@truncate((q24 << 3) +% (abi.read16(r7_p) +% 0x38))))));
            rt.r[1] = r5_y;
            rt.r[2] = abi.read32((rem_idx << 2) +% abi.read32(0x08050A50));
            rt.r[3] = r8_cb;
            if (!hw.drawDispatchCall(0x08050A17)) return;
        }

        abi.write32(rt.r[13] +% 0x8, (abi.read32(rt.r[13] +% 0x8) +% 8) & 0xFFFF);
        r10_i = (r10_i +% 1) & 0xFFFF;
    }

    rt.r[13] +%= 0x14;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep42Abi() callconv(.c) void {
    if (!abi.enter(0x080508B4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[0] = abi.read8(rt.r[4]);
    rt.r[6] = abi.read32(0x08050AF0);
    rt.r[1] = 0;
    finishDesignCardStep43From(0);
}

pub fn uiDlgDesignCardStep43Abi() callconv(.c) void {
    if (!abi.enter(0x080508C0)) return;
    finishDesignCardStep43From(0);
}

pub fn uiDlgDesignCardStep44Abi() callconv(.c) void {
    if (!abi.enter(0x080508EA)) return;
    finishDesignCardStep43From(1);
}

pub fn uiDlgDesignCardStep45Abi() callconv(.c) void {
    if (!abi.enter(0x080508FA)) return;
    finishDesignCardStep43From(2);
}

pub fn uiDlgDesignCardStep52Abi() callconv(.c) void {
    if (!abi.enter(0x08050F4C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0x4;

    var r5_ptr = abi.read32(0x080510E4);
    var idx: i32 = 0;
    while (idx < @as(i32, abi.read8(abi.read32(r5_ptr) +% 0x45))) : (idx += 1) {
        const idx_u: u32 = @bitCast(idx);
        const card_base = abi.read32(abi.read32(0x080510E8));
        const r9_v: u32 = (abi.read8((idx_u *% 0x68) +% card_base +% 0x68 +% 0x1A) +% 3) & 0xFF;
        const r7_y: u32 = @bitCast(@as(i32, @bitCast(rt.asrConst((idx_u << 21) +% (@as(u32, 0x80) << 14), 16))));
        const tile_hi: u32 = @bitCast(@as(i32, @bitCast(rt.asrConst(r9_v << 24, 12))));

        var r3_x: u32 = 0x54;
        var r6_ch: u32 = abi.read8(abi.read32(r5_ptr) +% 0x41 +% idx_u);
        const ch_s: i32 = @as(i8, @bitCast(@as(u8, @truncate(r6_ch))));
        if (ch_s > 0x31) {
            r6_ch = (r6_ch -% 0x32) & 0xFF;
            rt.r[0] = 0x54;
            rt.r[1] = r7_y;
            rt.r[2] = abi.read32(0x080510F0);
            rt.r[3] = (tile_hi | abi.read32(0x080510EC)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x08050FC1)) return;
            r3_x = 0x6F;
        }

        abi.write32(rt.r[13], r3_x);
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(@as(u8, @truncate(r6_ch))))));
        rt.r[1] = 0xA;
        if (!math.divSigned32Call(0x08050FCF)) return;
        const q_s: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
        var j: i32 = 0;
        while (j < q_s) : (j += 1) {
            rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(@truncate(r3_x)))));
            rt.r[1] = r7_y;
            rt.r[2] = abi.read32(0x080510F0);
            rt.r[3] = (tile_hi | abi.read32(0x080510F4)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x08051007)) return;
            r3_x = (r3_x +% 0x13) & 0xFFFF;
        }

        abi.write32(rt.r[13], r3_x);
        rt.r[0] = abi.read8(abi.read32(abi.read32(0x080510E4)) +% 0x41 +% idx_u);
        rt.r[1] = 0xA;
        if (!math.modUnsigned32Call(0x08051033)) return;
        var rem_s: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
        if (rem_s > 4) {
            rem_s -= 5;
            rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(@truncate(r3_x)))));
            rt.r[1] = r7_y;
            rt.r[2] = abi.read32(0x080510FC);
            rt.r[3] = (tile_hi | abi.read32(0x080510F8)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x0805106B)) return;
            r3_x = (r3_x +% 0xF) & 0xFFFF;
        }

        var k: i32 = 0;
        while (k < rem_s) : (k += 1) {
            rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(@truncate(r3_x)))));
            rt.r[1] = r7_y;
            rt.r[2] = abi.read32(0x080510FC);
            rt.r[3] = (tile_hi | abi.read32(0x08051100)) & 0xFFFF;
            if (!hw.drawDispatchCall(0x080510A7)) return;
            r3_x = (r3_x +% 0xB) & 0xFFFF;
        }

        r5_ptr = abi.read32(0x080510E4);
    }

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep60Abi() callconv(.c) void {
    if (!abi.enter(0x08051E68)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0x4;

    const r4_st = abi.read32(0x08051EB0);
    abi.write16(abi.read32(r4_st) +% 0x22, 0xC8);
    rt.r[0] = abi.read32(0x08051EB4);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08051E83)) return;

    const p_b8 = abi.read32(0x08051EB8);
    abi.write8(p_b8 +% 1, (abi.read8(p_b8 +% 1) & 0x3F) | 0x40);
    const p_bc = abi.read32(0x08051EBC);
    abi.write8(p_bc +% 1, abi.read8(p_bc +% 1) & 0xFB);

    const p_c0 = abi.read32(0x08051EC0);
    if (abi.read8(p_c0 +% 1) != 0) {
        abi.write16(abi.read32(r4_st) +% 0x28, abi.read8(abi.read32(0x08051F50)));
    } else {
        abi.write16(abi.read32(r4_st) +% 0x28, abi.read8(p_c0 +% 2) -% 0x74);
    }

    const r7_p = abi.read32(0x08051F58);
    const v5c: u16 = @truncate(abi.read32(0x08051F5C));
    abi.write16(abi.read32(r7_p) +% 0x20, v5c);
    abi.write16(abi.read32(0x08051F54), v5c);
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x08051EDD)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x08051EE1)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x08051EE5)) return;
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08051EE9)) return;

    const r4_dst = abi.read32(0x08051F60);
    const r5_fill: u32 = @as(u32, 0xA0) << 7;
    abi.write32(rt.r[13], r5_fill);
    rt.r[0] = r4_dst;
    rt.r[1] = abi.read32(0x08051F64);
    rt.r[2] = 0;
    rt.r[3] = 0xC;
    if (!hw.copyTileRectCall(0x08051EFD)) return;

    rt.r[0] = r4_dst;
    rt.r[1] = abi.read32(0x08051F68);
    rt.r[2] = @as(u32, 0x80) << 4;
    if (!dma.copyAutoAbiCall(0x08051F09)) return;

    const r10_vram: u32 = @as(u32, 0xC0) << 19;
    rt.r[0] = abi.read32(0x08051F6C);
    rt.r[1] = r10_vram;
    if (!hw.syncDisplayRegCall(0x08051F15)) return;

    rt.r[0] = abi.read32(0x08051F70);
    rt.r[1] = 0xA0;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08051F1F)) return;

    abi.write32(rt.r[13], r5_fill);
    rt.r[0] = r4_dst;
    rt.r[1] = abi.read32(0x08051F74);
    rt.r[2] = 0;
    rt.r[3] = 0xC;
    if (!hw.copyTileRectCall(0x08051F2D)) return;

    rt.r[0] = 0x8;
    rt.r[1] = 0x1;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload10Abi, 0x08051F35)) return;

    const r1_idx = abi.read16(abi.read32(r7_p) +% 0x28);
    if (r1_idx +% 1 <= 9) {
        rt.r[0] = (@as(u32, r1_idx) << 9) +% abi.read32(0x08051F78);
        rt.r[1] = abi.read32(0x08051F7C);
        rt.r[2] = @as(u32, 0x80) << 2;
        if (!dma.copyAutoAbiCall(0x08051F4F)) return;
    } else {
        const r8_dst = abi.read32(0x08052014);
        var k: u32 = 0;
        while (k <= 3) : (k += 1) {
            const num = abi.read16(abi.read32(r7_p) +% 0x28) +% 1;
            rt.r[0] = num;
            rt.r[1] = 0xA;
            if (!math.divSigned32Call(0x08051F99)) return;
            rt.r[0] = (((rt.r[0] << 3) +% ((k << 1) +% 0x90)) << 5) +% r8_dst;
            rt.r[1] = (((k << 2) +% 0x41) << 5) +% r10_vram;
            rt.r[2] = 0x40;
            if (!dma.copyAutoAbiCall(0x08051FB5)) return;

            rt.r[0] = abi.read16(abi.read32(r7_p) +% 0x28) +% 1;
            rt.r[1] = 0xA;
            if (!math.modSigned32Call(0x08051FC3)) return;
            rt.r[0] = (((rt.r[0] << 3) +% ((k << 1) +% 0x90)) << 5) +% r8_dst;
            rt.r[1] = (((k << 2) +% 0x43) << 5) +% r10_vram;
            rt.r[2] = 0x40;
            if (!dma.copyAutoAbiCall(0x08051FD9)) return;
        }
    }

    if (abi.read8(abi.read32(0x08052018) +% 1) == 0) {
        const p28 = abi.read16(abi.read32(abi.read32(0x08052020)) +% 0x28);
        rt.r[0] = abi.read32((@as(u32, p28) << 2) +% abi.read32(0x0805201C));
        rt.r[1] = abi.read32(0x08052024);
        if (!hw.syncDisplayRegCall(0x08051FFF)) return;
        const p28b = abi.read16(abi.read32(abi.read32(0x08052020)) +% 0x28);
        rt.r[0] = abi.read32((@as(u32, p28b) << 2) +% abi.read32(0x08052028));
        rt.r[1] = abi.read32(0x0805202C);
        if (!hw.syncDisplayRegCall(0x08052011)) return;
    } else {
        rt.r[0] = abi.read8(abi.read32(0x08052064) +% 0x20);
        if (!abi.call(uiDlgDesignCardStep59Abi, 0x0805203B)) return;
        rt.r[1] = abi.read32(0x08052068);
        if (!hw.syncDisplayRegCall(0x08052041)) return;
        rt.r[0] = abi.read32(abi.read32(0x0805206C));
        rt.r[1] = abi.read32(0x08052070);
        if (!hw.syncDisplayRegCall(0x0805204B)) return;
    }

    rt.r[0] = abi.read32(0x08052074);
    rt.r[1] = @as(u32, 0xB0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08052057)) return;

    var co_id: u32 = 0;
    if (abi.read8(abi.read32(0x08052078) +% 1) != 0) {
        if (!abi.call(dialogs.uiDlgResultMenuStep95Abi, 0x08052081)) return;
        co_id = rt.r[0] & 0xFF;
    }
    rt.r[0] = co_id;
    rt.r[1] = 0x60;
    if (!abi.call(dialogs.uiDlgBgTileSetup9Abi, 0x0805208D)) return;
    rt.r[0] = co_id;
    if (!abi.call(co.coUnitPalettePtrAbi, 0x08052093)) return;
    rt.r[1] = @as(u32, 0xE8) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0805209D)) return;

    if (!hw.markDisplayDirtyCall(0x080520A1)) return;
    if (!hw.markBgDirtyCall(0x080520A5)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080520A9)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x080520AD)) return;

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

fn designCardSettleTowardZero(addr: u32) bool {
    const val: i32 = @bitCast(rt.sext16(abi.read16(addr)));
    if (val == 0) return false;
    const adj: i32 = @as(i32, @intFromBool(val < 0));
    abi.write16(addr, @truncate(@as(u32, @bitCast(@divTrunc(val +% adj, 2)))));
    return true;
}

pub fn uiDlgDesignCardStep53Abi() callconv(.c) void {
    if (!abi.enter(0x08051104)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    rt.r[13] -%= 0x8;
    const r6_obj = rt.r[0];

    const step_s: i32 = @bitCast(rt.sext16(abi.read16(r6_obj +% 0x1E)));
    if (step_s >= 0 and step_s <= 9) {
        switch (step_s) {
            0 => {
                if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08051155)) return;
                const cnt: u8 = @truncate(rt.r[0]);
                const p_244 = abi.read32(0x08051244);
                const st0 = abi.read32(p_244);
                abi.write8(st0 +% 0x45, cnt);
                abi.write16(st0 +% 0x38, 0x18);
                abi.write16(st0 +% 0x3A, 0x18);
                abi.write16(st0 +% 0x3C, 0x8);
                abi.write16(st0 +% 0x3E, 0x20);

                var i: u32 = 0;
                while (i < abi.read8(abi.read32(p_244) +% 0x45)) : (i += 1) {
                    const st_i = abi.read32(p_244);
                    abi.write16(st_i +% 0x30 +% (i << 1), 0xE0);
                    abi.write8(st_i +% 0x41 +% i, 0);
                }

                const p_248 = abi.read32(0x08051248);
                const p_24c = abi.read32(0x0805124C);
                rt.r[0] = (@as(u32, abi.read8(p_248 +% (@as(u32, 0xC5) << 2))) << 5) +% p_24c;
                rt.r[1] = @as(u32, 0xC0) << 2;
                rt.r[2] = 0x20;
                if (!dma.copyPaletteCall(0x080511B9)) return;

                rt.r[0] = (@as(u32, abi.read8(p_248 +% 0x4)) << 5) +% p_24c;
                rt.r[1] = @as(u32, 0xC8) << 2;
                rt.r[2] = 0x20;
                if (!dma.copyPaletteCall(0x080511C9)) return;

                const r5_254 = abi.read32(0x08051254);
                var j: u32 = 0;
                while (j < abi.read8(abi.read32(p_244) +% 0x45)) : (j += 1) {
                    const card_off = (j *% 0x68) +% abi.read32(r5_254) +% 0x68;
                    rt.r[0] = abi.read8(card_off +% 0x1D);
                    rt.r[1] = ((j << 20) +% abi.read32(0x08051258)) >> 16;
                    if (!abi.call(co.coTagTilesUploadAbi, 0x080511FD)) return;

                    const card_off2 = (j *% 0x68) +% abi.read32(r5_254) +% 0x68;
                    rt.r[0] = abi.read8(card_off2 +% 0x1D);
                    rt.r[1] = j +% 0xA;
                    if (!abi.call(co.coUnitPaletteUploadSlotAbi, 0x0805120D)) return;
                }

                if (!abi.call(dialogs.uiDlgDmaPaletteUpload27Abi, 0x08051223)) return;
                rt.r[0] = abi.read32(0x0805125C);
                rt.r[1] = @as(u32, 0xF8) << 2;
                rt.r[2] = 0x20;
                if (!dma.copyPaletteCall(0x0805122F)) return;

                rt.r[0] = abi.read32(0x08051260);
                rt.r[1] = @as(u32, 0xA0) << 2;
                rt.r[2] = 0x80;
                if (!dma.copyPaletteCall(0x0805123B)) return;

                abi.write16(r6_obj +% 0x20, 0);
                abi.write16(r6_obj +% 0x22, 0);
                abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
            },
            1 => {
                if (rt.sext16(abi.read16(r6_obj +% 0x22)) == 0) {
                    if (!sound.playSfxCall(0x72, 0x08051273)) return;
                    abi.write16(r6_obj +% 0x22, abi.read16(r6_obj +% 0x22) +% 1);
                }
                const st_p = abi.read32(abi.read32(0x08051298));
                const idx: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20)))));
                const slot_addr = st_p +% 0x30 +% (idx << 1);
                const v: i32 = @bitCast(rt.sext16(abi.read16(slot_addr)));
                if (v == 0) {
                    abi.write16(r6_obj +% 0x22, 0);
                    abi.write16(r6_obj +% 0x20, abi.read16(r6_obj +% 0x20) +% 1);
                } else {
                    const adj: i32 = @as(i32, @intFromBool(v < 0));
                    abi.write16(slot_addr, @truncate(@as(u32, @bitCast(@divTrunc(v +% adj, 2)))));
                }
                const cnt = @as(i32, abi.read8(abi.read32(abi.read32(0x080512C4)) +% 0x45));
                if (@as(i32, @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20)))) >= cnt) {
                    abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
                    abi.write16(r6_obj +% 0x20, 0);
                }
            },
            2 => {
                const st_p = abi.read32(abi.read32(0x08051324));
                _ = designCardSettleTowardZero(st_p +% 0x38);
                _ = designCardSettleTowardZero(st_p +% 0x3A);
                _ = designCardSettleTowardZero(st_p +% 0x3C);
                _ = designCardSettleTowardZero(st_p +% 0x3E);
                if (abi.read32(st_p +% 0x38) == 0 and abi.read32(st_p +% 0x3C) == 0) {
                    abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
                    abi.write16(r6_obj +% 0x20, 0);
                }
            },
            3 => {
                const st_ptr = abi.read32(0x080513D8);
                const dst_base = abi.read32(0x080513DC);
                const fill_arg = abi.read32(0x080513E0);
                var i: u32 = 0;
                while (i < abi.read8(abi.read32(st_ptr) +% 0x45)) : (i += 1) {
                    const row = ((i << 26) +% (@as(u32, 0xC0) << 19)) >> 24;
                    const cur20: i32 = @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20)));
                    const cur20_u: u32 = @bitCast(cur20);
                    if (cur20 <= 2) {
                        abi.write32(rt.r[13], fill_arg);
                        rt.r[0] = dst_base;
                        rt.r[1] = abi.read32(0x080513E4);
                        rt.r[2] = (3 -% cur20_u) & 0xFFFF;
                        rt.r[3] = row;
                        if (!hw.copyTileRectCall(0x08051365)) return;

                        abi.write32(rt.r[13], fill_arg);
                        rt.r[0] = dst_base;
                        rt.r[1] = abi.read32(0x080513E8);
                        rt.r[2] = (4 -% @as(u32, abi.read16(r6_obj +% 0x20))) & 0xFFFF;
                        rt.r[3] = row;
                        if (!hw.copyTileRectCall(0x0805137B)) return;
                    } else if (cur20 <= 0x16) {
                        abi.write32(rt.r[13], fill_arg);
                        rt.r[0] = dst_base;
                        rt.r[1] = abi.read32(0x080513E8);
                        rt.r[2] = (cur20_u +% 5) & 0xFFFF;
                        rt.r[3] = row;
                        if (!hw.copyTileRectCall(0x08051397)) return;

                        abi.write32(rt.r[13], fill_arg);
                        rt.r[0] = dst_base;
                        rt.r[1] = abi.read32(0x080513EC);
                        rt.r[2] = (@as(u32, abi.read16(r6_obj +% 0x20)) +% 6) & 0xFFFF;
                        rt.r[3] = row;
                        if (!hw.copyTileRectCall(0x080513AB)) return;
                    }
                }
                if (!hw.markBgDirtyCall(0x080513C1)) return;
                const next20: i32 = @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20) +% 1));
                abi.write16(r6_obj +% 0x20, @truncate(@as(u32, @bitCast(next20))));
                if (next20 > 0x17) {
                    abi.write16(r6_obj +% 0x20, 0);
                    abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
                }
            },
            4 => {
                if ((abi.read32(abi.read32(0x08051460)) & 3) == 0) {
                    const cur20: i32 = @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20)));
                    if (cur20 >= 0) {
                        const p41 = abi.read32(abi.read32(0x08051464)) +% 0x41 +% @as(u32, @bitCast(cur20));
                        abi.write8(p41, abi.read8(p41) +% 1);
                    }
                    const p41_2 = abi.read32(abi.read32(0x08051464)) +% 0x41 +% @as(u32, @bitCast(cur20));
                    const cap = abi.read8((@as(u32, @bitCast(cur20)) *% 0x68) +% abi.read32(abi.read32(0x08051468)) +% 0x68 +% 0x10);
                    if (abi.read8(p41_2) >= cap) {
                        abi.write8(p41_2, cap);
                        const next20 = abi.read16(r6_obj +% 0x20) +% 1;
                        abi.write16(r6_obj +% 0x20, next20);
                        const cnt = @as(i32, abi.read8(abi.read32(abi.read32(0x08051464)) +% 0x45));
                        if (@as(i32, @bitCast(rt.sext16(next20))) == cnt) {
                            abi.write16(r6_obj +% 0x20, 0);
                            abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
                        }
                    } else {
                        if ((abi.read16(abi.read32(abi.read32(0x08051460)) +% 0x4) & 8) == 0) {
                            if (!sound.playSfxCall(0x80, 0x08051473)) return;
                        } else {
                            if (!sound.playSfxCall(0x6F, 0x0805145F)) return;
                        }
                    }
                }
            },
            5 => {
                if ((abi.read16(abi.read32(abi.read32(0x080514A0)) +% 0x4) & 1) != 0) {
                    const next20 = abi.read16(r6_obj +% 0x20) +% 1;
                    abi.write16(r6_obj +% 0x20, next20);
                    if (@as(i32, @bitCast(rt.sext16(next20))) > 0x78) {
                        abi.write16(r6_obj +% 0x20, 0);
                        abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
                    }
                }
            },
            6 => {
                const st_p = abi.read32(abi.read32(0x080514F4));
                inline for ([_]struct { off: u32, lim: u16 }{
                    .{ .off = 0x38, .lim = 0x18 },
                    .{ .off = 0x3A, .lim = 0x18 },
                    .{ .off = 0x3C, .lim = 0x8 },
                    .{ .off = 0x3E, .lim = 0x20 },
                }) |f| {
                    const cur = abi.read16(st_p +% f.off);
                    if (cur != f.lim) abi.write16(st_p +% f.off, cur +% 1);
                }
                if (abi.read32(st_p +% 0x38) == abi.read32(0x080514F8) and
                    abi.read32(st_p +% 0x3C) == abi.read32(0x080514FC))
                {
                    abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
                }
            },
            7 => {
                const st_ptr = abi.read32(0x08051620);
                const r4_dst = abi.read32(0x08051624);
                const r8_fill = abi.read32(0x08051628);
                var i: u32 = 0;
                while (i < abi.read8(abi.read32(st_ptr) +% 0x45)) : (i += 1) {
                    const row = ((i << 26) +% (@as(u32, 0xC0) << 19)) >> 24;
                    const cur20: i32 = @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20)));
                    const cur20_u: u32 = @bitCast(cur20);
                    if (cur20 <= 1) {
                        abi.write32(rt.r[13], 2);
                        abi.write32(rt.r[13] +% 4, @as(u32, 0xBA) << 1);
                        rt.r[0] = r4_dst;
                        rt.r[1] = (cur20_u +% 1) & 0xFFFF;
                        rt.r[2] = row;
                        rt.r[3] = 1;
                        if (!hw.fillTileRectCall(0x08051547)) return;

                        abi.write32(rt.r[13], r8_fill);
                        rt.r[0] = r4_dst;
                        rt.r[1] = abi.read32(0x0805162C);
                        rt.r[2] = (@as(u32, abi.read16(r6_obj +% 0x20)) +% 2) & 0xFFFF;
                        rt.r[3] = row;
                        if (!hw.copyTileRectCall(0x0805155D)) return;

                        abi.write32(rt.r[13], r8_fill);
                        rt.r[0] = r4_dst;
                        rt.r[1] = abi.read32(0x08051630);
                        rt.r[2] = (@as(u32, abi.read16(r6_obj +% 0x20)) +% 3) & 0xFFFF;
                        rt.r[3] = row;
                        if (!hw.copyTileRectCall(0x08051573)) return;
                    } else if (cur20 <= 0x15) {
                        abi.write32(rt.r[13], 2);
                        abi.write32(rt.r[13] +% 4, @as(u32, 0xBA) << 1);
                        rt.r[0] = r4_dst;
                        rt.r[1] = (0x1C -% cur20_u) & 0xFFFF;
                        rt.r[2] = row;
                        rt.r[3] = 1;
                        if (!hw.fillTileRectCall(0x08051599)) return;

                        abi.write32(rt.r[13], r8_fill);
                        rt.r[0] = r4_dst;
                        rt.r[1] = abi.read32(0x08051630);
                        rt.r[2] = (0x1A -% @as(u32, abi.read16(r6_obj +% 0x20))) & 0xFFFF;
                        rt.r[3] = row;
                        if (!hw.copyTileRectCall(0x080515B1)) return;

                        abi.write32(rt.r[13], r8_fill);
                        rt.r[0] = r4_dst;
                        rt.r[1] = abi.read32(0x08051634);
                        rt.r[2] = (0x1B -% @as(u32, abi.read16(r6_obj +% 0x20))) & 0xFFFF;
                        rt.r[3] = row;
                        if (!hw.copyTileRectCall(0x080515C9)) return;
                    } else if (cur20 == 0x16) {
                        abi.write32(rt.r[13], 2);
                        abi.write32(rt.r[13] +% 4, @as(u32, 0xBA) << 1);
                        rt.r[0] = r4_dst;
                        rt.r[1] = 3;
                        rt.r[2] = row;
                        rt.r[3] = 4;
                        if (!hw.fillTileRectCall(0x080515E5)) return;
                    }
                }
                if (!hw.markBgDirtyCall(0x080515FB)) return;
                const next20: i32 = @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20) +% 1));
                abi.write16(r6_obj +% 0x20, @truncate(@as(u32, @bitCast(next20))));
                if (next20 == 0x17) {
                    abi.write16(r6_obj +% 0x20, 0);
                    abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
                    const p40 = abi.read32(st_ptr) +% 0x40;
                    abi.write8(p40, abi.read8(p40) +% 1);
                }
            },
            8 => {
                const st_ptr = abi.read32(0x0805168C);
                const st_arr = abi.read32(st_ptr) +% 0x30;
                const cur20: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20)))));
                const slot = st_arr +% (cur20 << 1);
                const new_v = (abi.read16(slot) -% 5) & @as(u16, @truncate(abi.read32(0x08051690)));
                abi.write16(slot, new_v);
                if (@as(i32, @bitCast(rt.sext16(new_v))) > @as(i32, @bitCast(abi.read32(0x08051694)))) {
                    if (!sound.playSfxCall(0x73, 0x0805166B)) return;
                    abi.write16(r6_obj +% 0x20, abi.read16(r6_obj +% 0x20) +% 1);
                }
                const cnt = @as(i32, abi.read8(abi.read32(st_ptr) +% 0x45));
                if (@as(i32, @bitCast(rt.sext16(abi.read16(r6_obj +% 0x20)))) >= cnt) {
                    abi.write16(r6_obj +% 0x1E, abi.read16(r6_obj +% 0x1E) +% 1);
                    abi.write16(r6_obj +% 0x20, 0);
                }
            },
            9 => {
                const p_830 = abi.read32(0x08051830);
                rt.r[0] = p_830;
                if (!proc.killProcByCallbackCall(0x080516A1)) return;
                rt.r[0] = p_830;
                if (!proc.killProcByCallbackCall(0x080516A7)) return;
                rt.r[0] = p_830;
                if (!proc.killProcByCallbackCall(0x080516B3)) return;
                rt.r[0] = abi.read8(abi.read32(0x08051834));
                if (!proc.clearProcSlotCall(0x080516C1)) return;
            },
            else => unreachable,
        }
    }

    const p_838 = abi.read32(0x08051838);
    const cur_step: i32 = @bitCast(rt.sext16(abi.read16(r6_obj +% 0x1E)));
    if (cur_step > 1) {
        if (cur_step <= 7) {
            var i: u32 = 0;
            while (i < abi.read8(abi.read32(p_838) +% 0x45)) : (i += 1) {
                const r8_cb = abi.read32(0x08051844);
                const r5_y: u32 = ((i << 29) >> 24);
                const st = abi.read32(p_838);
                const card_off = (i *% 0x68) +% abi.read32(abi.read32(0x08051848)) +% 0x68;
                const tag_tile = abi.read8(card_off +% 0x1A);

                rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(st +% 0x38) +% 0x8))));
                rt.r[1] = r5_y +% 0x28;
                rt.r[2] = r8_cb;
                rt.r[3] = ((@as(u32, tag_tile) << 2) +% abi.read32(0x0805184C)) | abi.read32(0x08051850);
                if (!hw.drawDispatchCall(0x08051767)) return;

                const st2 = abi.read32(p_838);
                rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(st2 +% 0x3A) +% 0x7))));
                rt.r[1] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(st2 +% 0x3C) +% @as(u16, @truncate(r5_y +% 0x1A))))));
                rt.r[2] = r8_cb;
                rt.r[3] = ((i << 2) +% abi.read32(0x08051854)) | abi.read32(0x08051858);
                if (!hw.drawDispatchCall(0x08051793)) return;

                const st3 = abi.read32(p_838);
                const val = abi.read8(st3 +% 0x41 +% i);
                rt.r[0] = val;
                rt.r[1] = 0xA;
                if (!math.divUnsigned32Call(0x080517A3)) return;
                const q = rt.r[0] & 0xFF;
                if (q != 0) {
                    const st4 = abi.read32(p_838);
                    rt.r[0] = (0x38 -% abi.read16(st4 +% 0x3E)) & abi.read32(0x0805185C);
                    rt.r[1] = r5_y +% 0x27;
                    rt.r[2] = r8_cb;
                    rt.r[3] = (@as(u32, @bitCast(@as(i32, @bitCast(rt.asrConst(q << 24, 22))))) +% abi.read32(0x08051860)) | abi.read32(0x08051864);
                    if (!hw.drawDispatchCall(0x080517D3)) return;
                }

                const st5 = abi.read32(p_838);
                rt.r[0] = abi.read8(st5 +% 0x41 +% i);
                rt.r[1] = 0xA;
                if (!math.modUnsigned32Call(0x080517E3)) return;
                const rem = rt.r[0];
                const st6 = abi.read32(p_838);
                rt.r[0] = (0x44 -% abi.read16(st6 +% 0x3E)) & abi.read32(0x0805185C);
                rt.r[1] = r5_y +% 0x27;
                rt.r[2] = r8_cb;
                rt.r[3] = (@as(u32, @bitCast(@as(i32, @bitCast(rt.asrConst(rem << 24, 22))))) +% abi.read32(0x08051860)) | abi.read32(0x08051864);
                if (!hw.drawDispatchCall(0x0805180D)) return;
            }
        }
        if (abi.read8(abi.read32(p_838) +% 0x45) != 0) {
            if (!abi.call(uiDlgDesignCardStep52Abi, 0x08051821)) return;
        }
    }

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep15Abi() callconv(.c) void {
    if (!abi.enter(0x080502E0)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x080502E8);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn uiDlgDesignCardStep23Abi() callconv(.c) void {
    if (!abi.enter(0x08050312)) return;
    rt.r[0] = abi.read8(rt.r[0]);
    if (!proc.clearProcSlotCall(0x08050319)) return;
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep27Abi() callconv(.c) void {
    if (!abi.enter(0x08050402)) return;
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep32Abi() callconv(.c) void {
    if (!abi.enter(0x0805053E)) return;
    rt.r[0] = abi.read8(rt.r[2]);
    if (!proc.clearProcSlotCall(0x08050547)) return;
    abi.write16(rt.r[4] +% 0x1E, abi.read16(rt.r[4] +% 0x1E) +% 1);
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

fn finishDrawDispatch060D() void {
    if (!hw.drawDispatchCall(0x0805060D)) return;
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep34Abi() callconv(.c) void {
    if (!abi.enter(0x08050600)) return;
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 16);
    rt.r[2] = abi.read32(0x08050618);
    rt.r[3] = abi.read32(0x0805061C);
    finishDrawDispatch060D();
}

pub fn uiDlgDesignCardStep35Abi() callconv(.c) void {
    if (!abi.enter(0x08050602)) return;
    rt.r[0] = rt.asrConst(rt.r[0], 16);
    rt.r[2] = abi.read32(0x08050618);
    rt.r[3] = abi.read32(0x0805061C);
    finishDrawDispatch060D();
}

pub fn uiDlgDesignCardStep36Abi() callconv(.c) void {
    if (!abi.enter(0x08050604)) return;
    rt.r[2] = abi.read32(0x08050618);
    rt.r[3] = abi.read32(0x0805061C);
    finishDrawDispatch060D();
}

pub fn uiDlgDesignCardStep37Abi() callconv(.c) void {
    if (!abi.enter(0x08050608)) return;
    finishDrawDispatch060D();
}

pub fn uiDlgDesignCardStep59Abi() callconv(.c) void {
    if (!abi.enter(0x08051E58)) return;
    abi.fetches(8);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    rt.r[1] = abi.read32(0x08051E64);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 14);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.recompReturn(rt.r[14]); return;
}

fn finishDrawDispatch010D(stage: u3) void {
    if (stage == 0) rt.r[2] = abi.read32(0x08050128);
    if (stage <= 1) {
        rt.r[3] = (rt.r[3] >> 14) +% abi.read32(0x0805012C);
    } else if (stage == 2) {
        rt.r[3] +%= rt.r[0];
    }
    if (stage <= 3) {
        rt.r[3] = ((rt.r[3] | abi.read32(0x08050130)) << 16) >> 16;
    } else {
        rt.r[3] >>= 16;
    }
    rt.r[0] = 0x5A;
    rt.r[1] = 0x59;
    if (!hw.drawDispatchCall(0x0805010D)) return;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep3Abi() callconv(.c) void {
    if (!abi.enter(0x080500F2)) return;
    finishDrawDispatch010D(0);
}

pub fn uiDlgDesignCardStep4Abi() callconv(.c) void {
    if (!abi.enter(0x080500F4)) return;
    finishDrawDispatch010D(1);
}

pub fn uiDlgDesignCardStep5Abi() callconv(.c) void {
    if (!abi.enter(0x080500F8)) return;
    finishDrawDispatch010D(2);
}

pub fn uiDlgDesignCardStep6Abi() callconv(.c) void {
    if (!abi.enter(0x080500FA)) return;
    finishDrawDispatch010D(3);
}

pub fn uiDlgDesignCardStep7Abi() callconv(.c) void {
    if (!abi.enter(0x08050102)) return;
    finishDrawDispatch010D(4);
}

fn finishDesignCardCheckArmy(stage: u3) void {
    var flag: u32 = rt.r[0];
    if (stage == 0) flag = abi.read32(0x08050324);
    if (stage <= 1) flag = abi.read8(flag +% 0x1D);
    if (stage <= 2) {
        if (flag > 1) {
            const p = abi.read32(abi.read32(0x08050340));
            abi.write8(p +% 0x46, 1);
            if (!abi.call(uiDlgDesignCardStep15Abi, 0x0805033B)) return;
            abi.popReturnTo(0);
            return;
        }
    } else if (stage == 3) {
        if (!rt.CPU_Z and rt.CPU_C) {
            const p = abi.read32(abi.read32(0x08050340));
            abi.write8(p +% 0x46, 1);
            if (!abi.call(uiDlgDesignCardStep15Abi, 0x0805033B)) return;
            abi.popReturnTo(0);
            return;
        }
    }

    if (stage <= 3) {
        if (!abi.call(campaign.world_map.campaignFlowCheckArmyAliveAbi, 0x0805030B)) return;
        flag = rt.r[0] << 24;
    }

    if (flag == 0) {
        const p = abi.read32(abi.read32(0x08050340));
        abi.write8(p +% 0x46, 1);
        if (!abi.call(uiDlgDesignCardStep15Abi, 0x0805033B)) return;
        abi.popReturnTo(0);
        return;
    }

    rt.r[0] = abi.read8(abi.read32(0x08050328));
    if (!proc.clearProcSlotCall(0x08050319)) return;
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep18Abi() callconv(.c) void {
    if (!abi.enter(0x080502FE)) return;
    finishDesignCardCheckArmy(0);
}

pub fn uiDlgDesignCardStep19Abi() callconv(.c) void {
    if (!abi.enter(0x08050300)) return;
    finishDesignCardCheckArmy(1);
}

pub fn uiDlgDesignCardStep20Abi() callconv(.c) void {
    if (!abi.enter(0x08050302)) return;
    finishDesignCardCheckArmy(2);
}

pub fn uiDlgDesignCardStep21Abi() callconv(.c) void {
    if (!abi.enter(0x08050304)) return;
    finishDesignCardCheckArmy(3);
}

pub fn uiDlgDesignCardStep22Abi() callconv(.c) void {
    if (!abi.enter(0x0805030C)) return;
    finishDesignCardCheckArmy(4);
}

pub fn uiDlgDesignCardStep24Abi() callconv(.c) void {
    if (!abi.enter(0x08050358)) return;
    abi.pushLr();
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0805035F)) return;
    if ((rt.r[0] << 24) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x08050370));
        if (!proc.clearProcSlotCall(0x0805036D)) return;
    }
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep25Abi() callconv(.c) void {
    if (!abi.enter(0x08050374)) return;
    abi.pushLr();
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x0805037B)) return;
    if ((rt.r[0] << 24) == 0 and abi.read8(abi.read32(0x0805039C)) != 0) {
        rt.r[0] = abi.read32(0x080503A0);
        if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x0805038F)) return;
        rt.r[0] = abi.read8(abi.read32(0x080503A4));
        if (!proc.clearProcSlotCall(0x08050397)) return;
    }
    abi.popReturnTo(0);
}

fn finishDesignCardAnimSlot7(stage: u2) void {
    var r1_v: i32 = @bitCast(rt.r[1]);
    if (stage <= 1) {
        r1_v = @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x1E)));
    }
    if (r1_v < 0) {
        r1_v +%= 3;
    }
    const q: u32 = (@as(u32, @bitCast(r1_v)) << 14) >> 16;
    const x: u32 = ((q << 20) +% (@as(u32, 0xB0) << 15)) >> 16;
    rt.r[0] = x;
    rt.r[1] = 0x4C;
    rt.r[2] = abi.read8(q +% abi.read32(0x0805053C));
    if (!abi.call(dialogs.uiDlgAnimSlotSpawn7Abi, 0x08050529)) return;

    abi.write16(rt.r[4] +% 0x1E, abi.read16(rt.r[4] +% 0x1E) +% 1);
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep29Abi() callconv(.c) void {
    if (!abi.enter(0x08050502)) return;
    finishDesignCardAnimSlot7(0);
}

pub fn uiDlgDesignCardStep30Abi() callconv(.c) void {
    if (!abi.enter(0x08050504)) return;
    finishDesignCardAnimSlot7(1);
}

pub fn uiDlgDesignCardStep31Abi() callconv(.c) void {
    if (!abi.enter(0x08050508)) return;
    finishDesignCardAnimSlot7(2);
}

pub fn uiDlgDesignCardStep33Abi() callconv(.c) void {
    if (!abi.enter(0x080505EC)) return;
    abi.pushLr();
    const sel = abi.read8(abi.read32(0x08050610) +% 1);
    rt.r[1] = if (sel == 3) 0x24 else 0x3;
    const raw: i32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08050614)) +% 0x8));
    rt.r[0] = @bitCast(raw);
    rt.r[2] = abi.read32(0x08050618);
    rt.r[3] = abi.read32(0x0805061C);
    finishDrawDispatch060D();
}

pub fn uiDlgDesignCardStep38Abi() callconv(.c) void {
    if (!abi.enter(0x08050634)) return;
    abi.pushLr();
    rt.r[0] = abi.read32(0x08050660);
    rt.r[1] = 0x80;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08050641)) return;
    rt.r[0] = abi.read32(0x08050664);
    rt.r[1] = @as(u32, 0xA0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0805064D)) return;
    if (abi.read8(abi.read32(0x08050668) +% 1) == 3) {
        abi.write16(abi.read32(0x0805066C), 1);
    }
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep47Abi() callconv(.c) void {
    if (!abi.enter(0x08050C34)) return;
    abi.pushLr();
    if ((abi.read16(abi.read32(abi.read32(0x08050C54)) +% 0x4) & 1) != 0) {
        if (!abi.call(uiDlgDesignCardStep15Abi, 0x08050C49)) return;
        rt.r[0] = abi.read8(abi.read32(0x08050C58));
        if (!proc.clearProcSlotCall(0x08050C51)) return;
    }
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep49Abi() callconv(.c) void {
    if (!abi.enter(0x08050CFE)) return;
    abi.write32(rt.r[13] +% 0x60, rt.r[1]);
    rt.r[5] = rt.r[1] << 5;
    rt.r[6] = 0;
    const idx = abi.read8(rt.r[1] +% 0x2) -% 0x74;
    rt.r[1] = (@as(u32, idx) << 2) +% abi.read32(0x08050D2C);
    rt.r[0] = abi.read32(rt.r[1]);
    if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08050D29)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep54Abi() callconv(.c) void {
    if (!abi.enter(0x08051888)) return;
    abi.pushLr();
    if (!abi.call(unit.records.hasAnyHumanArmyWithFlag40, 0x0805188F)) return;
    const is_one = (rt.r[0] & 0xFF) == 1;
    rt.r[1] = 0;
    if (is_one) {
        rt.r[0] = abi.read32(0x080518A0);
        if (!proc.spawnProcCall(0x0805189F)) return;
    } else {
        rt.r[0] = abi.read32(0x080518B0);
        if (!proc.spawnProcCall(0x080518AD)) return;
    }
    abi.popReturnTo(0);
}

fn finishDesignCardStage3Fallback() void {
    const p = abi.read32(abi.read32(0x08050340));
    abi.write8(p +% 0x46, 1);
    if (!abi.call(uiDlgDesignCardStep15Abi, 0x0805033B)) return;
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep16Abi() callconv(.c) void {
    if (!abi.enter(0x080502EC)) return;
    abi.pushLr();
    const mask = abi.read32(abi.read32(0x0805031C)) & abi.read32(0x08050320);
    if (mask != (@as(u32, 0x80) << 16)) {
        finishDesignCardStage3Fallback();
        return;
    }
    finishDesignCardCheckArmy(0);
}

pub fn uiDlgDesignCardStep17Abi() callconv(.c) void {
    if (!abi.enter(0x080502F8)) return;
    if (rt.r[0] != (rt.r[1] << 16)) {
        finishDesignCardStage3Fallback();
        return;
    }
    finishDesignCardCheckArmy(0);
}

pub fn uiDlgDesignCardStep26Abi() callconv(.c) void {
    if (!abi.enter(0x080503A8)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[13] -%= 0x8;
    const r1_p = abi.read32(0x080503BC);
    if (abi.read16(r1_p) > 0x8F) {
        abi.write16(r1_p, 0x90);
        rt.r[0] = abi.read8(abi.read32(0x0805040C));
        if (!proc.clearProcSlotCall(0x080503CD)) return;
    } else {
        abi.write16(r1_p, abi.read16(r1_p) +% 4);
    }

    const r3_dst = abi.read32(0x08050410);
    const r2_ptr = abi.read32(0x08050414);
    const r1_v = abi.read16(r2_ptr);
    const r4_lim: u32 = @as(u32, 0x80) << 2;
    abi.write16(r3_dst, @truncate((r4_lim -% r1_v) & (r4_lim -% 1)));

    rt.r[0] = abi.read32(0x08050418);
    rt.r[1] = ((@as(u32, abi.read16(r2_ptr)) >> 3) -% 1) & 0x1F;
    abi.write32(rt.r[13], 5);
    abi.write32(rt.r[13] +% 4, @as(u32, 0xBA) << 1);
    rt.r[2] = 7;
    rt.r[3] = 1;
    if (!hw.fillTileRectCall(0x08050401)) return;
    if (!hw.markBgDirtyCall(0x08050405)) return;

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep41Abi() callconv(.c) void {
    if (!abi.enter(0x08050804)) return;
    abi.write32(rt.r[13] +% 0xA0, rt.r[3]);
    rt.r[6] = 0;
    rt.r[3] = (rt.r[3] +% 0x40) & rt.r[0];
    rt.r[5] &= rt.r[0];
    rt.r[1] = (rt.r[0] << 8) & rt.r[0];
    rt.r[2] &= rt.r[0];
    if (!abi.call(screens.uiSpawnProc50630Abi, 0x08050825)) return;

    const r1_v = abi.read16(rt.r[4] +% 0x1E);
    if (@as(i32, @bitCast(rt.sext16(r1_v))) <= 0x60) {
        abi.write16(rt.r[4] +% 0x1E, r1_v +% 1);
    }
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep50Abi() callconv(.c) void {
    if (!abi.enter(0x08050D78)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    const r1_v = abi.read16(rt.r[4] +% 0x1E);
    const v_s: i32 = @bitCast(rt.sext16(r1_v));
    if (v_s != 0) {
        const next_v: u16 = r1_v -% 4;
        abi.write16(rt.r[4] +% 0x1E, next_v);
        if (@as(i16, @bitCast(next_v)) <= 0) {
            abi.write16(rt.r[4] +% 0x1E, 0);
            rt.r[0] = abi.read32(0x08050DD0);
            rt.r[1] = 0;
            if (!proc.spawnProcCall(0x08050D9D)) return;
        }
    }

    const r1_idx = abi.read8(abi.read32(abi.read32(0x08050DD4)) +% 0x2E);
    const r2_base = abi.read32(abi.read32(0x08050DD8));
    rt.r[0] = abi.read8((0x68 *% @as(u32, r1_idx)) +% r2_base +% 0x1D);
    if (!abi.call(campaign.save_flags.campaignMissionEntryField08Abi, 0x08050DB5)) return;

    const r0_s: i32 = @bitCast(abi.signExtend16(@truncate(abi.read16(rt.r[4] +% 0x1E) +% (rt.r[0] +% 0x88))));
    rt.r[0] = @bitCast(r0_s);
    rt.r[1] = 8;
    rt.r[2] = abi.read32(0x08050DDC);
    rt.r[3] = abi.read32(0x08050DE0);
    if (!hw.drawDispatchCall(0x08050DC9)) return;

    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep51Abi() callconv(.c) void {
    if (!abi.enter(0x08050E20)) return;
    abi.pushLr();
    if (abi.read8(abi.read32(0x08050E60)) == 0) {
        abi.popReturnTo(0);
        return;
    }
    if (!abi.call(state_mod.init.stateScriptPoolLookupAAbi, 0x08050E2F)) return;
    if ((rt.r[0] << 24) != 0) {
        abi.popReturnTo(0);
        return;
    }
    if (abi.read8(abi.read32(abi.read32(0x08050E64)) +% 0x46) != 0) {
        if ((abi.read16(abi.read32(abi.read32(0x08050E68)) +% 0x4) & 1) == 0) {
            abi.popReturnTo(0);
            return;
        }
    }
    rt.r[0] = abi.read32(0x08050E6C);
    if (!abi.call(state_mod.init.stateLookupTextResourceAbi, 0x08050E55)) return;
    rt.r[0] = abi.read8(abi.read32(0x08050E70));
    if (!proc.clearProcSlotCall(0x08050E5D)) return;
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep56Abi() callconv(.c) void {
    if (!abi.enter(0x08051B30)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    const diff: u32 = @bitCast(@as(i32, @bitCast(abi.signExtend16(abi.read16(rt.r[4] +% 0x1E) -% 0xA))));
    if (diff <= 0x28) {
        const target = abi.read32((diff << 2) +% abi.read32(0x08051B4C));
        switch (target & ~@as(u32, 1)) {
            0x08051BF4 => {
                rt.r[0] = abi.read32(0x08051C00);
                rt.r[1] = 0;
                if (!proc.spawnProcCall(0x08051BFD)) return;
            },
            0x08051C0C => {},
            0x08051C04 => {
                rt.r[0] = abi.read8(abi.read32(0x08051C18));
                if (!proc.clearProcSlotCall(0x08051C0D)) return;
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }
    abi.write16(rt.r[4] +% 0x1E, abi.read16(rt.r[4] +% 0x1E) +% 1);
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgDesignCardStep57Abi() callconv(.c) void {
    if (!abi.enter(0x08051C40)) return;
    abi.pushLr();
    if (abi.read8(abi.read32(0x08051C80)) == 0) {
        abi.popReturnTo(0);
        return;
    }
    const r1_p = abi.read32(abi.read32(0x08051C84));
    const timer = abi.read16(r1_p +% 0x2C) +% 1;
    abi.write16(r1_p +% 0x2C, timer);
    var fire = timer > 0xDC;
    if ((abi.read16(abi.read32(abi.read32(0x08051C88)) +% 0x4) & 1) != 0) {
        fire = true;
    }
    if (fire) {
        rt.r[0] = abi.read8(abi.read32(0x08051C8C));
        if (!proc.clearProcSlotCall(0x08051C7D)) return;
    }
    abi.popReturnTo(0);
}

fn runDlgMetricSlotsQueryBody(start_block: u32) void {
    if (start_block == 2) {
        abi.zeroExt16(4);
        rt.r[0] = rt.r[4];
        rt.r[1] = 0x57;
    }
    if (start_block <= 3) {
        if (!battle.damage.resolveCombatStateCall(0x08050203)) return;
    }
    rt.r[4] = abi.popReg();
    abi.popReturnTo(0);
}
