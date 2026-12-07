//! Lifted Advance Wars UI, menus, result screens, BG tilemaps & fade transitions (`0x0803D038..0x0807660C`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const link = @import("../link.zig");
const proc = @import("../proc.zig");
const dialogs = @import("dialogs.zig");
const hud = @import("hud.zig");
const intel = @import("intel.zig");
const shop = @import("shop.zig");
const clusters = @import("../clusters.zig");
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



/// Write UI dialog state halfwords `+0x1A = u16(r0)` and `+0x1E = u16(r1)` (`0x08049000`).

pub fn uiDialogStateWrite1A1EAbi() callconv(.c) void {
    if (!abi.enter(0x08049000)) return;
    abi.fetches(7);
    const state_ptr = mem.readU32(types.addr.ui_dialog_state_ptr);
    rt.r[2] = state_ptr;
    mem.writeU16(state_ptr +% 0x1A, @truncate(rt.r[0]));
    mem.writeU16(state_ptr +% 0x1E, @truncate(rt.r[1]));
    abi.retLr();
}



/// Read UI dialog state halfword `+0x1A` (`0x08049010`).

pub fn uiDialogStateRead1AAbi() callconv(.c) void {
    if (!abi.enter(0x08049010)) return;
    abi.fetches(6);
    const state_ptr = mem.readU32(types.addr.ui_dialog_state_ptr);
    rt.r[0] = mem.readU16(state_ptr +% 0x1A);
    abi.retLr();
}



/// Snapshot post-battle/summary stats (`0x0201_226C` & `0x0201_2B3C`) into panel `[r0 + 0x20..0x2E]` (`0x0803D038`).

pub fn uiSnapshotSummaryStatsAbi() callconv(.c) void {
    if (!abi.enter(0x0803D038)) return;
    abi.fetches(43);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const panel = rt.r[0];
    const summary = abi.read32(0x0803D08C);
    abi.write16(panel +% 0x20, abi.read8(summary +% 0x1D));
    abi.write16(panel +% 0x22, abi.read8(summary +% 0x1F));
    abi.write16(panel +% 0x24, abi.read8(summary +% 0x20));
    abi.write16(panel +% 0x26, @truncate(abi.read32(summary +% 0x10)));
    abi.write16(panel +% 0x28, @truncate(abi.read32(summary +% 0x14)));
    abi.write16(panel +% 0x2A, 0);

    const base_off = abi.read32(0x0803D090);
    const any_sum: u32 = @as(u32, abi.read8(summary +% 0x1C0)) +%
        abi.read8(summary +% base_off) +%
        abi.read8(summary +% base_off +% 1) +%
        abi.read8(summary +% base_off +% 2);
    const has_any: u32 = @as(u32, @bitCast(-@as(i32, @bitCast(any_sum)))) >> 31;
    abi.write16(panel +% 0x2C, @truncate(has_any));

    const flag_val = abi.read8(abi.read32(0x0803D094));
    abi.write16(panel +% 0x2E, flag_val);

    rt.r[1] = flag_val;
    rt.r[2] = abi.read8(summary +% base_off +% 2);
    rt.r[3] = summary;
    rt.updateNz(has_any);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Clear panel `+0x1E = 0` and `+0x20 = 0` (`u16`) (`0x0803D2C4`).

pub fn uiClearPanelFields1E20Abi() callconv(.c) void {
    if (!abi.enter(0x0803D2C4)) return;
    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, 0);
    abi.write16(rt.r[0] +% 0x20, 0);
    abi.setRegNz(&rt.r[1], 0);
    abi.retLr();
}



/// Initialize summary result flags `[0x0201_226C + 0x0C] = 0`, `[+0x1D] = 1` (`0x0803D588`).

pub fn uiInitSummaryResultFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x0803D588)) return;
    abi.fetches(8);
    const base = abi.read32(0x0803D594);
    abi.write8(base +% 0xC, 0);
    abi.write8(base +% 0x1D, 1);
    rt.r[0] = base;
    abi.setRegNz(&rt.r[1], 1);
    abi.retLr();
}



/// Increment `[*(0x082E_BB70) + 0x8CF]` (`u8`) (`0x0804505C`).

pub fn uiIncrWorkStructByte8CFAbi() callconv(.c) void {
    if (!abi.enter(0x0804505C)) return;
    abi.fetches(10);
    const dst = abi.read32(abi.read32(0x0804506C)) +% abi.read32(0x08045070);
    const next: u32 = @as(u32, abi.read8(dst)) +% 1;
    abi.write8(dst, @truncate(next));
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], next);
    abi.retLr();
}



/// Set `[*(0x0300_48D4) + 0x22] = 1` (`0x08048BD0`).

pub fn uiSetPtr48D4Byte22OneAbi() callconv(.c) void {
    if (!abi.enter(0x08048BD0)) return;
    abi.fetches(8);
    const dst = abi.read32(abi.read32(0x08048BDC)) +% 0x22;
    abi.write8(dst, 1);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 1);
    abi.retLr();
}



/// Set `[*(0x0300_48D4) + 0x20] = 0xFF` (`0x08048F4C`).

pub fn uiSetPtr48D4Byte20FFAbi() callconv(.c) void {
    if (!abi.enter(0x08048F4C)) return;
    abi.fetches(8);
    const dst = abi.read32(abi.read32(0x08048F58)) +% 0x20;
    abi.write8(dst, 0xFF);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 0xFF);
    abi.retLr();
}



/// Increment menu step byte `[0x0201_FD7F]` (`0x080494B4`).

pub fn uiIncrMenuStepByteAbi() callconv(.c) void {
    if (!abi.enter(0x080494B4)) return;
    abi.fetches(7);
    const dst = abi.read32(0x080494C0);
    const next: u32 = @as(u32, abi.read8(dst)) +% 1;
    abi.write8(dst, @truncate(next));
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], next);
    abi.retLr();
}



/// Set UI cursor byte `[0x0201_FD93] = u8(r0)` (`0x0804B454`).

pub fn uiSetCursorByteFD93Abi() callconv(.c) void {
    if (!abi.enter(0x0804B454)) return;
    abi.fetches(5);
    const dst = abi.read32(0x0804B45C);
    abi.write8(dst, @truncate(rt.r[0]));
    rt.r[1] = dst;
    abi.retLr();
}



/// Sync cursor coordinates `[0x0300_48FC] = [0x0300_48EC]`, `[0x0300_48E4] = [0x0300_48DC]` (`0x0804B4E8`).

pub fn uiSyncCursorCoords48FCAbi() callconv(.c) void {
    if (!abi.enter(0x0804B4E8)) return;
    abi.fetches(11);
    abi.write16(abi.read32(0x0804B4FC), abi.read16(abi.read32(0x0804B500)));
    const dst2 = abi.read32(0x0804B504);
    const val2 = abi.read16(abi.read32(0x0804B508));
    abi.write16(dst2, val2);
    rt.r[1] = dst2;
    rt.r[0] = val2;
    abi.retLr();
}



/// Reset `*(0x0300_4904) + 0x36 = 0` and `+0x38 = 0x10` (`0x0804C3B8`).

pub fn uiResetWork4904FieldsAbi() callconv(.c) void {
    if (!abi.enter(0x0804C3B8)) return;
    abi.fetches(9);
    const base = abi.read32(abi.read32(0x0804C3C8));
    abi.write16(base +% 0x36, 0);
    abi.write16(base +% 0x38, 0x10);
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], 0x10);
    abi.retLr();
}



/// UI predicate returning `1` (`0x0804C664`).

pub fn uiPredicateTrueAbi() callconv(.c) void {
    if (!abi.enter(0x0804C664)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}



/// Initialize card transition state using `[0x0201_FDD5]` and `*(0x0830_9118)` (`0x0805196C`).

pub fn uiInitCardTransitionStateAbi() callconv(.c) void {
    if (!abi.enter(0x0805196C)) return;
    abi.fetches(36);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const obj = rt.r[0];
    const ctr_addr = abi.read32(0x080519B0);
    const idx8 = abi.read8(ctr_addr);
    abi.write16(obj +% 0x22, idx8);
    const signed_idx: i16 = @bitCast(abi.read16(obj +% 0x22));
    const y_val: u32 = @bitCast((@as(i32, signed_idx) << 5) +% 0x38);
    abi.write16(obj +% 0x1E, @truncate(y_val));

    const other = abi.read32(abi.read32(0x080519B4));
    abi.write16(other +% 0x20, 0x40);
    abi.write8(ctr_addr, idx8 +% 1);
    abi.write8(obj +% 0x26, 0x50);
    abi.write8(obj +% 0x28, 0);
    abi.write8(other +% 0x2A, 0);
    abi.write16(obj +% 0x24, 0);

    rt.r[12] = obj;
    rt.r[0] = obj;
    rt.r[1] = other +% 0x2A;
    rt.r[2] = ctr_addr;
    rt.r[3] = 0;

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(0x50);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Reset `*(0x0830_95F0) + 0x26 = 0` and `+0x24 = 0x07D0` (`0x08051D18`).

pub fn uiResetWork3095F0FieldsAbi() callconv(.c) void {
    if (!abi.enter(0x08051D18)) return;
    abi.fetches(10);
    const obj = abi.read32(abi.read32(0x08051D28));
    abi.write16(obj +% 0x26, 0);
    abi.write16(obj +% 0x24, 0x07D0);
    rt.r[1] = obj;
    abi.setRegNz(&rt.r[0], 0x07D0);
    abi.retLr();
}



/// Initialize menu layout globals from cursor table `0x083B_7BEC` / `0x083B_7C02` (`0x0805A2F8`).

pub fn uiInitMenuLayoutGlobalsAbi() callconv(.c) void {
    if (!abi.enter(0x0805A2F8)) return;
    abi.fetches(40);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    abi.write16(abi.read32(0x0805A344), abi.read16(abi.read32(0x0805A348)));
    abi.write16(abi.read32(0x0805A34C), 0);
    abi.write16(abi.read32(0x0805A350), 0);

    const menu = abi.read32(0x0805A35C);
    const key_a = abi.read16(menu +% 0xA);
    const key_b = abi.read16(menu +% 0x1A);

    const dst_a = abi.read32(0x0805A354);
    const tbl_a = abi.read32(0x0805A358);
    abi.write16(dst_a, abi.read16(tbl_a +% (@as(u32, key_a) << 1)));
    abi.write16(dst_a +% 2, abi.read16(tbl_a +% (@as(u32, key_b) << 1)));

    const dst_b = abi.read32(0x0805A360);
    const tbl_b = abi.read32(0x0805A364);
    abi.write16(dst_b, abi.read16(tbl_b +% (@as(u32, key_a) << 1)));
    const last_v = abi.read16(tbl_b +% (@as(u32, key_b) << 1));
    abi.write16(dst_b +% 2, last_v);

    rt.r[1] = key_b;
    rt.r[2] = tbl_b;
    rt.r[3] = dst_b;
    rt.updateNz(@as(u32, key_b) << 1);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Set UI flag bits in `0x0300_4918` and reset `+0x02 = 0xFFFF` (`0x0805B5AC`).

pub fn uiSetFlagsAndResetField02Abi() callconv(.c) void {
    if (!abi.enter(0x0805B5AC)) return;
    abi.fetches(24);
    const addr = abi.read32(0x0805B5D8);
    const cur = abi.read8(addr);
    const mask_clr = @as(u32, @bitCast(-@as(i32, 2))) & @as(u32, @bitCast(-@as(i32, 5))) & @as(u32, @bitCast(-@as(i32, 9)));
    _ = mask_clr;
    // Exact sequence: ((cur & ~1) | 2) & ~0xC | 0x70 -> effectively ((cur & ~0xD) | 0x72)
    const next_flags: u8 = @truncate(((cur & 0xFE) | 0x02) & 0xF3 | 0x70);
    abi.write8(addr, next_flags);
    const fill = abi.read32(0x0805B5DC);
    abi.write16(addr +% 2, @truncate(fill));
    rt.r[2] = addr;
    rt.r[1] = 0x40;
    rt.r[0] = fill;
    abi.retLr();
}



/// Populate 5 menu grid halfwords into `0x0300_4CB0[row * 0xB4 + col * 36]` (`0x0805DC84`).

pub fn uiPopulateMenuGridHalfwordsAbi() callconv(.c) void {
    if (!abi.enter(0x0805DC84)) return;
    abi.fetches(62);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const src = rt.r[0];
    const base = abi.read32(0x0805DCFC);
    const row = abi.read16(src);
    const col = abi.read16(src +% 2);
    const dst = base +% (@as(u32, row) *% 0xB4) +% (@as(u32, col) *% 36);

    abi.write16(dst +% 0x0C, abi.read16(src +% 0x4));
    abi.write16(dst +% 0x10, abi.read16(src +% 0x6));
    abi.write16(dst +% 0x0E, abi.read16(src +% 0x8));
    abi.write16(dst +% 0x12, abi.read16(src +% 0xA));
    const v5 = abi.read16(src +% 0xC);
    abi.write16(dst +% 0x16, v5);

    rt.r[1] = dst;
    rt.r[2] = v5;
    rt.r[3] = 0xB4;
    rt.updateNz(dst -% base);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Write BG tilemap screen entry into `0x0202_25DC[r1]` (`0x0805E680`).

pub fn uiWriteBgTilemapEntry25DCAbi() callconv(.c) void {
    if (!abi.enter(0x0805E680)) return;
    shared.writeTilemapScreenEntry(0x0805E6A4);
}



/// Write BG tilemap screen entry into `0x0202_15DC[r1]` (`0x0805E908`).

pub fn uiWriteBgTilemapEntry15DCAbi() callconv(.c) void {
    if (!abi.enter(0x0805E908)) return;
    shared.writeTilemapScreenEntry(0x0805E92C);
}



/// Enable blend layer bits in `bldcnt_shadow` (`0x0300_3354`) (`0x0805EC0C`).

pub fn uiEnableBlendShadowBitsAbi() callconv(.c) void {
    if (!abi.enter(0x0805EC0C)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const addr = abi.read32(0x0805EC34);
    const v1 = hal.video.enableBlendShadowBits(addr, 0x34, 0x38);

    rt.r[1] = addr;
    rt.r[2] = 0x20;
    rt.r[3] = 0x10;
    rt.updateNz(v1);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Configure BG control shadows (`0x0300_3364`, `0x0300_2F2C`) from table `0x083B_7CE0` (`0x0805EC38`).

pub fn uiConfigBgControlShadowsAbi() callconv(.c) void {
    if (!abi.enter(0x0805EC38)) return;
    abi.fetches(29);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const idx: u16 = @truncate(rt.r[0]);
    const tbl = abi.read32(0x0805EC74);
    const alt = abi.read16(tbl +% (@as(u32, idx ^ 1) << 1));
    abi.write16(abi.read32(0x0805EC70), @truncate(0x0608 | alt));

    const dst2 = abi.read32(0x0805EC78);
    const mask2 = abi.read32(0x0805EC7C);
    const entry2 = abi.read16(tbl +% (@as(u32, idx) << 1));
    const combined: u32 = mask2 | entry2;
    abi.write16(dst2, @truncate(combined));

    rt.r[0] = tbl +% (@as(u32, idx) << 1);
    rt.r[1] = combined;
    rt.r[2] = dst2;
    rt.r[3] = mask2;
    rt.updateNz(combined);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// UI no-op stub (`0x08062EC8`).

pub fn uiNoopStub62EC8Abi() callconv(.c) void {
    if (!abi.enter(0x08062EC8)) return;
    abi.fetches(3);
    abi.retLr();
}



/// UI no-op stub (`0x0806586C`).

pub fn uiNoopStub6586CAbi() callconv(.c) void {
    if (!abi.enter(0x0806586C)) return;
    abi.fetches(3);
    abi.retLr();
}



/// Increment UI panel manager dirty byte `[*(0x083B_918C) + 0x2D]` (`0x0806D8D4`).

pub fn uiIncrPanelManagerDirtyAAbi() callconv(.c) void {
    if (!abi.enter(0x0806D8D4)) return;
    shared.uiResetCursorDirty(0x0806D8E4);
}



/// Bump UI dirty counter and set panel `+0x26 = 0x10` (`0x0806D944`).

pub fn uiBumpDirtySetMode16AAbi() callconv(.c) void {
    if (!abi.enter(0x0806D944)) return;
    shared.uiSetMode16AndBump(0x0806D958);
}



/// Bind active UI panel slot without updating `+0x38` (`0x0806DE20`).

pub fn uiBindActivePanelSlotOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x0806DE20)) return;
    shared.uiSetActiveItem(0x0806DE48, false);
}



/// Set fade target `0xFFFE` and clear timer `+0x3A` (`0x0806DF00`).

pub fn uiSetFadeTargetFFFEAAbi() callconv(.c) void {
    if (!abi.enter(0x0806DF00)) return;
    shared.uiSetFadeMaskFFFE(0x0806DF0C);
}



/// Bump UI dirty counter and set fade target `2`, `+0x3A = 0` (`0x0806DF48`).

pub fn uiBumpAndSetFadeTarget2AAbi() callconv(.c) void {
    if (!abi.enter(0x0806DF48)) return;
    shared.uiBumpAndSetFade2(0x0806DF60);
}



/// Bind active UI panel slot with `+0x38 = 0x4E` (`0x0806DFAC`).

pub fn uiBindActivePanelSlot4EAbi() callconv(.c) void {
    if (!abi.enter(0x0806DFAC)) return;
    shared.uiSetActiveItem(0x0806DFD8, true);
}



/// Set fade target `0xFFFE` and clear timer `+0x3A` (`0x0806E2D4`).

pub fn uiSetFadeTargetFFFEBAbi() callconv(.c) void {
    if (!abi.enter(0x0806E2D4)) return;
    shared.uiSetFadeMaskFFFE(0x0806E2E0);
}



/// Bump UI dirty counter and set fade target `2`, `+0x3A = 0` (`0x0806E31C`).

pub fn uiBumpAndSetFadeTarget2BAbi() callconv(.c) void {
    if (!abi.enter(0x0806E31C)) return;
    shared.uiBumpAndSetFade2(0x0806E334);
}



/// Bump UI dirty counter and set panel `+0x26 = 0xB, +0x38 = 0` (`0x0806E380`).

pub fn uiBumpAndSetMode0BAbi() callconv(.c) void {
    if (!abi.enter(0x0806E380)) return;
    abi.fetches(13);
    const ctr = shared.bumpUiDirtyCounter(0x0806E398);
    const val = abi.read8(ctr);
    abi.write16(rt.r[0] +% 0x26, 0xB);
    abi.write16(rt.r[0] +% 0x38, 0);
    rt.r[3] = 0;
    rt.r[2] = val;
    rt.r[1] = 0xB;
    abi.retLr();
}



/// Set panel state `[r0 + 0x26] = 3` (`0x0806F564`).

pub fn uiSetPanelState3Abi() callconv(.c) void {
    if (!abi.enter(0x0806F564)) return;
    abi.fetches(5);
    abi.write16(rt.r[0] +% 0x26, 3);
    abi.setRegNz(&rt.r[1], 3);
    abi.retLr();
}



/// Reset panel anim counters `+0x30 = 0x200`, `+0x34 = -1` (`0x08070EFC`).

pub fn uiResetPanelAnimCountersAbi() callconv(.c) void {
    if (!abi.enter(0x08070EFC)) return;
    abi.fetches(9);
    abi.write32(rt.r[0] +% 0x30, 0x200);
    const neg1: u32 = @bitCast(-@as(i32, 1));
    abi.write32(rt.r[0] +% 0x34, neg1);
    rt.r[1] = neg1;
    abi.retLr();
}



/// Set panel `+0x44 = 0x10`, enable upper bits in `ui_blend_ctrl`, write `0x10` to `0x0300_1E40` (`0x08070F78`).

pub fn uiEnableUpperBlendCtrlAbi() callconv(.c) void {
    if (!abi.enter(0x08070F78)) return;
    abi.fetches(13);
    abi.write16(rt.r[0] +% 0x44, 0x10);
    const ctrl = abi.read32(0x08070F90);
    abi.write8(ctrl, abi.read8(ctrl) | 0xC0);
    const dst = abi.read32(0x08070F94);
    abi.write16(dst, 0x10);
    rt.r[2] = 0x10;
    rt.r[3] = abi.read8(ctrl);
    rt.r[1] = ctrl;
    rt.r[0] = dst;
    abi.retLr();
}



/// Configure blend mask + fade `0x10` / `0` and panel `+0x44=0x19, +0x2C=0x200` (`0x08071004`).

pub fn uiApplyBlendFade19And200Abi() callconv(.c) void {
    if (!abi.enter(0x08071004)) return;
    shared.uiApplyBlendReset(0x08071064, 0x08071068, 0x0807106C, 0x10, 0, 0);
}



/// Set panel `+0x44 = 7` (`u16`) (`0x08071184`).

pub fn uiSetPanelField44SevenAbi() callconv(.c) void {
    if (!abi.enter(0x08071184)) return;
    abi.fetches(6);
    rt.r[0] +%= 0x44;
    abi.write16(rt.r[0], 7);
    abi.setRegNz(&rt.r[1], 7);
    abi.retLr();
}



/// Configure blend mask + fade `8` / `8` and clear panel `+0x44 = 0` (`0x080714C4`).

pub fn uiApplyBlendFade8Clear44Abi() callconv(.c) void {
    if (!abi.enter(0x080714C4)) return;
    shared.uiApplyBlendReset(0x08071518, 0x0807151C, 0x08071520, 8, 8, 1);
}



/// Configure full blend mask on `0x0300_3388` and store `(r1, r3, r2)` in panel `+0x30/34/38` (`0x08072C6C`).

pub fn uiConfigFullBlendMaskStore3Abi() callconv(.c) void {
    if (!abi.enter(0x08072C6C)) return;
    abi.fetches(40);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const ctrl = abi.read32(0x08072CB8);
    abi.write8(ctrl, abi.read8(ctrl) | 0xDF);
    abi.write8(ctrl +% 1, abi.read8(ctrl +% 1) & 0xF0);

    abi.write32(rt.r[0] +% 0x30, rt.r[1]);
    abi.write32(rt.r[0] +% 0x38, rt.r[2]);
    abi.write32(rt.r[0] +% 0x34, rt.r[3]);
    const dst = abi.read32(0x08072CBC);
    abi.write16(dst, @truncate(rt.r[1]));

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Clear panel `+0x48 = 0` (`u8`) and `+0x2C = 0` (`u32`) (`0x08073B08`).

pub fn uiClearPanelFields48And2CAbi() callconv(.c) void {
    if (!abi.enter(0x08073B08)) return;
    abi.fetches(8);
    abi.write8(rt.r[0] +% 0x48, 0);
    abi.write32(rt.r[0] +% 0x2C, 0);
    rt.r[2] = rt.r[0] +% 0x48;
    abi.setRegNz(&rt.r[1], 0);
    abi.retLr();
}



/// Configure blend mask and set fade `0` / `0x10` (`0x08073CE8`).

pub fn uiApplyBlendFade0And10Abi() callconv(.c) void {
    if (!abi.enter(0x08073CE8)) return;
    shared.uiApplyBlendReset(0x08073D34, 0x08073D38, 0x08073D3C, 0, 0x10, 2);
}



/// Write vertical 1x2 BG tile pair (`tile+0x2A`, `tile+0x3A`) into `0x0201_2B40` at `(x, y)` (`0x08074630`).

pub fn uiWriteVerticalTilePair2B40Abi() callconv(.c) void {
    if (!abi.enter(0x08074630)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const x = rt.r[0];
    const y = rt.r[1];
    const tile_base = rt.r[2];
    const buf = abi.read32(0x08074658);

    const addr_top = buf +% (((y << 5) +% x) << 1);
    abi.write16(addr_top, @truncate(tile_base +% 0x2A));
    const addr_bot = buf +% ((((y +% 1) << 5) +% x) << 1);
    const tile_bot = tile_base +% 0x3A;
    abi.write16(addr_bot, @truncate(tile_bot));

    rt.r[1] = addr_bot;
    rt.r[2] = tile_bot;
    rt.r[3] = addr_top;

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Set panel `+0x44 = 0x0F` (`u16`) (`0x08075090`).

pub fn uiSetPanelField44FifteenAbi() callconv(.c) void {
    if (!abi.enter(0x08075090)) return;
    abi.fetches(6);
    rt.r[0] +%= 0x44;
    abi.write16(rt.r[0], 0xF);
    abi.setRegNz(&rt.r[1], 0xF);
    abi.retLr();
}



/// Configure blend mask + fade `0` / `0x10` and reset panel `+0x1C=1, +0x42=0, +0x44=0` (`0x08075B60`).

pub fn uiApplyBlendFade0And10ResetAbi() callconv(.c) void {
    if (!abi.enter(0x08075B60)) return;
    shared.uiApplyBlendReset(0x08075BC0, 0x08075BC4, 0x08075BC8, 0, 0x10, 3);
}



/// Increment UI panel manager dirty byte `[*(0x083B_918C) + 0x2D]` (`0x080761C0`).

pub fn uiIncrPanelManagerDirtyBAbi() callconv(.c) void {
    if (!abi.enter(0x080761C0)) return;
    shared.uiResetCursorDirty(0x080761D0);
}



/// Bump UI dirty counter and set panel `+0x26 = 0x10` (`0x08076228`).

pub fn uiBumpDirtySetMode16BAbi() callconv(.c) void {
    if (!abi.enter(0x08076228)) return;
    shared.uiSetMode16AndBump(0x0807623C);
}



/// Bump UI dirty counter and set panel `+0x26 = 0x10, +0x28 = 0xF0` (`0x0807660C`).

pub fn uiBumpDirtySetMode16AndF0Abi() callconv(.c) void {
    if (!abi.enter(0x0807660C)) return;
    abi.fetches(13);
    const ctr = shared.bumpUiDirtyCounter(0x08076624);
    const val = abi.read8(ctr);
    abi.write16(rt.r[0] +% 0x26, 0x10);
    abi.write16(rt.r[0] +% 0x28, 0xF0);
    rt.r[2] = val;
    rt.r[1] = 0xF0;
    abi.retLr();
}



/// Forward to `0x08018D84(1, 0x10)` (`0x08018DE4`).

pub fn uiPanelMode16Slot1Abi() callconv(.c) void {
    if (!abi.enter(0x08018DE4)) return;
    shared.callUiPanelMode16(1, 0x08018DEF);
}



/// Forward to `0x08018D84(2, 0x10)` (`0x08018DF4`).

pub fn uiPanelMode16Slot2Abi() callconv(.c) void {
    if (!abi.enter(0x08018DF4)) return;
    shared.callUiPanelMode16(2, 0x08018DFF);
}



/// Forward to `0x080193C0(r0, u16(r1), u16(r2), u16(r3), 0)` (`0x080195E8`).

pub fn uiWidgetDraw4ArgZeroAbi() callconv(.c) void {
    if (!abi.enter(0x080195E8)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], 0);
    rt.r[1] &= 0xFFFF;
    rt.r[2] &= 0xFFFF;
    rt.r[3] &= 0xFFFF;
    rt.r[4] = 0;
    rt.updateNz(0);
    if (!abi.call(uiWidgetDraw5ArgAbi, 0x08019601)) return;
    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Forward to `0x08019E60(r0, r1, r2, r3, 0)` returning `r0` (`0x08019F04`).

pub fn uiOamQueueAllocWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08019F04)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], 0);
    rt.r[4] = 0;
    rt.updateNz(0);
    if (!abi.call(state.init.stateAllocOamQueueEntrySlotAbi, 0x08019F11)) return;
    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Forward to `0x08019F18(r0, r1, r2, r3, 0, 0x27)` returning `r0` (`0x08019F60`).

pub fn uiOamQueueInitDefaultAbi() callconv(.c) void {
    if (!abi.enter(0x08019F60)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;
    abi.write32(rt.r[13], 0);
    abi.write32(rt.r[13] +% 4, 0x27);
    rt.r[4] = 0x27;
    rt.updateNz(0x27);
    if (!abi.call(state.init.stateAllocOamQueueAndInitAbi, 0x08019F71)) return;
    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Forward to `0x08019F18(r0, r1, r2, 0, orig_r3, sp_arg)` returning `r0` (`0x08019F78`).

pub fn uiOamQueueInitWithSpAbi() callconv(.c) void {
    if (!abi.enter(0x08019F78)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;
    const sp_arg = abi.read32(rt.r[13] +% 0x10);
    abi.write32(rt.r[13], rt.r[3]);
    abi.write32(rt.r[13] +% 4, sp_arg);
    rt.r[4] = sp_arg;
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(state.init.stateAllocOamQueueAndInitAbi, 0x08019F89)) return;
    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Forward to `0x08019F18(r0, r1, r2, 0, 0, 0x27)` returning `r0` (`0x08019F90`).

pub fn uiOamQueueInitZeroR3Abi() callconv(.c) void {
    if (!abi.enter(0x08019F90)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 8;
    abi.write32(rt.r[13], 0);
    abi.write32(rt.r[13] +% 4, 0x27);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(state.init.stateAllocOamQueueAndInitAbi, 0x08019FA3)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Emit 4-byte command `0x39` with active slot & `0x0300_4310 + 0x3E` flag (`0x08030D90`).

pub fn uiSendPacket4Cmd39Abi() callconv(.c) void {
    if (!abi.enter(0x08030D90)) return;
    shared.sendPacket4(0x39, 0x08030DBC, 0x08030DC0, 0x08030DC4, 0x08030DB7);
}



/// Spawn `0x0828_C17C` UI proc with `proc->+0x1C = 0` (`0x080328A0`).

pub fn uiSpawnBannerProcC17CAbi() callconv(.c) void {
    if (!abi.enter(0x080328A0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080328B4);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x080328AB)) return;
    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1C, 0);
    abi.popReturn();
}



/// Clear HUD/window bits `0x41` / `0x21` and end proc `0x0828_C17C` (`0x080328B8`).

pub fn uiClearHudBitsEndC17CAbi() callconv(.c) void {
    if (!abi.enter(0x080328B8)) return;
    abi.fetches(18);
    abi.pushLr();
    const reg_a = abi.read32(0x080328DC);
    abi.write8(reg_a +% 1, abi.read8(reg_a +% 1) & ~@as(u8, 0x41));
    const reg_b = abi.read32(0x080328E0);
    abi.write8(reg_b, abi.read8(reg_b) & ~@as(u8, 0x21));
    rt.r[0] = abi.read32(0x080328E4);
    if (!proc_mod.killProcByCallbackCall(0x080328D9)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Update banner position using `(proc->+0x1E, proc->+0x20)` via `0x08049998` (`0x0803290C`).

pub fn uiUpdateBannerPosAbi() callconv(.c) void {
    if (!abi.enter(0x0803290C)) return;
    abi.fetches(8);
    abi.pushLr();
    const x = abi.read16(rt.r[0] +% 0x1E);
    const y = abi.read16(rt.r[0] +% 0x20);
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(dialogs.uiDlgResultMenuStep33Abi, 0x08032919)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn `0x0828_C18C` banner proc storing `(id=r0, x=r1, y=r2)` (`0x0803291C`).

pub fn uiSpawnBannerProcC18CAbi() callconv(.c) void {
    if (!abi.enter(0x0803291C)) return;
    abi.fetches(10);
    abi.pushLr();
    inline for ([_]u8{ 6, 5, 4 }) |reg| {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[reg]);
    }
    rt.r[6] = rt.r[0];
    rt.r[4] = rt.r[1];
    rt.r[5] = rt.r[2];
    rt.r[0] = abi.read32(0x08032938);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x0803292D)) return;
    abi.fetches(8);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
    abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[5]));
    abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[6]));
    inline for ([_]u8{ 4, 5, 6 }) |reg| {
        rt.r[reg] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    abi.popReturn();
}



/// End `0x0828_C18C` banner proc (`0x0803293C`).

pub fn uiEndBannerProcC18CAbi() callconv(.c) void {
    if (!abi.enter(0x0803293C)) return;
    shared.endProcPool(0x08032948, 0x08032945);
}



/// Spawn banner proc variant `0x12` at X from `0x0803295C` (`0x0803294C`).

pub fn uiSpawnBannerVariant12Abi() callconv(.c) void {
    if (!abi.enter(0x0803294C)) return;
    shared.spawnBannerProc3291C(0x12, 0x0803295C, 0x08032959);
}



/// Spawn banner proc variant `0x13` at X from `0x08032970` (`0x08032960`).

pub fn uiSpawnBannerVariant13Abi() callconv(.c) void {
    if (!abi.enter(0x08032960)) return;
    shared.spawnBannerProc3291C(0x13, 0x08032970, 0x0803296D);
}



/// Spawn banner proc variant `0x14` at X from `0x08032984` (`0x08032974`).

pub fn uiSpawnBannerVariant14Abi() callconv(.c) void {
    if (!abi.enter(0x08032974)) return;
    shared.spawnBannerProc3291C(0x14, 0x08032984, 0x08032981);
}



/// End UI panel proc `0x08033238` (`0x0803322C`).

pub fn uiEndPanelProc33238Abi() callconv(.c) void {
    if (!abi.enter(0x0803322C)) return;
    shared.endProcPool(0x08033238, 0x08033235);
}



/// Spawn `0x0828_C1BC` proc with default coordinates `(0x64, 0x48)` and ID `0x64` (`0x08033384`).

pub fn uiSpawnCenteredProcC1BCAbi() callconv(.c) void {
    if (!abi.enter(0x08033384)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803339C);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0803338F)) return;
    abi.fetches(9);
    abi.write16(rt.r[0] +% 0x22, 0x64);
    abi.write16(rt.r[0] +% 0x1E, 0x64);
    abi.write16(rt.r[0] +% 0x20, 0x48);
    abi.popReturn();
}



/// End `0x0828_C1BC` UI proc (`0x080333A0`).

pub fn uiEndCenteredProcC1BCAbi() callconv(.c) void {
    if (!abi.enter(0x080333A0)) return;
    shared.endProcPool(0x080333AC, 0x080333A9);
}



/// Emit 4-byte command `0x38` with active slot & zero payload (`0x080335F4`).

pub fn uiSendPacket4Cmd38Abi() callconv(.c) void {
    if (!abi.enter(0x080335F4)) return;
    shared.sendPacket4(0x38, 0x08033614, 0x08033618, null, 0x0803360F);
}



/// End `0x0828_C21C` UI proc (`0x0803361C`).

pub fn uiEndPanelProcC21CAbi() callconv(.c) void {
    if (!abi.enter(0x0803361C)) return;
    shared.endProcPool(0x08033628, 0x08033625);
}



/// Play/queue UI banner effect `0x54` at signed `i16(arg0 + 48)` with priority `3` (`0x0803385C`).

pub fn uiPlayBannerEffect54Abi() callconv(.c) void {
    if (!abi.enter(0x0803385C)) return;
    abi.fetches(13);
    abi.pushLr();
    const y_off: u16 = @truncate(rt.r[0] +% 0x30);
    rt.r[1] = @bitCast(abi.signExtend16(y_off));
    abi.setRegNz(&rt.r[0], 0x54);
    abi.setRegNz(&rt.r[2], 3);
    if (!abi.call(facade.dialogs.uiDlgBgTileSetup4Abi, 0x08033873)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn `0x0828_C54C` proc (`0x080338E8`).

pub fn uiSpawnProcC54CAbi() callconv(.c) void {
    if (!abi.enter(0x080338E8)) return;
    shared.spawnProcZero(0x080338F8, 0x080338F3);
}



/// Spawn `0x0828_C5C4` proc (`0x08034008`).

pub fn uiSpawnProcC5C4Abi() callconv(.c) void {
    if (!abi.enter(0x08034008)) return;
    shared.spawnProcZero(0x08034018, 0x08034013);
}



/// End `0x0828_C5C4` proc (`0x0803401C`).

pub fn uiEndProcC5C4Abi() callconv(.c) void {
    if (!abi.enter(0x0803401C)) return;
    shared.endProcPool(0x08034028, 0x08034025);
}



/// Spawn `0x0828_C2C4` UI overlay proc (`0x0803470C`).

pub fn uiSpawnOverlayProcC2C4Abi() callconv(.c) void {
    if (!abi.enter(0x0803470C)) return;
    shared.spawnProcZero(0x0803471C, 0x08034717);
}



/// Return `1` if `0x0803473C` proc is currently running, else `0` (`0x08034720`).

pub fn uiCheckOverlayProc3473CAbi() callconv(.c) void {
    if (!abi.enter(0x08034720)) return;
    shared.checkProcActive(0x0803473C, 0x08034729);
}



/// Spawn `0x0828_C79C` UI overlay proc (`0x08034740`).

pub fn uiSpawnOverlayProcC79CAbi() callconv(.c) void {
    if (!abi.enter(0x08034740)) return;
    shared.spawnProcZero(0x08034750, 0x0803474B);
}



/// Return `1` if `0x0828_C79C` proc is currently running, else `0` (`0x08034754`).

pub fn uiCheckOverlayProcC79CAbi() callconv(.c) void {
    if (!abi.enter(0x08034754)) return;
    shared.checkProcActive(0x08034770, 0x0803475D);
}



/// Spawn `0x0828_C974` UI overlay proc (`0x08034774`).

pub fn uiSpawnOverlayProcC974Abi() callconv(.c) void {
    if (!abi.enter(0x08034774)) return;
    shared.spawnProcZero(0x08034784, 0x0803477F);
}



/// Return `1` if `0x0828_C974` proc is currently running, else `0` (`0x08034788`).

pub fn uiCheckOverlayProcC974Abi() callconv(.c) void {
    if (!abi.enter(0x08034788)) return;
    shared.checkProcActive(0x080347A4, 0x08034791);
}



/// Spawn `0x080347B8` UI overlay proc (`0x080347A8`).

pub fn uiSpawnOverlayProc347B8Abi() callconv(.c) void {
    if (!abi.enter(0x080347A8)) return;
    shared.spawnProcZero(0x080347B8, 0x080347B3);
}



/// Forward 5-arg `(r0, u16 r1..r3, u16 [sp+0])` UI widget draw to `0x08019424` (`0x080193C0`).

pub fn uiWidgetDraw5ArgAbi() callconv(.c) void {
    if (!abi.enter(0x080193C0)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    rt.r[4] = abi.read32(rt.r[13] +% 0xC) & 0xFFFF;
    rt.r[1] &= 0xFFFF;
    rt.r[2] &= 0xFFFF;
    rt.r[3] &= 0xFFFF;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(state.init.stateBuildWindowMenuPanelBAbi, 0x080193DD)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Resolve UI text resource `0x0802C66C` via `0x08018400` (`0x0802C660`).

pub fn uiResolveText2C66CAbi() callconv(.c) void {
    if (!abi.enter(0x0802C660)) return;
    shared.callUI18400Pool(0x0802C66C, 0x0802C669);
}



/// Resolve UI string `0x0802C67C` via `0x080183C0` (`0x0802C670`).

pub fn uiResolveString2C67CAbi() callconv(.c) void {
    if (!abi.enter(0x0802C670)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0802C67C);
    if (!abi.call(state.init.stateResolveAssetStringAbi, 0x0802C679)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn `0x0802C6B0` proc and clear HUD flag bit `2` at `*(0x0802C6B4) + 1` (`0x0802C694`).

pub fn uiSpawnProcAndClearFlag2Abi() callconv(.c) void {
    if (!abi.enter(0x0802C694)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0802C6B0);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0802C69F)) return;
    abi.fetches(10);
    const dst = abi.read32(0x0802C6B4) +% 1;
    abi.write8(dst, abi.read8(dst) & ~@as(u8, 2));
    abi.popReturn();
}



/// Dispatch UI menu mode `1` via `0x080353A8` (`0x08037FC4`).

pub fn uiDispatchMenuMode1AAbi() callconv(.c) void {
    if (!abi.enter(0x08037FC4)) return;
    shared.callMenuAction353A8(1, 0x08037FCD);
}



/// Close/reset active menu panel via `0x08035804` (`0x08037FD0`).

pub fn uiCloseActiveMenuPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08037FD0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state_mod.init.stateSetBattleUiByte2DOneAbi, 0x08037FD7)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Dispatch UI menu mode `0` via `0x080353A8` (`0x08037FDC`).

pub fn uiDispatchMenuMode0Abi() callconv(.c) void {
    if (!abi.enter(0x08037FDC)) return;
    shared.callMenuAction353A8(0, 0x08037FE5);
}



/// Dispatch UI menu mode `1` via `0x080353A8` (`0x08037FE8`).

pub fn uiDispatchMenuMode1BAbi() callconv(.c) void {
    if (!abi.enter(0x08037FE8)) return;
    shared.callMenuAction353A8(1, 0x08037FF1);
}



/// Dispatch UI menu mode `2` via `0x080353A8` (`0x08037FF4`).

pub fn uiDispatchMenuMode2Abi() callconv(.c) void {
    if (!abi.enter(0x08037FF4)) return;
    shared.callMenuAction353A8(2, 0x08037FFD);
}



/// Resolve UI text resource `0x08038928` via `0x08018400` (`0x0803891C`).

pub fn uiResolveText38928Abi() callconv(.c) void {
    if (!abi.enter(0x0803891C)) return;
    shared.callUI18400Pool(0x08038928, 0x08038925);
}



/// Refresh tactical HUD via `0x08019608` (`0x080389DC`).

pub fn uiRefreshTacticalHudAbi() callconv(.c) void {
    if (!abi.enter(0x080389DC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc_mod.procScriptDispatchHandleAbi, 0x080389E3)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Return `1` if `0x08038C40` proc is active, else `0` (`0x08038C24`).

pub fn uiCheckProc38C40ActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08038C24)) return;
    shared.checkProcActive(0x08038C40, 0x08038C2D);
}



/// Spawn `0x080397B4` overlay proc storing `u16(r0)` at `+0x1E` (`0x0803979C`).

pub fn uiSpawnOverlayProc397B4Abi() callconv(.c) void {
    if (!abi.enter(0x0803979C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFFFF;
    rt.r[0] = abi.read32(0x080397B4);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x080397AD)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}



/// End `0x08039A30` UI proc (`0x08039A24`).

pub fn uiEndProc39A30Abi() callconv(.c) void {
    if (!abi.enter(0x08039A24)) return;
    shared.endProcPool(0x08039A30, 0x08039A2D);
}



/// Spawn `0x08039EFC` UI proc (`0x08039EEC`).

pub fn uiSpawnProc39EFCAbi() callconv(.c) void {
    if (!abi.enter(0x08039EEC)) return;
    shared.spawnProcZero(0x08039EFC, 0x08039EF7);
}



/// Spawn `0x0803A660` UI proc (`0x0803A650`).

pub fn uiSpawnProc3A660Abi() callconv(.c) void {
    if (!abi.enter(0x0803A650)) return;
    shared.spawnProcZero(0x0803A660, 0x0803A65B);
}



/// Spawn `0x0803BC44` overlay proc storing `u8(r0)` at `+0x20` (`0x0803BC2C`).

pub fn uiSpawnOverlayProc3BC44Abi() callconv(.c) void {
    if (!abi.enter(0x0803BC2C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFF;
    rt.r[0] = abi.read32(0x0803BC44);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0803BC3D)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}



/// Return `1` if `0x0803BD70` proc is active, else `0` (`0x0803BD54`).

pub fn uiCheckProc3BD70ActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0803BD54)) return;
    shared.checkProcActive(0x0803BD70, 0x0803BD5D);
}



/// Queue overlay callback `0x0803C828` with arg `1` via `0x08015824` (`0x0803C818`).

pub fn uiQueueOverlayCallback3C828Abi() callconv(.c) void {
    if (!abi.enter(0x0803C818)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803C828);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x0803C823)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Return `1` if `0x0803D034` UI proc is active, else `0` (`0x0803D018`).

pub fn uiCheckProc3D034ActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0803D018)) return;
    shared.checkProcActive(0x0803D034, 0x0803D021);
}



/// Spawn `0x0803D2C0` UI proc (`0x0803D2B0`).

pub fn uiSpawnProc3D2C0Abi() callconv(.c) void {
    if (!abi.enter(0x0803D2B0)) return;
    shared.spawnProcZero(0x0803D2C0, 0x0803D2BB);
}



/// Dispatch UI palette/panel init `0x0801B478` (`0x0803D2CC`).

pub fn uiDispatchPanelInitB478Abi() callconv(.c) void {
    if (!abi.enter(0x0803D2CC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(co.coSaveRecordCommitAndStepAbi, 0x0803D2D3)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Dispatch UI palette/panel cleanup `0x0801B4F8` (`0x0803D2D8`).

pub fn uiDispatchPanelCleanupB4F8Abi() callconv(.c) void {
    if (!abi.enter(0x0803D2D8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(co.coSaveRecordEraseAndInitAbi, 0x0803D2DF)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn `0x0803D44C` UI proc (`0x0803D43C`).

pub fn uiSpawnProc3D44CAbi() callconv(.c) void {
    if (!abi.enter(0x0803D43C)) return;
    shared.spawnProcZero(0x0803D44C, 0x0803D447);
}



/// End `0x0803D4CC` UI proc (`0x0803D4C0`).

pub fn uiEndProc3D4CCAbi() callconv(.c) void {
    if (!abi.enter(0x0803D4C0)) return;
    shared.endProcPool(0x0803D4CC, 0x0803D4C9);
}



/// Return `1` if `0x0803D4EC` UI proc is active, else `0` (`0x0803D4D0`).

pub fn uiCheckProc3D4ECActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0803D4D0)) return;
    shared.checkProcActive(0x0803D4EC, 0x0803D4D9);
}



/// Clear `[0x0803D584]` flag byte and configure menu via `0x08048AA4(..., 6)` (`0x0803D570`).

pub fn uiClearFlagAndConfigMenuAbi() callconv(.c) void {
    if (!abi.enter(0x0803D570)) return;
    abi.fetches(9);
    abi.pushLr();
    const ptr = abi.read32(0x0803D584);
    abi.write8(ptr, 0);
    rt.r[0] = ptr;
    abi.setRegNz(&rt.r[1], 6);
    if (!abi.call(facade.dialogs.uiDlgResultMenuStep11Abi, 0x0803D57F)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn indexed proc `0x0803D614` via `0x080131E0` (`0x0803D604`).

pub fn uiSpawnIndexedProc3D614Abi() callconv(.c) void {
    if (!abi.enter(0x0803D604)) return;
    shared.callUIProc31E0(0x0803D614, 0x0803D60F);
}



/// End `0x0803D624` UI proc (`0x0803D618`).

pub fn uiEndProc3D624Abi() callconv(.c) void {
    if (!abi.enter(0x0803D618)) return;
    shared.endProcPool(0x0803D624, 0x0803D621);
}



/// Spawn `0x0803DB10` UI proc (`0x0803DB00`).

pub fn uiSpawnProc3DB10Abi() callconv(.c) void {
    if (!abi.enter(0x0803DB00)) return;
    shared.spawnProcZero(0x0803DB10, 0x0803DB0B);
}



/// Query byte proc flag `0x0803DB24` via `0x08013BA0` (`0x0803DB14`).

pub fn uiQueryProcFlag3DB24Abi() callconv(.c) void {
    if (!abi.enter(0x0803DB14)) return;
    shared.queryUI13BA0(0x0803DB24, 0x0803DB1D);
}



/// Spawn `0x0803DB38` UI proc (`0x0803DB28`).

pub fn uiSpawnProc3DB38Abi() callconv(.c) void {
    if (!abi.enter(0x0803DB28)) return;
    shared.spawnProcZero(0x0803DB38, 0x0803DB33);
}



/// Query byte proc flag `0x0803DB4C` via `0x08013BA0` (`0x0803DB3C`).

pub fn uiQueryProcFlag3DB4CAbi() callconv(.c) void {
    if (!abi.enter(0x0803DB3C)) return;
    shared.queryUI13BA0(0x0803DB4C, 0x0803DB45);
}



/// Spawn `0x0803DB7C` UI proc (`0x0803DB6C`).

pub fn uiSpawnProc3DB7CAbi() callconv(.c) void {
    if (!abi.enter(0x0803DB6C)) return;
    shared.spawnProcZero(0x0803DB7C, 0x0803DB77);
}



/// Open/draw UI window preset `0x0803DBD4..0x0803DBDC` (`0x0803DBC4`).

pub fn uiOpenWindowPreset3DBD4Abi() callconv(.c) void {
    if (!abi.enter(0x0803DBC4)) return;
    shared.callUIWindow11060(null, null, 0x0803DBD4, 0x0803DBD8, 0x0803DBDC, 0x0803DBD1);
}



/// Spawn `0x0803DC10` UI proc (`0x0803DC00`).

pub fn uiSpawnProc3DC10Abi() callconv(.c) void {
    if (!abi.enter(0x0803DC00)) return;
    shared.spawnProcZero(0x0803DC10, 0x0803DC0B);
}



/// Dispatch UI panel mode `1` via `0x0803DD24` (`0x0803DC14`).

pub fn uiDispatchPanelMode1Abi() callconv(.c) void {
    if (!abi.enter(0x0803DC14)) return;
    shared.callUIStep3DD24(1, 0x0803DC1D);
}



/// Dispatch UI panel mode `2` via `0x0803DD24` (`0x0803DC20`).

pub fn uiDispatchPanelMode2Abi() callconv(.c) void {
    if (!abi.enter(0x0803DC20)) return;
    shared.callUIStep3DD24(2, 0x0803DC29);
}



/// Dispatch UI panel mode `3` via `0x0803DD24` (`0x0803DC2C`).

pub fn uiDispatchPanelMode3Abi() callconv(.c) void {
    if (!abi.enter(0x0803DC2C)) return;
    shared.callUIStep3DD24(3, 0x0803DC35);
}



/// Dispatch UI panel mode `4` via `0x0803DD24` (`0x0803DC38`).

pub fn uiDispatchPanelMode4Abi() callconv(.c) void {
    if (!abi.enter(0x0803DC38)) return;
    shared.callUIStep3DD24(4, 0x0803DC41);
}



/// Set UI window mode byte `3` and open window `0x0803DC60..0x0803DC68` (`0x0803DC44`).

pub fn uiOpenWindowMode3Abi() callconv(.c) void {
    if (!abi.enter(0x0803DC44)) return;
    shared.callUIWindow11060(3, 0x0803DC5C, 0x0803DC60, 0x0803DC64, 0x0803DC68, 0x0803DC57);
}



/// Trigger UI helper `0x0806A3A0` (`0x0803DD94`).

pub fn uiTriggerPanelSetup6A3A0Abi() callconv(.c) void {
    if (!abi.enter(0x0803DD94)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(uiClearCountersSpawn6A3C4Abi, 0x0803DD9B)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Set UI window mode byte `4` and open window `0x0803DDBC..0x0803DDC4` (`0x0803DDA0`).

pub fn uiOpenWindowMode4AAbi() callconv(.c) void {
    if (!abi.enter(0x0803DDA0)) return;
    shared.callUIWindow11060(4, 0x0803DDB8, 0x0803DDBC, 0x0803DDC0, 0x0803DDC4, 0x0803DDB3);
}



/// Set UI window mode byte `4` and open window `0x0803DDE4..0x0803DDEC` (`0x0803DDC8`).

pub fn uiOpenWindowMode4BAbi() callconv(.c) void {
    if (!abi.enter(0x0803DDC8)) return;
    shared.callUIWindow11060(4, 0x0803DDE0, 0x0803DDE4, 0x0803DDE8, 0x0803DDEC, 0x0803DDDB);
}



/// Trigger UI helper `0x0804DA34` (`0x0803DDF0`).

pub fn uiTriggerOverlay4DA34Abi() callconv(.c) void {
    if (!abi.enter(0x0803DDF0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(uiSpawnProc4DA44Abi, 0x0803DDF7)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Set mode byte `2` at `*(0x0803DE20)+1` and spawn `0x0803DE24` proc (`0x0803DE0C`).

pub fn uiSetMode2SpawnProc3DE24Abi() callconv(.c) void {
    if (!abi.enter(0x0803DE0C)) return;
    abi.fetches(10);
    abi.pushLr();
    abi.write8(abi.read32(0x0803DE20) +% 1, 2);
    rt.r[0] = abi.read32(0x0803DE24);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc_mod.spawnProcCall(0x0803DE1D)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn `0x0803E934` UI proc (`0x0803E924`).

pub fn uiSpawnProc3E934Abi() callconv(.c) void {
    if (!abi.enter(0x0803E924)) return;
    shared.spawnProcZero(0x0803E934, 0x0803E92F);
}



/// Return `1` if `0x0803E954` UI proc is active, else `0` (`0x0803E938`).

pub fn uiCheckProc3E954ActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0803E938)) return;
    shared.checkProcActive(0x0803E954, 0x0803E941);
}



/// Dispatch slot entry `u8(r0)` (stride `24`) callback pair `(+0x10, 1, +0x0C)` via `0x0807B454` (`0x0803EE30`).

pub fn uiDispatchSlotCallbackPairAbi() callconv(.c) void {
    if (!abi.enter(0x0803EE30)) return;
    abi.fetches(19);
    abi.pushLr();
    const base = abi.read32(0x0803EE58);
    const entry = base +% ((rt.r[0] & 0xFF) * 24);
    rt.r[0] = abi.read32(entry +% 0x10);
    abi.setRegNz(&rt.r[1], 1);
    rt.r[2] = abi.read32(entry +% 0xC);
    if (!abi.call(math.callViaR2, 0x0803EE53)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Return `1` if `0x0803FBD0` UI proc is active, else `0` (`0x0803FBB4`).

pub fn uiCheckProc3FBD0ActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0803FBB4)) return;
    shared.checkProcActive(0x0803FBD0, 0x0803FBBD);
}



/// Spawn `0x08040178` UI proc (`0x08040168`).

pub fn uiSpawnProc40178Abi() callconv(.c) void {
    if (!abi.enter(0x08040168)) return;
    shared.spawnProcZero(0x08040178, 0x08040173);
}



/// Spawn `0x08040AFC` UI proc (`0x08040AEC`).

pub fn uiSpawnProc40AFCAbi() callconv(.c) void {
    if (!abi.enter(0x08040AEC)) return;
    shared.spawnProcZero(0x08040AFC, 0x08040AF7);
}



/// Trigger transition via `0x08010C18` with `(0x08040B1C, 0x08040B20, 0, 0, stack: 0x08040B24)` (`0x08040B00`).

pub fn uiCopyTileRect40B1CAbi() callconv(.c) void {
    if (!abi.enter(0x08040B00)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    rt.r[0] = abi.read32(0x08040B1C);
    rt.r[1] = abi.read32(0x08040B20);
    abi.write32(rt.r[13], abi.read32(0x08040B24));
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x08040B15)) return;
    abi.fetches(5);
    rt.r[13] +%= 4;
    abi.popReturn();
}



/// Spawn `0x08041F0C` UI proc (`0x08041EFC`).

pub fn uiSpawnProc41F0CAbi() callconv(.c) void {
    if (!abi.enter(0x08041EFC)) return;
    shared.spawnProcZero(0x08041F0C, 0x08041F07);
}



/// Reset hardware audio/display state and apply blend preset `(0xF, 6)` (`0x08042B28`).

pub fn uiApplyBlendPresetF6Abi() callconv(.c) void {
    if (!abi.enter(0x08042B28)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x08042B2F)) return;
    abi.fetches(27);
    const reg = abi.read32(0x08042B60);
    abi.write8(reg, @truncate((abi.read8(reg) & 0x3F) | 0x44));
    abi.write8(reg +% 1, abi.read8(reg +% 1) | 0x1A);
    abi.write16(abi.read32(0x08042B64), 0xF);
    abi.write16(abi.read32(0x08042B68), 6);
    abi.popReturn();
}



/// Spawn `0x08044E7C` UI proc (`0x08044E6C`).

pub fn uiSpawnProc44E7CAbi() callconv(.c) void {
    if (!abi.enter(0x08044E6C)) return;
    shared.callUIProc320C(0x08044E7C, 1, null, 0x08044E77);
}



/// End `0x08044E8C` UI proc (`0x08044E80`).

pub fn uiEndProc44E8CAbi() callconv(.c) void {
    if (!abi.enter(0x08044E80)) return;
    shared.endProcPool(0x08044E8C, 0x08044E89);
}



/// Spawn `0x08044EA0` UI proc at priority `0x7E` (`0x08044E90`).

pub fn uiSpawnProc44EA0Prio7EAbi() callconv(.c) void {
    if (!abi.enter(0x08044E90)) return;
    shared.callUIProc320C(0x08044EA0, 0x7E, null, 0x08044E9B);
}



/// Spawn `0x08044EB4` UI proc at priority `0x7F` (`0x08044EA4`).

pub fn uiSpawnProc44EB4Prio7FAbi() callconv(.c) void {
    if (!abi.enter(0x08044EA4)) return;
    shared.callUIProc320C(0x08044EB4, 0x7F, null, 0x08044EAF);
}



/// Spawn `0x08045084` UI proc (`0x08045074`).

pub fn uiSpawnProc45084Abi() callconv(.c) void {
    if (!abi.enter(0x08045074)) return;
    shared.spawnProcZero(0x08045084, 0x0804507F);
}



/// Trigger UI helper `0x08020D14(2)` (`0x08045568`).

pub fn uiPanCameraTowardsCursor2Abi() callconv(.c) void {
    if (!abi.enter(0x08045568)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 2);
    if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x08045571)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Invoke `0x08045308` with state bytes `[0x080459BC]` and `[0x080459C0]` (`0x080459A8`).

pub fn uiScreenInvoke45308WithBytesAbi() callconv(.c) void {
    if (!abi.enter(0x080459A8)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x080459BC));
    rt.r[1] = abi.read8(abi.read32(0x080459C0));
    if (!abi.call(uiScreenDrawDivParticleAbi, 0x080459B7)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Reset UI/unit panel state via `0x0801B8D4(0)` (`0x08045A0C`).

pub fn uiResetUnitPanelStateAAbi() callconv(.c) void {
    if (!abi.enter(0x08045A0C)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.records.lookupUnitRecordCall(0x08045A15)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// End `0x08045A24` UI proc (`0x08045A18`).

pub fn uiEndProc45A24Abi() callconv(.c) void {
    if (!abi.enter(0x08045A18)) return;
    shared.endProcPool(0x08045A24, 0x08045A21);
}



/// Reset UI/unit panel state via `0x0801B8D4(0)` (`0x08046DAC`).

pub fn uiResetUnitPanelStateBAbi() callconv(.c) void {
    if (!abi.enter(0x08046DAC)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.records.lookupUnitRecordCall(0x08046DB5)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn `0x08046DFC` UI proc (`0x08046DEC`).

pub fn uiSpawnProc46DFCAbi() callconv(.c) void {
    if (!abi.enter(0x08046DEC)) return;
    shared.spawnProcZero(0x08046DFC, 0x08046DF7);
}



/// Store `u16(r0)` at `*(0x080471C0)+0x2A` and dispatch table entry `0x080471C4[r0]` via `0x08018400` (`0x080471A4`).

pub fn uiStore2ADispatch471C4Abi() callconv(.c) void {
    if (!abi.enter(0x080471A4)) return;
    abi.fetches(14);
    abi.pushLr();
    const idx = rt.r[0] & 0xFFFF;
    rt.r[1] = abi.read32(abi.read32(0x080471C0));
    abi.write16(rt.r[1] +% 0x2A, @truncate(idx));
    rt.r[1] = abi.read32(0x080471C4);
    rt.r[0] = abi.read32(rt.r[1] +% (idx << 2));
    if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080471BD)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Dispatch table entry `0x0804720C[u16(r0)]` via `0x08018400` (`0x080471F8`).

pub fn uiDispatchTable4720CAbi() callconv(.c) void {
    if (!abi.enter(0x080471F8)) return;
    abi.fetches(10);
    abi.pushLr();
    const idx_off = ((rt.r[0] & 0xFFFF) << 16) >> 14;
    rt.r[1] = abi.read32(0x0804720C);
    rt.r[0] = abi.read32(rt.r[1] +% idx_off);
    if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08047209)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Reset hardware audio/display state and apply blend preset `(0x42, 0x18, 0xF, 6)` (`0x0804723C`).

pub fn uiApplyBlendPreset4218Abi() callconv(.c) void {
    if (!abi.enter(0x0804723C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x08047243)) return;
    shared.applyBlendSceneSetup(0x08047270, 0x08047274, 0x08047278, 0x42, 25);
    abi.popReturn();
}



/// Dispatch UI callback `0x08047584` via `0x08018400` (`0x08047578`).

pub fn uiDispatchCallback47584Abi() callconv(.c) void {
    if (!abi.enter(0x08047578)) return;
    shared.callUI18400Direct(0x08047584, 0x08047581);
}



/// Spawn `0x080478D8` UI proc (`0x080478C8`).

pub fn uiSpawnProc478D8Abi() callconv(.c) void {
    if (!abi.enter(0x080478C8)) return;
    shared.spawnProcZero(0x080478D8, 0x080478D3);
}



/// End `0x080478E8` UI proc (`0x080478DC`).

pub fn uiEndProc478E8Abi() callconv(.c) void {
    if (!abi.enter(0x080478DC)) return;
    shared.endProcPool(0x080478E8, 0x080478E5);
}



/// Spawn `0x080487B0` UI proc (`0x080487A0`).

pub fn uiSpawnProc487B0Abi() callconv(.c) void {
    if (!abi.enter(0x080487A0)) return;
    shared.spawnProcZero(0x080487B0, 0x080487AB);
}



/// Dispatch indexed callback `0x080487D0[*(0x080487D4)+0x5C]` via `0x08018400` (`0x080487B4`).

pub fn uiDispatchIndexed487D0Abi() callconv(.c) void {
    if (!abi.enter(0x080487B4)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[1] = abi.read32(0x080487D0);
    const idx = abi.read8(abi.read32(abi.read32(0x080487D4)) +% 0x5C);
    rt.r[0] = abi.read32(rt.r[1] +% (idx << 2));
    if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080487CB)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Dispatch UI callback `0x08048810` via `0x08018400` (`0x08048804`).

pub fn uiDispatchCallback48810Abi() callconv(.c) void {
    if (!abi.enter(0x08048804)) return;
    shared.callUI18400Direct(0x08048810, 0x0804880D);
}



/// Allocate `0x6C`-byte UI buffer into `[0x08048AA0]` (`0x08048A8C`).

pub fn uiAllocWorkBuf6CAbi() callconv(.c) void {
    if (!abi.enter(0x08048A8C)) return;
    shared.allocProcWorkBuf(0x08048AA0, 0x6C, 0x08048A97);
}



/// Release UI buffer `[0x08048B3C]` (`0x08048B2C`).

pub fn uiFreeWorkBuf48B3CAbi() callconv(.c) void {
    if (!abi.enter(0x08048B2C)) return;
    shared.freeProcWorkBuf(0x08048B3C, 0x08048B37);
}



/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x08048B5C)) != -1`, else `0` (`0x08048B40`).

pub fn uiCheckProc48B5CActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08048B40)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08048B5C);
    if (!proc_mod.allocProcSlotCall(0x08048B49)) return;

    abi.fetches(11);
    const inverted: u32 = @bitCast(~abi.signExtend8(@truncate(rt.r[0])));
    var neg_inv: u32 = undefined;
    rt.cpuSub(&neg_inv, 0, inverted, true);
    const res = (neg_inv | inverted) >> 31;
    rt.cpuAdd(&rt.r[0], res, 0, true);
    rt.r[1] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}



/// Clear flag `[0x08048B74]+1` and spawn `0x08048B78` UI proc (`0x08048B60`).

pub fn uiClearFlagSpawnProc48B78Abi() callconv(.c) void {
    if (!abi.enter(0x08048B60)) return;
    shared.callUIProc320C(0x08048B78, 0, 0x08048B74, 0x08048B6F);
}



/// Spawn indexed proc `0x0804921C` via `0x080131E0` (`0x0804920C`).

pub fn uiSpawnIndexedProc4921CAbi() callconv(.c) void {
    if (!abi.enter(0x0804920C)) return;
    shared.callUIProc31E0(0x0804921C, 0x08049217);
}



/// Allocate `0x24`-byte UI buffer into `[0x080495A8]` (`0x08049594`).

pub fn uiAllocWorkBuf24Abi() callconv(.c) void {
    if (!abi.enter(0x08049594)) return;
    shared.allocProcWorkBuf(0x080495A8, 0x24, 0x0804959F);
}



/// Release UI buffer `[0x080495BC]` (`0x080495AC`).

pub fn uiFreeWorkBuf495BCAbi() callconv(.c) void {
    if (!abi.enter(0x080495AC)) return;
    shared.freeProcWorkBuf(0x080495BC, 0x080495B7);
}



/// Release UI buffer `[0x080498C0]` (`0x080498B0`).

pub fn uiFreeWorkBuf498C0Abi() callconv(.c) void {
    if (!abi.enter(0x080498B0)) return;
    shared.freeProcWorkBuf(0x080498C0, 0x080498BB);
}



/// Set flag word `*(0x08049E1C)+0x50 = 0x40` and reset via `0x0804A400(0)` (`0x08049E08`).

pub fn uiSetFlag50AndReset4A400Abi() callconv(.c) void {
    if (!abi.enter(0x08049E08)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[1] = abi.read32(abi.read32(0x08049E1C));
    abi.write32(rt.r[1] +% 0x50, 0x40);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(dialogs.uiDlgResultMenuStep46Abi, 0x08049E19)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Upload selected `0x7F`-masked UI graphics table entry via `0x080122D8` (`0x0804A1A8`).

pub fn uiUploadMaskedGfxEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0804A1A8)) return;
    abi.fetches(29);
    abi.pushLr();
    rt.r[13] -%= 8;
    rt.r[2] = abi.read32(0x0804A1E4);
    const tbl = abi.read32(0x0804A1E8);
    const st = abi.read32(abi.read32(0x0804A1EC));
    const idx = abi.read8(st +% 0x30 +% abi.read8(st +% 0x2F)) & 0x7F;
    rt.r[3] = abi.read32(tbl +% (idx << 2));
    abi.write32(rt.r[13], 0x3000);
    abi.write32(rt.r[13] +% 4, 0x100);
    abi.setRegNz(&rt.r[0], 2);
    abi.setRegNz(&rt.r[1], 0xE);
    if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x0804A1DF)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}



/// Reset hardware audio/display state and apply blend preset `(0x46, 0x18, 0xF, 6)` (`0x0804A3BC`).

pub fn uiApplyBlendPreset4618Abi() callconv(.c) void {
    if (!abi.enter(0x0804A3BC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x0804A3C3)) return;
    shared.applyBlendSceneSetup(0x0804A3F4, 0x0804A3F8, 0x0804A3FC, 0x46, 27);
    abi.popReturn();
}



/// Spawn `0x0804B41C` UI proc (`0x0804B40C`).

pub fn uiSpawnProc4B41CAbi() callconv(.c) void {
    if (!abi.enter(0x0804B40C)) return;
    shared.spawnProcZero(0x0804B41C, 0x0804B417);
}



/// End `0x0804B42C` UI proc (`0x0804B420`).

pub fn uiEndProc4B42CAbi() callconv(.c) void {
    if (!abi.enter(0x0804B420)) return;
    shared.endProcPool(0x0804B42C, 0x0804B429);
}



/// Spawn `0x0804B450` UI proc (`0x0804B440`).

pub fn uiSpawnProc4B450Abi() callconv(.c) void {
    if (!abi.enter(0x0804B440)) return;
    shared.spawnProcZero(0x0804B450, 0x0804B44B);
}



/// Dispatch UI callback `0x0804C1B4` via `0x08018400` (`0x0804C1A8`).

pub fn uiDispatchCallback4C1B4Abi() callconv(.c) void {
    if (!abi.enter(0x0804C1A8)) return;
    shared.callUI18400Direct(0x0804C1B4, 0x0804C1B1);
}



/// Clear byte `*(0x0804C23C)+0x33`, query `0x08049010`, and store result into `+0x34` (`0x0804C220`).

pub fn uiClearByte33CopyDialog1AAbi() callconv(.c) void {
    if (!abi.enter(0x0804C220)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(0x0804C23C);
    abi.write8(abi.read32(rt.r[4]) +% 0x33, 0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(uiDialogStateRead1AAbi, 0x0804C231)) return;

    abi.fetches(7);
    rt.r[1] = abi.read32(rt.r[4]);
    abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}



/// Spawn `0x0804C5AC` UI proc (`0x0804C59C`).

pub fn uiSpawnProc4C5ACAbi() callconv(.c) void {
    if (!abi.enter(0x0804C59C)) return;
    shared.spawnProcZero(0x0804C5AC, 0x0804C5A7);
}



/// Allocate `0x40`-byte UI buffer into `[0x0804C618]` (`0x0804C604`).

pub fn uiAllocWorkBuf40Abi() callconv(.c) void {
    if (!abi.enter(0x0804C604)) return;
    shared.allocProcWorkBuf(0x0804C618, 0x40, 0x0804C60F);
}



/// Spawn `0x0804C64C` UI proc (`0x0804C63C`).

pub fn uiSpawnProc4C64CAbi() callconv(.c) void {
    if (!abi.enter(0x0804C63C)) return;
    shared.spawnProcZero(0x0804C64C, 0x0804C647);
}



/// Release UI buffer `[0x0804C660]` (`0x0804C650`).

pub fn uiFreeWorkBuf4C660Abi() callconv(.c) void {
    if (!abi.enter(0x0804C650)) return;
    shared.freeProcWorkBuf(0x0804C660, 0x0804C65B);
}



/// Store `r0` at `*(0x0804C694) + [0x0804C698]` and forward `r0` to `0x08018400` (`0x0804C680`).

pub fn uiStoreAndLookupText4C694Abi() callconv(.c) void {
    if (!abi.enter(0x0804C680)) return;
    abi.fetches(10);
    abi.pushLr();
    const base = abi.read32(abi.read32(0x0804C694));
    const off = abi.read32(0x0804C698);
    rt.r[2] = off;
    rt.cpuAdd(&rt.r[1], base, off, true);
    abi.write32(rt.r[1], rt.r[0]);
    if (!abi.call(state.init.stateLookupTextResourceAbi, 0x0804C691)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn indexed proc `0x0804D994` via `0x080131E0` (`0x0804D984`).

pub fn uiSpawnIndexedProc4D994Abi() callconv(.c) void {
    if (!abi.enter(0x0804D984)) return;
    shared.callUIProc31E0(0x0804D994, 0x0804D98F);
}



/// Spawn `0x0804DA44` UI proc (`0x0804DA34`).

pub fn uiSpawnProc4DA44Abi() callconv(.c) void {
    if (!abi.enter(0x0804DA34)) return;
    shared.spawnProcZero(0x0804DA44, 0x0804DA3F);
}



/// Reset hardware audio/display state and apply blend preset `(0x44, 0x18, 0xF, 6)` (`0x0804DC68`).

pub fn uiApplyBlendPreset4418Abi() callconv(.c) void {
    if (!abi.enter(0x0804DC68)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x0804DC6F)) return;
    shared.applyBlendSceneSetup(0x0804DC9C, 0x0804DCA0, 0x0804DCA4, 0x44, 25);
    abi.popReturn();
}



/// Upload VRAM `0x0804E4F0..0x0804E4F4` (`0x2000` bytes) via `0x08010C18` and apply blend `(0x44, 0x18, 0xF, 6)` (`0x0804E4A8`).

pub fn uiUploadVramAndBlend4418Abi() callconv(.c) void {
    if (!abi.enter(0x0804E4A8)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    rt.r[0] = abi.read32(0x0804E4F0);
    rt.r[1] = abi.read32(0x0804E4F4);
    abi.write32(rt.r[13], 0x2000);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x0804E4BF)) return;

    shared.applyBlendSceneSetup(0x0804E4F8, 0x0804E4FC, 0x0804E500, 0x44, 26);
    rt.r[13] +%= 4;
    abi.popReturn();
}



/// End `0x0804F1F4` UI proc (`0x0804F1E8`).

pub fn uiEndProc4F1F4Abi() callconv(.c) void {
    if (!abi.enter(0x0804F1E8)) return;
    shared.endProcPool(0x0804F1F4, 0x0804F1F1);
}



/// Close UI proc via `0x0804F7AC` and set `*(0x0804F6E4)+0x24 = 0xFF` (`0x0804F6D0`).

pub fn uiCloseProcAndMark24FFAbi() callconv(.c) void {
    if (!abi.enter(0x0804F6D0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(uiEndProc4F7B8Abi, 0x0804F6D7)) return;

    abi.fetches(8);
    rt.r[1] = abi.read32(abi.read32(0x0804F6E4));
    abi.setRegNz(&rt.r[0], 0xFF);
    abi.write16(rt.r[1] +% 0x24, 0xFF);
    abi.popReturn();
}



/// End `0x0804F7B8` UI proc (`0x0804F7AC`).

pub fn uiEndProc4F7B8Abi() callconv(.c) void {
    if (!abi.enter(0x0804F7AC)) return;
    shared.endProcPool(0x0804F7B8, 0x0804F7B5);
}



/// End `0x0804F7C8` UI proc (`0x0804F7BC`).

pub fn uiEndProc4F7C8Abi() callconv(.c) void {
    if (!abi.enter(0x0804F7BC)) return;
    shared.endProcPool(0x0804F7C8, 0x0804F7C5);
}



/// End `0x0804F7D8` UI proc (`0x0804F7CC`).

pub fn uiEndProc4F7D8Abi() callconv(.c) void {
    if (!abi.enter(0x0804F7CC)) return;
    shared.endProcPool(0x0804F7D8, 0x0804F7D5);
}



/// Spawn `0x0804F7EC` UI proc at priority `0x7E` (`0x0804F7DC`).

pub fn uiSpawnProc4F7ECPrio7EAbi() callconv(.c) void {
    if (!abi.enter(0x0804F7DC)) return;
    shared.callUIProc320C(0x0804F7EC, 0x7E, null, 0x0804F7E7);
}



/// End `0x0804F7FC` UI proc (`0x0804F7F0`).

pub fn uiEndProc4F7FCAbi() callconv(.c) void {
    if (!abi.enter(0x0804F7F0)) return;
    shared.endProcPool(0x0804F7FC, 0x0804F7F9);
}



/// Release UI buffer `[0x0804F834]` (`0x0804F824`).

pub fn uiFreeWorkBuf4F834Abi() callconv(.c) void {
    if (!abi.enter(0x0804F824)) return;
    shared.freeProcWorkBuf(0x0804F834, 0x0804F82F);
}



/// Spawn `0x08050564` UI proc (`0x08050554`).

pub fn uiSpawnProc50564Abi() callconv(.c) void {
    if (!abi.enter(0x08050554)) return;
    shared.spawnProcZero(0x08050564, 0x0805055F);
}



/// Spawn `0x08050630` UI proc (`0x08050620`).

pub fn uiSpawnProc50630Abi() callconv(.c) void {
    if (!abi.enter(0x08050620)) return;
    shared.spawnProcZero(0x08050630, 0x0805062B);
}



/// Spawn `0x08050C80` UI proc (`0x08050C70`).

pub fn uiSpawnProc50C80Abi() callconv(.c) void {
    if (!abi.enter(0x08050C70)) return;
    shared.spawnProcZero(0x08050C80, 0x08050C7B);
}



/// Spawn `0x08050EB0` UI proc (`0x08050EA0`).

pub fn uiSpawnProc50EB0Abi() callconv(.c) void {
    if (!abi.enter(0x08050EA0)) return;
    shared.spawnProcZero(0x08050EB0, 0x08050EAB);
}



/// Spawn `0x08051884` UI proc (`0x08051874`).

pub fn uiSpawnProc51884Abi() callconv(.c) void {
    if (!abi.enter(0x08051874)) return;
    shared.spawnProcZero(0x08051884, 0x0805187F);
}



/// Reset UI panel state via `0x0801B8D4(0)` and clear `[0x08051C38]` / `*(0x08051C3C)+0x2C` (`0x08051C1C`).

pub fn uiResetPanelAndClear2CAbi() callconv(.c) void {
    if (!abi.enter(0x08051C1C)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.records.lookupUnitRecordCall(0x08051C25)) return;

    abi.fetches(11);
    abi.write8(abi.read32(0x08051C38), 0);
    rt.r[1] = abi.read32(abi.read32(0x08051C3C));
    abi.setRegNz(&rt.r[0], 0);
    abi.write16(rt.r[1] +% 0x2C, 0);
    abi.popReturn();
}



/// Store `u8(r0)` at `*(0x08051CF0)+0x2E` and spawn `0x08051CF4` UI proc (`0x08051CD8`).

pub fn uiSetByte2ESpawn51CF4Abi() callconv(.c) void {
    if (!abi.enter(0x08051CD8)) return;
    shared.callUISet2ESpawn320C(0x08051CF0, 0x08051CF4, 0x08051CEB);
}



/// Store `u8(r0)` at `*(0x08051D10)+0x2E` and spawn `0x08051D14` UI proc (`0x08051CF8`).

pub fn uiSetByte2ESpawn51D14Abi() callconv(.c) void {
    if (!abi.enter(0x08051CF8)) return;
    shared.callUISet2ESpawn320C(0x08051D10, 0x08051D14, 0x08051D0B);
}



/// Spawn `0x080521FC` UI proc (`0x080521EC`).

pub fn uiSpawnProc521FCAbi() callconv(.c) void {
    if (!abi.enter(0x080521EC)) return;
    shared.spawnProcZero(0x080521FC, 0x080521F7);
}



/// Spawn `0x0805222C` UI proc (`0x0805221C`).

pub fn uiSpawnProc5222CAbi() callconv(.c) void {
    if (!abi.enter(0x0805221C)) return;
    shared.spawnProcZero(0x0805222C, 0x08052227);
}



/// Dispatch `u16(r0)` to `0x08053368` (`0x08053400`).

pub fn uiDispatchU16Mask53368AAbi() callconv(.c) void {
    if (!abi.enter(0x08053400)) return;
    shared.callUIMaskU16Step53368(0x0805340B);
}



/// Dispatch `u16(r0)` to `0x08053368` (`0x08053410`).

pub fn uiDispatchU16Mask53368BAbi() callconv(.c) void {
    if (!abi.enter(0x08053410)) return;
    shared.callUIMaskU16Step53368(0x0805341B);
}



/// Select item `u16(r0)`, copy table word `[0x08053518][r0]` into `[0x08053514]`, and dispatch `0x08053368` (`0x080534F0`).

pub fn uiSelectItemCopyAndDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x080534F0)) return;
    abi.fetches(15);
    abi.pushLr();
    const id = rt.r[0] & 0xFFFF;
    rt.r[0] = id;
    abi.write16(abi.read32(0x08053510), @truncate(id));
    rt.r[3] = abi.read32(0x08053514);
    rt.r[2] = abi.read32(0x08053518);
    rt.r[1] = abi.read16((id << 1) +% rt.r[2]);
    abi.write16(rt.r[3], @truncate(rt.r[1]));
    if (!abi.call(battle.scene_bg.sceneSpawnSideCoBackdropAbi, 0x0805350B)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Dispatch `0x60`-strided UI entry `(+0x30, +0x34)` via `0x08054BA8` (`0x08054840`).

pub fn uiDispatch60StrideMetricAAbi() callconv(.c) void {
    if (!abi.enter(0x08054840)) return;
    shared.callMenuMetric54BA8(0x08054868, 0x0805486C, 0x08054863);
}



/// Dispatch `0x60`-strided UI entry `(+0x30, +0x34)` via `0x08054BA8` (`0x08055260`).

pub fn uiDispatch60StrideMetricBAbi() callconv(.c) void {
    if (!abi.enter(0x08055260)) return;
    shared.callMenuMetric54BA8(0x08055288, 0x0805528C, 0x08055283);
}



/// Forward masked `(u16 r0, u16 r1, u16 r2)` to `0x080573B4` (`0x0805739C`).

pub fn uiUploadCompactCardTilesWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0805739C)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[0] &= 0xFFFF;
    rt.r[1] &= 0xFFFF;
    rt.r[2] &= 0xFFFF;
    if (!abi.call(unit.overlay.unitUploadCompactCardTilesetAbi, 0x080573AF)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Trigger UI action `0x08059E6C` (`0x08059E44`).

pub fn uiTriggerSceneClearMaskAbi() callconv(.c) void {
    if (!abi.enter(0x08059E44)) return;
    shared.callVoidForward(battle.scene_hud.sceneClearControllerMaskAbi, 0x08059E4B);
}



/// Trigger UI action `0x0805A198` (`0x08059FFC`).

pub fn uiTriggerSceneTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x08059FFC)) return;
    shared.callVoidForward(battle.scene_hud.sceneTeardownFullBattleSceneAbi, 0x0805A003);
}



/// Forward `u16(r0)` to `0x0805A5C4` (`0x0805A5B4`).

pub fn uiForwardPanelCallbackR12Abi() callconv(.c) void {
    if (!abi.enter(0x0805A5B4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFFFF;
    if (!abi.call(battle.scene_hud.sceneInvokePanelCallbackR12Abi, 0x0805A5BF)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Trigger UI action `0x08061DA0` (`0x08064900`).

pub fn uiTriggerClearAiUnitFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x08064900)) return;
    shared.callVoidForward(ai.scoring.clearAiUnitAssignedFlags, 0x08064907);
}



/// Trigger UI action `0x08066040` (`0x08064C88`).

pub fn uiTriggerAdvanceAiUnitStateAbi() callconv(.c) void {
    if (!abi.enter(0x08064C88)) return;
    shared.callVoidForward(ai.actions.advanceAiUnitByState, 0x08064C8F);
}



/// Clear `[0x0806A3BC]` UI counters, set `[0x0806A3C0]+1 = 4`, and spawn `0x0806A3C4` proc (`0x0806A3A0`).

pub fn uiClearCountersSpawn6A3C4Abi() callconv(.c) void {
    if (!abi.enter(0x0806A3A0)) return;
    abi.fetches(14);
    abi.pushLr();
    const st = abi.read32(0x0806A3BC);
    abi.write8(st, 0);
    abi.write16(st +% 2, 0);
    abi.write8(abi.read32(0x0806A3C0) +% 1, 4);
    rt.r[0] = abi.read32(0x0806A3C4);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x0806A3B9)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Return `1` if `i8(procFindSlotByScriptDefAbi(0x0806A3E4)) != -1`, else `0` (`0x0806A3C8`).

pub fn uiCheckProc6A3E4ActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0806A3C8)) return;
    shared.checkUIProc13B70Active(0x0806A3E4, 0x0806A3D1);
}



/// Pass `(u16 r0+0x24, u16 r0+0x28)` to `0x08049998` (`0x0806A8B4`).

pub fn uiForwardPair49998Abi() callconv(.c) void {
    if (!abi.enter(0x0806A8B4)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[2] = abi.read16(rt.r[0] +% 0x24);
    rt.r[1] = abi.read16(rt.r[0] +% 0x28);
    rt.r[0] = rt.r[2];
    if (!abi.call(dialogs.uiDlgResultMenuStep33Abi, 0x0806A8C1)) return;
    abi.fetches(4);
    abi.popReturn();
}



/// Spawn `0x0806A8E0` UI proc and record `(r1, r2, r0)` at `+0x24/+0x28/+0x2C` (`0x0806A8C4`).

pub fn uiSpawnProc6A8E0WithArgsAbi() callconv(.c) void {
    if (!abi.enter(0x0806A8C4)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[6] = rt.r[0];
    rt.r[4] = rt.r[1];
    rt.r[5] = rt.r[2];
    rt.r[0] = abi.read32(0x0806A8E0);
    abi.setRegNz(&rt.r[1], 1);
    if (!proc_mod.spawnProcCall(0x0806A8D5)) return;

    abi.fetches(8);
    abi.write32(rt.r[0] +% 0x24, rt.r[4]);
    abi.write32(rt.r[0] +% 0x28, rt.r[5]);
    abi.write32(rt.r[0] +% 0x2C, rt.r[6]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}



/// End `0x0806A8F0` UI proc (`0x0806A8E4`).

pub fn uiEndProc6A8F0Abi() callconv(.c) void {
    if (!abi.enter(0x0806A8E4)) return;
    shared.endProcPool(0x0806A8F0, 0x0806A8ED);
}



/// Spawn `0x0806BB18` overlay proc linked to parent `r0`, initializing table ptr `+0x3C` and timer `+0x44 = 8` (`0x0806BADC`).

pub fn uiSpawnLinkedProc6BB18Abi() callconv(.c) void {
    if (!abi.enter(0x0806BADC)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0806BB18);
    abi.setRegNz(&rt.r[1], 5);
    if (!proc_mod.spawnProcCall(0x0806BAE9)) return;

    abi.fetches(26);
    const proc_ptr = rt.r[0];
    rt.r[3] = proc_ptr;
    abi.write32(proc_ptr +% 0x20, rt.r[4]);
    abi.write16(proc_ptr +% 0x44, 8);
    rt.r[4] = rt.r[4] +% 0x46;
    const key: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[4])));
    rt.r[1] = abi.read32(0x0806BB1C);
    abi.write32(proc_ptr +% 0x3C, abi.read32(rt.r[1] +% (key << 2)));
    abi.write16(proc_ptr +% 0x40, 0);
    rt.r[0] = key;
    rt.r[2] = 0;
    abi.setRegNz(&rt.r[5], 0);
    abi.write32(proc_ptr +% 0x2C, key);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}



/// Spawn `0x0806BB5C` overlay proc storing parent `r0` at `+0x20` (`0x0806BB48`).

pub fn uiSpawnLinkedProc6BB5CAbi() callconv(.c) void {
    if (!abi.enter(0x0806BB48)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0806BB5C);
    abi.setRegNz(&rt.r[1], 6);
    if (!proc_mod.spawnProcCall(0x0806BB55)) return;

    abi.fetches(6);
    abi.write32(rt.r[0] +% 0x20, rt.r[4]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}



/// Set UI proc timers `(r0+0x1C = 1, r0+0x44 = 0x10)` and signal `0x08013BD0([0x0806BD34])` (`0x0806BD1C`).

pub fn uiSetProcTimersAndSignalAbi() callconv(.c) void {
    if (!abi.enter(0x0806BD1C)) return;
    abi.fetches(12);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x1C, 1);
    abi.write16(rt.r[0] +% 0x44, 0x10);
    rt.r[1] = 0x10;
    rt.r[0] = abi.read8(abi.read32(0x0806BD34));
    if (!proc_mod.clearProcSlotCall(0x0806BD31)) return;
    abi.fetches(4);
    abi.popReturn();
}











pub fn uiScreenStubReturnBAbi() callconv(.c) void { abi.popReturnFetches4Legacy(0x08040304); }


pub fn uiScreenRunTailClearAAbi() callconv(.c) void {
    if (!abi.enter(0x08041F0C)) return;
    runScreenTailClearBody(0);
}


pub fn uiScreenRunTailClearBAbi() callconv(.c) void {
    if (!abi.enter(0x08041F10)) return;
    runScreenTailClearBody(1);
}


pub fn uiScreenRunCopyPalSyncAAbi() callconv(.c) void {
    if (!abi.enter(0x08041F50)) return;
    runScreenCopyPalSyncBody(0);
}


pub fn uiScreenRunCopyPalSyncBAbi() callconv(.c) void {
    if (!abi.enter(0x08041F54)) return;
    runScreenCopyPalSyncBody(1);
}


pub fn uiScreenStubReturnAAbi() callconv(.c) void {
    if (!abi.enter(0x08040300)) return;
    abi.fetches(3);
    abi.fetches(3);
    abi.popRegsSeq(&.{ 4, 5 });
    abi.fetches(4);
    abi.popReturnTo(0);
}


pub fn uiMenuStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x08042E24)) return;
    clusters.clusterUiMenuStep(0);
}


inline fn runScreenDrawDivModRow(
    comptime addr_ptr: u32,
    comptime addr_off: u32,
    mod_div: u32,
    comptime lr1: u32,
    comptime lr2: u32,
    comptime lr3: u32,
    r6_add: u32,
) bool {
    rt.r[0] = abi.read8(abi.read32(abi.read32(addr_ptr)) +% abi.read32(addr_off));
    rt.r[1] = mod_div;
    if (!math.modUnsigned32Call(lr1)) return false;
    rt.r[0] = rt.r[0] & 0xFF;
    rt.r[1] = 0xA;
    if (!math.divUnsigned32Call(lr2)) return false;
    const val = rt.r[0] & 0xFF;
    rt.r[4] = val;
    rt.r[0] = val;
    if (!abi.call(uiScreenDrawHelperStubAbi, lr3)) return false;
    rt.r[6] = val +% r6_add;
    return true;
}

pub fn uiScreenDrawDivModPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08044F44)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const mode = abi.read8(abi.read32(0x08044F58));
    if (mode <= 5) {
        switch (mode) {
            0 => {
                rt.r[7] = 0;
                if (!runScreenDrawDivModRow(0x08044FA4, 0x08044FA8, 0x32, 0x08044F8B, 0x08044F95, 0x08044F9F, 5)) return;
            },
            1 => {
                rt.r[7] = 1;
                if (!runScreenDrawDivModRow(0x08044FD8, 0x08044FDC, 0x28, 0x08044FBF, 0x08044FC9, 0x08044FD3, 0xA)) return;
            },
            2 => {
                rt.r[7] = 2;
                if (!runScreenDrawDivModRow(0x0804500C, 0x08045010, 0x1E, 0x08044FF3, 0x08044FFD, 0x08045007, 0xE)) return;
            },
            3 => {
                rt.r[7] = 3;
                rt.r[6] = 0x11;
            },
            4 => {
                rt.r[7] = 4;
                rt.r[6] = 0x12;
            },
            else => {
                const target = abi.read32(abi.read32(0x08044F5C) +% (@as(u32, mode) << 2));
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }

    const r5_ptr = abi.read32(0x08045054);
    const r4_flag = abi.read32(0x08045058);
    rt.r[5] = r5_ptr;
    rt.r[4] = r4_flag;
    rt.r[0] = 0x38;
    rt.r[1] = 0x79;
    rt.r[2] = r5_ptr;
    rt.r[3] = ((rt.r[7] << 3) +% 0xB8) | r4_flag;
    rt.r[3] &= 0xFFFF;
    if (!hw.drawDispatchCall(0x08045039)) return;
    rt.r[0] = 0x38;
    rt.r[1] = 0x89;
    rt.r[2] = r5_ptr;
    rt.r[3] = ((rt.r[6] << 3) +% 0xB8) | r4_flag;
    rt.r[3] &= 0xFFFF;
    if (!hw.drawDispatchCall(0x0804504D)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenMarkDirtySpawnAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08045088)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8, 9, 10 });
    rt.r[13] -%= 0x14;

    const x_arg = rt.r[0] & 0xFF;
    const r9_row = rt.r[1] & 0xFF;
    var r10_idx: u32 = 0;
    const r4_st = abi.read32(0x080450DC);

    var r7_slot: u32 = 0;
    while (r7_slot <= 6) : (r7_slot = (r7_slot +% 1) & 0xFFFF) {
        const unit_ptr = abi.read32(abi.read32(0x080450E4)) +% (@as(u32, abi.read16(abi.read32(0x080450E0))) *% 0x68);
        var table_off = (@as(u32, abi.read8(r4_st +% 0x2C)) << 2) +% (@as(u32, abi.read8(unit_ptr +% 0x1E)) << 7);
        if (abi.read8(r4_st +% 0x8) != 0) {
            table_off +%= @as(u32, abi.read8(unit_ptr +% 0x1D)) *% 292;
        } else {
            table_off +%= 0x124;
        }
        const row_base = abi.read32(abi.read32(0x08045160) +% table_off);
        const r5_col = abi.read8(r7_slot +% abi.read32(0x08045164));
        const val = abi.read8(row_base +% (@as(u32, r5_col) *% 20) +% r9_row);
        if (val != 0xFF) {
            const pos_tbl = abi.read32(0x08045168);
            const anim_x = (x_arg +% (@as(u32, abi.read8(pos_tbl +% (r10_idx << 1))) << 3)) >> 3;
            const anim_y = abi.read8(pos_tbl +% (r10_idx << 1) +% 1);
            const unit_ptr2 = abi.read32(abi.read32(0x08045174)) +% (@as(u32, abi.read16(abi.read32(0x08045178))) *% 0x68);
            var r2_off = (@as(u32, abi.read8(r4_st +% 0x2C)) << 2) +% (@as(u32, abi.read8(unit_ptr2 +% 0x1E)) << 7);
            if (abi.read8(r4_st +% 0x8) != 0) {
                r2_off +%= @as(u32, abi.read8(unit_ptr2 +% 0x1D)) *% 292;
            } else {
                r2_off +%= 0x124;
            }
            const row_base2 = abi.read32(abi.read32(0x08045170) +% 0x34 +% r2_off);
            const r5_col2 = abi.read8(r7_slot +% abi.read32(0x08045164));
            const arg3 = abi.read8(row_base2 +% (@as(u32, r5_col2) *% 20) +% r9_row);
            abi.write32(rt.r[13], @as(u32, 0x80) << 8);
            abi.write32(rt.r[13] +% 0x4, 0);
            rt.r[0] = anim_x;
            rt.r[1] = anim_y;
            rt.r[2] = abi.read32(0x0804516C);
            rt.r[3] = arg3;
            if (!sprite_anim.spawnSpriteAnimExCall(0x080451B1)) return;
            r10_idx = (r10_idx +% 1) & 0xFFFF;
        }
    }

    if (!hw.markDisplayDirtyCall(0x080451CB)) return;
    rt.r[13] +%= 0x14;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenDrawPropertyIncomeAbi() callconv(.c) void {
    if (!abi.enter(0x0804521C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8, 9 });
    rt.r[13] -%= 0x8;
    const r4_x = rt.r[0] & 0xFF;
    const r5_y = rt.r[1] & 0xFF;
    const r8_cb = abi.read32(0x080452C8);
    const r3_anim1 = abi.read32(abi.read32(0x080452CC) +% (r5_y *% 20));
    const r6_flag = @as(u32, 0x80) << 8;

    abi.write32(rt.r[13], r6_flag);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = (r4_x +% 0x48) >> 3;
    rt.r[1] = 1;
    rt.r[2] = r8_cb;
    rt.r[3] = r3_anim1;
    if (!sprite_anim.spawnSpriteAnimCall(0x08045257)) return;

    const r9_x38 = r4_x +% 0x38;
    abi.write32(rt.r[13], r6_flag);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = r9_x38 >> 3;
    rt.r[1] = 3;
    rt.r[2] = r8_cb;
    rt.r[3] = abi.read32(0x080452D0);
    if (!sprite_anim.spawnSpriteAnimCall(0x0804526D)) return;

    rt.r[0] = r5_y;
    if (!abi.call(map.terrain.getPropertyIncomeValue, 0x08045273)) return;
    if (rt.r[0] != 0) {
        abi.write32(rt.r[13], r6_flag);
        abi.write32(rt.r[13] +% 0x4, rt.r[0]);
        rt.r[0] = (r4_x +% 0x58) >> 3;
        rt.r[1] = 5;
        rt.r[2] = r8_cb;
        rt.r[3] = abi.read32(0x080452D4);
        if (!sprite_anim.spawnSpriteAnimCall(0x0804528D)) return;
    }

    const r3_map = abi.read32(0x080452D8);
    const r6_idx = abi.read32(0x080452DC);
    var r2_i: u32 = 0;
    while (r2_i <= 2) : (r2_i = (r2_i +% 1) & 0xFFFF) {
        const r7_v = abi.read8(r2_i +% r6_idx);
        if (abi.read8(r5_y +% ((@as(u32, r7_v) *% 7) << 4) +% r3_map +% 0x24) != 0) {
            abi.write32(rt.r[13], r6_flag);
            abi.write32(rt.r[13] +% 0x4, 0);
            rt.r[0] = r9_x38 >> 3;
            rt.r[1] = 7;
            rt.r[2] = r8_cb;
            rt.r[3] = abi.read32(0x080452E0);
            if (!sprite_anim.spawnSpriteAnimCall(0x080452C5)) return;
            break;
        }
    }

    rt.r[0] = r4_x;
    rt.r[1] = r5_y;
    if (!abi.call(uiScreenMarkDirtySpawnAnimAbi, 0x080452F7)) return;
    if (!hw.markDisplayDirtyCall(0x080452FB)) return;

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenPanCameraPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x08045574)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 0x8;
    rt.r[0] = 0x2;
    if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0804557F)) return;

    const r1_keys = abi.read16(abi.read32(abi.read32(0x080455CC)) +% 0x4);
    if ((r1_keys & 0xC0) == 0) {
        const r1_k2 = abi.read16(abi.read32(abi.read32(0x08045668)) +% 0x4);
        if ((r1_k2 & (@as(u32, 0x81) << 1)) != 0) {
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0804563B)) return;
            if (!abi.call(uiEndProc45A24Abi, 0x0804563F)) return;
            rt.r[0] = abi.read8(abi.read32(0x0804566C));
            if (!proc.clearProcSlotCall(0x08045647)) return;
            if (!sound.playSfxCall(0x66, 0x0804564D)) return;
        }
    } else if ((r1_keys & 0x40) != 0) {
        const r5_flag = abi.read32(0x080455D0);
        if (abi.read8(r5_flag) != 0) {
            const r4_ptr = abi.read32(0x080455D8);
            abi.write32(rt.r[13], 0x8);
            abi.write32(rt.r[13] +% 0x4, @as(u32, 0xBA) << 1);
            rt.r[0] = abi.read32(0x080455D4);
            rt.r[1] = (abi.read8(r4_ptr) >> 3) +% 1;
            rt.r[2] = 0xB;
            rt.r[3] = 0xC;
            if (!hw.fillTileRectCall(0x080455B9)) return;
            rt.r[0] = abi.read8(r4_ptr);
            rt.r[1] = abi.read8(abi.read32(0x080455DC));
            if (!abi.call(uiScreenMarkDirtySpawnAnimAbi, 0x080455C3)) return;
            abi.write8(r5_flag, 0);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x080455CB)) return;
            if (!sound.playSfxCall(0x67, 0x08045627)) return;
        }
    } else {
        const r5_flag = abi.read32(0x08045654);
        if (abi.read8(r5_flag) == 0) {
            const r4_ptr = abi.read32(0x08045658);
            rt.r[0] = abi.read8(r4_ptr);
            if (!abi.call(uiScreenFillTileRectDirtyAbi, 0x080455F1)) return;
            abi.write8(r5_flag, 1);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x080455F9)) return;
            const team = abi.read8(abi.read32(0x08045664));
            const anim = abi.read32(abi.read32(0x08045660) +% ((@as(u32, team) -% 1) << 2));
            abi.write32(rt.r[13], @as(u32, 0x80) << 8);
            abi.write32(rt.r[13] +% 0x4, @as(u32, 0x80) << 1);
            rt.r[0] = (abi.read8(r4_ptr) >> 3) +% 1;
            rt.r[1] = 0xB;
            rt.r[2] = abi.read32(0x0804565C);
            rt.r[3] = anim;
            if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x08045621)) return;
            if (!sound.playSfxCall(0x67, 0x08045627)) return;
        }
    }

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenCursorHelperAAbi() callconv(.c) void {
    if (!abi.enter(0x08045FEC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8 });
    const r7_obj = rt.r[0];
    const r4_arg = rt.r[1] & 0xFFFF;
    var r6_cnt: u32 = 0;
    const r3_base: u32 = abi.read16(abi.read32(0x08046080));
    const r5_tbl = abi.read32(abi.read32(0x0804607C));
    const r1_flags = abi.read8(r5_tbl +% ((r3_base +% r4_arg) *% 12) +% 0x1);
    if ((r1_flags & 0x8) != 0) {
        r6_cnt = 1;
        if ((r1_flags & 0x10) == 0) {
            const limit = abi.read8(r7_obj +% 0x21);
            if (limit > 0) {
                const idx_tbl = abi.read32(0x08046084);
                var i: u32 = 0;
                while (i < limit) : (i = (i +% 1) & 0xFFFF) {
                    const slot = r5_tbl +% ((@as(u32, abi.read8(i +% idx_tbl)) +% r3_base) *% 12);
                    if ((abi.read8(slot +% 0x1) & 0x8) != 0) {
                        if (r4_arg == (abi.read8(slot +% 0x7) -% r3_base) or r4_arg == (abi.read8(slot +% 0x8) -% r3_base)) {
                            r6_cnt = (r6_cnt +% 1) & 0xFFFF;
                        }
                    }
                }
            }
        }
    }
    rt.r[0] = r6_cnt;
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}


pub fn uiScreenDrawDivJitterParticleAbi() callconv(.c) void {
    if (!abi.enter(0x08046B54)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8 });
    const r8_obj = rt.r[0];
    const p22 = r8_obj +% 0x22;
    if (abi.read8(p22) > 0x1D) abi.write8(p22, 0);
    const r5_cur: u32 = abi.read8(p22);
    const r7_val: u32 = if (r5_cur > 0xE) (0x1E -% r5_cur) & 0xFFFF else r5_cur;
    rt.r[0] = r7_val;
    rt.r[1] = 0x5;
    if (!math.divUnsigned32Call(0x08046B83)) return;
    const r7_div = rt.r[0] & 0xFFFF;
    abi.write8(p22, @truncate(r5_cur +% 1));

    const tbl = abi.read32(0x08046C38);
    const f1e: u32 = abi.read8(r8_obj +% 0x1E);
    const r5_c = abi.read32(0x08046C3C);
    const r6_d = abi.read32(0x08046C40);
    rt.r[0] = @bitCast(rt.sext16(@truncate(abi.read8(tbl +% (f1e *% 3) +% 1) -% r7_div)));
    rt.r[1] = 0x28;
    rt.r[2] = r5_c;
    rt.r[3] = r6_d;
    if (!hw.drawDispatchCall(0x08046BB3)) return;

    rt.r[0] = @bitCast(rt.sext16(@truncate((abi.read8(tbl +% (f1e *% 3) +% 2) +% r7_div) | (@as(u32, 0x80) << 5))));
    rt.r[1] = 0x28;
    rt.r[2] = r5_c;
    rt.r[3] = r6_d;
    if (!hw.drawDispatchCall(0x08046BDD)) return;

    rt.r[0] = abi.read8(tbl +% (f1e *% 3)) -% 4;
    rt.r[1] = 0x28;
    rt.r[2] = abi.read32(abi.read32(0x08046C44) +% (f1e << 2));
    rt.r[3] = abi.read32(0x08046C48);
    if (!hw.drawDispatchCall(0x08046BFB)) return;

    const p20 = r8_obj +% 0x20;
    if (abi.read8(p20) != 0) {
        rt.r[0] = 0x19;
        rt.r[1] = 0x38;
        rt.r[2] = 0x4;
        if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08046C0F)) return;
    }
    const r1_21 = abi.read8(r8_obj +% 0x21);
    if (r1_21 > 5) {
        if (@as(i32, @bitCast(@as(u32, abi.read8(p20)))) < @as(i32, @bitCast(@as(u32, r1_21) -% 6))) {
            rt.r[0] = 0x19;
            rt.r[1] = 0x97;
            rt.r[2] = 0x5;
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08046C2D)) return;
        }
    }

    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenDrawCompositeStepAbi() callconv(.c) void {
    if (!abi.enter(0x08046C4C)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4_obj = rt.r[0];
    if (abi.read8(r4_obj +% 0x21) == 0) {
        rt.r[0] = r4_obj;
        if (!abi.call(uiScreenDrawDivJitterParticleAbi, 0x08046C83)) return;
        const r4_a = abi.read32(0x08046CE8);
        const r3_b = abi.read32(0x08046CEC);
        rt.r[0] = 0xC;
        rt.r[1] = 0x8;
        rt.r[2] = r4_a;
        rt.r[3] = r3_b;
        if (!hw.drawDispatchCall(0x08046C91)) return;
        inline for (.{
            .{ 0x6A, 0x8, 0x08046CF0, 0x08046C9D },
            .{ 0xA2, 0x8, 0x08046CF4, 0x08046CA9 },
            .{ 0x4C, 0x20, 0x08046CF8, 0x08046CB5 },
            .{ 0x7A, 0x20, 0x08046CFC, 0x08046CC1 },
            .{ 0x9D, 0x20, 0x08046D00, 0x08046CCD },
            .{ 0xC8, 0x20, 0x08046D04, 0x08046CD9 },
        }) |row| {
            rt.r[0] = row[0];
            rt.r[1] = row[1];
            rt.r[2] = r4_a;
            rt.r[3] = abi.read32(row[2]);
            if (!hw.drawDispatchCall(row[3])) return;
        }
    } else {
        rt.r[0] = r4_obj;
        if (!abi.call(uiScreenPlaySfxAndStepAbi, 0x08046C5F)) return;
        const diff = (@as(u32, abi.read8(r4_obj +% 0x1F)) -% @as(u32, abi.read8(r4_obj +% 0x20))) << 20;
        rt.r[0] = 0xE;
        rt.r[1] = @bitCast(rt.asrConst(diff +% (@as(u32, 0xE8) << 14), 16));
        rt.r[2] = abi.read32(0x08046CE0);
        rt.r[3] = abi.read32(0x08046CE4);
        if (!hw.drawDispatchCall(0x08046C7D)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenClearProcPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x08046D08)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r5_obj = rt.r[0];
    const r1_keys = abi.read16(abi.read32(abi.read32(0x08046D20)) +% 0x4);
    if ((r1_keys & 0x1) != 0) {
        var r4_idx: i32 = @bitCast(rt.sext16(abi.read8(r5_obj +% 0x1F)));
        const tbl = abi.read32(0x08046D58);
        var r6_sel: u32 = rt.r[6];
        while (r4_idx >= 0) {
            r6_sel = abi.read8(@as(u32, @bitCast(r4_idx)) +% tbl);
            rt.r[0] = r5_obj;
            rt.r[1] = r6_sel;
            if (!abi.call(uiScreenCursorHelperAAbi, 0x08046D41)) return;
            if ((rt.r[0] & 0xFFFF) == 0) break;
            r4_idx = @as(i16, @truncate(r4_idx -% 1));
        }
        abi.write16(r5_obj +% 0x28, @truncate(r6_sel));
        if (!sound.playSfxCall(0x65, 0x08046D4F)) return;
        rt.r[0] = abi.read8(abi.read32(0x08046D5C));
        if (!proc.clearProcSlotCall(0x08046D57)) return;
    } else if ((r1_keys & 0x2) != 0) {
        if (!sound.playSfxCall(0x66, 0x08046D6F)) return;
        rt.r[0] = abi.read8(abi.read32(0x08046D7C));
        if (!proc.clearProcSlotCall(0x08046D77)) return;
        abi.write16(abi.read32(0x08046D80), 0x1);
    } else {
        rt.r[0] = r5_obj;
        if (!abi.call(uiScreenCopyMaskedPalDivAbi, 0x08046D8B)) return;
        rt.r[0] = r5_obj;
        if (!abi.call(uiScreenDrawCompositeStepAbi, 0x08046D91)) return;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenPlaySfxAndUpdateTextAbi() callconv(.c) void {
    if (!abi.enter(0x080475C8)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    var r4_moved: u32 = 0;
    const r2_keys_ptr = abi.read32(0x08047688);
    if ((abi.read16(abi.read32(r2_keys_ptr) +% 0x2) & 0x40) != 0) {
        const st = abi.read32(abi.read32(0x0804768C));
        const cur = rt.sext16(abi.read16(st +% 0x1E));
        const min_v = abi.read8(abi.read32(0x08047690) +% 0x36);
        if (cur == min_v) {
            abi.popRegsSeq(&.{ 4, 5 });
            abi.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        }
        const nxt = (abi.read16(st +% 0x1E) -% 1) & 0xFFFF;
        abi.write16(st +% 0x1E, @truncate(nxt));
        r4_moved = 1;
        const cur_scroll = abi.read16(st +% 0x20);
        if (nxt == cur_scroll) {
            const scroll_s: i32 = @bitCast(rt.sext16(cur_scroll));
            if (scroll_s > 0) {
                abi.write16(st +% 0x20, @truncate(cur_scroll -% 1));
                abi.write8(st +% 0x28, 0x2);
            }
        }
    }
    if ((abi.read16(abi.read32(r2_keys_ptr) +% 0x2) & 0x80) != 0) {
        const st = abi.read32(abi.read32(0x0804768C));
        const cur = rt.sext16(abi.read16(st +% 0x1E));
        const cnt: u32 = abi.read8(st +% 0x29);
        if (cur == ((cnt -% 1) & 0xFFFFFFFF)) {
            abi.popRegsSeq(&.{ 4, 5 });
            abi.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        }
        const nxt = (abi.read16(st +% 0x1E) +% 1) & 0xFFFF;
        abi.write16(st +% 0x1E, @truncate(nxt));
        r4_moved = 1;
        const r0_s = rt.sext16(@truncate(nxt));
        const r1_s = rt.sext16(abi.read16(st +% 0x20));
        if ((r0_s -% r1_s) == 3) {
            if (@as(i32, @bitCast(r1_s)) < @as(i32, @bitCast(cnt -% 5))) {
                abi.write16(st +% 0x20, @truncate(@as(u32, @bitCast(r1_s)) +% 1));
                abi.write8(st +% 0x28, 0x3);
            }
        }
    }
    if (r4_moved == 1) {
        if (!sound.playSfxCall(0x67, 0x08047667)) return;
        if (!abi.call(dialogs.uiDlgProcSpawn8Abi, 0x0804766B)) return;
        rt.r[0] = abi.read16(abi.read32(abi.read32(0x0804768C)) +% 0x1E);
        if (!abi.call(uiStore2ADispatch471C4Abi, 0x08047675)) return;
    }
    rt.r[0] = 0x4;
    rt.r[1] = abi.read16(abi.read32(abi.read32(0x0804768C)) +% 0x20);
    rt.r[2] = 0x3;
    if (!abi.call(uiScreenFillRectDirtyAnimAbi, 0x08047683)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenTrigAnimCoordsAbi() callconv(.c) void {
    if (!abi.enter(0x080479A4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 0x4;

    const slot = (@as(u32, @bitCast(rt.sext16(abi.read16(abi.read32(0x080479E8))))) *% 96) +% abi.read32(0x080479EC);
    const r2_st = abi.read32(abi.read32(0x080479F0));
    const r1_s: u32 = @bitCast(rt.sext16(abi.read16(r2_st +% 0x20)));
    rt.r[0] = (abi.read8(r2_st +% 0x1E) +% (r1_s *% 15)) & 0xFF;
    if (!abi.call(uiScreenTailHelperStubAbi, 0x080479D3)) return;

    const helper_ret = rt.r[0] & 0xFF;
    const f1c = abi.read16(slot +% 0x1C);
    const advance_20 = (f1c == 0 and helper_ret == 0x40) or
        (f1c == 1 and helper_ret == 0x24) or
        (f1c == 2 and helper_ret == 0x25) or
        (f1c == 3 and helper_ret == 0x23);
    if (advance_20) {
        abi.write16(slot +% 0x1E, 0x110);
        abi.write16(slot +% 0x20, abi.read16(slot +% 0x20) +% 1);
    } else {
        abi.write16(slot +% 0x1E, 0x100);
        abi.write16(slot +% 0x20, 0);
    }

    rt.r[0] = rt.sext16(abi.read16(slot +% 0x20)) << 4;
    rt.r[1] = 0x168;
    if (!math.modSigned32Call(0x08047A3F)) return;
    if (!math.sinDegCall(0x08047A43)) return;
    const s_off: u32 = @bitCast(rt.asrConst(rt.r[0] << 16, 25));
    const x_coord: u32 = @bitCast(rt.asrConst((@as(u32, abi.read16(slot +% 0x1E)) +% s_off) << 16, 16));
    const r5_p = abi.read32(0x08047AA4);
    rt.r[0] = rt.sext16(abi.read16(r5_p));
    rt.r[1] = x_coord;
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08047A5D)) return;
    rt.r[0] = rt.sext16(abi.read16(r5_p));
    rt.r[1] = x_coord;
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x08047A67)) return;

    const sp = rt.r[13];
    rt.r[0] = rt.sext16(abi.read16(r5_p));
    rt.r[1] = sp;
    rt.r[2] = sp +% 0x2;
    if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x08047A77)) return;

    const diff = (abi.read16(slot +% 0x24) -% abi.read16(abi.read32(0x08047AA8))) & abi.read32(0x08047AAC);
    abi.write16(sp, @truncate(diff));
    rt.r[0] = rt.sext16(abi.read16(r5_p));
    rt.r[1] = rt.sext16(abi.read16(sp));
    rt.r[2] = rt.sext16(abi.read16(sp +% 0x2));
    if (!sprite_anim.updateSpriteAnimCall(0x08047A9B)) return;

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenDrawDivParticleAbi() callconv(.c) void {
    if (!abi.enter(0x08045308)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8, 9, 10 });
    rt.r[13] -%= 0x4;

    const r7_val = rt.r[0] & 0xFF;
    const r8_val = rt.r[1] & 0xFF;
    abi.write32(rt.r[13], 0);
    const r5_x4 = r7_val +% 4;
    rt.r[0] = r5_x4;
    rt.r[1] = 0x8;
    rt.r[2] = abi.read32(0x08045354);
    rt.r[3] = @as(u32, 0xE0) << 8;
    if (!hw.drawDispatchCall(0x08045333)) return;

    var r0_off: u32 = 0;
    if (r8_val == 8) {
        const idx = abi.read8(abi.read32(0x0804535C));
        rt.r[0] = r5_x4;
        rt.r[1] = 0x8;
        rt.r[2] = abi.read32(abi.read32(0x08045358) +% (@as(u32, idx) << 2));
        rt.r[3] = 0;
        if (!hw.drawDispatchCall(0x0804534F)) return;
        r0_off = 0x20;
    } else {
        const r4_off = r8_val << 2;
        rt.r[0] = r5_x4;
        rt.r[1] = 0x8;
        rt.r[2] = abi.read32(abi.read32(0x08045474) +% r4_off);
        rt.r[3] = 0;
        if (!hw.drawDispatchCall(0x08045375)) return;
        r0_off = r4_off;
    }

    const r5_x55 = r7_val +% 0x55;
    const r4_tbl = abi.read32(0x08045478);
    const r1_base = abi.read32(0x0804547C);
    rt.r[0] = @bitCast(rt.asrConst(@as(u32, abi.read8(((r0_off +% r8_val) << 2) +% r1_base +% 0x8)) << 24, 24));
    rt.r[1] = 0xA;
    if (!math.divSigned32Call(0x08045391)) return;
    rt.r[0] = r5_x55;
    rt.r[1] = 0x1A;
    rt.r[2] = abi.read32(r4_tbl +% @as(u32, @bitCast(rt.asrConst(rt.r[0] << 24, 22))));
    rt.r[3] = abi.read32(0x08045480);
    if (!hw.drawDispatchCall(0x080453A3)) return;

    const r4_x38 = r7_val +% 0x38;
    rt.r[0] = r4_x38;
    rt.r[1] = 0x29;
    rt.r[2] = abi.read32(0x08045484);
    rt.r[3] = abi.read32(0x08045488);
    if (!hw.drawDispatchCall(0x080453B3)) return;

    const r9_x4 = r7_val +% 4;
    const r10_x8 = r7_val +% 8;
    const r6_x58: u32 = @bitCast(rt.asrConst((r7_val +% 0x58) << 16, 16));
    const idx_tbl = abi.read32(0x0804548C);
    const map_tbl = abi.read32(0x08045490);
    const tile_flag = abi.read32(0x08045494);
    const draw_p2 = abi.read32(0x08045498);
    var r5_i: i32 = 0;
    while (r5_i <= 2) : (r5_i = @as(i16, @truncate(r5_i +% 1))) {
        const r3_v = abi.read8(@as(u32, @bitCast(r5_i)) +% idx_tbl);
        if (abi.read8(((@as(u32, r3_v) *% 7) << 4) +% r8_val +% map_tbl) != 0) {
            rt.r[0] = r6_x58;
            rt.r[1] = 0x38;
            rt.r[2] = draw_p2;
            rt.r[3] = (((@as(u32, @bitCast(r5_i)) << 2) +% (@as(u32, 0xE4) << 1)) | tile_flag) & 0xFFFF;
            if (!hw.drawDispatchCall(0x080453FD)) return;
        }
    }

    rt.r[0] = r9_x4;
    rt.r[1] = 1;
    rt.r[2] = abi.read32(0x0804549C);
    rt.r[3] = abi.read32(0x080454A0);
    if (!hw.drawDispatchCall(0x08045415)) return;

    if (abi.read8(abi.read32(0x080454A4)) == 0) {
        rt.r[0] = r4_x38;
        rt.r[1] = 0x55;
        rt.r[2] = 0x4;
        if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08045543)) return;
        rt.r[0] = r10_x8;
        rt.r[1] = 0x50;
        rt.r[2] = abi.read32(0x08045560);
        rt.r[3] = abi.read32(0x08045564);
        if (!hw.drawDispatchCall(0x0804554F)) return;
    } else {
        rt.r[0] = r4_x38;
        rt.r[1] = 0x98;
        rt.r[2] = 0x5;
        if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08045429)) return;
        rt.r[0] = r10_x8;
        rt.r[1] = 0x50;
        rt.r[2] = abi.read32(0x080454A8);
        rt.r[3] = abi.read32(0x080454AC);
        if (!hw.drawDispatchCall(0x08045435)) return;

        const r10_ptr = abi.read32(0x080454B0) +% 0x34;
        const r6_st = abi.read32(0x080454B4);
        const r9_pos = abi.read32(0x080454B8);
        var r5_j: i32 = 0;
        while (r5_j <= 6) : (r5_j = @as(i16, @truncate(r5_j +% 1))) {
            const unit_ptr = abi.read32(abi.read32(0x080454C0)) +% (@as(u32, abi.read16(abi.read32(0x080454BC))) *% 0x68);
            var off = (@as(u32, abi.read8(r6_st +% 0x2C)) << 2) +% (@as(u32, abi.read8(unit_ptr +% 0x1E)) << 7);
            if (abi.read8(r6_st +% 0x8) != 0) {
                off +%= @as(u32, abi.read8(unit_ptr +% 0x1D)) *% 292;
            } else {
                off +%= 0x124;
            }
            const row_base = abi.read32(off +% r10_ptr);
            const r3_col = abi.read8(@as(u32, @bitCast(r5_j)) +% abi.read32(0x08045528));
            if (abi.read8(row_base +% (@as(u32, r3_col) *% 20) +% r8_val) != 0xFF) {
                const sp_cnt = abi.read32(rt.r[13]);
                rt.r[0] = abi.read8(r9_pos +% (sp_cnt << 1)) +% r7_val;
                rt.r[1] = abi.read8(r9_pos +% (sp_cnt << 1) +% 1);
                rt.r[2] = abi.read32(0x08045534);
                rt.r[3] = (((@as(u32, @bitCast(r5_j)) << 3) +% abi.read32(0x0804552C)) | abi.read32(0x08045530)) & 0xFFFF;
                if (!hw.drawDispatchCall(0x08045511)) return;
                abi.write32(rt.r[13], (sp_cnt +% 1) & 0xFFFF);
            }
        }
    }

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenCursorHelperBAbi() callconv(.c) void {
    if (!abi.enter(0x08046088)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8, 9, 10 });
    rt.r[13] -%= 0x18;

    const r0_obj = rt.r[0];
    var r6_key = rt.r[1] & 0xFFFF;
    const r2_mode = rt.r[2] & 0xFFFF;
    const r3_arg = rt.r[3] & 0xFFFF;
    var r9_ret: u32 = 0;
    const limit = abi.read8(r0_obj +% 0x21);

    if (r2_mode != 1) {
        if (limit > 0) {
            const base_x: u32 = abi.read16(abi.read32(0x08046220));
            const tbl = abi.read32(abi.read32(0x0804621C));
            const idx_tbl = abi.read32(0x08046224);
            var i: u32 = 0;
            while (i < limit) : (i = (i +% 1) & 0xFFFF) {
                const r4_id = abi.read8(i +% idx_tbl);
                const slot = tbl +% ((@as(u32, r4_id) +% base_x) *% 12);
                if ((abi.read8(slot +% 0x1) & 0x10) != 0) {
                    const d7 = (abi.read8(slot +% 0x7) -% base_x) & 0xFFFFFFFF;
                    const d8 = (abi.read8(slot +% 0x8) -% base_x) & 0xFFFFFFFF;
                    if (r6_key == d7 or r6_key == d8) {
                        r6_key = r4_id;
                        if (limit > 0) {
                            const r7_lim = (r3_arg +% 1) & 0xFFFF;
                            var j: u32 = 0;
                            while (j < limit) : (j = (j +% 1) & 0xFFFF) {
                                const slot2 = tbl +% ((@as(u32, abi.read8(j +% idx_tbl)) +% base_x) *% 12);
                                if ((abi.read8(slot2 +% 0x1) & 0x10) != 0) {
                                    const d7_2 = (abi.read8(slot2 +% 0x7) -% base_x) & 0xFFFF;
                                    const d8_2 = (abi.read8(slot2 +% 0x8) -% base_x) & 0xFFFF;
                                    if (r6_key == d7_2 or r6_key == d8_2) {
                                        if (r7_lim < limit) {
                                            var k: u32 = 0;
                                            while (k < limit) : (k = (k +% 1) & 0xFFFF) {
                                                const kv = abi.read8(k +% idx_tbl);
                                                if (kv == d7_2 or kv == d8_2) {
                                                    r9_ret = (r9_ret +% 2) & 0xFFFF;
                                                    break;
                                                }
                                            }
                                        }
                                        break;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    } else if (limit > 0) {
        const tbl = abi.read32(abi.read32(0x0804612C));
        const base_x: u32 = abi.read16(abi.read32(0x08046130));
        const idx_tbl = abi.read32(0x08046134);
        const r7_lim = (r3_arg +% 1) & 0xFFFF;
        var i: u32 = 0;
        while (i < limit) : (i = (i +% 1) & 0xFFFF) {
            const slot = tbl +% ((@as(u32, abi.read8(i +% idx_tbl)) +% base_x) *% 12);
            if ((abi.read8(slot +% 0x1) & 0x10) != 0) {
                const d7 = (abi.read8(slot +% 0x7) -% base_x) & 0xFFFF;
                const d8 = (abi.read8(slot +% 0x8) -% base_x) & 0xFFFF;
                if (r6_key == d7 or r6_key == d8) {
                    if (r7_lim < limit) {
                        var k: u32 = 0;
                        while (k < limit) : (k = (k +% 1) & 0xFFFF) {
                            const kv = abi.read8(k +% idx_tbl);
                            if (kv == d7 or kv == d8) {
                                r9_ret = (r9_ret +% 1) & 0xFFFF;
                                break;
                            }
                        }
                    }
                    break;
                }
            }
        }
    }

    rt.r[0] = r9_ret;
    rt.r[13] +%= 0x18;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}


pub fn uiScreenInitFullSubScreenAbi() callconv(.c) void {
    if (!abi.enter(0x0804662C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8, 9, 10 });
    rt.r[13] -%= 0x8;

    const r7_obj = rt.r[0];
    abi.write16(r7_obj +% 0x28, 0);
    abi.write8(r7_obj +% 0x22, 0);
    abi.write8(r7_obj +% 0x1E, 0);
    abi.write8(r7_obj +% 0x1F, 0);
    const r10_p20 = r7_obj +% 0x20;
    abi.write8(r10_p20, 0);

    const r5_c: u32 = @as(u32, 0xAB) << 1;
    rt.r[0] = r5_c;
    rt.r[1] = 0x43;
    if (!battle.damage.resolveCombatStateCall(0x0804665D)) return;
    rt.r[0] = (rt.r[0] +% r5_c) & 0xFFFF;
    rt.r[1] = 0x44;
    if (!battle.damage.resolveCombatStateCall(0x08046669)) return;

    rt.r[0] = abi.read16(abi.read32(0x080467E4));
    rt.r[1] = @as(u32, 0xAC) << 1;
    if (!abi.call(uiScreenResolveCombatStubAbi, 0x08046675)) return;

    const r5_v = r5_c +% 6;
    rt.r[0] = r5_v;
    rt.r[1] = 0x5;
    if (!battle.damage.resolveCombatStateCall(0x0804667F)) return;
    var r4_acc = (rt.r[0] +% r5_v) & 0xFFFF;
    inline for (.{
        .{ 0x6, 0x0804668F },
        .{ 0x7, 0x0804669D },
        .{ 0x16, 0x080466AB },
        .{ 0x31, 0x080466B9 },
        .{ 0x19, 0x080466C7 },
    }) |step| {
        rt.r[0] = r4_acc;
        rt.r[1] = step[0];
        if (!battle.damage.resolveCombatStateCall(step[1])) return;
        r4_acc = (r4_acc +% rt.r[0]) & 0xFFFF;
    }

    var r4_dst = abi.read32(0x080467E8);
    rt.r[0] = r4_dst;
    rt.r[1] = abi.read32(0x080467EC);
    rt.r[2] = 0x60;
    if (!dma.copyAutoAbiCall(0x080466D3)) return;
    r4_dst +%= 0x20;
    rt.r[0] = r4_dst;
    rt.r[1] = abi.read32(0x080467F0);
    rt.r[2] = 0x40;
    if (!dma.copyAutoAbiCall(0x080466DF)) return;
    r4_dst = abi.read32(0x080467F4);
    rt.r[0] = r4_dst;
    rt.r[1] = abi.read32(0x080467F8);
    rt.r[2] = 0x40;
    if (!dma.copyAutoAbiCall(0x080466EB)) return;
    rt.r[0] = r4_dst;
    rt.r[1] = abi.read32(0x080467FC);
    rt.r[2] = 0x40;
    if (!dma.copyAutoAbiCall(0x080466F5)) return;

    const r4_tbl = abi.read32(0x08046800);
    const r5_src = abi.read32(0x08046808);
    rt.r[0] = (@as(u32, abi.read8(abi.read32(0x08046804))) << 5) +% r5_src;
    rt.r[1] = @as(u32, 0xF0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804670B)) return;

    const r2_ptbl = abi.read32(0x0804680C);
    const r8_units = abi.read32(0x08046810);
    const r9_idx: u32 = abi.read16(abi.read32(0x080467E4));
    const team_b = abi.read8(abi.read32(r8_units) +% (r9_idx *% 0x68) +% 0x1A);
    rt.r[0] = abi.read32(r2_ptbl +% ((@as(u32, team_b) -% 1) << 2));
    rt.r[1] = abi.read32(0x08046814);
    rt.r[2] = 0x2;
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08046733)) return;

    rt.r[0] = (@as(u32, abi.read8(r4_tbl +% 0x4)) << 5) +% r5_src;
    rt.r[1] = @as(u32, 0xA0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08046743)) return;
    rt.r[0] = (@as(u32, abi.read8(r4_tbl +% 0xCC)) << 5) +% r5_src;
    rt.r[1] = @as(u32, 0xA8) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08046755)) return;
    rt.r[0] = (@as(u32, abi.read8(abi.read32(0x08046804))) << 5) +% r5_src;
    rt.r[1] = @as(u32, 0xB0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08046767)) return;

    const diff = (@as(u32, abi.read8(r7_obj +% 0x1F)) -% @as(u32, abi.read8(r10_p20))) << 20;
    rt.r[0] = 0xE;
    rt.r[1] = @bitCast(rt.asrConst(diff +% (@as(u32, 0xE8) << 14), 16));
    rt.r[2] = abi.read32(0x08046818);
    rt.r[3] = abi.read32(0x0804681C);
    if (!hw.drawDispatchCall(0x08046783)) return;

    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x08046789)) return;
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x0804678D)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x08046791)) return;

    abi.write32(rt.r[13], abi.read32(0x08046828));
    rt.r[0] = abi.read32(0x08046820);
    rt.r[1] = abi.read32(0x08046824);
    rt.r[2] = 0x1;
    rt.r[3] = 0x0;
    if (!hw.copyTileRectCall(0x080467A1)) return;

    rt.r[0] = r7_obj;
    rt.r[1] = abi.read8(r7_obj +% 0x1E);
    if (!abi.call(uiScreenStateHelperStubAbi, 0x080467A9)) return;

    const anim_tbl = abi.read32(0x08046830);
    const r9_idx2: u32 = abi.read16(abi.read32(0x080467E4));
    const team_b2 = abi.read8(abi.read32(r8_units) +% (r9_idx2 *% 0x68) +% 0x1A);
    const r5_f = @as(u32, 0x80) << 8;
    abi.write32(rt.r[13], r5_f);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = 0x4;
    rt.r[1] = 0x1;
    rt.r[2] = abi.read32(0x0804682C);
    rt.r[3] = abi.read32(anim_tbl +% (@as(u32, team_b2) << 2));
    if (!sprite_anim.spawnSpriteAnimCall(0x080467D5)) return;

    const r1_21 = r7_obj +% 0x21;
    const v21 = abi.read8(r1_21);
    const r3_anim = if (v21 != 0) @as(u32, abi.read8(r7_obj +% 0x1F)) +% 1 else v21;
    const r6_cb = abi.read32(0x080468B0);
    abi.write32(rt.r[13], r5_f);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = 0x10;
    rt.r[1] = 0x1;
    rt.r[2] = r6_cb;
    rt.r[3] = r3_anim;
    if (!sprite_anim.spawnSpriteAnimExCall(0x0804684F)) return;

    abi.write32(rt.r[13], r5_f);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = 0x11;
    rt.r[1] = 0x1;
    rt.r[2] = r6_cb;
    rt.r[3] = abi.read32(0x080468B4);
    if (!sprite_anim.spawnSpriteAnimCall(0x0804685F)) return;

    abi.write32(rt.r[13], r5_f);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = 0x13;
    rt.r[1] = 0x1;
    rt.r[2] = r6_cb;
    rt.r[3] = abi.read8(r1_21);
    if (!sprite_anim.spawnSpriteAnimExCall(0x08046873)) return;

    const r2_u = abi.read16(abi.read32(0x080468B8));
    const r3_u = abi.read32(abi.read32(abi.read32(0x080468BC)) +% (@as(u32, r2_u) *% 0x68));
    abi.write32(rt.r[13], r5_f);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = 0x1B;
    rt.r[1] = 0x1;
    rt.r[2] = r6_cb;
    rt.r[3] = r3_u;
    if (!sprite_anim.spawnSpriteAnimExCall(0x08046891)) return;

    rt.r[0] = r7_obj;
    if (!abi.call(uiScreenDivCopyTilemapAnimAbi, 0x08046897)) return;
    if (!hw.markDisplayDirtyCall(0x0804689B)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804689F)) return;

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


fn finishScreenPlaySfxAndStep() void {
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenPlaySfxAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08046948)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const r4_obj = rt.r[0];
    var r7_flag: u32 = 0;

    if ((abi.read16(abi.read32(abi.read32(0x08046988)) +% 0x2) & 0x40) != 0) {
        const cur = abi.read8(r4_obj +% 0x1F);
        if (cur == 0) {
            finishScreenPlaySfxAndStep();
            return;
        }
        abi.write8(r4_obj +% 0x1F, cur -% 1);
        r7_flag = 1;
        rt.r[0] = r4_obj;
        if (!abi.call(uiScreenAudioHelperStubAbi, 0x08046971)) return;
        const r2_v = abi.read8(r4_obj +% 0x1F);
        const p20 = r4_obj +% 0x20;
        if (r2_v == abi.read8(p20) and r2_v != 0) {
            abi.write8(p20, r2_v -% 1);
        } else if (r2_v == abi.read8(r4_obj +% 0x21) -% 1) {
            abi.write8(p20, r2_v);
        }
        if (!sound.playSfxCall(0x67, 0x0804699F)) return;
    }

    if ((abi.read16(abi.read32(abi.read32(0x080469D4)) +% 0x2) & 0x80) != 0) {
        const r1_cur = abi.read8(r4_obj +% 0x1F);
        const p21 = r4_obj +% 0x21;
        const lim: i32 = @bitCast(@as(u32, abi.read8(p21)) -% 1);
        if (@as(i32, @bitCast(@as(u32, r1_cur))) >= lim) {
            finishScreenPlaySfxAndStep();
            return;
        }
        abi.write8(r4_obj +% 0x1F, r1_cur +% 1);
        r7_flag = 1;
        rt.r[0] = r4_obj;
        if (!abi.call(uiScreenAudioHelperStubAbi, 0x080469C9)) return;
        const v21 = abi.read8(p21);
        const r5_lim: u32 = if (v21 > 5) (v21 -% 6) else 0;
        const r0_cur = abi.read8(r4_obj +% 0x1F);
        const p20 = r4_obj +% 0x20;
        const r3_20 = abi.read8(p20);
        if ((r0_cur -% r3_20) == 5 and @as(i32, @bitCast(@as(u32, r3_20))) < @as(i32, @bitCast(rt.sext16(@truncate(r5_lim))))) {
            abi.write8(p20, r3_20 +% 1);
        } else {
            const r2_v = r3_20 +% 1;
            if (@as(i32, @bitCast(@as(u32, r0_cur) -% @as(u32, r2_v))) > 4) {
                abi.write8(p20, r2_v);
            }
        }
        if (!sound.playSfxCall(0x67, 0x08046A11)) return;
    }

    if ((abi.read16(abi.read32(abi.read32(0x08046A48)) +% 0x2) & (@as(u32, 0x80) << 2)) != 0) {
        const p20 = r4_obj +% 0x20;
        const r3_20 = abi.read8(p20);
        if (r3_20 == 0) {
            finishScreenPlaySfxAndStep();
            return;
        }
        r7_flag = 1;
        const r1_1f: u32 = abi.read8(r4_obj +% 0x1F);
        const r5_diff = (r1_1f -% @as(u32, r3_20)) & 0xFFFF;
        const r5_s: i32 = @bitCast(rt.sext16(@truncate(r5_diff)));
        if ((@as(i32, @bitCast(r1_1f)) -% r5_s) > 5) {
            abi.write8(r4_obj +% 0x1F, @truncate(r1_1f -% 6));
            abi.write8(p20, r3_20 -% 6);
        } else {
            abi.write8(r4_obj +% 0x1F, @truncate(r5_diff));
            abi.write8(p20, 0);
        }
        if (!sound.playSfxCall(0x67, 0x08046A5D)) return;
    }

    if ((abi.read16(abi.read32(abi.read32(0x08046A9C)) +% 0x2) & (@as(u32, 0x80) << 1)) != 0) {
        const p20 = r4_obj +% 0x20;
        const r5_20 = abi.read8(p20);
        const r6_21 = abi.read8(r4_obj +% 0x21);
        if (@as(i32, @bitCast(@as(u32, r5_20))) >= @as(i32, @bitCast(@as(u32, r6_21) -% 6))) {
            finishScreenPlaySfxAndStep();
            return;
        }
        r7_flag = 1;
        const r1_1f: u32 = abi.read8(r4_obj +% 0x1F);
        const r5_diff = (r1_1f -% @as(u32, r5_20)) & 0xFFFF;
        const r5_s: i32 = @bitCast(rt.sext16(@truncate(r5_diff)));
        if ((@as(i32, @bitCast(r1_1f)) -% r5_s +% 12) <= @as(i32, @bitCast(@as(u32, r6_21)))) {
            abi.write8(r4_obj +% 0x1F, @truncate(r1_1f +% 6));
            abi.write8(p20, r5_20 +% 6);
        } else {
            const r2_v = r6_21 -% 6;
            abi.write8(p20, r2_v);
            abi.write8(r4_obj +% 0x1F, @truncate(r2_v +% r5_diff));
        }
        if (!sound.playSfxCall(0x67, 0x08046AB1)) return;
    }

    if ((abi.read16(abi.read32(abi.read32(0x08046AC8)) +% 0x2) & 0x20) != 0) {
        const f1e = abi.read8(r4_obj +% 0x1E);
        abi.write8(r4_obj +% 0x1E, if (f1e == 0) 3 else f1e -% 1);
        r7_flag = 1;
        rt.r[0] = r4_obj;
        if (!abi.call(uiScreenAudioHelperStubAbi, 0x08046AD9)) return;
        if (!sound.playSfxCall(0x67, 0x08046ADF)) return;
    }

    if ((abi.read16(abi.read32(abi.read32(0x08046AF8)) +% 0x2) & 0x10) != 0) {
        const f1e = abi.read8(r4_obj +% 0x1E);
        abi.write8(r4_obj +% 0x1E, if (f1e > 2) 0 else f1e +% 1);
        r7_flag = 1;
        rt.r[0] = r4_obj;
        if (!abi.call(uiScreenAudioHelperStubAbi, 0x08046B09)) return;
        if (!sound.playSfxCall(0x67, 0x08046B0F)) return;
    }

    if ((abi.read16(abi.read32(abi.read32(0x08046B4C)) +% 0x4) & 0xC) != 0) {
        if (abi.read8(r4_obj +% 0x21) == 0) {
            finishScreenPlaySfxAndStep();
            return;
        }
        const p_b50 = abi.read32(0x08046B50);
        abi.write8(p_b50, (abi.read8(p_b50) +% 1) & 1);
        r7_flag = 1;
        if (!sound.playSfxCall(0x67, 0x08046B3B)) return;
    }

    if (r7_flag == 1) {
        rt.r[0] = r4_obj;
        if (!abi.call(dialogs.uiDlgTextPanelDraw1Abi, 0x08046B45)) return;
    }
    finishScreenPlaySfxAndStep();
}


fn finishScreenFillRectDirtyAnim() void {
    rt.r[13] +%= 0x10;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenFillRectDirtyAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08046E8C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8, 9, 10 });
    rt.r[13] -%= 0x10;

    const r7_a = rt.r[0] & 0xFFFF;
    var r6_b = rt.r[1] & 0xFFFF;
    const r2_c = rt.r[2] & 0xFFFF;
    var r10_flag: u32 = 0;
    const r2_p28 = abi.read32(abi.read32(0x08046EC8)) +% 0x28;
    const mode = abi.read8(r2_p28);
    if (mode == 0) {
        finishScreenFillRectDirtyAnim();
        return;
    }
    if (mode == 1) {
        abi.write8(r2_p28, 0);
    } else if (mode == 2) {
        abi.write8(r2_p28, 1);
        r10_flag = 1;
    } else if (mode == 3) {
        r6_b = (r6_b -% 1) & 0xFFFF;
        r10_flag = 1;
        abi.write8(r2_p28, 1);
    }

    abi.write32(rt.r[13], 0xE);
    abi.write32(rt.r[13] +% 0x4, @as(u32, 0xBA) << 1);
    rt.r[0] = abi.read32(abi.read32(0x08046FAC)) +% 0x2C;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0xB;
    if (!hw.fillTileRectCall(0x08046F09)) return;

    const r4_lim: i32 = @bitCast(r7_a +% r10_flag);
    const r9_lim: i32 = @bitCast(r7_a << 1);
    if (r4_lim > 0) {
        const tbl_b0 = abi.read32(0x08046FB0);
        const tbl_b4 = abi.read32(0x08046FB4);
        const arg_sp = (r2_c << 28) >> 16;
        var r5_i: i32 = 0;
        while (r5_i < r4_lim) : (r5_i = @as(i16, @truncate(r5_i +% 1))) {
            const r3_idx = abi.read8(r6_b +% @as(u32, @bitCast(r5_i)) +% tbl_b4);
            const r2_bg = abi.read32(abi.read32(0x08046FAC)) +% 0x2C;
            const r3_anim = abi.read32(((@as(u32, r3_idx) *% 15) << 2) +% tbl_b0);
            abi.write32(rt.r[13], arg_sp);
            abi.write32(rt.r[13] +% 0x4, 0);
            rt.r[0] = 0;
            rt.r[1] = @bitCast(rt.asrConst(@as(u32, @bitCast(r5_i)) << 17, 16));
            rt.r[2] = r2_bg;
            rt.r[3] = r3_anim;
            if (!sprite_anim.spawnSpriteAnimCall(0x08046F4D)) return;
        }
    }

    if (r9_lim > 0) {
        const r8_dst = abi.read32(0x08046FB8);
        var r5_y: i32 = 0;
        while (r5_y < r9_lim) : (r5_y = @as(i16, @truncate(r5_y +% 1))) {
            const r6_drow = (@as(u32, @bitCast(r5_y)) +% 5) << 5;
            const r5_srow = (@as(u32, @bitCast(r5_y)) +% r10_flag) << 5;
            const src_base = abi.read32(abi.read32(0x08046FAC)) +% 0x2C;
            var r4_x: u32 = 0;
            while (r4_x <= 0xA) : (r4_x = (r4_x +% 1) & 0xFFFF) {
                const val = abi.read16(src_base +% ((r5_srow +% r4_x) << 1));
                abi.write16(r8_dst +% ((r6_drow +% r4_x +% 1) << 1), val);
            }
            if (!hw.markDisplayDirtyCall(0x08046F93)) return;
        }
    }

    finishScreenFillRectDirtyAnim();
}


pub fn uiScreenDrawDivPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08047064)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8 });

    const r5_st = abi.read32(abi.read32(0x0804717C));
    const r4_cnt: u32 = abi.read8(r5_st +% 0x29);
    const r6_div: u32 = if (@as(i32, @bitCast(r4_cnt)) > 3) 4 else r4_cnt;
    rt.r[0] = abi.read32(0x08047180);
    rt.r[1] = r4_cnt;
    if (!math.divSigned32Call(0x08047085)) return;

    rt.r[0] = rt.r[0] *% @as(u32, @bitCast(rt.sext16(abi.read16(r5_st +% 0x20))));
    rt.r[1] = @as(u32, 0xFA) << 1;
    if (!math.divSigned32Call(0x08047093)) return;
    var r5_cur_y = (rt.r[0] +% 0x2F) & 0xFFFF;

    rt.r[0] = 0x64 *% r4_cnt;
    rt.r[1] = r6_div;
    if (!math.divSigned32Call(0x080470A3)) return;
    rt.r[1] = rt.r[0];
    rt.r[0] = abi.read32(0x08047184);
    if (!math.divSigned32Call(0x080470AB)) return;

    const r7_v = rt.r[0] & 0xFFFF;
    var r4_blocks = r7_v >> 4;
    const r6_x: u32 = 0x76;
    const draw_p2 = abi.read32(0x08047188);
    const draw_p3 = abi.read32(0x0804718C);
    while (r4_blocks != 0) : (r4_blocks = (r4_blocks -% 1) & 0xFFFF) {
        rt.r[0] = r6_x;
        rt.r[1] = @bitCast(rt.sext16(@truncate(r5_cur_y)));
        rt.r[2] = draw_p2;
        rt.r[3] = draw_p3;
        if (!hw.drawDispatchCall(0x080470CD)) return;
        r5_cur_y = (r5_cur_y +% 0x10) & 0xFFFF;
    }

    const rem = r7_v & 0xF;
    if (rem != 0) {
        rt.r[0] = r6_x;
        rt.r[1] = @bitCast(rt.sext16(@truncate(r5_cur_y)));
        rt.r[2] = abi.read32(abi.read32(0x08047190) +% ((rem -% 1) << 2));
        rt.r[3] = draw_p3;
        if (!hw.drawDispatchCall(0x080470FD)) return;
    }

    rt.r[0] = r6_x;
    rt.r[1] = 0x2D;
    rt.r[2] = abi.read32(0x08047194);
    rt.r[3] = draw_p3;
    if (!hw.drawDispatchCall(0x0804710B)) return;

    const r7_ptr = abi.read32(0x0804717C);
    const r6_st = abi.read32(r7_ptr);
    var r5_f22: u32 = abi.read16(r6_st +% 0x22);
    if (r5_f22 > 0x1D) r5_f22 = 0;
    const r4_arg: u32 = if (r5_f22 > 0xE) (0x1E -% r5_f22) & 0xFFFF else r5_f22;

    rt.r[0] = r4_arg;
    rt.r[1] = 0x5;
    if (!math.divUnsigned32Call(0x0804712D)) return;
    const r4_div = rt.r[0] & 0xFFFF;
    abi.write16(r6_st +% 0x22, @truncate(r5_f22 +% 1));
    if (rt.sext16(abi.read16(r6_st +% 0x20)) != 0) {
        rt.r[0] = abi.read32(0x08047198);
        rt.r[1] = @bitCast(rt.sext16(@truncate(0x25 -% r4_div)));
        rt.r[2] = abi.read32(0x0804719C);
        rt.r[3] = abi.read32(0x080471A0);
        if (!hw.drawDispatchCall(0x0804714F)) return;
    }
    const st = abi.read32(r7_ptr);
    const cur_row: i32 = @bitCast(rt.sext16(abi.read16(st +% 0x20)));
    const max_row: i32 = @bitCast(@as(u32, abi.read8(st +% 0x29)) -% 4);
    if (cur_row < max_row) {
        rt.r[0] = 0x75;
        rt.r[1] = @bitCast(rt.sext16(@truncate(r4_div +% 0x65)));
        rt.r[2] = abi.read32(0x0804719C);
        rt.r[3] = abi.read32(0x080471A0);
        if (!hw.drawDispatchCall(0x08047171)) return;
    }
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


fn finishScreenInitPreviewAndPanelsA() void {
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenInitPreviewAndPanelsAAbi() callconv(.c) void {
    if (!abi.enter(0x08047694)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 0x8;
    const r5_st = abi.read32(0x080476B0);
    const r2_st = abi.read32(r5_st);
    const r0_state = abi.read8(r2_st +% 0x26);

    switch (r0_state) {
        1 => {
            if ((abi.read16(abi.read32(abi.read32(0x08047794)) +% 0xC) & 0x2) != 0) {
                if (!sound.playSfxCall(0x66, 0x08047779)) return;
                rt.r[0] = abi.read16(abi.read32(r5_st) +% 0x1E);
                if (!abi.call(dialogs.uiDlgProcSpawn9Abi, 0x08047781)) return;
                rt.r[0] = abi.read32(0x08047798);
                if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08047787)) return;
                const p26 = abi.read32(r5_st) +% 0x26;
                abi.write8(p26, abi.read8(p26) +% 1);
            } else {
                if (!abi.call(state.init.stateScriptPoolLookupAAbi, 0x080477A1)) return;
                if ((rt.r[0] & 0xFF) == 0) {
                    rt.r[0] = abi.read32(0x080477B8);
                    if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080477AD)) return;
                    rt.r[0] = abi.read8(abi.read32(0x080477BC));
                    if (!proc.clearProcSlotCall(0x080477B5)) return;
                    finishScreenInitPreviewAndPanelsA();
                    return;
                }
            }
        },
        0 => {
            const keys = abi.read16(abi.read32(abi.read32(0x080476E8)) +% 0x4);
            if ((keys & 0x2) != 0) {
                if (!sound.playSfxCall(0x66, 0x080476D7)) return;
                if (!abi.call(dialogs.uiDlgProcSpawn8Abi, 0x080476DB)) return;
                rt.r[0] = abi.read32(0x080476EC);
                if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080476E1)) return;
                abi.write16(abi.read32(0x080476F0), 1);
                rt.r[0] = abi.read8(abi.read32(0x080477BC));
                if (!proc.clearProcSlotCall(0x080477B5)) return;
                finishScreenInitPreviewAndPanelsA();
                return;
            } else if ((keys & 0x9) != 0) {
                const r4_p = abi.read32(0x08047754);
                const idx = rt.sext16(abi.read16(r2_st +% 0x1E));
                abi.write8(r4_p +% 0x2, abi.read8(@as(u32, @bitCast(idx)) +% abi.read32(0x08047758) +% 0x4));
                if (!abi.call(dialogs.uiDlgProcSpawn8Abi, 0x08047711)) return;
                rt.r[0] = abi.read16(abi.read32(r5_st) +% 0x1E);
                if (!abi.call(uiDispatchTable4720CAbi, 0x08047719)) return;
                abi.write32(rt.r[13], 0x8);
                abi.write32(rt.r[13] +% 0x4, @as(u32, 0xBA) << 1);
                rt.r[0] = abi.read32(0x0804775C);
                rt.r[1] = 0x1;
                rt.r[2] = 0x5;
                rt.r[3] = 0xB;
                if (!hw.fillTileRectCall(0x0804772F)) return;
                if (!hw.markDisplayDirtyCall(0x08047733)) return;
                rt.r[0] = abi.read8(r4_p +% 0x2);
                if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x08047739)) return;
                rt.r[0] = abi.read32(0x08047760);
                if (!abi.call(campaign.minimap.renderMinimapPreviewTiles, 0x0804773F)) return;
                if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x08047743)) return;
                const p26 = abi.read32(r5_st) +% 0x26;
                abi.write8(p26, abi.read8(p26) +% 1);
                if (!sound.playSfxCall(0x71, 0x08047753)) return;
            }
        },
        2 => abi.write8(r2_st +% 0x26, 3),
        3 => {
            rt.r[0] = abi.read16(r2_st +% 0x1E);
            if (!abi.call(uiStore2ADispatch471C4Abi, 0x080477CD)) return;
            const st_cur = abi.read32(r5_st);
            abi.write8(st_cur +% 0x28, 1);
            rt.r[0] = 0x4;
            rt.r[1] = abi.read16(st_cur +% 0x20);
            rt.r[2] = 0x3;
            if (!abi.call(uiScreenFillRectDirtyAnimAbi, 0x080477E3)) return;
            abi.write8(abi.read32(r5_st) +% 0x26, 0);
        },
        else => {},
    }

    const r4_st = abi.read32(0x08047818);
    if (abi.read8(abi.read32(r4_st) +% 0x26) == 0) {
        if (!abi.call(uiScreenPlaySfxAndUpdateTextAbi, 0x080477F9)) return;
        const cur = abi.read32(r4_st);
        const diff = (@as(u32, abi.read16(cur +% 0x1E)) -% @as(u32, abi.read16(cur +% 0x20))) << 20;
        rt.r[0] = 0x3;
        rt.r[1] = (diff +% (@as(u32, 0xA0) << 14)) >> 16;
        if (!abi.call(uiScreenCopyPalModDrawAbi, 0x08047811)) return;
    }
    finishScreenInitPreviewAndPanelsA();
}


pub fn uiScreenInitMapTilesAndPalAbi() callconv(.c) void {
    if (!abi.enter(0x08045670)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8 });
    rt.r[13] -%= 0x8;

    abi.write16(abi.read32(0x080458A8), 0);
    abi.write16(abi.read32(0x080458AC), 0);
    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x08045689)) return;

    abi.write32(rt.r[13], abi.read32(0x080458BC));
    rt.r[0] = abi.read32(0x080458B0);
    rt.r[1] = abi.read32(0x080458B4);
    rt.r[2] = abi.read8(abi.read32(0x080458B8)) >> 3;
    rt.r[3] = 0;
    if (!hw.copyTileRectCall(0x0804569D)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080456A1)) return;

    var r6_acc = abi.read32(0x080458C0);
    rt.r[0] = r6_acc;
    rt.r[1] = 0x29;
    if (!battle.damage.resolveCombatStateCall(0x080456AB)) return;
    var r4_acc = (rt.r[0] +% r6_acc) & 0xFFFF;
    inline for (.{
        .{ 0x2A, 0x080456BB },
        .{ 0x2B, 0x080456C9 },
        .{ 0x2C, 0x080456D7 },
        .{ 0x2D, 0x080456E5 },
        .{ 0x2E, 0x080456F3 },
        .{ 0x2F, 0x08045701 },
        .{ 0x3F, 0x0804570F },
        .{ 0x41, 0x0804571D },
        .{ 0x3D, 0x0804572B },
    }) |step| {
        rt.r[0] = r4_acc;
        rt.r[1] = step[0];
        if (!battle.damage.resolveCombatStateCall(step[1])) return;
        r4_acc = (r4_acc +% rt.r[0]) & 0xFFFF;
    }

    r6_acc +%= 0x4B;
    rt.r[0] = r6_acc;
    rt.r[1] = 0x59;
    if (!battle.damage.resolveCombatStateCall(0x08045735)) return;
    r4_acc = (rt.r[0] +% r6_acc) & 0xFFFF;
    rt.r[0] = r4_acc;
    rt.r[1] = 0x5A;
    if (!battle.damage.resolveCombatStateCall(0x08045745)) return;
    r4_acc = (r4_acc +% rt.r[0]) & 0xFFFF;
    rt.r[0] = r4_acc;
    rt.r[1] = 0x5B;
    if (!battle.damage.resolveCombatStateCall(0x08045753)) return;

    r6_acc +%= 0xC;
    rt.r[0] = r6_acc;
    rt.r[1] = 0x5C;
    if (!battle.damage.resolveCombatStateCall(0x0804575D)) return;
    rt.r[0] = (rt.r[0] +% r6_acc) & 0xFFFF;
    rt.r[1] = 0x5D;
    if (!battle.damage.resolveCombatStateCall(0x08045769)) return;

    rt.r[0] = abi.read32(0x080458C4);
    rt.r[1] = abi.read32(0x080458C8);
    if (!dma.copyVramCheckedCall(0x08045771)) return;

    const sp4 = rt.r[13] +% 0x4;
    abi.write16(sp4, 0);
    const r1_p = abi.read32(0x080458CC);
    abi.write32(r1_p, sp4);
    const r8_vram = abi.read32(0x080458D0);
    abi.write32(r1_p +% 0x4, r8_vram);
    abi.write32(r1_p +% 0x8, abi.read32(0x080458D4));

    rt.r[0] = abi.read8(abi.read32(0x080458D8));
    if (!abi.call(map.terrain.getPropertyIncomeValue, 0x0804578D)) return;
    const inc = rt.r[0] & 0xFFFF;
    if (inc != 0) {
        const r4_1000 = @as(u32, 0xFA) << 2;
        rt.r[0] = inc;
        rt.r[1] = r4_1000;
        if (!math.divUnsigned32Call(0x080457A1)) return;
        const r6_k = rt.r[0] & 0xFFFF;
        rt.r[0] = inc;
        rt.r[1] = r4_1000;
        if (!math.modUnsigned32Call(0x080457AD)) return;
        const r4_rem = rt.r[0] & 0xFFFF;
        rt.r[0] = r4_rem;
        rt.r[1] = 0x64;
        if (!math.modUnsigned32Call(0x080457B9)) return;
        const r7_rem2 = rt.r[0] & 0xFFFF;
        var r6_nz = r6_k;
        if (r6_k != 0) {
            rt.r[0] = abi.read32(abi.read32(0x080458DC) +% (r6_k << 2));
            rt.r[1] = r8_vram;
            if (!dma.copyVramCheckedCall(0x080457D1)) return;
        }
        rt.r[0] = r4_rem;
        rt.r[1] = 0x64;
        if (!math.divUnsigned32Call(0x080457D9)) return;
        const r5_h = rt.r[0] & 0xFFFF;
        if (r5_h != 0 or r6_k != 0) {
            rt.r[0] = abi.read32(abi.read32(0x080458DC) +% (r5_h << 2));
            rt.r[1] = abi.read32(0x080458E0);
            if (!dma.copyVramCheckedCall(0x080457F3)) return;
            r6_nz = (r6_nz +% r5_h) & 0xFFFF;
        }
        rt.r[0] = r7_rem2;
        rt.r[1] = 0xA;
        if (!math.divUnsigned32Call(0x08045801)) return;
        const r5_t = rt.r[0] & 0xFFFF;
        if (r5_t != 0 or r6_nz != 0) {
            rt.r[0] = abi.read32(abi.read32(0x080458DC) +% (r5_t << 2));
            rt.r[1] = abi.read32(0x080458E4);
            if (!dma.copyVramCheckedCall(0x0804581B)) return;
        }
        rt.r[0] = r7_rem2;
        rt.r[1] = 0xA;
        if (!math.modUnsigned32Call(0x08045825)) return;
        rt.r[0] = abi.read32(abi.read32(0x080458DC) +% ((rt.r[0] & 0xFFFF) << 2));
        rt.r[1] = abi.read32(0x080458E8);
        if (!dma.copyVramCheckedCall(0x08045833)) return;
    }

    const r5_tbl = abi.read32(0x080458EC);
    const r4_pal = abi.read32(0x080458F0);
    const c1 = @as(u32, 0xB9) << 2;
    rt.r[0] = (@as(u32, abi.read8(r5_tbl +% c1)) << 5) +% r4_pal;
    rt.r[1] = c1 -% 0x24;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804584B)) return;
    rt.r[0] = (@as(u32, abi.read8(r5_tbl +% (@as(u32, 0xA6) << 1))) << 5) +% r4_pal;
    rt.r[1] = @as(u32, 0xF0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08045861)) return;
    rt.r[0] = (@as(u32, abi.read8(r5_tbl +% (@as(u32, 0xB3) << 2))) << 5) +% r4_pal;
    rt.r[1] = @as(u32, 0xF8) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08045877)) return;

    const r5_d8 = abi.read32(0x080458D8);
    if (abi.read8(r5_d8) == 8) {
        const r4_p = abi.read32(0x080458F8);
        rt.r[0] = abi.read32(abi.read32(0x080458F4) +% (@as(u32, abi.read8(r4_p)) << 2));
        rt.r[1] = @as(u32, 0x98) << 2;
        rt.r[2] = 0x60;
        if (!dma.copyPaletteCall(0x08045895)) return;
        rt.r[0] = abi.read32(abi.read32(0x080458FC) +% (@as(u32, abi.read8(r4_p)) << 2));
        rt.r[1] = abi.read32(0x08045900);
        if (!hw.syncDisplayRegCall(0x080458A5)) return;
    } else {
        const r4_b = abi.read32(0x08045984);
        rt.r[0] = abi.read32(r4_b +% 0x10 +% ((@as(u32, abi.read8(r5_d8)) *% 5) << 2));
        rt.r[1] = @as(u32, 0x98) << 2;
        rt.r[2] = 0x60;
        if (!dma.copyPaletteCall(0x08045921)) return;
        rt.r[0] = abi.read32(r4_b +% 0xC +% ((@as(u32, abi.read8(r5_d8)) *% 5) << 2));
        rt.r[1] = abi.read32(0x08045988);
        if (!hw.syncDisplayRegCall(0x08045935)) return;
    }

    var r4_d = abi.read32(0x0804598C);
    rt.r[0] = r4_d;
    rt.r[1] = abi.read32(0x08045990);
    rt.r[2] = 0x60;
    if (!dma.copyAutoAbiCall(0x08045941)) return;
    rt.r[0] = r4_d +% 0x20;
    rt.r[1] = abi.read32(0x08045994);
    rt.r[2] = 0x40;
    if (!dma.copyAutoAbiCall(0x0804594D)) return;
    r4_d +%= 0x60;
    rt.r[0] = r4_d;
    rt.r[1] = abi.read32(0x08045998);
    rt.r[2] = 0x20;
    if (!dma.copyAutoAbiCall(0x08045959)) return;
    rt.r[0] = r4_d;
    rt.r[1] = abi.read32(0x0804599C);
    rt.r[2] = 0x20;
    if (!dma.copyAutoAbiCall(0x08045963)) return;

    rt.r[0] = abi.read8(abi.read32(0x080459A0));
    rt.r[1] = abi.read8(abi.read32(0x080459A4));
    if (!abi.call(uiScreenDrawPropertyIncomeAbi, 0x0804596F)) return;
    if (!abi.call(dialogs.uiDlgBgTileSetup7Abi, 0x08045973)) return;
    if (!sound.playSfxCall(0x65, 0x08045979)) return;

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


fn appendStateHelperMatchedEntries(
    r7_obj: u32,
    sp40: u32,
    r4_max_val: i8,
    is_zero: bool,
) void {
    const tbl_idx = abi.read32(if (is_zero) @as(u32, 0x08045BF4) else 0x08045D9C);
    const tbl_a = abi.read32(if (is_zero) @as(u32, 0x08045BF8) else 0x08045DA0);
    const base_b: u32 = abi.read16(abi.read32(if (is_zero) @as(u32, 0x08045BFC) else 0x08045DA4));
    const out_list = abi.read32(if (is_zero) @as(u32, 0x08045C00) else 0x08045DA8);
    var r9_cnt: u32 = 0;

    if (is_zero) {
        const sp48: i32 = @as(i32, r4_max_val) + 1;
        if (sp48 > 1) {
            var cur_rank: i32 = 0;
            while (cur_rank < sp48) : (cur_rank += 1) {
                var slot_j: i32 = 0;
                while (slot_j < 0x18) : (slot_j = @as(i8, @truncate(slot_j +% 1))) {
                    const rank_j: i8 = @bitCast(abi.read8(@as(u32, @bitCast(slot_j)) +% tbl_idx));
                    if (rank_j == cur_rank) {
                        var r3_u: u32 = 1;
                        while (r3_u <= 0x3F) : (r3_u += 1) {
                            const slot = tbl_a +% ((base_b +% r3_u) *% 12);
                            if (abi.read8(slot) == @as(u8, @intCast(slot_j))) {
                                abi.write8(out_list +% r9_cnt, @truncate(r3_u));
                                r9_cnt = (r9_cnt +% 1) & 0xFF;
                            }
                        }
                    }
                }
            }
        }
    } else if (r4_max_val > 0) {
        var cur_rank: i32 = r4_max_val;
        while (cur_rank > 0) : (cur_rank -= 1) {
            var slot_j: i32 = 0;
            while (slot_j < 0x18) : (slot_j = @as(i8, @truncate(slot_j +% 1))) {
                const rank_j: i8 = @bitCast(abi.read8(@as(u32, @bitCast(slot_j)) +% tbl_idx));
                if (rank_j == cur_rank) {
                    var r3_u: u32 = 1;
                    while (r3_u <= 0x3F) : (r3_u += 1) {
                        const slot = tbl_a +% ((base_b +% r3_u) *% 12);
                        if (abi.read8(slot) == @as(u8, @intCast(slot_j))) {
                            abi.write8(out_list +% r9_cnt, @truncate(r3_u));
                            r9_cnt = (r9_cnt +% 1) & 0xFF;
                        }
                    }
                }
            }
        }
    }

    abi.write8(out_list +% r9_cnt, 0xFF);
    abi.write8(r7_obj +% 0x21, @truncate(r9_cnt));

    if (sp40 == 0) {
        var k: u32 = 0;
        while (k < r9_cnt) : (k += 1) {
            abi.write8(rt.r[13] +% k, abi.read8(out_list +% k));
        }
    } else if (r9_cnt > 0) {
        const sp_base = abi.read32(abi.read32(if (is_zero) @as(u32, 0x08045C84) else 0x08045E2C));
        const r7_utbl = abi.read32(if (is_zero) @as(u32, 0x08045C88) else 0x08045E30);
        const r10_bx: u32 = abi.read16(abi.read32(if (is_zero) @as(u32, 0x08045C8C) else 0x08045E34));
        const arr_idx = abi.read32(if (is_zero) @as(u32, 0x08045C90) else 0x08045E38);
        var sp44: u32 = 0;
        var r4_target: i32 = if (is_zero) 0 else 0x64;
        while (true) {
            var r5_i: u32 = 0;
            while (r5_i < r9_cnt) : (r5_i += 1) {
                const r3_uid = abi.read8(r5_i +% arr_idx);
                const r2_slot = sp_base +% ((r10_bx +% r3_uid) *% 12);
                const match = switch (sp40) {
                    1 => (abi.read8(r2_slot +% 0x4) & 0x7F) == r4_target,
                    2 => (abi.read8(r2_slot +% 0x6) & 0x7F) == r4_target,
                    3 => blk: {
                        const f4 = abi.read16(r2_slot +% 0x4);
                        if (r4_target == 0 or r4_target == 0x64) {
                            if ((f4 & (@as(u32, 0xF0) << 3)) != 0) break :blk false;
                            const u_flag13 = abi.read8(((@as(u32, abi.read8(r2_slot)) *% 7) << 4) +% r7_utbl +% 0x13);
                            break :blk if (r4_target == 0) (u_flag13 != 0) else (u_flag13 == 0);
                        }
                        break :blk ((@as(u32, f4) << 21) >> 28) == @as(u32, @bitCast(r4_target));
                    },
                    else => true,
                };
                if (match) {
                    abi.write8(rt.r[13] +% sp44, r3_uid);
                    sp44 = (sp44 +% 1) & 0xFF;
                }
            }
            if (is_zero) {
                r4_target = @as(i8, @truncate(r4_target +% 1));
                if (r4_target >= 0x64) break;
            } else {
                r4_target = @as(i8, @truncate(r4_target -% 1));
                if (r4_target < 0) break;
            }
        }
    }

    var sp44_out: u32 = 0;
    const out_final = abi.read32(0x08045FE8);
    const r10_bx: u32 = abi.read16(abi.read32(0x08045FE0));
    const r7_tbl = abi.read32(abi.read32(0x08045FE4));
    var sp54: u32 = 0;
    while (sp54 < r9_cnt) : (sp54 += 1) {
        const r3_v = abi.read8(rt.r[13] +% sp54);
        if (r3_v == 0xFF) continue;
        const r2_slot = r7_tbl +% ((r10_bx +% r3_v) *% 12);
        if ((abi.read8(r2_slot +% 0x1) & 0x8) != 0) continue;

        abi.write8(out_final +% sp44_out, r3_v);
        abi.write8(rt.r[13] +% sp54, 0xFF);
        sp44_out = (sp44_out +% 1) & 0xFF;

        if ((abi.read8(r2_slot +% 0x1) & 0x10) != 0 and r9_cnt > 0) {
            const d7: i32 = @bitCast(rt.sext16(@truncate(abi.read8(r2_slot +% 0x7) -% r10_bx)));
            const d8: i32 = @bitCast(rt.sext16(@truncate(abi.read8(r2_slot +% 0x8) -% r10_bx)));
            var k: u32 = 0;
            while (k < r9_cnt) : (k += 1) {
                const cand = abi.read8(rt.r[13] +% k);
                if (cand == d7 or cand == d8) {
                    abi.write8(out_final +% sp44_out, cand);
                    abi.write8(rt.r[13] +% k, 0xFF);
                    sp44_out = (sp44_out +% 1) & 0xFF;
                    const slot2 = r7_tbl +% ((r10_bx +% cand) *% 12);
                    if ((abi.read8(slot2 +% 0x1) & 0x10) != 0 and r9_cnt > 0) {
                        const d7_2: i32 = @bitCast(rt.sext16(@truncate(abi.read8(slot2 +% 0x7) -% r10_bx)));
                        const d8_2: i32 = @bitCast(rt.sext16(@truncate(abi.read8(slot2 +% 0x8) -% r10_bx)));
                        var m: u32 = 0;
                        while (m < r9_cnt) : (m += 1) {
                            const cand2 = abi.read8(rt.r[13] +% m);
                            if (cand2 == d7_2 or cand2 == d8_2) {
                                abi.write8(out_final +% sp44_out, cand2);
                                abi.write8(rt.r[13] +% m, 0xFF);
                                sp44_out = (sp44_out +% 1) & 0xFF;
                            }
                        }
                    }
                }
            }
        }
    }
    abi.write8(out_final +% sp44_out, 0xFF);
}

pub fn uiScreenStateHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x08045AC8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8, 9, 10 });
    rt.r[13] -%= 0x60;

    const r7_obj = rt.r[0];
    const sp40 = rt.r[1];
    const r10_tbl0 = abi.read32(0x08045BF0);
    const r8_tbl1 = abi.read32(0x08045BF4);

    var r4_max_val: i8 = 0;
    var slot_i: i32 = 0;
    while (slot_i < 0x18) : (slot_i = @as(i8, @truncate(slot_i +% 1))) {
        const v: i8 = @bitCast(abi.read8(@as(u32, @bitCast(slot_i)) +% r8_tbl1));
        if (v > r4_max_val) r4_max_val = v;
    }

    appendStateHelperMatchedEntries(r7_obj, sp40, r4_max_val, abi.read8(r10_tbl0) == 0);

    rt.r[13] +%= 0x60;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenDivCopyTilemapAnimAbi() callconv(.c) void {
    if (!abi.enter(0x0804625C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 8, 9, 10 });
    rt.r[13] -%= 0x14;

    const r10_obj = rt.r[0];
    rt.r[0] = rt.r[13] +% 0xC;
    rt.r[1] = abi.read32(0x08046284);
    rt.r[2] = 0x4;
    if (!abi.call(crt.cMemcpy, 0x08046275)) return;

    const r5_p20 = r10_obj +% 0x20;
    var row_idx: u32 = 0;
    while (row_idx <= 5) : (row_idx = (row_idx +% 1) & 0xFFFF) {
        const idx_tbl = if (row_idx == 0) abi.read32(0x08046288) else abi.read32(0x08046560);
        const start_off = abi.read8(r5_p20);
        const r8_entry = abi.read8(start_off +% row_idx +% idx_tbl);
        if (r8_entry == 0xFF) break;

        const base_x: u32 = abi.read16(abi.read32(0x08046318));
        const r6_slot = abi.read32(abi.read32(0x08046314)) +% ((base_x +% r8_entry) *% 12);
        if (abi.read8(r6_slot) == 0) break;

        rt.r[0] = r10_obj;
        rt.r[1] = r8_entry;
        if (!abi.call(uiScreenCursorHelperAAbi, 0x080462BB)) return;
        const r7_cnt = (rt.r[0] +% 1) & 0xFFFF;
        const r9_y2 = row_idx << 1;

        if ((abi.read8(r6_slot +% 0x1) & 0x8) != 0) {
            rt.r[0] = r10_obj;
            rt.r[1] = r8_entry;
            rt.r[2] = (r7_cnt -% 1) & 0xFFFF;
            rt.r[3] = (abi.read8(r5_p20) +% row_idx) & 0xFFFF;
            if (!abi.call(uiScreenCursorHelperBAbi, 0x080462E9)) return;
            const b_ret = rt.r[0] & 0xFFFF;
            abi.write32(rt.r[13], @as(u32, 0x80) << 8);
            abi.write32(rt.r[13] +% 0x4, 0);
            rt.r[1] = @bitCast(rt.sext16(@truncate(r9_y2 +% 7)));
            if (b_ret == 1) {
                rt.r[0] = @bitCast(rt.sext16(@truncate(r7_cnt)));
                rt.r[2] = abi.read32(0x08046344);
                rt.r[3] = abi.read32(0x08046348);
                if (!sprite_anim.spawnSpriteAnimCall(0x08046343)) return;
            } else if (b_ret == 2) {
                rt.r[0] = @bitCast(rt.sext16(@truncate(r7_cnt -% 1)));
                rt.r[2] = abi.read32(0x080463FC);
                rt.r[3] = abi.read32(0x08046400);
                if (!sprite_anim.spawnSpriteAnimCall(0x08046369)) return;
            } else {
                rt.r[0] = @bitCast(rt.sext16(@truncate(r7_cnt)));
                rt.r[2] = abi.read32(0x0804631C);
                rt.r[3] = abi.read32(0x08046320);
                if (!sprite_anim.spawnSpriteAnimCall(0x08046313)) return;
            }
        }

        const r3_bx: u32 = abi.read16(abi.read32(0x08046404));
        const slot2 = abi.read32(abi.read32(0x08046408)) +% ((r8_entry +% r3_bx) *% 12);
        const arg0 = if ((abi.read8(slot2 +% 0x1) & 0x1) != 0) @as(u32, 0x80) << 1 else r3_bx;
        const r4_y = (r9_y2 +% 7) & 0xFFFF;
        abi.write32(rt.r[13], arg0);
        abi.write32(rt.r[13] +% 0x4, abi.read8(r6_slot +% 0x7));
        abi.write32(rt.r[13] +% 0x8, abi.read8(r6_slot +% 0x5) >> 3);
        rt.r[0] = abi.read32(0x080463FC);
        rt.r[1] = (r7_cnt +% 1) & 0xFFFF;
        rt.r[2] = r4_y;
        rt.r[3] = abi.read8(r6_slot);
        if (!abi.call(map.overlay.mapWritePackedTilemapDefaultAbi, 0x080463B1)) return;

        const r7_flag = (abi.read8(r6_slot +% 0x1) >> 3) & 1;
        const unit_id: u32 = abi.read8(r6_slot);
        const r3_anim = abi.read32(abi.read32(0x0804640C) +% ((unit_id *% 7) << 4));
        const pal_sp = abi.read16(rt.r[13] +% 0xC +% (r7_flag << 1));
        abi.write32(rt.r[13], @as(u32, 0x80) << 8);
        abi.write32(rt.r[13] +% 0x4, pal_sp);
        rt.r[0] = 0x8;
        rt.r[1] = @bitCast(rt.sext16(@truncate(r4_y)));
        rt.r[2] = abi.read32(0x080463FC);
        rt.r[3] = r3_anim;
        if (!sprite_anim.spawnSpriteAnimCall(0x080463E1)) return;

        const r1_hp = abi.read8(r6_slot +% 0x4);
        var r3_hp: u32 = 0;
        if ((r1_hp & 0x7F) != 0) {
            rt.r[0] = (r1_hp & 0x7F) -% 1;
            rt.r[1] = 0xA;
            if (!bios.divSwiCall(0x080463F7)) return;
            r3_hp = rt.r[0] +% 1;
        }
        const r5_y7: u32 = @bitCast(rt.sext16(@truncate(r9_y2 +% 7)));
        const r9_cb = abi.read32(0x080464B4);
        const r8_f = @as(u32, 0x80) << 8;
        const r4_p = abi.read16(rt.r[13] +% 0xC +% (r7_flag << 1));
        abi.write32(rt.r[13], r8_f);
        abi.write32(rt.r[13] +% 0x4, r4_p);
        rt.r[0] = 0x10;
        rt.r[1] = r5_y7;
        rt.r[2] = r9_cb;
        rt.r[3] = r3_hp;
        if (!sprite_anim.spawnSpriteAnimExCall(0x0804643D)) return;

        abi.write32(rt.r[13], r8_f);
        abi.write32(rt.r[13] +% 0x4, r4_p);
        rt.r[0] = 0x13;
        rt.r[1] = r5_y7;
        rt.r[2] = r9_cb;
        rt.r[3] = abi.read8(r6_slot +% 0x6) & 0x7F;
        if (!sprite_anim.spawnSpriteAnimExCall(0x08046455)) return;

        abi.write32(rt.r[13], r8_f);
        abi.write32(rt.r[13] +% 0x4, r4_p);
        rt.r[0] = 0x14;
        rt.r[1] = r5_y7;
        rt.r[2] = r9_cb;
        rt.r[3] = abi.read32(0x080464B8);
        if (!sprite_anim.spawnSpriteAnimCall(0x08046467)) return;

        const r7_utbl = abi.read32(0x080464BC);
        const u_off = (unit_id *% 7) << 4;
        abi.write32(rt.r[13], r8_f);
        abi.write32(rt.r[13] +% 0x4, r4_p);
        rt.r[0] = 0x16;
        rt.r[1] = r5_y7;
        rt.r[2] = r9_cb;
        rt.r[3] = abi.read8(u_off +% r7_utbl +% 0x12);
        if (!sprite_anim.spawnSpriteAnimExCall(0x08046487)) return;

        if (abi.read8(u_off +% r7_utbl +% 0xD) == 0) {
            abi.write32(rt.r[13], r8_f);
            abi.write32(rt.r[13] +% 0x4, r4_p);
            rt.r[0] = 0x19;
            rt.r[1] = r5_y7;
            rt.r[2] = r9_cb;
            if (abi.read8(u_off +% r7_utbl +% 0x13) != 0) {
                rt.r[3] = abi.read32(0x080464C0);
                if (!sprite_anim.spawnSpriteAnimCall(0x080464B1)) return;
            } else {
                rt.r[3] = abi.read32(0x080464DC);
                if (!sprite_anim.spawnSpriteAnimCall(0x080464D9)) return;
            }
        } else {
            abi.write32(rt.r[13], r8_f);
            abi.write32(rt.r[13] +% 0x4, r4_p);
            rt.r[0] = 0x18;
            rt.r[1] = r5_y7;
            rt.r[2] = r9_cb;
            rt.r[3] = (@as(u32, abi.read16(r6_slot +% 0x4)) << 21) >> 28;
            if (!sprite_anim.spawnSpriteAnimExCall(0x080464F9)) return;

            abi.write32(rt.r[13], r8_f);
            abi.write32(rt.r[13] +% 0x4, r4_p);
            rt.r[0] = 0x19;
            rt.r[1] = r5_y7;
            rt.r[2] = r9_cb;
            rt.r[3] = abi.read32(0x0804655C);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804650D)) return;

            abi.write32(rt.r[13], r8_f);
            abi.write32(rt.r[13] +% 0x4, r4_p);
            rt.r[0] = 0x1B;
            rt.r[1] = r5_y7;
            rt.r[2] = r9_cb;
            rt.r[3] = abi.read8(u_off +% r7_utbl +% 0xD);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804652B)) return;
        }
    }

    rt.r[13] +%= 0x14;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenInitMinimapAndPanelsAbi() callconv(.c) void {
    if (!abi.enter(0x0804727C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0x4;

    rt.r[0] = abi.read32(0x08047318);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08047287)) return;
    if (!abi.call(proc.procVramSyncStepAbi, 0x0804728B)) return;
    if (!abi.call(proc.fadeCommitAndStepAbi, 0x0804728F)) return;
    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x08047295)) return;
    rt.r[0] = 0x15;
    if (!abi.call(state.init.stateUploadPaletteAndUpdateSaveAbi, 0x0804729B)) return;
    if (!abi.call(dialogs.uiDlgBgTileSetup6Abi, 0x0804729F)) return;
    rt.r[0] = 0;
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x080472A5)) return;
    if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x080472A9)) return;

    rt.r[0] = abi.read32(0x0804731C);
    rt.r[1] = @as(u32, 0xA0) << 1;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080472B5)) return;
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x080472B9)) return;
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x080472BD)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x080472C1)) return;
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x080472C5)) return;

    abi.write8(abi.read32(0x08047320), 0x9);
    const r6_st = abi.read32(0x08047324);
    const r2_st = abi.read32(r6_st);
    const r7_src = abi.read32(0x08047328);
    abi.write16(r2_st +% 0x1E, abi.read8(r7_src +% 0x1F));
    const r4_p = abi.read32(0x0804732C);
    const r3_res = abi.read32(0x08047330);
    abi.write8(r4_p +% 0x2, abi.read8(@as(u32, @bitCast(rt.sext16(abi.read16(r2_st +% 0x1E)))) +% r3_res +% 0x4));
    abi.write8(r2_st +% 0x26, 0);
    abi.write8(abi.read32(r6_st) +% 0x29, abi.read8(r7_src +% 0x1E));

    const p29 = abi.read32(r6_st) +% 0x29;
    const r1_v = abi.read8(p29);
    if (@as(i32, @bitCast(@as(u32, r1_v))) < @as(i32, @bitCast(@as(u32, abi.read8(r3_res +% 0x37)) +% 1))) {
        abi.write8(p29, r1_v +% 1);
    }

    if (abi.read8(r7_src +% 0x1E) <= 3) {
        abi.write16(abi.read32(r6_st) +% 0x20, 0);
    } else {
        const r1_s = abi.read32(r6_st);
        const r0_s: i32 = @bitCast(rt.sext16(abi.read16(r1_s +% 0x1E)));
        const max_s: i32 = @bitCast(@as(u32, abi.read8(r1_s +% 0x29)) -% 4);
        if (r0_s > max_s) {
            abi.write16(r1_s +% 0x20, @truncate(@as(u32, @bitCast(max_s))));
        } else {
            const r2_v = abi.read16(r1_s +% 0x1E);
            abi.write16(r1_s +% 0x20, if (r0_s == 0) r2_v else r2_v -% 1);
        }
    }

    const r2_p = abi.read32(0x08047508);
    const r1_s = abi.read32(r2_p);
    const r4_v: u32 = (abi.read16(r1_s +% 0x20) +% 3) & 0xFFFF;
    if (@as(i32, @bitCast(rt.sext16(abi.read16(r1_s +% 0x1E)))) > @as(i32, @bitCast(r4_v))) {
        abi.write16(r1_s +% 0x1E, @truncate(r4_v));
    }

    const cur_s = abi.read32(r2_p);
    abi.write16(cur_s +% 0x24, 0);
    abi.write16(abi.read32(0x0804750C), 0);
    const cnt = abi.read8(cur_s +% 0x29);
    if (cnt > 0) {
        const r6_idx = abi.read32(0x08047510);
        const r5_names = abi.read32(0x08047514);
        var r4_i: u32 = 0;
        while (r4_i < cnt) : (r4_i = (r4_i +% 1) & 0xFFFF) {
            const r2_id: u32 = abi.read8(r4_i +% r6_idx);
            rt.r[0] = abi.read32(r5_names +% ((r2_id *% 15) << 2));
            rt.r[1] = 0;
            if (!abi.call(co.coNameCompareAndMeasureAbi, 0x08047397)) return;
        }
    }

    const r6_p = abi.read32(0x08047508);
    const cur2 = abi.read32(r6_p);
    const diff = (@as(u32, abi.read16(cur2 +% 0x1E)) -% @as(u32, abi.read16(cur2 +% 0x20))) << 20;
    rt.r[0] = 0x3;
    rt.r[1] = (diff +% (@as(u32, 0xA0) << 14)) >> 16;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload13Abi, 0x080473C3)) return;

    rt.r[0] = abi.read32(0x08047518);
    rt.r[1] = 0x43;
    if (!battle.damage.resolveCombatStateCall(0x080473CB)) return;

    const c_1 = @as(u32, 0x87) << 2;
    const r4_pal = abi.read32(0x08047520);
    rt.r[0] = (@as(u32, abi.read8(abi.read32(0x0804751C) +% c_1)) << 5) +% r4_pal;
    rt.r[1] = c_1 +% 0x24;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080473E3)) return;

    rt.r[0] = abi.read32(0x08047524);
    rt.r[1] = 0;
    rt.r[2] = 0xC;
    if (!abi.call(intel.uiIntelCopyPalSyncRegAbi, 0x080473ED)) return;

    rt.r[0] = r4_pal +% 0xC0;
    rt.r[1] = @as(u32, 0xE0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080473FB)) return;

    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = 0x2;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload12Abi, 0x08047405)) return;

    const r4_p28 = abi.read32(0x08047528);
    rt.r[0] = r4_p28;
    rt.r[1] = 0x60;
    rt.r[2] = 0x40;
    if (!dma.copyPaletteCall(0x08047411)) return;
    rt.r[0] = r4_p28;
    rt.r[1] = @as(u32, 0xC0) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0804741D)) return;

    rt.r[0] = 0;
    rt.r[1] = abi.read32(0x0804752C);
    rt.r[2] = 0;
    if (!abi.call(shop.uiShopCopyVramCheckedAbi, 0x08047427)) return;

    rt.r[0] = 0;
    rt.r[1] = abi.read32(0x08047530);
    rt.r[2] = 0x6;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload7Abi, 0x08047431)) return;

    rt.r[0] = 0;
    rt.r[1] = abi.read32(0x08047534);
    rt.r[2] = 0x4;
    rt.r[3] = 0;
    if (!abi.call(dialogs.uiDlgResultMenuStep32Abi, 0x0804743D)) return;

    const r5_dst = abi.read32(0x08047538);
    const r4_h = abi.read32(0x08047540);
    abi.write32(rt.r[13], r4_h);
    rt.r[0] = r5_dst;
    rt.r[1] = abi.read32(0x0804753C);
    rt.r[2] = 0;
    rt.r[3] = 0x1;
    if (!hw.copyTileRectCall(0x0804744F)) return;

    abi.write32(rt.r[13], r4_h);
    rt.r[0] = r5_dst;
    rt.r[1] = abi.read32(0x08047544);
    rt.r[2] = 0;
    rt.r[3] = 0x4;
    if (!hw.copyTileRectCall(0x0804745D)) return;

    abi.write32(rt.r[13], r4_h);
    rt.r[0] = r5_dst;
    rt.r[1] = abi.read32(0x08047548);
    rt.r[2] = 0x12;
    rt.r[3] = 0xC;
    if (!hw.copyTileRectCall(0x0804746B)) return;

    rt.r[0] = abi.read32(0x0804754C);
    rt.r[1] = 0xA0;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08047475)) return;

    const cur3 = abi.read32(r6_p);
    if (abi.read8(cur3 +% 0x26) == 0) {
        abi.write8(cur3 +% 0x28, 1);
        const cur4 = abi.read32(r6_p);
        const n_rows = abi.read8(cur4 +% 0x29);
        rt.r[0] = if (n_rows > 3) 4 else n_rows;
        rt.r[1] = abi.read16(cur4 +% 0x20);
        rt.r[2] = 0x3;
        if (!abi.call(uiScreenFillRectDirtyAnimAbi, 0x080474A1)) return;
    }

    rt.r[0] = abi.read32(0x08047550);
    rt.r[1] = abi.read32(0x08047554);
    rt.r[2] = @as(u32, 0x80) << 2;
    if (!dma.copyAutoAbiCall(0x080474AD)) return;

    rt.r[0] = abi.read32(0x08047558);
    rt.r[1] = @as(u32, 0xA8) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080474B9)) return;

    rt.r[0] = abi.read8(abi.read32(0x0804755C) +% 0x2);
    if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x080474C1)) return;
    rt.r[0] = abi.read32(0x08047560);
    if (!abi.call(campaign.minimap.renderMinimapPreviewTiles, 0x080474C7)) return;
    if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x080474CB)) return;

    rt.r[0] = abi.read32(0x08047564);
    rt.r[1] = @as(u32, 0xB8) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080474D7)) return;

    rt.r[0] = abi.read32(0x08047568);
    rt.r[1] = abi.read32(0x0804756C);
    if (!hw.syncDisplayRegCall(0x080474DF)) return;
    rt.r[0] = abi.read32(0x08047570);
    rt.r[1] = abi.read32(0x08047574);
    if (!hw.syncDisplayRegCall(0x080474E7)) return;

    if (!hw.markDisplayDirtyCall(0x080474EB)) return;
    if (!hw.markBgDirtyCall(0x080474EF)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080474F3)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x080474F7)) return;
    if (!abi.call(uiApplyBlendPreset4218Abi, 0x080474FB)) return;

    rt.r[0] = 0xCE;
    if (!abi.call(sound.switchBgmAndSyncVolume, 0x08047501)) return;

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenSetupVramAndPalettesAbi() callconv(.c) void {
    if (!abi.enter(0x08047B64)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6 });
    rt.r[13] -%= 0x8;

    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x08047B73)) return;
    rt.r[0] = abi.read32(0x08047C34);
    if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x08047B79)) return;
    rt.r[0] = abi.read32(0x08047C38);
    if (!abi.call(state.loop.setVBlankCallback, 0x08047B7F)) return;
    rt.r[0] = abi.read32(0x08047C3C);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08047B85)) return;

    const r5_st = abi.read32(0x08047C40);
    const st = abi.read32(r5_st);
    inline for ([_]u32{ 0x1E, 0x20, 0x22, 0x24, 0x26, 0x28, 0x2A }) |off| {
        abi.write16(st +% off, 0);
    }
    abi.write8(st +% 0x63, 0);
    abi.write8(st +% 0x61, 0xE -% (abi.read8(st +% 0x5E) >> 1));
    abi.write8(st +% 0x62, 0);
    abi.write8(st +% 0x64, 0);
    abi.write8(st +% 0x68, 0);

    rt.r[0] = 0;
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x08047BC9)) return;
    if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x08047BCD)) return;

    rt.r[0] = abi.read32(0x08047C44);
    rt.r[1] = @as(u32, 0xA0) << 1;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08047BD9)) return;

    const p_c48 = abi.read32(0x08047C48);
    abi.write8(p_c48 +% 1, (abi.read8(p_c48 +% 1) & 0x3F) | 0x40);
    const p_c4c = abi.read32(0x08047C4C);
    abi.write8(p_c4c +% 1, abi.read8(p_c4c +% 1) & 0xFD);

    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 0x4, abi.read32(0x08047C54));
    rt.r[0] = abi.read32(0x08047C50);
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x1E;
    if (!hw.fillTileRectCall(0x08047C07)) return;

    if (abi.read8(abi.read32(0x08047C58)) != 0 or abi.read8(abi.read32(r5_st) +% 0x5C) != 0) {
        abi.write16(abi.read32(0x08047C5C), @truncate(abi.read32(0x08047C60)));
        abi.write16(abi.read32(0x08047C64), @as(u16, 0xEC) << 1);
        abi.write16(abi.read32(r5_st) +% 0x2A, 0xF0);
    } else {
        const r3_v = abi.read32(0x08047E28);
        abi.write16(abi.read32(0x08047E24), @truncate(r3_v));
        abi.write16(abi.read32(0x08047E2C), @truncate(r3_v -% 1));
        abi.write16(abi.read32(r5_st) +% 0x2A, 0xA0);
    }

    if (!abi.call(proc.winBoxStyleInitAAbi, 0x08047C81)) return;
    const r8_cb = abi.read32(0x08047E30);
    rt.r[0] = r8_cb;
    rt.r[1] = abi.read32(0x08047E34);
    rt.r[2] = @as(u32, 0x80) << 4;
    if (!dma.copyAutoAbiCall(0x08047C8F)) return;
    if (!abi.call(proc.winBoxStyleInitCAbi, 0x08047C93)) return;
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08047C97)) return;

    const r6_anims = abi.read32(0x08047E38);
    const r5_f: u32 = @as(u32, 0x80) << 8;
    inline for ([_]struct { y: u32, off: u32, lr: u32 }{
        .{ .y = 0x6, .off = 0x0, .lr = 0x08047CAF },
        .{ .y = 0x8, .off = 0x4, .lr = 0x08047CBF },
        .{ .y = 0xA, .off = 0x8, .lr = 0x08047CCF },
        .{ .y = 0xC, .off = 0xC, .lr = 0x08047CDF },
        .{ .y = 0xE, .off = 0x10, .lr = 0x08047CEF },
    }) |item| {
        abi.write32(rt.r[13], r5_f);
        abi.write32(rt.r[13] +% 0x4, 0);
        rt.r[0] = 0x6;
        rt.r[1] = item.y;
        rt.r[2] = r8_cb;
        rt.r[3] = abi.read32(r6_anims +% item.off);
        if (!sprite_anim.spawnSpriteAnimCall(item.lr)) return;
    }

    const r2_st = abi.read32(0x08047E3C);
    const st2 = abi.read32(r2_st);
    const r5_src = abi.read32(st2 +% 0x58);
    var r4_i: i32 = 0;
    while (r4_i < @as(i32, abi.read8(st2 +% 0x5F))) : (r4_i += 1) {
        const idx: u32 = @bitCast(r4_i);
        abi.write8(abi.read32(r2_st) +% 0x41 +% idx, abi.read8(r5_src +% idx));
    }
    const r5_e3c = abi.read32(0x08047E3C);
    abi.write8(abi.read32(r5_e3c) +% 0x41 +% @as(u32, @bitCast(r4_i)), 0);
    rt.r[0] = abi.read32(r5_e3c) +% 0x41;
    if (!abi.call(proc.fadeSlotStatusCheckAbi, 0x08047D39)) return;
    if (!abi.call(uiScreenTailNoopStubAbi, 0x08047D3D)) return;

    var r4_k: i32 = 0;
    const st3 = abi.read32(r5_e3c);
    while (r4_k < @as(i32, abi.read8(st3 +% 0x5F))) : (r4_k += 1) {
        const idx: u32 = @bitCast(r4_k);
        const ch = abi.read8(st3 +% 0x41 +% idx);
        if (ch == 0) break;
        abi.write8(st3 +% 0x2C +% idx, ch);
    }
    abi.write8(abi.read32(r5_e3c) +% 0x5D, @truncate(@as(u32, @bitCast(r4_k))));
    rt.r[0] = 0;
    if (!abi.call(dialogs.uiDlgResultMenuStep2Abi, 0x08047D95)) return;
    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = 0;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload12Abi, 0x08047D9F)) return;

    rt.r[0] = abi.read32(0x08047E40);
    rt.r[1] = 0;
    if (!abi.call(proc.procSpawnRootAbi, 0x08047DA7)) return;

    rt.r[0] = abi.read32(0x08047E44);
    rt.r[1] = abi.read32(0x08047E48);
    if (!dma.copyVramCheckedCall(0x08047DAF)) return;
    rt.r[0] = abi.read32(0x08047E4C);
    rt.r[1] = abi.read32(0x08047E50);
    if (!dma.copyVramCheckedCall(0x08047DB7)) return;

    const r4_p1 = abi.read32(0x08047E54);
    inline for ([_]struct { off: u32, lr: u32 }{
        .{ .off = 0xB8 << 2, .lr = 0x08047DC5 },
        .{ .off = 0xA0 << 2, .lr = 0x08047DD1 },
    }) |p| {
        rt.r[0] = r4_p1;
        rt.r[1] = p.off;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(p.lr)) return;
    }

    const r4_p2 = abi.read32(0x08047E58);
    inline for ([_]struct { off: u32, lr: u32 }{
        .{ .off = 0x80 << 2, .lr = 0x08047DDF },
        .{ .off = 0x88 << 2, .lr = 0x08047DEB },
        .{ .off = 0x90 << 2, .lr = 0x08047DF7 },
        .{ .off = 0x98 << 2, .lr = 0x08047E03 },
        .{ .off = 0xA8 << 2, .lr = 0x08047E0F },
    }) |p| {
        rt.r[0] = r4_p2;
        rt.r[1] = p.off;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(p.lr)) return;
    }

    const r6_dst = if (abi.read8(abi.read32(0x08047E5C)) != 0 or abi.read8(abi.read32(r5_e3c) +% 0x5C) != 0)
        abi.read32(0x08047E60)
    else
        abi.read32(0x08047F54);
    const r5_st2 = abi.read32(0x08047F5C);
    const tile_arg = abi.read32(0x08047F60);

    abi.write32(rt.r[13], tile_arg);
    rt.r[0] = r6_dst;
    rt.r[1] = abi.read32(0x08047F58);
    rt.r[2] = (@as(u32, abi.read8(abi.read32(r5_st2) +% 0x61)) -% 1) & 0xFFFF;
    rt.r[3] = 1;
    if (!hw.copyTileRectCall(0x08047E83)) return;

    var r4_row: i32 = 0;
    while (r4_row < @as(i32, abi.read8(abi.read32(r5_st2) +% 0x5E))) : (r4_row += 1) {
        abi.write32(rt.r[13], tile_arg);
        rt.r[0] = r6_dst;
        rt.r[1] = abi.read32(0x08047F64);
        rt.r[2] = (@as(u32, abi.read8(abi.read32(r5_st2) +% 0x61)) +% @as(u32, @bitCast(r4_row))) & 0xFFFF;
        rt.r[3] = 1;
        if (!hw.copyTileRectCall(0x08047EA9)) return;
    }

    abi.write32(rt.r[13], tile_arg);
    rt.r[0] = r6_dst;
    rt.r[1] = abi.read32(0x08047F68);
    rt.r[2] = (@as(u32, abi.read8(abi.read32(r5_st2) +% 0x61)) +% @as(u32, @bitCast(r4_row))) & 0xFFFF;
    rt.r[3] = 1;
    if (!hw.copyTileRectCall(0x08047EDB)) return;

    abi.write32(rt.r[13], tile_arg);
    rt.r[0] = r6_dst;
    rt.r[1] = abi.read32(0x08047F6C);
    rt.r[2] = 5;
    rt.r[3] = 5;
    if (!hw.copyTileRectCall(0x08047EE9)) return;

    if (!hw.markDisplayDirtyCall(0x08047EED)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08047EF1)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08047EF5)) return;

    rt.r[0] = 0;
    rt.r[1] = 0x26;
    rt.r[2] = 6;
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload7Abi, 0x08047EFF)) return;

    rt.r[0] = abi.read32(0x08047F70);
    rt.r[1] = 0;
    if (!abi.call(proc.procSpawnRootAbi, 0x08047F07)) return;

    if (abi.read8(abi.read32(r5_st2) +% 0x5C) != 0) {
        abi.write32(rt.r[13], 1);
        rt.r[0] = 0x64;
        rt.r[1] = 0x8C;
        rt.r[2] = 0;
        rt.r[3] = 1;
        if (!abi.call(dialogs.uiDlgAnimSlotSpawn3Abi, 0x08047F21)) return;
    }
    inline for ([_]struct { slot: u32, x: u32, arg2: u32, arg3: u32, lr: u32 }{
        .{ .slot = 2, .x = 0x86, .arg2 = 0x8, .arg3 = 2, .lr = 0x08047F31 },
        .{ .slot = 3, .x = 0xA8, .arg2 = 0x10, .arg3 = 3, .lr = 0x08047F41 },
    }) |sp| {
        abi.write32(rt.r[13], sp.slot);
        rt.r[0] = sp.x;
        rt.r[1] = 0x8C;
        rt.r[2] = sp.arg2;
        rt.r[3] = sp.arg3;
        if (!abi.call(dialogs.uiDlgAnimSlotSpawn3Abi, sp.lr)) return;
    }

    rt.r[0] = 0xCE;
    if (!abi.call(sound.switchBgmAndSyncVolume, 0x08047F47)) return;

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


fn finishAnimSetCoordYStub() void {
    rt.r[0] = rt.sext16(abi.read16(rt.r[5]));
    rt.r[1] = rt.r[4];
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0804020D)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiAnimSetCoordXYStubAbi() callconv(.c) void {
    if (!abi.enter(0x080401FE)) return;
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08040203)) return;
    finishAnimSetCoordYStub();
}

pub fn uiAnimSetCoordYStubAbi() callconv(.c) void {
    if (!abi.enter(0x08040200)) return;
    finishAnimSetCoordYStub();
}


pub fn uiScreenAudioHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x080468C0)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[1], 0x31);
    abi.write16(rt.r[0] +% 0x26, @truncate(rt.r[1]));
    abi.setRegNz(&rt.r[1], 0x10);
    abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}


pub fn uiScreenStateResetStubAbi() callconv(.c) void {
    if (!abi.enter(0x08047FB4)) return;
    abi.fetches(12);
    rt.r[0] = abi.read32(0x08047FC8);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
    rt.r[1] = abi.read8(rt.r[1] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}


fn finishHudPanelClear() void {
    if ((abi.read16(abi.read32(abi.read32(0x08040160)) +% 0x4) & 0x3) != 0) {
        if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
        rt.r[0] = abi.read8(abi.read32(0x08040164));
        if (!proc.clearProcSlotCall(0x0804014F)) return;
    }
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiDrawHudPanelClearAAbi() callconv(.c) void {
    if (!abi.enter(0x08040022)) return;
    if (!hud.drawUiPanelCall(0x08040027)) return;
    rt.r[4] +%= abi.read32(rt.r[5]);
    abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
    finishHudPanelClear();
}

pub fn uiDrawHudPanelClearBAbi() callconv(.c) void {
    if (!abi.enter(0x080400EC)) return;
    if (!hud.drawUiPanelCall(0x080400F1)) return;
    rt.r[4] +%= abi.read32(rt.r[5]);
    abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
    finishHudPanelClear();
}

pub fn uiRebuildMasksClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x080400F4)) return;
    abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
    finishHudPanelClear();
}

fn runSpawnProc41F20Body() void {
    abi.pushLr();
    if ((abi.read16(abi.read32(abi.read32(0x08041F3C))) & (@as(u32, 0x80) << 2)) != 0) {
        rt.r[0] = abi.read32(0x08041F40);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08041F3B)) return;
    } else {
        rt.r[0] = abi.read32(0x08041F50);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08041F4D)) return;
    }
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiSpawnProc41F20EntryAbi() callconv(.c) void {
    if (!abi.enter(0x08041F1C)) return;
    abi.pushRegs(&.{ 6, 14 });
    rt.r[6] = 0;
    runSpawnProc41F20Body();
}

pub fn uiSpawnProc41F20BodyAbi() callconv(.c) void {
    if (!abi.enter(0x08041F20)) return;
    runSpawnProc41F20Body();
}

pub fn uiScreenFillTileRectDirtyAbi() callconv(.c) void {
    if (!abi.enter(0x080451DC)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[13] -%= 0x8;
    const r3_dst = abi.read32(0x08045214);
    const r2_ptr = abi.read32(0x08045218);
    const r4_v = abi.read8(r2_ptr);
    var r0_s: i32 = @bitCast(rt.r[0] +% (@as(u32, r4_v) << 3));
    if (r0_s < 0) r0_s +%= 7;
    const tile_x = (@as(u32, @bitCast(r0_s)) << 13) >> 16;
    abi.write32(rt.r[13], 0x8);
    abi.write32(rt.r[13] +% 0x4, @as(u32, 0xBA) << 1);
    rt.r[0] = r3_dst;
    rt.r[1] = tile_x;
    rt.r[2] = abi.read8(r2_ptr +% 0x1);
    rt.r[3] = 0x8;
    if (!hw.fillTileRectCall(0x08045209)) return;
    if (!hw.markDisplayDirtyCall(0x0804520D)) return;
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenClearProcScriptLookupAbi() callconv(.c) void {
    if (!abi.enter(0x0804781C)) return;
    abi.pushLr();
    if (!abi.call(state.init.stateScriptPoolLookupAAbi, 0x08047823)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x08047834));
        if (!proc.clearProcSlotCall(0x08047831)) return;
    }
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenTailHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x080478EC)) return;
    const r2 = rt.r[0] & 0xFF;
    const r1 = abi.read32(abi.read32(0x08047910));
    const f5c = abi.read8(r1 +% 0x5C);
    const f68 = abi.read8(r1 +% 0x68);
    const base = if (f5c != 0)
        (if (f68 != 0) abi.read32(0x08047914) else abi.read32(0x08047920))
    else
        (if (f68 == 0) abi.read32(0x08047934) else abi.read32(0x08047940));
    rt.r[0] = abi.read8(r2 +% base);
    abi.retLr();
}

pub fn uiScreenTailNoopStubAbi() callconv(.c) void {
    if (!abi.enter(0x08047FCC)) return;
    const r2 = abi.read32(0x08047FFC);
    var r1: u32 = 0;
    while (@as(i32, @bitCast(r1)) < @as(i32, @bitCast(@as(u32, abi.read8(abi.read32(r2) +% 0x5F)) +% 1))) {
        abi.write8(abi.read32(r2) +% 0x2C +% r1, 0);
        r1 = (r1 +% 1) & 0xFF;
    }
    abi.retLr();
}

pub fn uiDrawRankBadgeClearAAbi() callconv(.c) void {
    if (!abi.enter(0x08040008)) return;
    rt.r[5] = abi.read32(0x08040030);
    rt.r[4] = rt.r[8] *% 0x68;
    rt.r[0] = abi.read8(rt.r[4] +% abi.read32(rt.r[5]) +% 0x1B);
    rt.r[1] = rt.asrConst(rt.r[9] << 24, 24);
    abi.write32(rt.r[13], 0x1);
    rt.r[2] = 0x0;
    rt.r[3] = 0x2;
    if (!abi.call(campaign.scoring.campaignScoringRankBadgeGetAbi, 0x08040027)) return;
    abi.write8(rt.r[4] +% abi.read32(rt.r[5]) +% 0x1B, @truncate(rt.r[0]));
    finishHudPanelClear();
}


pub fn uiDrawRankBadgeClearBAbi() callconv(.c) void {
    if (!abi.enter(0x080400FC)) return;
    rt.r[4] = abi.read32(0x08040118);
    rt.r[0] = abi.read8(rt.r[4] +% 0xD);
    rt.r[1] = rt.asrConst(rt.r[9] << 24, 24);
    abi.write32(rt.r[13], 0x1);
    rt.r[2] = 0x0;
    rt.r[3] = 0x1;
    if (!abi.call(campaign.scoring.campaignScoringRankBadgeGetAbi, 0x08040113)) return;
    abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
    finishHudPanelClear();
}


pub fn uiDrawRankBadgeClearCAbi() callconv(.c) void {
    if (!abi.enter(0x08040100)) return;
    rt.r[1] = rt.asrConst(rt.r[9] << 24, 24);
    abi.write32(rt.r[13], 0x1);
    rt.r[2] = 0x0;
    rt.r[3] = 0x1;
    if (!abi.call(campaign.scoring.campaignScoringRankBadgeGetAbi, 0x08040113)) return;
    abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
    finishHudPanelClear();
}

pub fn uiTrigAnimSetCoordsAbi() callconv(.c) void {
    if (!abi.enter(0x08040190)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const idx: u32 = @bitCast(rt.sext16(abi.read16(abi.read32(0x080401C0))));
    const slot = (idx *% 96) +% abi.read32(0x080401C4);
    const target = abi.read8(abi.read32(abi.read32(0x080401C8)) +% 0x5F) -% 1;
    if (abi.read16(slot +% 0x1C) != target) {
        abi.write16(slot +% 0x1E, 0x100);
        abi.write16(slot +% 0x20, 0x0);
    } else {
        abi.write16(slot +% 0x1E, 0x140);
        abi.write16(slot +% 0x20, abi.read16(slot +% 0x20) +% 1);
    }
    rt.r[0] = rt.sext16(abi.read16(slot +% 0x20)) << 4;
    rt.r[1] = 0x168;
    if (!math.modSigned32Call(0x080401E5)) return;
    if (!math.sinDegCall(0x080401E9)) return;
    const s_off: u32 = @bitCast(rt.asrConst(rt.r[0] << 16, 25));
    const x_coord: u32 = @bitCast(rt.asrConst((@as(u32, abi.read16(slot +% 0x1E)) +% s_off) << 16, 16));
    rt.r[4] = x_coord;
    rt.r[5] = abi.read32(0x08040214);
    rt.r[0] = rt.sext16(abi.read16(rt.r[5]));
    rt.r[1] = x_coord;
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08040203)) return;
    finishAnimSetCoordYStub();
}

pub fn uiScreenDrawHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x08044EE8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r2 = rt.r[0] & 0xFFFF;
    const r5 = abi.read32(0x08044F04);
    const r4 = abi.read32(r5);
    const r6 = abi.read32(0x08044F08);
    const r3 = r4 +% r6;
    const r1 = abi.read8(r3);
    if (r1 != 0) {
        abi.write8(r3, @truncate(r1 -% 1));
    } else {
        const p1 = r4 +% abi.read32(0x08044F28);
        if (abi.read8(p1) != r2) {
            abi.write8(p1, @truncate(r2));
            if ((r2 & 0xFF) == 0) {
                abi.write8(abi.read32(r5) +% r6, 0x1E);
            } else {
                const p_40 = abi.read32(r5) +% abi.read32(0x08044F40);
                abi.write8(p_40, @truncate(abi.read8(p_40) +% 1));
            }
        } else {
            const p_40 = abi.read32(r5) +% abi.read32(0x08044F40);
            abi.write8(p_40, @truncate(abi.read8(p_40) +% 1));
        }
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenRefreshViewportAndDirtyAbi() callconv(.c) void {
    if (!abi.enter(0x080459C4)) return;
    abi.pushRegs(&.{ 4, 14 });
    const base = abi.read32(0x08045A04);
    const limit: i32 = @bitCast(abi.read32(0x08045A08));
    var idx: i32 = 0;
    while (idx <= limit) : (idx = @as(i16, @truncate(idx +% 1))) {
        abi.write16(base +% (@as(u32, @bitCast(idx)) << 1), @as(u16, 0xBA) << 1);
    }
    if (!hw.markDisplayDirtyCall(0x080459EB)) return;
    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!abi.call(dialogs.uiDlgBgTileSetup2Abi, 0x080459F7)) return;
    if (!abi.call(map.terrain.refreshViewportTerrainTiles, 0x080459FB)) return;
    if (!abi.call(map.terrain.refreshViewportOverlayTiles, 0x080459FF)) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiSpawnOverlayAndRefreshMapAbi() callconv(.c) void {
    if (!abi.enter(0x08045A28)) return;
    abi.pushRegs(&.{ 4, 14 });
    const arg0 = rt.r[0] & 0xFFFF;
    abi.write8(abi.read32(0x08045A94), @truncate(arg0 & 0x1F));
    const high = arg0 & 0xE0;
    const team_val: u32 = if (high == 0)
        0
    else
        abi.read8(abi.read32(abi.read32(0x08045A9C)) +% (((high << 16) >> 21) *% 0x68) +% 0x1A);
    abi.write8(abi.read32(0x08045A98), @truncate(team_val));
    abi.write8(abi.read32(0x08045AA0), 0);
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x08045A61)) return;
    rt.r[0] = abi.read32(0x08045AA4);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x08045A69)) return;
    rt.r[0] = abi.read32(0x08045AA8);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x08045A71)) return;
    const r1_w = abi.read16(abi.read32(0x08045AAC));
    var r0_s: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(abi.read32(0x08045AB0)) +% 0x4)));
    if (r0_s < 0) r0_s +%= 0xF;
    const diff = @as(i32, @bitCast(@as(u32, r1_w))) -% (r0_s >> 4);
    if (diff > 6) {
        abi.write8(abi.read32(0x08045AC4), 0);
    } else {
        abi.write8(abi.read32(0x08045AB4), 0x80);
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenResolveCombatStubAbi() callconv(.c) void {
    if (!abi.enter(0x080465C8)) return;
    abi.pushLr();
    const idx = rt.r[0] & 0xFFFF;
    const arg0 = rt.r[1] & 0xFFFF;
    const val = abi.read8(abi.read32(abi.read32(0x080465EC)) +% (idx *% 0x68) +% 0x1A);
    rt.r[0] = arg0;
    switch (val) {
        2 => {
            rt.r[1] = 1;
            if (!battle.damage.resolveCombatStateCall(0x0804660B)) return;
        },
        3 => {
            rt.r[1] = 2;
            if (!battle.damage.resolveCombatStateCall(0x08046615)) return;
        },
        4 => {
            rt.r[1] = 3;
            if (!battle.damage.resolveCombatStateCall(0x0804661F)) return;
        },
        5 => {
            rt.r[1] = 4;
            if (!battle.damage.resolveCombatStateCall(0x08046629)) return;
        },
        else => {
            rt.r[1] = 0;
            if (!battle.damage.resolveCombatStateCall(0x08046601)) return;
        },
    }
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenCopyMaskedPalDivAbi() callconv(.c) void {
    if (!abi.enter(0x080468CC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    const r5 = rt.r[0];
    if (abi.read16(r5 +% 0x26) > 0x61) abi.write16(r5 +% 0x26, 0);
    const cur_v = abi.read16(r5 +% 0x26);
    const r6: u32 = if (cur_v > 0x30) (0x62 -% cur_v) & 0xFFFF else cur_v;
    const unit_idx = abi.read16(abi.read32(0x08046930));
    const team = abi.read8(abi.read32(abi.read32(0x08046934)) +% (@as(u32, unit_idx) *% 0x68) +% 0x1A);
    const tbl_ptr = ((team -% 1) << 2) +% abi.read32(0x0804692C);
    rt.r[0] = r6;
    rt.r[1] = 0x7;
    if (!math.divUnsigned32Call(0x0804690D)) return;
    rt.r[0] = abi.read32(tbl_ptr) +% ((rt.r[0] << 16) >> 15);
    rt.r[1] = abi.read32(0x08046938);
    rt.r[2] = 0x2;
    if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804691F)) return;
    const timer = abi.read16(r5 +% 0x24);
    if (timer == 0) {
        abi.write16(r5 +% 0x26, abi.read16(r5 +% 0x26) +% 1);
    } else {
        abi.write16(r5 +% 0x24, timer -% 1);
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenCopyPalModDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08046FFC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const x_arg: u32 = @bitCast(rt.sext16(@truncate(rt.r[0])));
    const y_arg: u32 = @bitCast(rt.sext16(@truncate(rt.r[1])));
    rt.r[0] = abi.read32(abi.read32(0x08047054));
    rt.r[1] = 0x78;
    if (!math.modUnsigned32Call(0x08047011)) return;
    const r5_off = (rt.r[0] << 14) >> 16;
    const pal_src = abi.read32(0x08047058);
    var r4_i: u32 = 0;
    while (r4_i <= 7) : (r4_i = (r4_i +% 1) & 0xFFFF) {
        rt.r[0] = r5_off +% r4_i;
        rt.r[1] = 0xF;
        if (!math.modSigned32Call(0x0804701F)) return;
        rt.r[0] = (rt.r[0] << 1) +% pal_src;
        rt.r[1] = ((r4_i << 17) +% (@as(u32, 0x9C) << 18)) >> 16;
        rt.r[2] = 0x2;
        if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08047035)) return;
    }
    rt.r[0] = x_arg;
    rt.r[1] = y_arg;
    rt.r[2] = abi.read32(0x0804705C);
    rt.r[3] = abi.read32(0x08047060);
    if (!hw.drawDispatchCall(0x0804704F)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenDrawDivUiTextAbi() callconv(.c) void {
    if (!abi.enter(0x0804711E)) return;
    const r4_diff = (rt.r[0] -% rt.r[4]) & 0xFFFF;
    rt.r[0] = r4_diff;
    rt.r[1] = 0x5;
    if (!math.divUnsigned32Call(0x0804712D)) return;
    const r4_div = rt.r[0] & 0xFFFF;
    abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[5] +% 1));
    if (rt.sext16(abi.read16(rt.r[6] +% 0x20)) != 0) {
        rt.r[0] = abi.read32(0x08047198);
        rt.r[1] = @bitCast(rt.sext16(@truncate(0x25 -% r4_div)));
        rt.r[2] = abi.read32(0x0804719C);
        rt.r[3] = abi.read32(0x080471A0);
        if (!hw.drawDispatchCall(0x0804714F)) return;
    }
    const st = abi.read32(rt.r[7]);
    const cur_row = rt.sext16(abi.read16(st +% 0x20));
    const max_row: i32 = @bitCast(@as(u32, abi.read8(st +% 0x29)) -% 4);
    if (cur_row < max_row) {
        rt.r[0] = 0x75;
        rt.r[1] = @bitCast(rt.sext16(@truncate(r4_div +% 0x65)));
        rt.r[2] = abi.read32(0x0804719C);
        rt.r[3] = abi.read32(0x080471A0);
        if (!hw.drawDispatchCall(0x08047171)) return;
    }
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn uiScreenClearProcDispatchTextAbi() callconv(.c) void {
    if (!abi.enter(0x08047588)) return;
    abi.pushLr();
    if (!abi.call(state.init.stateScriptPoolLookupAAbi, 0x0804758F)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        const st = abi.read32(abi.read32(0x080475AC));
        rt.r[0] = abi.read16(st +% 0x1E);
        if (abi.read8(st +% 0x26) != 0) {
            if (!abi.call(uiDispatchTable4720CAbi, 0x080475A9)) return;
        } else {
            if (!abi.call(uiStore2ADispatch471C4Abi, 0x080475B7)) return;
        }
        rt.r[0] = abi.read8(abi.read32(0x080475C4));
        if (!proc.clearProcSlotCall(0x080475BF)) return;
    }
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenInitPreviewAndPanelsBAbi() callconv(.c) void {
    if (!abi.enter(0x08047716)) return;
    abi.write32(rt.r[13], 0x8);
    abi.write32(rt.r[13] +% 0x4, @as(u32, 0xBA) << 1);
    rt.r[0] = abi.read32(0x0804775C);
    rt.r[1] = 0x1;
    rt.r[2] = 0x5;
    rt.r[3] = 0xB;
    if (!hw.fillTileRectCall(0x0804772F)) return;
    if (!hw.markDisplayDirtyCall(0x08047733)) return;
    rt.r[0] = abi.read8(rt.r[4] +% 0x2);
    if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x08047739)) return;
    rt.r[0] = abi.read32(0x08047760);
    if (!abi.call(campaign.minimap.renderMinimapPreviewTiles, 0x0804773F)) return;
    if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x08047743)) return;

    const p26 = abi.read32(rt.r[5]) +% 0x26;
    abi.write8(p26, abi.read8(p26) +% 1);
    if (!sound.playSfxCall(0x71, 0x08047753)) return;

    const r4_st = abi.read32(0x08047818);
    if (abi.read8(abi.read32(r4_st) +% 0x26) == 0) {
        if (!abi.call(uiScreenPlaySfxAndUpdateTextAbi, 0x080477F9)) return;
        const st = abi.read32(r4_st);
        const diff = (@as(u32, abi.read16(st +% 0x1E)) -% @as(u32, abi.read16(st +% 0x20))) << 20;
        rt.r[0] = 0x3;
        rt.r[1] = (diff +% (@as(u32, 0xA0) << 14)) >> 16;
        if (!abi.call(uiScreenCopyPalModDrawAbi, 0x08047811)) return;
    }

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenDrawRankAndTitleTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08047838)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[13] -%= 0x8;
    abi.write32(rt.r[13], 0x8);
    rt.r[0] = 0xAC;
    rt.r[1] = 0x60;
    rt.r[2] = 0x0;
    rt.r[3] = abi.read32(0x08047868);
    if (!abi.call(hw.drawPackedObj5ArgAbi, 0x0804784D)) return;

    const r4_st = abi.read32(0x0804786C);
    if (abi.read8(abi.read32(r4_st) +% 0x26) == 0) {
        if (!abi.call(uiScreenDrawDivPanelAbi, 0x08047881)) return;
        rt.r[2] = abi.read16(abi.read32(r4_st) +% 0x20);
        abi.write32(rt.r[13], abi.read32(0x080478B8));
        abi.write32(rt.r[13] +% 0x4, 0xC);
        rt.r[0] = 0x65;
        rt.r[1] = 0x0;
        rt.r[3] = 0x4;
        if (!abi.call(intel.uiIntelDrawRankBadgeAbi, 0x08047897)) return;
    } else {
        rt.r[0] = 0x23;
        rt.r[1] = abi.read32(0x08047870);
        rt.r[2] = abi.read32(0x08047874);
        rt.r[3] = abi.read32(0x08047878);
        if (!hw.drawDispatchCall(0x08047865)) return;
    }

    rt.r[0] = 0x88;
    rt.r[1] = 0x4;
    rt.r[2] = abi.read32(0x080478BC);
    rt.r[3] = abi.read32(0x080478C0);
    if (!hw.drawDispatchCall(0x080478A3)) return;
    rt.r[0] = abi.read32(0x080478C4);
    rt.r[1] = 0x4;
    if (!abi.call(dialogs.uiDlgResultMenuStep33Abi, 0x080478AB)) return;
    if (!abi.call(state.loop.animateTitleBannerTiles, 0x080478AF)) return;

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


pub fn uiScreenForwardTailHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08047F74)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5 = abi.read32(0x08047FB0);
    const r2 = abi.read32(r5);
    var r4 = abi.read8(r2 +% 0x5D);
    const r0 = abi.read8(r2 +% 0x5F);
    if (r4 >= r0) r4 = (r0 -% 1) & 0xFF;
    const r1: u32 = @bitCast(rt.sext16(abi.read16(r2 +% 0x20)));
    rt.r[0] = (abi.read8(r2 +% 0x1E) +% (r1 *% 15)) & 0xFF;
    if (!abi.call(uiScreenTailHelperStubAbi, 0x08047FA3)) return;
    abi.write8(abi.read32(r5) +% 0x2C +% r4, @truncate(rt.r[0]));
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}




fn runScreenTailClearBody(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(4);
        abi.pushRegs(&.{ 6, 14 });
        abi.setRegNz(&rt.r[6], 0);
    }
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08041F1C);
    if (!proc.killProcByCallbackCall(0x08041F19)) return;
    abi.fetches(4);
    abi.popReturnTo(0);
}



fn runScreenCopyPalSyncBody(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(4);
        abi.pushRegs(&.{ 4, 6, 14 });
        abi.setRegNz(&rt.r[6], 0);
    }
    abi.fetches(15);
    abi.pushRegs(&.{ 4, 14 });
    abi.copyRegFlags(&rt.r[4], rt.r[0]);
    abi.zeroExt16(4);
    rt.r[0] = abi.read32(0x08041F84);
    abi.setRegNz(&rt.r[1], rt.r[1] << 21);
    abi.setRegNz(&rt.r[2], 0x80);
    abi.setRegNz(&rt.r[2], rt.r[2] << 18);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08041F6F)) return;
    abi.fetches(9);
    rt.r[0] = abi.read32(0x08041F88);
    abi.setRegNz(&rt.r[4], rt.r[4] << 5);
    rt.r[1] = abi.read32(0x08041F8C);
    rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
    abi.copyRegFlags(&rt.r[1], rt.r[4]);
    if (!hw.syncDisplayRegCall(0x08041F7D)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnTo(0);
}





