//! Lifted Advance Wars UI, menus, result screens, BG tilemaps & fade transitions (`0x0803D038..0x0807660C`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const link = @import("../link.zig");
const proc = @import("../proc.zig");
const legacy_wrap_2 = @import("legacy_wrap_2.zig");
const hud = @import("hud.zig");
const legacy_clusters = @import("../legacy_clusters.zig");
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
    if (!abi.call(legacy_wrap_2.func_08049998, 0x08032919)) return;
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
    if (!abi.call(facade.legacy_wrap_2.func_08020CDC, 0x08033873)) return;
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
    if (!abi.call(facade.legacy_wrap_2.func_08048AA4, 0x0803D57F)) return;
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
    if (!abi.call(legacy_wrap_2.func_0804A400, 0x08049E19)) return;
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
    if (!abi.call(battle.scene.sceneSpawnSideCoBackdropAbi, 0x0805350B)) return;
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
    shared.callVoidForward(battle.scene.sceneClearControllerMaskAbi, 0x08059E4B);
}


/// Trigger UI action `0x0805A198` (`0x08059FFC`).
pub fn uiTriggerSceneTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x08059FFC)) return;
    shared.callVoidForward(battle.scene.sceneTeardownFullBattleSceneAbi, 0x0805A003);
}


/// Forward `u16(r0)` to `0x0805A5C4` (`0x0805A5B4`).
pub fn uiForwardPanelCallbackR12Abi() callconv(.c) void {
    if (!abi.enter(0x0805A5B4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFFFF;
    if (!abi.call(battle.scene.sceneInvokePanelCallbackR12Abi, 0x0805A5BF)) return;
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
    if (!abi.call(legacy_wrap_2.func_08049998, 0x0806A8C1)) return;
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










pub fn uiScreenStubReturnBAbi() callconv(.c) void { legacy_clusters.popReturnFetches4Legacy(0x08040304); }

pub fn uiScreenRunTailClearAAbi() callconv(.c) void {
    if (!abi.enter(0x08041F0C)) return;
    runScreenTailClearBody(0);
}

pub fn uiScreenRunTailClearBAbi() callconv(.c) void {
    if (!abi.enter(0x08041F10)) return;
    runScreenTailClearBody(1);
}

pub fn uiIntelStubNoopAbi() callconv(.c) void {
    if (!abi.enter(0x08044374)) return;
    abi.fetches(19);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
    rt.r[0] = abi.read32(0x0804439C);
    abi.setRegNz(&rt.r[2], 0xF);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
    rt.r[1] = abi.read32(0x080443A0);
    abi.setRegNz(&rt.r[0], 0x6);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[0] = abi.read32(0x080443A4);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.r[1] = abi.read32(0x080443A8);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
    legacy_clusters.popReturnTo(0);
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
    legacy_clusters.popRegsSeq(&.{ 4, 5 });
    abi.fetches(4);
    legacy_clusters.popReturnTo(0);
}

pub fn uiMenuStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x08042E24)) return;
    legacy_clusters.clusterUiMenuStep(0);
}

pub fn uiIntelDrawMissionEntrySfxAbi() callconv(.c) void {
    if (!abi.enter(0x08040506)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0804059C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080405A0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[5] = abi.read32(0x080405A4);
            rt.r[3] = abi.read32(0x080405A8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0804054F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[3] = abi.read32(0x080405AC);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08040563)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        12 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5F, true);
            rt.r[0] = abi.read32(0x080405D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(legacy_wrap_2.func_08040778, 0x080405C5)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x0804061C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08040620);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(campaign.save_flags.campaignMissionEntryField08Abi, 0x080405FF)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x080405CB)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 14;
        },
        18 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08040624);
            rt.r[3] = abi.read32(0x08040628);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!hw.drawDispatchCall(0x08040617)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelSpawnUnitOverlayAbi() callconv(.c) void {
    if (!abi.enter(0x0804062C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08040637)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(25);
            rt.r[7] = abi.read32(0x0804067C);
            rt.r[2] = abi.read32(0x08040680);
            rt.r[4] = abi.read32(0x08040684);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x62, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08040665)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x56, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x080406E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x62, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x080406BF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x080406E8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x62, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x18, true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x080406E3)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            continue :blk 14;
        },
        10 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x080406A0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x62, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            continue :blk 8;
        },
        11 => {
            abi.fetches(3);
            continue :blk 14;
        },
        12 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x08040718);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x62, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x08040711)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawMapMetaPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08040B28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040B65)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[1], rt.r[4] << 20);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x08040BB4);
            rt.r[5] = abi.read8(rt.r[0] +% 0x3);
            rt.r[6] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[0]);
            rt.r[0] = abi.read32(0x08040BB8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = abi.read32(0x08040BBC);
            if (!hw.drawDispatchCall(0x08040B5B)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08040BC0);
            rt.r[3] = abi.read32(0x08040BC4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x08040B79)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 1;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08040BC8);
            rt.r[3] = abi.read32(0x08040BCC);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[1], 0x18);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08040B87)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08040BD0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x2A);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08040B93)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x08040BD4);
            abi.setRegNz(&rt.r[3], 0xC3);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            abi.setRegNz(&rt.r[0], 0x8C);
            abi.setRegNz(&rt.r[1], 0x2A);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08040BA3)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08040BD8);
            abi.setRegNz(&rt.r[0], 0xBE);
            abi.setRegNz(&rt.r[1], 0x2A);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08040BAF)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopWriteTilemapAndAnimAAbi() callconv(.c) void {
    if (!abi.enter(0x08041328)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(0x0804140C);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            rt.r[9] = rt.r[3];
            continue :blk 1;
        },
        1 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(0x08041410);
            rt.r[0] = abi.read32(0x08041414);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08041418);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804141C);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[4], rt.r[7] << 17);
            abi.setRegNz(&rt.r[3], 0xB0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            rt.r[0] = abi.read32(0x08041420);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.write32(rt.r[13] +% 0x8, rt.r[6]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!abi.call(map.overlay.mapWritePackedTilemapDefaultAbi, 0x0804138D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read32(0x08041424);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x080413AB)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x08041418);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804141C);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x17);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080413CF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08041418);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804141C);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080413F3)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn uiShopWriteTilemapAndAnimBAbi() callconv(.c) void {
    if (!abi.enter(0x080413E6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080413F3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(0x08041410);
            rt.r[0] = abi.read32(0x08041414);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08041418);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804141C);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[4], rt.r[7] << 17);
            abi.setRegNz(&rt.r[3], 0xB0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            rt.r[0] = abi.read32(0x08041420);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.write32(rt.r[13] +% 0x8, rt.r[6]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!abi.call(map.overlay.mapWritePackedTilemapDefaultAbi, 0x0804138D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read32(0x08041424);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x080413AB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x08041418);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804141C);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x17);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080413CF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08041418);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804141C);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn uiShopSpawnParticleAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x080416E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x080417A0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x55, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x57);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x080416FF)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x54, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080417A4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08041723)) return;
            continue :blk 4;
        },
        6 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080417A0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x53, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[5], 0x1);
            if (!sound.playSfxCall(0x67, 0x08041755)) return;
            continue :blk 7;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080417A0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x55, true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x53, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_2.func_080416B8, 0x0804179B)) return;
            continue :blk 9;
        },
        14 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[5], 0x1);
            if (!sound.playSfxCall(0x67, 0x08041793)) return;
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn uiShopDrawPackedObjModAbi() callconv(.c) void {
    if (!abi.enter(0x08042C58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x08042C65)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08042D60);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            rt.r[3] = abi.read32(0x08042D64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08042C79)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x08042D5C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 0;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08042D5C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x34);
            abi.setRegNz(&rt.r[3], 0x34);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x36);
            abi.setRegNz(&rt.r[3], 0x36);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x36, @truncate(rt.r[0]));
            continue :blk 7;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x36, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x54);
            rt.r[1] = abi.read16(rt.r[1] +% 0x34);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[4] = abi.read32(0x08042D68);
            rt.r[3] = abi.read32(0x08042D6C);
            abi.setRegNz(&rt.r[1], 0x85);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08042CDB)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x36);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x08042D70);
            abi.setRegNz(&rt.r[1], 0x85);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08042CEF)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08042D74);
            rt.r[3] = abi.read32(0x08042D78);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!hw.drawDispatchCall(0x08042D05)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08042D84);
            rt.r[0] = abi.read32(0x08042D5C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xAC);
            abi.setRegNz(&rt.r[1], 0x70);
            abi.setRegNz(&rt.r[3], 0x38);
            if (!abi.call(hw.drawPackedObj5ArgAbi, 0x08042D51)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 5);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(uiShopKillProcAndQueueOamAbi, 0x08042D55)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x08042D23)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[1] = abi.read32(0x08042D7C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x08042D80);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08042D35)) return;
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn uiIntelMissionFlagSpawnAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08042F08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 24);
            rt.r[1] = abi.read32(0x08042F60);
            rt.r[0] = abi.read32(0x08042F64);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08042FA0);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(map.cursor_fog.getTileInfoParamWord, 0x08042F7B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            if (!abi.call(campaign.scoring.campaignMissionFlagSetSlotAbi, 0x08042F3D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[0] = abi.read32(0x08042FA4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            abi.setRegNz(&rt.r[0], rt.r[7] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            if (!sprite_anim.spawnSpriteAnimCall(0x08042F93)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            rt.r[3] = abi.read32(0x08042F68);
            abi.setRegNz(&rt.r[0], rt.r[7] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!sprite_anim.spawnSpriteAnimCall(0x08042F5D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn uiIntelUploadSmallCoPortraitAbi() callconv(.c) void {
    if (!abi.enter(0x08043478)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0804357C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08043580);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0xE);
            abi.setRegNz(&rt.r[3], 0xA);
            if (!hw.fillTileRectCall(0x080434AD)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.r[7] = abi.read32(0x08043584);
            rt.r[0] = abi.read32(0x08043588);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[6], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0804358C);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08043590);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!abi.call(turn.cycle.scoreToRankGrade, 0x080434E3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804356F)) return;
            continue :blk 1;
        },
        6 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[1] = abi.read32(0x08043594);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08043503)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!abi.call(co.coPortraitSmallPtrAbi, 0x08043509)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08043598);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08043511)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0804359C);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x080435A0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080435A4);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x0804352D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(19);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x10);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804354F)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(16);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x12);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804356B)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn uiIntelUploadCoTagsAndPalAbi() callconv(.c) void {
    if (!abi.enter(0x080435A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[0] = abi.read32(0x0804362C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x08043630);
            rt.r[2] = abi.read32(0x08043634);
            rt.r[0] = abi.read32(0x08043638);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 20);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coTagTilesUploadAbi, 0x0804360D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(campaign.scoring.campaignMissionFlagSetSlotAbi, 0x0804361B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coUnitPaletteUploadSlotAbi, 0x0804362B)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x19, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[0] = abi.read32(0x08043678);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804364B)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 10;
        },
        10 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[3] = abi.read32(0x0804367C);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawFlaggedLabelAbi() callconv(.c) void {
    if (!abi.enter(0x08043680)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[1] = abi.read32(0x080436AC);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4D, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x24);
            abi.setRegNz(&rt.r[3], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x2C, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4D);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2D, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 5;
        },
        5 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(0x08043768);
            rt.r[2] = abi.read32(0x0804376C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x1C);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.r[8] = rt.r[2];
            continue :blk 8;
        },
        7 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            abi.setRegNz(&rt.r[0], 0xC9);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x91);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x0804377C);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x0804375D)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08043770);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(campaign.scoring.campaignMissionFlagSetSlotAbi, 0x080436ED)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            abi.setRegNz(&rt.r[0], 0xF7);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x80);
            rt.r[2] = abi.read32(0x08043774);
            abi.setRegNz(&rt.r[3], 0x8);
            if (!hw.drawDispatchCall(0x0804370B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(24);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            abi.setRegNz(&rt.r[0], 0xF0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], rt.r[5] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x88, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.r[2] = abi.read32(0x08043778);
            if (!hw.drawDispatchCall(0x08043737)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn uiIntelCopyPalAndScoreDivAbi() callconv(.c) void {
    if (!abi.enter(0x08043918)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[2] = abi.read32(0x080439DC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x080439E0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080439E4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0xA3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(campaign.scoring.campaignMissionFlagSetSlotAbi, 0x08043A0F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(campaign.scoring.campaignSaveSlotDivCalcAbi, 0x08043941)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 8);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x88);
            if (!battle.damage.resolveCombatStateCall(0x08043955)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(uiIntelKillProcAndRelease4228Abi, 0x08043A19)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x08043A2D)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x080439E8);
            abi.setRegNz(&rt.r[1], 0xD3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x080439EC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804396F)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043A24);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08043A21)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08043A31)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080439F0);
            rt.r[1] = abi.read32(0x080439F4);
            if (!dma.copyVramCheckedCall(0x08043977)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x0804397B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(0x080439F8);
            rt.r[12] = rt.r[2];
            rt.r[3] = abi.read32(0x080439FC);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 5);
            continue :blk 16;
        },
        16 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 15;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080439BB)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080439DC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x080439E0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08043A00);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08043A04);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawRankBadgeAbi() callconv(.c) void {
    if (!abi.enter(0x08043D2C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[4] = abi.read32(rt.r[13] +% 0x24);
            rt.r[5] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[10] = rt.r[4];
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043D74);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[6] << 2);
            rt.r[3] +%= rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[5] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08043E24);
            if (!hw.drawDispatchCall(0x08043E0B)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(9);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read32(0x08043DE4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08043DB8);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[2] = abi.read32(0x08043DBC);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        12 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[4] << 20);
            abi.setRegNz(&rt.r[2], 0xA4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 14);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 7;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(turn.cycle.scoreToRankGrade, 0x08043DA3)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[4] << 20);
            abi.setRegNz(&rt.r[1], 0xA4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn uiIntelKillProcPlaySfxScoreAbi() callconv(.c) void {
    if (!abi.enter(0x08044660)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x080446B0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080446B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(uiIntelKillProcAndRelease4228Abi, 0x0804468F)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08044724);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080446B8);
            if (!proc.killProcByCallbackCall(0x08044695)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(campaign.scoring.campaignMissionFlagSetSlotAbi, 0x080446DF)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x08044728);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080446BC);
            if (!proc.killProcByCallbackCall(0x0804469B)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(uiIntelKillProcAndRelease4228Abi, 0x080446F5)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x080446A1)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804472C);
            if (!proc.killProcByCallbackCall(0x080446FB)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080446C0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080446C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080446AF)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08044730);
            if (!proc.killProcByCallbackCall(0x08044701)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            continue :blk 1;
        },
        17 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08044734);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x71, 0x08044715)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044738);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804471D)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiIntelClearProcSlotOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x08044C3C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x08044C78);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x08044C7C);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044CA4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044C98);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044CB4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x08044CE8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 13;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08044CE4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            continue :blk 7;
        },
        16 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08044CEC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08044CDF)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelClearProcAndBg1DirtyAbi() callconv(.c) void {
    if (!abi.enter(0x08044CF0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x08044D1C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x08044D20);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(0x08044D98);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x46, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xFF, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08044D9C);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x80);
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            continue :blk 15;
        },
        12 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(0x08044D6C);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x46, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x08044D70);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08044D74);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            continue :blk 10;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x08044DC0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x08044DC4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08044DC8);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 18;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x08044E28);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(3);
            continue :blk 15;
        },
        17 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08044E20);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xFF, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08044E24);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x40);
            continue :blk 10;
        },
        19 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08044E20);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08044E2C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x08044E0D)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08044E11)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044E30);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08044E19)) return;
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawDivModPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08044F44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x08044F58);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08045054);
            abi.setRegNz(&rt.r[3], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xB8, true);
            rt.r[0] = abi.read32(0x08045058);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x38);
            abi.setRegNz(&rt.r[1], 0x79);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08045039)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08044F5C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804501A => continue :blk 8,
                0x08045014 => continue :blk 7,
                0x08044FE0 => continue :blk 6,
                0x08044FAC => continue :blk 5,
                0x08044F78 => continue :blk 4,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        3 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xB8, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x38);
            abi.setRegNz(&rt.r[1], 0x89);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0804504D)) return;
            continue :blk 9;
        },
        4 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08044FA4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08044FA8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x32);
            if (!math.modUnsigned32Call(0x08044F8B)) return;
            continue :blk 10;
        },
        5 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[0] = abi.read32(0x08044FD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08044FDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!math.modUnsigned32Call(0x08044FBF)) return;
            continue :blk 11;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[7], 0x2);
            rt.r[0] = abi.read32(0x0804500C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08045010);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1E);
            if (!math.modUnsigned32Call(0x08044FF3)) return;
            continue :blk 12;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x3);
            abi.setRegNz(&rt.r[6], 0x11);
            continue :blk 1;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x4);
            abi.setRegNz(&rt.r[6], 0x12);
            continue :blk 1;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08044F95)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08044FC9)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08044FFD)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenDrawHelperStubAbi, 0x08044F9F)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenDrawHelperStubAbi, 0x08044FD3)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenDrawHelperStubAbi, 0x08045007)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x5, true);
            continue :blk 1;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xA, true);
            continue :blk 1;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xE, true);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiScreenMarkDirtySpawnAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08045088)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[4] = abi.read32(0x080450DC);
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[2] = abi.read32(0x080450E0);
            rt.r[0] = abi.read32(0x080450E4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x92);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.r[6] = abi.read32(0x08045160);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x08045164);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[8] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(36);
            rt.r[2] = abi.read32(0x08045168);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[5] = abi.read32(0x0804516C);
            rt.r[12] = rt.r[5];
            rt.r[3] = abi.read32(0x08045170);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[6] = abi.read32(0x08045174);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[5] = abi.read32(0x08045178);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[6] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[7], 0x6, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080451CB)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(26);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.r[2] = rt.r[12];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080451B1)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawPropertyIncomeAbi() callconv(.c) void {
    if (!abi.enter(0x0804521C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(31);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            rt.r[1] = abi.read32(0x080452C8);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read32(0x080452CC);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08045257)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            rt.r[3] = abi.read32(0x080452D0);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x0804526D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(map.terrain.getPropertyIncomeValue, 0x08045273)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x080452D8);
            rt.r[6] = abi.read32(0x080452DC);
            continue :blk 6;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            rt.r[3] = abi.read32(0x080452D4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x0804528D)) return;
            continue :blk 4;
        },
        6 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(14);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[2] = abi.read32(0x080452C8);
            rt.r[3] = abi.read32(0x080452E0);
            if (!sprite_anim.spawnSpriteAnimCall(0x080452C5)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(uiScreenMarkDirtySpawnAnimAbi, 0x080452F7)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080452FB)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenPanCameraPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x08045574)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0804557F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080455CC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08045668);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x81);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0804563B)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x080455D0);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x08045654);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(uiEndProc45A24Abi, 0x0804563F)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x080455D4);
            rt.r[4] = abi.read32(0x080455D8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xBA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xB);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.fillTileRectCall(0x080455B9)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08045658);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(uiScreenFillTileRectDirtyAbi, 0x080455F1)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804566C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08045647)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x080455DC);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(uiScreenMarkDirtySpawnAnimAbi, 0x080455C3)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x080455F9)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0804564D)) return;
            continue :blk 5;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x080455CB)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(22);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = abi.read32(0x0804565C);
            rt.r[3] = abi.read32(0x08045660);
            rt.r[1] = abi.read32(0x08045664);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xB);
            if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x08045621)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(3);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08045627)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn uiScreenCursorHelperAAbi() callconv(.c) void {
    if (!abi.enter(0x08045FEC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[2] = abi.read32(0x0804607C);
            rt.r[0] = abi.read32(0x08046080);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[5] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x1);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[8] = rt.r[5];
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08046084);
            rt.r[12] = rt.r[0];
            continue :blk 5;
        },
        5 => {
            abi.fetches(16);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[7] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[3], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if (!rt.CPU_C) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawDivJitterParticleAbi() callconv(.c) void {
    if (!abi.enter(0x08046B54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[8] = rt.r[0];
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x22, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1D, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[7] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0xE, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            if (!math.divUnsigned32Call(0x08046B83)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08046C38);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read32(0x08046C3C);
            rt.r[6] = abi.read32(0x08046C40);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x08046BB3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(23);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x28);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x08046BDD)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(17);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[0] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[2] = abi.read32(0x08046C44);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x08046C48);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!hw.drawDispatchCall(0x08046BFB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x19);
            abi.setRegNz(&rt.r[1], 0x38);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08046C0F)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x19);
            abi.setRegNz(&rt.r[1], 0x97);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08046C2D)) return;
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawCompositeStepAbi() callconv(.c) void {
    if (!abi.enter(0x08046C4C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenDrawDivJitterParticleAbi, 0x08046C83)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenPlaySfxAndStepAbi, 0x08046C5F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08046CE8);
            rt.r[3] = abi.read32(0x08046CEC);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08046C91)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[0], 0xE8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08046CE0);
            rt.r[3] = abi.read32(0x08046CE4);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!hw.drawDispatchCall(0x08046C7D)) return;
            continue :blk 1;
        },
        5 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08046CF0);
            abi.setRegNz(&rt.r[0], 0x6A);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08046C9D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08046CF4);
            abi.setRegNz(&rt.r[0], 0xA2);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08046CA9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08046CF8);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08046CB5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08046CFC);
            abi.setRegNz(&rt.r[0], 0x7A);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08046CC1)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08046D00);
            abi.setRegNz(&rt.r[0], 0x9D);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08046CCD)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08046D04);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08046CD9)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenClearProcPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x08046D08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08046D20);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1F);
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08046D6F)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(uiScreenCopyMaskedPalDivAbi, 0x08046D8B)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08046D7C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08046D77)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(uiScreenDrawCompositeStepAbi, 0x08046D91)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08046D58);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(uiScreenCursorHelperAAbi, 0x08046D41)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            abi.write16(rt.r[5] +% 0x28, @truncate(rt.r[6]));
            if (!sound.playSfxCall(0x65, 0x08046D4F)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08046D80);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 9;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08046D5C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08046D57)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 5;
        },
        15 => {
            abi.fetches(3);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn uiScreenPlaySfxAndUpdateTextAbi() callconv(.c) void {
    if (!abi.enter(0x080475C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x08047688);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804768C);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08047690);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804768C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x29);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[12] = rt.r[3];
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[1] = abi.read16(rt.r[3] +% 0x20);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08047667)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804768C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(uiScreenFillRectDirtyAnimAbi, 0x08047683)) return;
            continue :blk 6;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[5] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x5, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_2.func_080471C8, 0x0804766B)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[3] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 4;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804768C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(uiStore2ADispatch471C4Abi, 0x08047675)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn uiScreenTrigAnimCoordsAbi() callconv(.c) void {
    if (!abi.enter(0x080479A4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x080479E8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x080479EC);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x080479F0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(uiScreenTailHelperStubAbi, 0x080479D3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read16(rt.r[6] +% 0x1C);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 14;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[4]));
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 5;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x08047A3F)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(3);
            continue :blk 8;
        },
        16 => {
            abi.fetches(3);
            continue :blk 5;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x23, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            continue :blk 8;
        },
        19 => {
            abi.fetches(4);
            if (!math.sinDegCall(0x08047A43)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 5;
        },
        21 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 25));
            rt.r[2] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[4], true);
            rt.r[5] = abi.read32(0x08047AA4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08047A5D)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x08047A67)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x08047A77)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(20);
            rt.r[2] = rt.r[13];
            rt.r[0] = abi.read32(0x08047AA8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[6] = abi.read16(rt.r[6] +% 0x24);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[3] = abi.read32(0x08047AAC);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            if (!sprite_anim.updateSpriteAnimCall(0x08047A9B)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawPaletteRowAAbi() callconv(.c) void {
    if (!abi.enter(0x080403FE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08040450);
            rt.r[3] = abi.read32(0x08040454);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x0804040B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x2F);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x0804041F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x91);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08040433)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0804047C);
            rt.r[3] = abi.read32(0x08040480);
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!hw.drawDispatchCall(0x08040479)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            continue :blk 16;
        },
        12 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08040468);
            abi.setRegNz(&rt.r[3], 0xA3);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            continue :blk 10;
        },
        13 => {
            abi.fetches(3);
            continue :blk 16;
        },
        14 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x08040584);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x62, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[4] = abi.read32(0x08040588);
            rt.r[3] = abi.read32(0x0804058C);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404AB)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08040594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x080404C5)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xD, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[3] = abi.read32(0x08040590);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404BB)) return;
            continue :blk 16;
        },
        18 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x080404CD)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x08040598);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080404DF)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804059C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0804059C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 31;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 22;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 30;
        },
        30 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080405A0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[5] = abi.read32(0x080405A4);
            rt.r[3] = abi.read32(0x080405A8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0804054F)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        32 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[3] = abi.read32(0x080405AC);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08040563)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        37 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5F, true);
            rt.r[0] = abi.read32(0x080405D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(legacy_wrap_2.func_08040778, 0x080405C5)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x0804061C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08040620);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(campaign.save_flags.campaignMissionEntryField08Abi, 0x080405FF)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x080405CB)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            continue :blk 43;
        },
        42 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 39;
        },
        43 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08040624);
            rt.r[3] = abi.read32(0x08040628);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!hw.drawDispatchCall(0x08040617)) return;
            continue :blk 44;
        },
        44 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawPaletteRowBAbi() callconv(.c) void {
    if (!abi.enter(0x0804040A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x2F);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x0804041F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x91);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08040433)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0804047C);
            rt.r[3] = abi.read32(0x08040480);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!hw.drawDispatchCall(0x08040479)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08040468);
            abi.setRegNz(&rt.r[3], 0xA3);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            continue :blk 9;
        },
        12 => {
            abi.fetches(3);
            continue :blk 15;
        },
        13 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x08040584);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x62, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[4] = abi.read32(0x08040588);
            rt.r[3] = abi.read32(0x0804058C);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404AB)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08040594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x080404C5)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xD, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[3] = abi.read32(0x08040590);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404BB)) return;
            continue :blk 15;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x080404CD)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x08040598);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080404DF)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804059C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0804059C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 30;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080405A0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[5] = abi.read32(0x080405A4);
            rt.r[3] = abi.read32(0x080405A8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0804054F)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 27;
        },
        31 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[3] = abi.read32(0x080405AC);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08040563)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 38;
        },
        36 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5F, true);
            rt.r[0] = abi.read32(0x080405D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(legacy_wrap_2.func_08040778, 0x080405C5)) return;
            continue :blk 39;
        },
        37 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 38;
        },
        38 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x0804061C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08040620);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(campaign.save_flags.campaignMissionEntryField08Abi, 0x080405FF)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x080405CB)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            continue :blk 42;
        },
        41 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 38;
        },
        42 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08040624);
            rt.r[3] = abi.read32(0x08040628);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!hw.drawDispatchCall(0x08040617)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelCopyPalAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x080407C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(34);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x08040868);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0804086C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x08040805)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitCAbi, 0x08040809)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08040870);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3E);
            if (!battle.damage.resolveCombatStateCall(0x08040813)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1F, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5E);
            if (!battle.damage.resolveCombatStateCall(0x0804081D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5F);
            if (!battle.damage.resolveCombatStateCall(0x0804082B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x60);
            if (!battle.damage.resolveCombatStateCall(0x08040839)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x61);
            if (!battle.damage.resolveCombatStateCall(0x08040847)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xCA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4C);
            if (!battle.damage.resolveCombatStateCall(0x08040853)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4D);
            if (!battle.damage.resolveCombatStateCall(0x08040861)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0xB0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x0804089D)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08040930);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!battle.damage.resolveCombatStateCall(0x0804088D)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x08040934);
            abi.setRegNz(&rt.r[1], 0xE2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[4] = abi.read32(0x08040938);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9C, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080408BD)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 10;
        },
        15 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080408CD)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0xC1);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x64, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080408E1)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x99);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080408F5)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x0804093C);
            rt.r[1] = abi.read32(0x08040940);
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08040944);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x08040907)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08040948);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x08040915)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0804094C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08040930);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(legacy_wrap_2.func_08040778, 0x0804092D)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040971)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 25;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x16);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[5] << 18);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(legacy_wrap_2.func_08040218, 0x08040967)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804097D)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 23;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08040981)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopTilemapStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08041428)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x08041544);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[7] = abi.read32(0x08041548);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[3] = rt.sext8(abi.read8(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x0804154C);
            rt.r[10] = rt.r[1];
            rt.r[3] = abi.read32(0x08041550);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[7], 0x68);
            rt.r[8] = rt.r[7];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[4] >> 16);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        8 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x36, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 11;
        },
        13 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[7] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[3], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08041554);
            rt.r[12] = rt.r[0];
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(uiShopWriteTilemapAndAnimAAbi, 0x08041533)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08041548);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
            abi.fetches(14);
            rt.r[7] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[5] = rt.r[10];
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(10);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08041544);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn uiShopTilemapDivStepAbi() callconv(.c) void {
    if (!abi.enter(0x08041558)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x080416A4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x080416A8);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[8] = rt.r[5];
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[9] = rt.r[1];
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        8 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x080416AC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[5] = abi.read32(0x080416B0);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4F, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!math.divSigned32Call(0x080415E5)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[10], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[10] = rt.r[6];
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 11;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            continue :blk 18;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 11;
        },
        18 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080416A8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(uiShopWriteTilemapAndAnimAAbi, 0x08041693)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x080416AC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[7] = abi.read32(0x080416B0);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!math.divSigned32Call(0x0804164F)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        25 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080416B4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080416A4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn uiShopDrawDispatchDivAbi() callconv(.c) void {
    if (!abi.enter(0x080417A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            rt.r[5] = abi.read32(0x080418B4);
            rt.r[7] = abi.read32(0x080418B8);
            rt.r[6] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x36, true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.divSigned32Call(0x080417DF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x5D);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read32(0x080418C0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[3] = abi.read32(0x080418C4);
            rt.r[10] = rt.r[3];
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read32(0x080418B8);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(24);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[7], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x080418C8);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041851)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x54);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[4], rt.r[4] >> 21);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080418CC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x54);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(0x080418C4);
            if (!hw.drawDispatchCall(0x0804186D)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 17);
            rt.r[7] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x080418B8);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 19);
            abi.setRegNz(&rt.r[3], 0xA8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 15);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 11;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(11);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080418D0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x080418E8);
            continue :blk 19;
        },
        17 => {
            abi.fetches(13);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419A8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041907)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(rt.r[13] +% 0xC);
            rt.r[5] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 5));
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x080418E5)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(13);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419AC);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x0804192B)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[7] << 5);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419B0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041953)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 21;
        },
        24 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(24);
            rt.r[1] = abi.read32(0x080419B4);
            rt.r[0] = abi.read32(0x080419B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x080419BC);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[4] = abi.read32(0x080419C0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn uiShopDrawDispatchOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x08041824)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[7], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x080418C8);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041851)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x54);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[4], rt.r[4] >> 21);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080418CC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x54);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(0x080418C4);
            if (!hw.drawDispatchCall(0x0804186D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 17);
            rt.r[7] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x080418B8);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 19);
            abi.setRegNz(&rt.r[3], 0xA8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 15);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(11);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080418D0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x080418E8);
            continue :blk 11;
        },
        9 => {
            abi.fetches(13);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419A8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041907)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(rt.r[13] +% 0xC);
            rt.r[5] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 5));
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x080418E5)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(13);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419AC);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x0804192B)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[7] << 5);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419B0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041953)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 13;
        },
        16 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(24);
            rt.r[1] = abi.read32(0x080419B4);
            rt.r[0] = abi.read32(0x080419B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x080419BC);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[4] = abi.read32(0x080419C0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(3);
            continue :blk 20;
        },
        20 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read32(0x080418B8);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn uiShopFillRectAndCommitAbi() callconv(.c) void {
    if (!abi.enter(0x08041D00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            if (!abi.call(uiShopCopyMaskedPaletteAbi, 0x08041D09)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08041D4C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x57, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08041D50);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(uiIntelCopyAutoAndDispatchAbi, 0x08041E13)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_2.func_08041A80, 0x08041E19)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08041D29)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08041E1D)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08041D2F)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041E70);
            rt.r[3] = abi.read32(0x08041E74);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!hw.drawDispatchCall(0x08041E37)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08041E21)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08041D54);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08041D37)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x57, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x57, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041E78);
            rt.r[3] = abi.read32(0x08041E7C);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!hw.drawDispatchCall(0x08041E43)) return;
            continue :blk 24;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08041E6C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 25;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        23 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 28;
        },
        24 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041E80);
            rt.r[3] = abi.read32(0x08041E84);
            abi.setRegNz(&rt.r[0], 0x38);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!hw.drawDispatchCall(0x08041E4F)) return;
            continue :blk 29;
        },
        25 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        26 => {
            abi.fetches(3);
            continue :blk 30;
        },
        27 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08041D58);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08041D9F)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08041E6C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 32;
        },
        30 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(uiShopStateStubAbi, 0x08041DA3)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x57, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08041DA7)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(uiIntelDrawMapMetaPanelAbi, 0x08041E6B)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(uiShopDrawItemRowStepAbi, 0x08041E8D)) return;
            continue :blk 30;
        },
        36 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x08041DF4);
            abi.setRegNz(&rt.r[6], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[4], 0xBA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x11);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xD);
            if (!hw.fillTileRectCall(0x08041DBF)) return;
            continue :blk 38;
        },
        37 => {
            abi.fetches(3);
            continue :blk 30;
        },
        38 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08041DD1)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08041DF8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.r[1] = abi.read32(0x08041DFC);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xE);
            if (!hw.fillTileRectCall(0x08041DE3)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08041DE7)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08041E00);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 25;
        },
        else => unreachable,
    }
}

pub fn uiShopDrawDivMenuGridAbi() callconv(.c) void {
    if (!abi.enter(0x08042560)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x08042580);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(0x08042604);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08042608);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xD, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(null, rt.r[3], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(28);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08042784);
            abi.setRegNz(&rt.r[3], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[2] = abi.read32(0x0804277C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(0x08042780);
            abi.setRegNz(&rt.r[3], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], 0x80);
            if (!hw.drawDispatchCall(0x080426FF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[2] = abi.read32(0x0804260C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.r[2] = abi.read32(0x08042610);
            if (!hw.drawDispatchCall(0x080425DB)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!math.divSigned32Call(0x0804262B)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(null, rt.r[2], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!math.divSigned32Call(0x08042651)) return;
            continue :blk 24;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08042774);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        20 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x08042788);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x38);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(uiShopCopyVramCheckedAbi, 0x0804273B)) return;
            continue :blk 27;
        },
        21 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 28;
        },
        22 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x08042604);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x1A, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 30;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 31;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(0x08042778);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[3] = abi.read32(0x0804277C);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.r[2] = abi.read32(0x08042780);
            if (!hw.drawDispatchCall(0x080426B3)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0xD);
            if (!abi.call(legacy_wrap_2.func_080422EC, 0x0804274F)) return;
            continue :blk 34;
        },
        28 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[1], 0xD);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x78);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 15;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 18);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 13;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 35;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 26;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[7] = abi.read32(0x08042774);
            rt.cpuSub(null, rt.r[5], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 5;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_2.func_080420D0, 0x08042753)) return;
            continue :blk 21;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!math.divSigned32Call(0x0804266B)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn uiShopRefreshCombatAndTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08042850)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[2] = abi.read32(0x08042A34);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x3E, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x36, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x34, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x3A, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x3C, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08042A38);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08042A3C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x08042A34);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x080428A9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08042A40);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x080428AD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x080428B1)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitCAbi, 0x080428B5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x08042A44);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x4A);
            if (!battle.damage.resolveCombatStateCall(0x080428E7)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x4B);
            if (!battle.damage.resolveCombatStateCall(0x080428F3)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x08042A34);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x44);
            if (!battle.damage.resolveCombatStateCall(0x0804290B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08042A48);
            abi.setRegNz(&rt.r[1], 0xD3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08042A4C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xD8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08042925)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08042A50);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804292F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(legacy_wrap_2.func_08043C64, 0x08042937)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(12);
            rt.r[5] = abi.read32(0x08042A54);
            rt.r[1] = abi.read32(0x08042A58);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804294B)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08042A5C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x08042959)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08042A60);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x12);
            abi.setRegNz(&rt.r[3], 0xE);
            if (!hw.copyTileRectCall(0x08042967)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08042A64);
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08042975)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x08042A44);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x38);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(uiShopCopyVramCheckedAbi, 0x08042989)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0xD);
            if (!abi.call(legacy_wrap_2.func_080422EC, 0x0804299D)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xE);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(legacy_wrap_2.func_080498C4, 0x080429A9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08042A68);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080429B5)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080429BF)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 28;
        },
        28 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08042A34);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x7, true);
            continue :blk 30;
        },
        30 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08042A6C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[5] << 17);
            rt.r[2] = abi.read32(0x08042A70);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080429ED)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 28;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080429FB)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080429FF)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08042A03)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08042A07)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(15);
            rt.r[1] = rt.r[13] +% 0x4;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08042A74);
            rt.r[0] = rt.r[13] +% 0x4;
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08042A78);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08042A7C);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            if (!abi.call(uiShopUploadCoTagAndPalAAbi, 0x08042A21)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_2.func_080420D0, 0x08042A25)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!abi.call(uiScreenRunCopyPalSyncBAbi, 0x08042A2D)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopDrawPackedObjPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08042B7C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x08042BE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x3C);
            abi.setRegNz(&rt.r[3], 0x3C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08042BE4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x3C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0xE);
            if (!abi.call(legacy_wrap_2.func_08049998, 0x08042C39)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(uiShopCopyCoTagOverlayAutoAbi, 0x08042B9F)) return;
            continue :blk 1;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08042BE8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08042D5C);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x3C);
            if (!math.modSigned32Call(0x08042C49)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(uiShopUploadCoTagAndPalBAbi, 0x08042C31)) return;
            continue :blk 4;
        },
        11 => {
            abi.fetches(4);
            abi.write16(rt.r[4] +% 0x3E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 14;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x22);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x22);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x08042D5C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            abi.write16(rt.r[2] +% 0x22, @truncate(rt.r[3]));
            continue :blk 21;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x22, @truncate(rt.r[0]));
            continue :blk 21;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 22;
        },
        18 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            continue :blk 22;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x08042C65)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08042BFC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 24;
        },
        22 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x22, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08042D5C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 24;
        },
        23 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08042D60);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            rt.r[3] = abi.read32(0x08042D64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08042C79)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(7);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            if (!sound.playSfxCall(0x67, 0x08042C29)) return;
            continue :blk 7;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08042D5C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x34);
            abi.setRegNz(&rt.r[3], 0x34);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
            continue :blk 30;
        },
        30 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
            continue :blk 32;
        },
        32 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x36);
            abi.setRegNz(&rt.r[3], 0x36);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x36, @truncate(rt.r[0]));
            continue :blk 28;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x36, @truncate(rt.r[0]));
            continue :blk 35;
        },
        35 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x54);
            rt.r[1] = abi.read16(rt.r[1] +% 0x34);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[4] = abi.read32(0x08042D68);
            rt.r[3] = abi.read32(0x08042D6C);
            abi.setRegNz(&rt.r[1], 0x85);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08042CDB)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x36);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x08042D70);
            abi.setRegNz(&rt.r[1], 0x85);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08042CEF)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08042D74);
            rt.r[3] = abi.read32(0x08042D78);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!hw.drawDispatchCall(0x08042D05)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08042D84);
            rt.r[0] = abi.read32(0x08042D5C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xAC);
            abi.setRegNz(&rt.r[1], 0x70);
            abi.setRegNz(&rt.r[3], 0x38);
            if (!abi.call(hw.drawPackedObj5ArgAbi, 0x08042D51)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 5);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(4);
            if (!abi.call(uiShopKillProcAndQueueOamAbi, 0x08042D55)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 43;
        },
        43 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x08042D23)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        45 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[1] = abi.read32(0x08042D7C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x08042D80);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08042D35)) return;
            continue :blk 39;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawMaskedParticleAbi() callconv(.c) void {
    if (!abi.enter(0x08043A7C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x08043BD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x08043A91)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x08043A9F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08043BDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0x9C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08043AB5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08043BE0);
            rt.r[3] = abi.read32(0x08043BE4);
            if (!hw.drawDispatchCall(0x08043ACF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043BE8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043BE8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x08043AE3)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(0x08043BF0);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08043C5C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x08043BEC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xFC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08043AF5)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08043BF4);
            rt.r[0] = abi.read32(0x08043BD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.divUnsigned32Call(0x08043B5D)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            rt.r[1] = abi.read32(0x08043C04);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x37, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[1] +% 0x32);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x34);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08043C27)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(13);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.r[1] = abi.read32(0x08043C60);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x37, true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08043BF0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[0] = abi.read16(rt.r[5] +% 0x32);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read16(rt.r[5] +% 0x34);
            rt.r[3] = abi.read32(0x08043BF8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08043BFC);
            rt.r[3] = abi.read32(0x08043C00);
            if (!hw.drawDispatchCall(0x08043B8F)) return;
            continue :blk 14;
        },
        19 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08043BF4);
            rt.r[0] = abi.read32(0x08043BD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.divUnsigned32Call(0x08043BB1)) return;
            continue :blk 24;
        },
        20 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[3] +% 0x32);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[3] +% 0x34);
            rt.r[4] = abi.read16(rt.r[3] +% 0x36);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08043C57)) return;
            continue :blk 20;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08043BF0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x32);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read16(rt.r[5] +% 0x34);
            rt.r[4] = abi.read16(rt.r[5] +% 0x36);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08043BFC);
            rt.r[3] = abi.read32(0x08043C00);
            if (!hw.drawDispatchCall(0x08043BD7)) return;
            continue :blk 29;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(3);
            continue :blk 20;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn uiIntelSetupPortraitScreenAbi() callconv(.c) void {
    if (!abi.enter(0x080443D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[5] = abi.read32(0x0804443C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08044440);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044540);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804462C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            rt.r[1] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(uiIntelFillRectAndDmaAbi, 0x08044621)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08044444);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08044494);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x37, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 16;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(3);
            continue :blk 10;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(uiIntelInitBg1StyleDirtyAbi, 0x0804441D)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(3);
            continue :blk 10;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(uiIntelInitBg1StyleDirtyAbi, 0x0804447D)) return;
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read32(0x08044544);
            continue :blk 19;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x080445CF)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[2] = abi.read16(rt.r[1] +% 0x20);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        18 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x26);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(uiIntelStateHelperCAbi, 0x0804450D)) return;
            continue :blk 25;
        },
        20 => {
            abi.fetches(10);
            rt.r[5] = abi.read32(0x0804462C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08044638);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.killProcByCallbackCall(0x080445DF)) return;
            continue :blk 26;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08044460);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 30;
        },
        24 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 30;
        },
        25 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08044548);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x88);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804463C);
            if (!proc.killProcByCallbackCall(0x080445E5)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 34;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 35;
        },
        29 => {
            abi.fetches(4);
            if (!abi.call(uiIntelStateHelperBAbi, 0x080444E5)) return;
            continue :blk 36;
        },
        30 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080444EC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x26);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        31 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08044544);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(uiIntelInitBg1StyleDirtyAbi, 0x0804452D)) return;
            continue :blk 39;
        },
        32 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08044628);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(uiIntelInitBg1StyleDirtyAbi, 0x0804455F)) return;
            continue :blk 40;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x080445ED)) return;
            continue :blk 41;
        },
        34 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        35 => {
            abi.fetches(4);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 34;
        },
        36 => {
            abi.fetches(4);
            if (!abi.call(uiIntelStateHelperCAbi, 0x080444E9)) return;
            continue :blk 42;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080444EC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 43;
        },
        39 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        40 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044640);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        42 => {
            abi.fetches(3);
            continue :blk 9;
        },
        43 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 35;
        },
        44 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 45;
        },
        45 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804454C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 50;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 47;
        },
        47 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804462C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 50;
        },
        48 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08044634);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(link.linkFxKillAndAllocSlotAbi, 0x08044607)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(uiIntelUploadSmallCoPortraitAbi, 0x0804460F)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(19);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(0x0804462C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x1E);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            rt.cpuSub(&rt.r[2], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08044630);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!abi.call(campaign.minimap.populateAvailableMapsForMode, 0x08044593)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(4);
            if (!abi.call(uiIntelUploadCoTagsAndPalAbi, 0x08044613)) return;
            continue :blk 5;
        },
        52 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 54;
        },
        53 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08044634);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        54 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 53;
        },
        55 => {
            abi.fetches(3);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 56;
        },
        56 => {
            abi.fetches(4);
            if (!abi.call(uiIntelStateHelperBAbi, 0x080445BB)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawDivPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0804473C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x08044850);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[5] +% 0x32);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read16(rt.r[5] +% 0x34);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = abi.read16(rt.r[5] +% 0x26);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(0x08044854);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[7] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[8], rt.r[7], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[4] = abi.read16(rt.r[5] +% 0x36);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08044779)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[8] = rt.r[7];
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.divSigned32Call(0x08044787)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[1] = rt.r[8];
            if (!math.divSigned32Call(0x08044799)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080447A1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[5], rt.r[3] << 16);
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.r[2] = abi.read32(0x08044858);
            rt.r[3] = abi.read32(0x0804485C);
            if (!hw.drawDispatchCall(0x080447C7)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        15 => {
            abi.fetches(15);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x08044860);
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804485C);
            if (!hw.drawDispatchCall(0x0804480B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044864);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08044850);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[4] = abi.read16(rt.r[2] +% 0x26);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read32(0x08044854);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], 0x32);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[3] = abi.read16(rt.r[2] +% 0x34);
            rt.r[4] = abi.read16(rt.r[2] +% 0x36);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08044868);
            rt.r[3] = abi.read32(0x0804485C);
            if (!hw.drawDispatchCall(0x08044843)) return;
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawFullStatsTableAbi() callconv(.c) void {
    if (!abi.enter(0x080448B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x080449C0);
            rt.r[5] = abi.read32(0x080449C4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x080449C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080449C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x080449CC);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(16);
            rt.r[4] = abi.read32(0x080449C4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x080449F4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[5] = abi.read32(0x080449D0);
            rt.r[3] = abi.read32(0x080449F8);
            abi.setRegNz(&rt.r[1], 0x30);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08044961)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xA3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080449D0);
            rt.r[3] = abi.read32(0x080449D4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x70);
            if (!hw.drawDispatchCall(0x080448ED)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080449E0);
            rt.r[3] = abi.read32(0x080449E4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0804490B)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x080449FC);
            abi.setRegNz(&rt.r[1], 0x30);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08044975)) return;
            continue :blk 4;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMissionFlagSetSlotAbi, 0x0804497F)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08044AB0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x8D);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080449D8);
            rt.r[3] = abi.read32(0x080449DC);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x74);
            if (!hw.drawDispatchCall(0x080448F9)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x080449E8);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x90);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08044917)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08044AB4);
            rt.r[3] = abi.read32(0x08044AB8);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!hw.drawDispatchCall(0x08044A1B)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(uiScreenDrawDivModPanelAbi, 0x080448FD)) return;
            continue :blk 6;
        },
        15 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080449EC);
            rt.r[3] = abi.read32(0x080449F0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            if (!hw.drawDispatchCall(0x08044923)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080449C4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8D);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x60);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!abi.call(legacy_wrap_2.func_08049998, 0x08044A23)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.r[3] = abi.read16(rt.r[0] +% 0x26);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x47);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(uiIntelDrawRankBadgeAbi, 0x08044939)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080449C0);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449A1)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08044ABC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(uiIntelDrawFlaggedLabelAbi, 0x0804493D)) return;
            continue :blk 1;
        },
        22 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449AB)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xA3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        25 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449B5)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08044AB0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x3);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449BF)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044AC0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            continue :blk 13;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(campaign.scoring.campaignSaveSlotDivCalcAbi, 0x08044A4F)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 19);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x20, true);
            rt.r[0] = abi.read32(0x08044AC4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x08044A63)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08044AC8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x08044ACC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08044A75)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08044AD0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x08044AD4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x08044AD8);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x86);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x19, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xE8);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x08044ADC);
            rt.r[3] = abi.read32(0x08044AE0);
            if (!hw.drawDispatchCall(0x08044AA9)) return;
            continue :blk 24;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawDivParticleAbi() callconv(.c) void {
    if (!abi.enter(0x08045308)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x4, true);
            rt.r[2] = abi.read32(0x08045354);
            abi.setRegNz(&rt.r[3], 0xE0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!hw.drawDispatchCall(0x08045333)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08045474);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08045375)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08045358);
            rt.r[0] = abi.read32(0x0804535C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0804534F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x20);
            continue :blk 6;
        },
        6 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x55, true);
            rt.r[4] = abi.read32(0x08045478);
            rt.r[1] = abi.read32(0x0804547C);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08045391)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 22));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x08045480);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1A);
            if (!hw.drawDispatchCall(0x080453A3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x38, true);
            rt.r[2] = abi.read32(0x08045484);
            rt.r[3] = abi.read32(0x08045488);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x29);
            if (!hw.drawDispatchCall(0x080453B3)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x4, true);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.setRegNz(&rt.r[6], rt.r[0] << 16);
            continue :blk 10;
        },
        10 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0804548C);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read32(0x08045490);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[3], rt.r[5] << 2);
            abi.setRegNz(&rt.r[2], 0xE4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read32(0x08045494);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[2] = abi.read32(0x08045498);
            if (!hw.drawDispatchCall(0x080453FD)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(0x0804549C);
            rt.r[3] = abi.read32(0x080454A0);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!hw.drawDispatchCall(0x08045415)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080454A4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            continue :blk 17;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08045429)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x55);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08045543)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            rt.r[2] = abi.read32(0x080454A8);
            rt.r[3] = abi.read32(0x080454AC);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!hw.drawDispatchCall(0x08045435)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            rt.r[2] = abi.read32(0x08045560);
            rt.r[3] = abi.read32(0x08045564);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!hw.drawDispatchCall(0x0804554F)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x080454B0);
            rt.r[6] = abi.read32(0x080454B4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(0x080454B8);
            rt.r[9] = rt.r[2];
            continue :blk 22;
        },
        21 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[2] = abi.read32(0x080454BC);
            rt.r[0] = abi.read32(0x080454C0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 25;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(17);
            rt.r[0] +%= rt.r[10];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08045528);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(22);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[1] +%= rt.r[9];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[4] << 3);
            rt.r[5] = abi.read32(0x0804552C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.r[5] = abi.read32(0x08045530);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x08045534);
            if (!hw.drawDispatchCall(0x08045511)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 27;
        },
        29 => {
            abi.fetches(3);
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn uiScreenCursorHelperBAbi() callconv(.c) void {
    if (!abi.enter(0x08046088)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x18;
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[9], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[9], rt.r[5], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0804621C);
            rt.r[0] = abi.read32(0x08046220);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.r[1] = rt.r[10];
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            continue :blk 7;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = rt.r[9];
            rt.r[13] +%= 0x18;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804612C);
            rt.r[1] = abi.read32(0x08046130);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[3] = rt.r[10];
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            rt.r[8] = rt.r[5];
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[7], rt.r[0] << 16);
            continue :blk 8;
        },
        7 => {
            abi.fetches(17);
            rt.r[7] = abi.read32(0x08046224);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[5] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x08046134);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[5] = abi.read8(rt.r[1] +% 0x7);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 4;
        },
        11 => {
            abi.fetches(12);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[8], true);
            if (!rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x14);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], rt.r[7] >> 16);
            rt.r[4] = abi.read32(rt.r[13] +% 0x10);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 15;
        },
        17 => {
            abi.fetches(3);
            continue :blk 4;
        },
        18 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804621C);
            rt.r[1] = abi.read32(0x08046220);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[7], rt.r[0] << 16);
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            continue :blk 4;
        },
        20 => {
            abi.fetches(4);
            rt.r[0] = rt.r[10];
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 22;
        },
        21 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08046224);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(12);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[12], true);
            if (!rt.CPU_C) {
                continue :blk 21;
            }
            continue :blk 10;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 4;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], rt.r[7] >> 16);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 22;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            rt.r[5] = abi.read32(0x08046224);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            continue :blk 4;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 10;
        },
        35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 32;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn uiScreenInitFullSubScreenAbi() callconv(.c) void {
    if (!abi.enter(0x0804662C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[7] +% 0x28, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x22, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[7] +% 0x1E, @truncate(rt.r[0]));
            abi.write8(rt.r[7] +% 0x1F, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x20);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[10] = rt.r[1];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0xAB);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x43);
            if (!battle.damage.resolveCombatStateCall(0x0804665D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x44);
            if (!battle.damage.resolveCombatStateCall(0x08046669)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080467E4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xAC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!abi.call(uiScreenResolveCombatStubAbi, 0x08046675)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x6, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            if (!battle.damage.resolveCombatStateCall(0x0804667F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!battle.damage.resolveCombatStateCall(0x0804668F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!battle.damage.resolveCombatStateCall(0x0804669D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x16);
            if (!battle.damage.resolveCombatStateCall(0x080466AB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x31);
            if (!battle.damage.resolveCombatStateCall(0x080466B9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x19);
            if (!battle.damage.resolveCombatStateCall(0x080466C7)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080467E8);
            rt.r[1] = abi.read32(0x080467EC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyAutoAbiCall(0x080466D3)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            rt.r[1] = abi.read32(0x080467F0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyAutoAbiCall(0x080466DF)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080467F4);
            rt.r[1] = abi.read32(0x080467F8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyAutoAbiCall(0x080466EB)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080467FC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyAutoAbiCall(0x080466F5)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x08046800);
            rt.r[3] = abi.read32(0x08046804);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 5);
            rt.r[5] = abi.read32(0x08046808);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804670B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x0804680C);
            rt.r[6] = abi.read32(0x08046810);
            rt.r[8] = rt.r[6];
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[9] = rt.r[0];
            rt.r[3] = abi.read32(0x080467E4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08046814);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08046733)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[6] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08046743)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xCC, true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08046755)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08046804);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08046767)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(16);
            rt.r[3] = abi.read8(rt.r[7] +% 0x1F);
            rt.r[2] = rt.r[10];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[3], 0xE8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08046818);
            rt.r[3] = abi.read32(0x0804681C);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!hw.drawDispatchCall(0x08046783)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08046789)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x0804678D)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitCAbi, 0x08046791)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08046820);
            rt.r[1] = abi.read32(0x08046824);
            rt.r[2] = abi.read32(0x08046828);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x080467A1)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(uiScreenStateHelperStubAbi, 0x080467A9)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(24);
            rt.r[2] = abi.read32(0x0804682C);
            rt.r[3] = abi.read32(0x08046830);
            rt.r[4] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[5] = abi.read32(0x080467E4);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!sprite_anim.spawnSpriteAnimCall(0x080467D5)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x21, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.r[3] = abi.read8(rt.r[7] +% 0x1F);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 28;
        },
        27 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 28;
        },
        28 => {
            abi.fetches(13);
            rt.r[6] = abi.read32(0x080468B0);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804684F)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(0x080468B4);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804685F)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x13);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08046873)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x080468B8);
            rt.r[0] = abi.read32(0x080468BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1B);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08046891)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(uiScreenDivCopyTilemapAnimAbi, 0x08046897)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804689B)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0804689F)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenPlaySfxAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08046948)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08046988);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080469D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x21, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08046A48);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(3);
            continue :blk 11;
        },
        6 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenAudioHelperStubAbi, 0x08046971)) return;
            continue :blk 12;
        },
        7 => {
            abi.fetches(3);
            continue :blk 11;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenAudioHelperStubAbi, 0x080469C9)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08046A9C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(3);
            continue :blk 11;
        },
        15 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x6, true);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 24;
        },
        17 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08046AC8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 27;
        },
        19 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1F);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 30;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 30;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[5]));
            continue :blk 31;
        },
        23 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x6, true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            continue :blk 31;
        },
        24 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08046AF8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        27 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0804699F)) return;
            continue :blk 1;
        },
        30 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        31 => {
            abi.fetches(6);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x67, 0x08046A5D)) return;
            continue :blk 10;
        },
        32 => {
            abi.fetches(6);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            continue :blk 40;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x6, true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 40;
        },
        34 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 41;
        },
        35 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 41;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08046B4C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 46;
        },
        39 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        40 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08046AB1)) return;
            continue :blk 17;
        },
        41 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenAudioHelperStubAbi, 0x08046AD9)) return;
            continue :blk 49;
        },
        42 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 50;
        },
        43 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 50;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 51;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 52;
        },
        46 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 48;
        },
        47 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 48;
        },
        48 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08046A11)) return;
            continue :blk 4;
        },
        49 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08046ADF)) return;
            continue :blk 26;
        },
        50 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(uiScreenAudioHelperStubAbi, 0x08046B09)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08046B50);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[7], 0x1);
            if (!sound.playSfxCall(0x67, 0x08046B3B)) return;
            continue :blk 45;
        },
        52 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(legacy_wrap_2.func_08046564, 0x08046B45)) return;
            continue :blk 11;
        },
        53 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08046B0F)) return;
            continue :blk 37;
        },
        else => unreachable,
    }
}

pub fn uiScreenFillRectDirtyAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08046E8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x08046EC8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x28, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[10] = rt.r[0];
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08046FAC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x08046F09)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        10 => {
            abi.fetches(3);
            continue :blk 7;
        },
        11 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[10] = rt.r[1];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        12 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.r[9] = rt.r[7];
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08046FB0);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[1], rt.r[5] << 17);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(0x08046FAC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], rt.r[5], true);
            rt.r[7] = abi.read32(0x08046FB4);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046F4D)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08046FB8);
            rt.r[8] = rt.r[1];
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        18 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x5, true);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[6], rt.r[0] << 5);
            abi.setRegNz(&rt.r[5], rt.r[1] << 5);
            continue :blk 19;
        },
        19 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[2] +%= rt.r[8];
            rt.r[1] = abi.read32(0x08046FAC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuSub(null, rt.r[4], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08046F93)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawDivPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08047064)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[6], 0x4);
            rt.r[0] = abi.read32(0x0804717C);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047180);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08047085)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.divSigned32Call(0x08047093)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!math.divSigned32Call(0x080470A3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08047184);
            if (!math.divSigned32Call(0x080470AB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 20);
            abi.setRegNz(&rt.r[0], 0x76);
            abi.setRegNz(&rt.r[6], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], 0x2D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(0x08047188);
            rt.r[3] = abi.read32(0x0804718C);
            if (!hw.drawDispatchCall(0x080470CD)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0xF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[7]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x08047190);
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804718C);
            if (!hw.drawDispatchCall(0x080470FD)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            rt.r[2] = abi.read32(0x08047194);
            rt.r[3] = abi.read32(0x0804718C);
            if (!hw.drawDispatchCall(0x0804710B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.r[7] = abi.read32(0x0804717C);
            rt.r[6] = abi.read32(rt.r[7] +% 0x0);
            rt.r[5] = abi.read16(rt.r[6] +% 0x22);
            rt.cpuSub(null, rt.r[5], 0x1D, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0xE, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1E);
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            if (!math.divUnsigned32Call(0x0804712D)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 16;
        },
        18 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08047198);
            abi.setRegNz(&rt.r[1], 0x25);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804719C);
            rt.r[3] = abi.read32(0x080471A0);
            if (!hw.drawDispatchCall(0x0804714F)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804719C);
            rt.r[3] = abi.read32(0x080471A0);
            abi.setRegNz(&rt.r[0], 0x75);
            if (!hw.drawDispatchCall(0x08047171)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenInitPreviewAndPanelsAAbi() callconv(.c) void {
    if (!abi.enter(0x08047694)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.r[5] = abi.read32(0x080476B0);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08047794);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08047779)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateScriptPoolLookupAAbi, 0x080477A1)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(legacy_wrap_2.func_08047210, 0x08047781)) return;
            continue :blk 13;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(3);
            continue :blk 15;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080476E8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(3);
            continue :blk 18;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047798);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08047787)) return;
            continue :blk 21;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080477B8);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080477AD)) return;
            continue :blk 22;
        },
        15 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08047818);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x080476D7)) return;
            continue :blk 25;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 26;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 15;
        },
        19 => {
            abi.fetches(3);
            continue :blk 27;
        },
        20 => {
            abi.fetches(3);
            continue :blk 15;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 15;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080477BC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080477B5)) return;
            continue :blk 28;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(uiScreenPlaySfxAndUpdateTextAbi, 0x080477F9)) return;
            continue :blk 29;
        },
        24 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_2.func_080471C8, 0x080476DB)) return;
            continue :blk 30;
        },
        26 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x08047754);
            rt.r[0] = abi.read32(0x08047758);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(legacy_wrap_2.func_080471C8, 0x08047711)) return;
            continue :blk 31;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            if (!abi.call(uiStore2ADispatch471C4Abi, 0x080477CD)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            continue :blk 24;
        },
        29 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[3] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(uiScreenCopyPalModDrawAbi, 0x08047811)) return;
            continue :blk 24;
        },
        30 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080476EC);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080476E1)) return;
            continue :blk 33;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(uiDispatchTable4720CAbi, 0x08047719)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(uiScreenFillRectDirtyAnimAbi, 0x080477E3)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080476F0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        34 => {
            abi.fetches(3);
            continue :blk 36;
        },
        35 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 15;
        },
        36 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804775C);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x0804772F)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08047733)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x08047739)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047760);
            if (!abi.call(campaign.minimap.renderMinimapPreviewTiles, 0x0804773F)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x08047743)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!sound.playSfxCall(0x71, 0x08047753)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(3);
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawArmyHudCardAbi() callconv(.c) void {
    if (!abi.enter(0x08040328)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[4] = abi.read32(0x08040394);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(unit.records.isArmyAlive, 0x08040337)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x0804034F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[1], 0x70);
            if (!abi.call(battle.damage.showArmyHudOverlayCard, 0x0804034B)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x08040398);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0804044C);
            rt.r[4] = abi.read32(0x08040448);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            abi.setRegNz(&rt.r[0], 0xAE);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!hw.drawDispatchCall(0x080403FF)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08040450);
            rt.r[3] = abi.read32(0x08040454);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x0804040B)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08040448);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x080403C9)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 16;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 6;
        },
        16 => {
            abi.fetches(9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08040448);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x2F);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x0804041F)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x91);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x08040433)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0804047C);
            rt.r[3] = abi.read32(0x08040480);
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!hw.drawDispatchCall(0x08040479)) return;
            continue :blk 30;
        },
        26 => {
            abi.fetches(3);
            continue :blk 31;
        },
        27 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08040468);
            abi.setRegNz(&rt.r[3], 0xA3);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            continue :blk 25;
        },
        28 => {
            abi.fetches(3);
            continue :blk 31;
        },
        29 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x08040584);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x62, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[4] = abi.read32(0x08040588);
            rt.r[3] = abi.read32(0x0804058C);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404AB)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(3);
            continue :blk 31;
        },
        31 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08040594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x080404C5)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xD, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[3] = abi.read32(0x08040590);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404BB)) return;
            continue :blk 31;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x080404CD)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x08040598);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080404DF)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804059C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0804059C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        42 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 46;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 37;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 45;
        },
        45 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080405A0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[5] = abi.read32(0x080405A4);
            rt.r[3] = abi.read32(0x080405A8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0804054F)) return;
            continue :blk 47;
        },
        46 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 43;
        },
        47 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[3] = abi.read32(0x080405AC);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08040563)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        50 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        51 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 54;
        },
        52 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5F, true);
            rt.r[0] = abi.read32(0x080405D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(legacy_wrap_2.func_08040778, 0x080405C5)) return;
            continue :blk 55;
        },
        53 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 54;
        },
        54 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x0804061C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08040620);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(campaign.save_flags.campaignMissionEntryField08Abi, 0x080405FF)) return;
            continue :blk 56;
        },
        55 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x080405CB)) return;
            continue :blk 57;
        },
        56 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            continue :blk 58;
        },
        57 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 54;
        },
        58 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08040624);
            rt.r[3] = abi.read32(0x08040628);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!hw.drawDispatchCall(0x08040617)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelCopyAutoAndDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x08040BDC)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.r[0] = abi.read32(0x08040C1C);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x08040C20);
            rt.r[1] = abi.read32(0x08040C24);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x08040BFD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08040C28);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!battle.damage.resolveCombatStateCall(0x08040C07)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3C);
            if (!battle.damage.resolveCombatStateCall(0x08040C15)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0xB0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040C55)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08040CD4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!battle.damage.resolveCombatStateCall(0x08040C45)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xB8);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x32);
            if (!battle.damage.resolveCombatStateCall(0x08040C69)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            continue :blk 4;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040CD8);
            rt.r[1] = abi.read32(0x08040CDC);
            if (!dma.copyVramCheckedCall(0x08040C71)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040CE0);
            rt.r[1] = abi.read32(0x08040CE4);
            if (!dma.copyVramCheckedCall(0x08040C79)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040CE8);
            rt.r[1] = abi.read32(0x08040CEC);
            if (!dma.copyVramCheckedCall(0x08040C81)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x08040CF0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[5] = abi.read32(0x08040CF4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08040C95)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xCC, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08040CA9)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4C, true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08040CBB)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08040CC1)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040CC5)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            continue :blk 23;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            rt.r[2] = abi.read32(0x08040D78);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08040EB4);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08040E11)) return;
            continue :blk 27;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            rt.r[2] = abi.read32(0x08040EA4);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08040D7C);
            rt.r[9] = rt.r[6];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x12, true);
            rt.r[6] = abi.read32(0x08040D78);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            continue :blk 30;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08040EB8);
            rt.r[1] = abi.read32(0x08040EBC);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x08040E1D)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08040EA8);
            rt.r[9] = rt.r[6];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x12, true);
            rt.r[6] = abi.read32(0x08040EA4);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            continue :blk 33;
        },
        29 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 34;
        },
        30 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.r[3] +%= rt.r[9];
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.r[0] +%= rt.r[8];
            rt.r[5] = abi.read32(0x08040D80);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 26;
        },
        31 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08040D84);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08040D7C);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08040D75)) return;
            continue :blk 35;
        },
        32 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08040EC0);
            rt.r[1] = abi.read32(0x08040EC4);
            abi.setRegNz(&rt.r[2], 0xE0);
            if (!dma.copyAutoAbiCall(0x08040E27)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.r[3] +%= rt.r[9];
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.r[0] +%= rt.r[8];
            rt.r[5] = abi.read32(0x08040EAC);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 29;
        },
        34 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08040EB0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08040EA8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x12);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08040E05)) return;
            continue :blk 23;
        },
        35 => {
            abi.fetches(3);
            continue :blk 23;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08040EC8);
            rt.r[1] = abi.read32(0x08040ECC);
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x08040E33)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x08040ED0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[3];
            continue :blk 38;
        },
        38 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x08040ED4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 41;
        },
        40 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            rt.r[9] = rt.r[4];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(3);
            continue :blk 44;
        },
        42 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 15));
            rt.r[6] = abi.read32(0x08040ED8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(0x08040EDC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        43 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 47;
        },
        44 => {
            abi.fetches(8);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[8];
            continue :blk 48;
        },
        45 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08040EE0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040F34 => continue :blk 46,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        46 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 43;
        },
        47 => {
            abi.fetches(3);
            continue :blk 40;
        },
        48 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x08040F93)) return;
            continue :blk 50;
        },
        50 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08040FD4);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08040FAB)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1B);
            rt.r[1] = abi.read32(0x08040FD8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1C);
            continue :blk 53;
        },
        53 => {
            abi.fetches(9);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08040FC5)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x8);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 55;
        },
        55 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08041263)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 57;
            }
            continue :blk 58;
        },
        57 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080412B0);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        58 => {
            abi.fetches(3);
            continue :blk 61;
        },
        59 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 60;
        },
        60 => {
            abi.fetches(17);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[0] = abi.read32(0x080412B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimExCall(0x080412A7)) return;
            continue :blk 63;
        },
        61 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08041050);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[2], 0x68);
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[0], true);
            rt.r[6] = abi.read16(rt.r[2] +% 0x14);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        62 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x0804131C);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412D1)) return;
            continue :blk 66;
        },
        63 => {
            abi.fetches(3);
            continue :blk 66;
        },
        64 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[5] << 17);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041058);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041011)) return;
            continue :blk 67;
        },
        65 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        66 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x080412D5)) return;
            continue :blk 70;
        },
        67 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0804105C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041039)) return;
            continue :blk 71;
        },
        68 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[0] << 17);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804108B)) return;
            continue :blk 72;
        },
        69 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080411A4);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(0x080411A8);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.r[8] = rt.r[2];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x08041113)) return;
            continue :blk 73;
        },
        70 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 7);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x08041320);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412F7)) return;
            continue :blk 74;
        },
        71 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041049)) return;
            continue :blk 75;
        },
        72 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x080410E0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410B3)) return;
            continue :blk 76;
        },
        73 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080411AC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x24);
            if (!math.divUnsigned32Call(0x08041133)) return;
            continue :blk 77;
        },
        74 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08041324);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            if (!math.divUnsigned32Call(0x08041307)) return;
            continue :blk 78;
        },
        75 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            continue :blk 79;
        },
        76 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410C7)) return;
            continue :blk 80;
        },
        77 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x080411B0);
            rt.r[0] = abi.read8(rt.r[3] +% 0xD);
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        78 => {
            abi.fetches(11);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        79 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410D7)) return;
            continue :blk 83;
        },
        80 => {
            abi.fetches(4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            continue :blk 79;
        },
        81 => {
            abi.fetches(17);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.r[0] = abi.read32(0x080411B8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 84;
            }
            continue :blk 82;
        },
        82 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            rt.r[4] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08041179)) return;
            continue :blk 85;
        },
        83 => {
            abi.fetches(3);
            continue :blk 86;
        },
        84 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[1]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 88;
            }
            continue :blk 87;
        },
        85 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804118F)) return;
            continue :blk 89;
        },
        86 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 55;
        },
        87 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read8(rt.r[4] +% 0x10);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411E5)) return;
            continue :blk 90;
        },
        88 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x080412A8);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804121D)) return;
            continue :blk 91;
        },
        89 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411A3)) return;
            continue :blk 92;
        },
        90 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08041200);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            rt.r[5] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411FD)) return;
            continue :blk 93;
        },
        91 => {
            abi.fetches(11);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804122F)) return;
            continue :blk 94;
        },
        92 => {
            abi.fetches(3);
            continue :blk 86;
        },
        93 => {
            abi.fetches(3);
            continue :blk 94;
        },
        94 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[3] = abi.read32(0x080412A8);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804124B)) return;
            continue :blk 86;
        },
        else => unreachable,
    }
}

pub fn uiIntelEvalMapMetaDivAAbi() callconv(.c) void {
    if (!abi.enter(0x08040EB8)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(53);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x80, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            rt.cpu_undefined(0xB770);
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            rt.cpu_undefined(0xB850);
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xE0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            rt.r[3] = 0x080412A4;
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuSub(null, rt.r[4], 0xB4, true);
            abi.setRegNz(&rt.r[0], 0);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 27);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 15));
            rt.r[6] = abi.read32(0x08040FCC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08040FD0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x28, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 15));
            rt.r[6] = abi.read32(0x08040ED8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(0x08040EDC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08040EE0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040F34 => continue :blk 2,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[8];
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            rt.r[9] = rt.r[4];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        9 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x08040F93)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08040FD4);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08040FAB)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1B);
            rt.r[1] = abi.read32(0x08040FD8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1C);
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08040FC5)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x8);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08041263)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080412B0);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            continue :blk 22;
        },
        20 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(17);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[0] = abi.read32(0x080412B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimExCall(0x080412A7)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08041050);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[2], 0x68);
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[0], true);
            rt.r[6] = abi.read16(rt.r[2] +% 0x14);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x0804131C);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412D1)) return;
            continue :blk 27;
        },
        24 => {
            abi.fetches(3);
            continue :blk 27;
        },
        25 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[5] << 17);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041058);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041011)) return;
            continue :blk 28;
        },
        26 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x080412D5)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0804105C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041039)) return;
            continue :blk 32;
        },
        29 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[0] << 17);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804108B)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080411A4);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(0x080411A8);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.r[8] = rt.r[2];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x08041113)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 7);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x08041320);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412F7)) return;
            continue :blk 35;
        },
        32 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041049)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x080410E0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410B3)) return;
            continue :blk 37;
        },
        34 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080411AC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x24);
            if (!math.divUnsigned32Call(0x08041133)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08041324);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            if (!math.divUnsigned32Call(0x08041307)) return;
            continue :blk 39;
        },
        36 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            continue :blk 40;
        },
        37 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410C7)) return;
            continue :blk 41;
        },
        38 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x080411B0);
            rt.r[0] = abi.read8(rt.r[3] +% 0xD);
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        39 => {
            abi.fetches(11);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410D7)) return;
            continue :blk 44;
        },
        41 => {
            abi.fetches(4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            continue :blk 40;
        },
        42 => {
            abi.fetches(17);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.r[0] = abi.read32(0x080411B8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            rt.r[4] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08041179)) return;
            continue :blk 46;
        },
        44 => {
            abi.fetches(3);
            continue :blk 47;
        },
        45 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[1]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        46 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804118F)) return;
            continue :blk 50;
        },
        47 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 16;
        },
        48 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read8(rt.r[4] +% 0x10);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411E5)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x080412A8);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804121D)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411A3)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08041200);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            rt.r[5] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411FD)) return;
            continue :blk 54;
        },
        52 => {
            abi.fetches(11);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804122F)) return;
            continue :blk 55;
        },
        53 => {
            abi.fetches(3);
            continue :blk 47;
        },
        54 => {
            abi.fetches(3);
            continue :blk 55;
        },
        55 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[3] = abi.read32(0x080412A8);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804124B)) return;
            continue :blk 47;
        },
        else => unreachable,
    }
}

pub fn uiIntelEvalMapMetaDivBAbi() callconv(.c) void {
    if (!abi.enter(0x08040F1E)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08040FD0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x28, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 15));
            rt.r[6] = abi.read32(0x08040ED8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(0x08040EDC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08040EE0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040F34 => continue :blk 1,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[8];
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            rt.r[9] = rt.r[4];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        8 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x08040F93)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08040FD4);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08040FAB)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1B);
            rt.r[1] = abi.read32(0x08040FD8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1C);
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08040FC5)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x8);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08041263)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080412B0);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 21;
        },
        19 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(17);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[0] = abi.read32(0x080412B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimExCall(0x080412A7)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08041050);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[2], 0x68);
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[0], true);
            rt.r[6] = abi.read16(rt.r[2] +% 0x14);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x0804131C);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412D1)) return;
            continue :blk 26;
        },
        23 => {
            abi.fetches(3);
            continue :blk 26;
        },
        24 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[5] << 17);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041058);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041011)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x080412D5)) return;
            continue :blk 30;
        },
        27 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0804105C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041039)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[0] << 17);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804108B)) return;
            continue :blk 32;
        },
        29 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080411A4);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(0x080411A8);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.r[8] = rt.r[2];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x08041113)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 7);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x08041320);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412F7)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041049)) return;
            continue :blk 35;
        },
        32 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x080410E0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410B3)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080411AC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x24);
            if (!math.divUnsigned32Call(0x08041133)) return;
            continue :blk 37;
        },
        34 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08041324);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            if (!math.divUnsigned32Call(0x08041307)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            continue :blk 39;
        },
        36 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410C7)) return;
            continue :blk 40;
        },
        37 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x080411B0);
            rt.r[0] = abi.read8(rt.r[3] +% 0xD);
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(11);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        39 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410D7)) return;
            continue :blk 43;
        },
        40 => {
            abi.fetches(4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            continue :blk 39;
        },
        41 => {
            abi.fetches(17);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.r[0] = abi.read32(0x080411B8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 42;
        },
        42 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            rt.r[4] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08041179)) return;
            continue :blk 45;
        },
        43 => {
            abi.fetches(3);
            continue :blk 46;
        },
        44 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[1]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        45 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804118F)) return;
            continue :blk 49;
        },
        46 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 15;
        },
        47 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read8(rt.r[4] +% 0x10);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411E5)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x080412A8);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804121D)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411A3)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08041200);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            rt.r[5] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411FD)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(11);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804122F)) return;
            continue :blk 54;
        },
        52 => {
            abi.fetches(3);
            continue :blk 46;
        },
        53 => {
            abi.fetches(3);
            continue :blk 54;
        },
        54 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[3] = abi.read32(0x080412A8);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804124B)) return;
            continue :blk 46;
        },
        else => unreachable,
    }
}

pub fn uiIntelFillRectAndDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08043008)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(30);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x20;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[1] = abi.read32(0x0804307C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3E, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3E, true);
            rt.r[5] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08043080);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x20;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write32(rt.r[13] +% 0x10, rt.r[7]);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFE);
            continue :blk 17;
        },
        13 => {
            abi.fetches(3);
            continue :blk 18;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x080431F8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08043240 => continue :blk 19,
                0x08043288 => continue :blk 20,
                0x080432EE => continue :blk 21,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        15 => {
            abi.fetches(3);
            continue :blk 22;
        },
        16 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(3);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        18 => {
            abi.fetches(5);
            rt.r[5] = rt.r[8];
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x9, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[10] = rt.r[1];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        21 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3E, true);
            abi.setRegNz(&rt.r[1], 0x1A);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[10] = rt.r[1];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        22 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x080430BB)) return;
            continue :blk 33;
        },
        23 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            continue :blk 17;
        },
        25 => {
            abi.fetches(3);
            continue :blk 5;
        },
        26 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08043460);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x8);
            if (!hw.fillTileRectCall(0x0804335B)) return;
            continue :blk 34;
        },
        27 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = rt.r[10];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            continue :blk 35;
        },
        28 => {
            abi.fetches(4);
            rt.r[5] = rt.r[10];
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            continue :blk 35;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0804329F)) return;
            continue :blk 36;
        },
        30 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(uiIntelMissionFlagSpawnAnimAbi, 0x080432D5)) return;
            continue :blk 37;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            continue :blk 38;
        },
        32 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = rt.r[10];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            continue :blk 38;
        },
        33 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        34 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        35 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[8] = rt.r[6];
            continue :blk 18;
        },
        36 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x080432B7)) return;
            continue :blk 43;
        },
        37 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(uiIntelMissionFlagSpawnAnimAbi, 0x080430D1)) return;
            continue :blk 47;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[10] = rt.r[7];
            continue :blk 42;
        },
        42 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        43 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(legacy_wrap_2.func_08042FA8, 0x080432BD)) return;
            continue :blk 30;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        45 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 52;
        },
        46 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 52;
        },
        47 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        48 => {
            abi.fetches(5);
            rt.r[7] = abi.read32(0x080431BC);
            rt.r[10] = rt.r[7];
            rt.r[4] = abi.read32(0x080431C0);
            continue :blk 53;
        },
        49 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080431C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        50 => {
            abi.fetches(28);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[5] << 6);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read32(0x08043464);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[9] = rt.r[5];
            rt.r[5] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        51 => {
            abi.fetches(7);
            rt.r[4] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            rt.r[5] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        52 => {
            abi.fetches(5);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[8] = rt.r[2];
            continue :blk 18;
        },
        53 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[12] = rt.r[0];
            rt.r[6] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x20);
            rt.r[7] +%= rt.r[12];
            rt.r[8] = rt.r[7];
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[9] = rt.r[5];
            continue :blk 60;
        },
        54 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(legacy_wrap_2.func_08042FA8, 0x08043169)) return;
            continue :blk 61;
        },
        55 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080431CC);
            rt.r[2] = abi.read32(0x080431D0);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.r[2] = abi.read32(0x080431D4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xF4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.enqueueOrCopyAbiCall(0x080431BB)) return;
            continue :blk 62;
        },
        56 => {
            abi.fetches(3);
            rt.r[5] = abi.read32(0x08043460);
            continue :blk 63;
        },
        57 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 50;
            }
            continue :blk 51;
        },
        58 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x08043460);
            rt.r[6] = abi.read32(0x08043464);
            continue :blk 64;
        },
        59 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[2] = abi.read32(0x0804346C);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.r[0] = abi.read32(0x08043470);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0xF4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = abi.read32(0x08043474);
            if (!dma.enqueueOrCopyAbiCall(0x0804344F)) return;
            continue :blk 5;
        },
        60 => {
            abi.fetches(29);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = rt.r[10];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[7] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 60;
            }
            continue :blk 65;
        },
        61 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[4] = abi.read32(0x080431C0);
            rt.r[5] = abi.read32(0x080431BC);
            continue :blk 66;
        },
        62 => {
            abi.fetches(3);
            continue :blk 5;
        },
        63 => {
            abi.fetches(33);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[7] = abi.read32(0x08043464);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 63;
            }
            continue :blk 57;
        },
        64 => {
            abi.fetches(32);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x81, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x08043468);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 64;
            }
            continue :blk 59;
        },
        65 => {
            abi.fetches(8);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (!rt.CPU_C) {
                continue :blk 53;
            }
            continue :blk 49;
        },
        66 => {
            abi.fetches(28);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x81, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.r[6] = abi.read32(0x080431C8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 66;
            }
            continue :blk 55;
        },
        else => unreachable,
    }
}

pub fn uiIntelInitOverviewScreenAbi() callconv(.c) void {
    if (!abi.enter(0x08043F04)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08043F0F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08043FC4);
            if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08043F15)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(dma.copyBgTilemapBlockA, 0x08043F19)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(state.init.stateUploadPaletteAndUpdateSaveAbi, 0x08043F1F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08043FC8);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            if (!abi.call(uiIntelSummaryHelperAbi, 0x08043F31)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08043F37)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(38);
            rt.r[2] = abi.read32(0x08043FCC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x3A, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x08043FD0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x08043FD4);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xBA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            continue :blk 8;
        },
        8 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x1F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[7] = abi.read8(rt.r[7] +% 0x1);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08043FD8);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044154);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08044158);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(uiIntelStateHelperAAbi, 0x08044039)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(campaign.minimap.populateAvailableMapsForMode, 0x08043FBB)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0804415C);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x08044043)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 21;
        },
        19 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08044024);
            rt.r[1] = abi.read32(0x08044020);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08044028);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(uiIntelStateHelperAAbi, 0x0804401D)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x08044047)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 17;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044160);
            rt.r[1] = abi.read32(0x08044164);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08044053)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x08044020);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!abi.call(campaign.minimap.populateAvailableMapsForMode, 0x08044001)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitCAbi, 0x08044057)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 19;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804405B)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08044168);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[3] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(legacy_wrap_2.func_08043A3C, 0x08044075)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            continue :blk 21;
        },
        32 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xA8);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x43);
            if (!battle.damage.resolveCombatStateCall(0x08044081)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x44);
            if (!battle.damage.resolveCombatStateCall(0x0804408D)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x32);
            if (!battle.damage.resolveCombatStateCall(0x08044095)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x28, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x33);
            if (!battle.damage.resolveCombatStateCall(0x080440A5)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x46);
            if (!battle.damage.resolveCombatStateCall(0x080440B3)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x47);
            if (!battle.damage.resolveCombatStateCall(0x080440C1)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x48);
            if (!battle.damage.resolveCombatStateCall(0x080440CF)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x49);
            if (!battle.damage.resolveCombatStateCall(0x080440DD)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x4C);
            if (!battle.damage.resolveCombatStateCall(0x080440E5)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x4D);
            if (!battle.damage.resolveCombatStateCall(0x080440F1)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x0804416C);
            abi.setRegNz(&rt.r[1], 0xCA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[5] = abi.read32(0x08044170);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804410B)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x8D);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044121)) return;
            continue :blk 44;
        },
        44 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044174);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804412D)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044178);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x08044135)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804417C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        47 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[3], 0x99);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044153)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044274);
            rt.r[1] = abi.read32(0x08044278);
            if (!dma.copyVramCheckedCall(0x08044189)) return;
            continue :blk 50;
        },
        49 => {
            abi.fetches(3);
            continue :blk 51;
        },
        50 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804427C);
            rt.r[1] = abi.read32(0x08044280);
            if (!dma.copyVramCheckedCall(0x08044191)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(uiIntelCopyPalSyncRegAbi, 0x080441A7)) return;
            continue :blk 53;
        },
        52 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044284);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804419D)) return;
            continue :blk 51;
        },
        53 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x08044288);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080441B5)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804428C);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080441BF)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08044290);
            rt.r[1] = abi.read32(0x08044294);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!dma.copyAutoAbiCall(0x080441CD)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08044298);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080441D7)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(uiIntelCopyPalAndScoreDivAbi, 0x080441DD)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x0804429C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(uiIntelUploadSmallCoPortraitAbi, 0x080441E7)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            rt.r[1] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(uiIntelFillRectAndDmaAbi, 0x080441FB)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080442A0);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044207)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080442A4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044213)) return;
            continue :blk 62;
        },
        62 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804421F)) return;
            continue :blk 63;
        },
        63 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080442A8);
            rt.r[1] = abi.read32(0x080442AC);
            if (!hw.syncDisplayRegCall(0x08044227)) return;
            continue :blk 64;
        },
        64 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080442B0);
            rt.r[1] = abi.read32(0x080442B4);
            if (!hw.syncDisplayRegCall(0x0804422F)) return;
            continue :blk 65;
        },
        65 => {
            abi.fetches(12);
            rt.r[5] = abi.read32(0x080442B8);
            rt.r[1] = abi.read32(0x080442BC);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x08044243)) return;
            continue :blk 66;
        },
        66 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080442C0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        67 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080442C4);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x08044259)) return;
            continue :blk 69;
        },
        68 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08044328);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x080442DF)) return;
            continue :blk 70;
        },
        69 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080442C8);
            rt.r[1] = abi.read32(0x080442CC);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x08044265)) return;
            continue :blk 71;
        },
        70 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804432C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x080442ED)) return;
            continue :blk 72;
        },
        71 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044271)) return;
            continue :blk 73;
        },
        72 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08044330);
            rt.r[1] = abi.read32(0x08044334);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x080442FF)) return;
            continue :blk 74;
        },
        73 => {
            abi.fetches(3);
            continue :blk 72;
        },
        74 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x7);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(legacy_wrap_2.func_080498C4, 0x0804430B)) return;
            continue :blk 75;
        },
        75 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804430F)) return;
            continue :blk 76;
        },
        76 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08044313)) return;
            continue :blk 77;
        },
        77 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08044317)) return;
            continue :blk 78;
        },
        78 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0804431B)) return;
            continue :blk 79;
        },
        79 => {
            abi.fetches(4);
            if (!abi.call(uiIntelUploadCoTagsAndPalAbi, 0x0804431F)) return;
            continue :blk 80;
        },
        80 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenInitMapTilesAndPalAbi() callconv(.c) void {
    if (!abi.enter(0x08045670)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x080458A8);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x080458AC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08045689)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x080458B0);
            rt.r[1] = abi.read32(0x080458B4);
            rt.r[2] = abi.read32(0x080458B8);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 3);
            rt.r[3] = abi.read32(0x080458BC);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0804569D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080456A1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x080458C0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x29);
            if (!battle.damage.resolveCombatStateCall(0x080456AB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2A);
            if (!battle.damage.resolveCombatStateCall(0x080456BB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2B);
            if (!battle.damage.resolveCombatStateCall(0x080456C9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2C);
            if (!battle.damage.resolveCombatStateCall(0x080456D7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2D);
            if (!battle.damage.resolveCombatStateCall(0x080456E5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2E);
            if (!battle.damage.resolveCombatStateCall(0x080456F3)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2F);
            if (!battle.damage.resolveCombatStateCall(0x08045701)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3F);
            if (!battle.damage.resolveCombatStateCall(0x0804570F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x41);
            if (!battle.damage.resolveCombatStateCall(0x0804571D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3D);
            if (!battle.damage.resolveCombatStateCall(0x0804572B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4B, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!battle.damage.resolveCombatStateCall(0x08045735)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5A);
            if (!battle.damage.resolveCombatStateCall(0x08045745)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5B);
            if (!battle.damage.resolveCombatStateCall(0x08045753)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5C);
            if (!battle.damage.resolveCombatStateCall(0x0804575D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x5D);
            if (!battle.damage.resolveCombatStateCall(0x08045769)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080458C4);
            rt.r[1] = abi.read32(0x080458C8);
            if (!dma.copyVramCheckedCall(0x08045771)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(16);
            rt.r[0] = rt.r[13] +% 0x4;
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x080458CC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x080458D0);
            rt.r[8] = rt.r[0];
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x080458D4);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.r[0] = abi.read32(0x080458D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(map.terrain.getPropertyIncomeValue, 0x0804578D)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x080458EC);
            abi.setRegNz(&rt.r[1], 0xB9);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[4] = abi.read32(0x080458F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804584B)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xFA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divUnsigned32Call(0x080457A1)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0xA6);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08045861)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.modUnsigned32Call(0x080457AD)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], 0xB3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08045877)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modUnsigned32Call(0x080457B9)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x080458D8);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        29 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080458F4);
            rt.r[4] = abi.read32(0x080458F8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyPaletteCall(0x08045895)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(16);
            rt.r[4] = abi.read32(0x08045984);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyPaletteCall(0x08045921)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080458DC);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[8];
            if (!dma.copyVramCheckedCall(0x080457D1)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divUnsigned32Call(0x080457D9)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080458FC);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08045900);
            if (!hw.syncDisplayRegCall(0x080458A5)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(12);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08045988);
            if (!hw.syncDisplayRegCall(0x08045935)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(3);
            continue :blk 37;
        },
        37 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0804598C);
            rt.r[1] = abi.read32(0x08045990);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyAutoAbiCall(0x08045941)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080458DC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080458E0);
            if (!dma.copyVramCheckedCall(0x080457F3)) return;
            continue :blk 42;
        },
        40 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[1] = abi.read32(0x08045994);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyAutoAbiCall(0x0804594D)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08045801)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 41;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x60, true);
            rt.r[1] = abi.read32(0x08045998);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x08045959)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        45 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804599C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x08045963)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 47;
        },
        47 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080458DC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080458E4);
            if (!dma.copyVramCheckedCall(0x0804581B)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080459A0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080459A4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(uiScreenDrawPropertyIncomeAbi, 0x0804596F)) return;
            continue :blk 50;
        },
        49 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x080458DC);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x08045825)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_2.func_080221D0, 0x08045973)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 14);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080458E8);
            if (!dma.copyVramCheckedCall(0x08045833)) return;
            continue :blk 21;
        },
        52 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08045979)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(8);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenStateHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x08045AC8)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x60;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.write32(rt.r[13] +% 0x40, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x44, rt.r[1]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x08045BF0);
            rt.r[10] = rt.r[2];
            rt.r[5] = abi.read32(0x08045BF4);
            rt.r[8] = rt.r[5];
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            abi.write32(rt.r[13] +% 0x58, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[1] +% rt.r[2]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x48, rt.r[0]);
            continue :blk 15;
        },
        12 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08045C00);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = rt.r[9];
            rt.r[5] = abi.read32(rt.r[13] +% 0x58);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[6]));
            rt.r[7] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[2] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[5], 24));
            rt.r[10] = rt.r[3];
            continue :blk 18;
        },
        14 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08045DA8);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = rt.r[9];
            rt.r[5] = abi.read32(rt.r[13] +% 0x58);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[6]));
            rt.r[7] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[2] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[5], 24));
            rt.r[10] = rt.r[3];
            continue :blk 21;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 24;
        },
        18 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.r[6] = abi.read32(0x08045D9C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[10], true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x64);
            continue :blk 29;
        },
        21 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.r[6] = abi.read32(0x08045BF4);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[10], true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        22 => {
            abi.fetches(3);
            continue :blk 32;
        },
        23 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08045C00);
            continue :blk 33;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[6], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        25 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[7] = abi.read32(0x08045DA0);
            rt.r[8] = rt.r[7];
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x08045DA4);
            rt.r[12] = rt.r[0];
            rt.r[7] = abi.read32(0x08045DA8);
            continue :blk 36;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 37;
        },
        27 => {
            abi.fetches(3);
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08045DA8);
            continue :blk 38;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[6], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        30 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[7] = abi.read32(0x08045BF8);
            rt.r[8] = rt.r[7];
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x08045BFC);
            rt.r[12] = rt.r[0];
            rt.r[7] = abi.read32(0x08045C00);
            continue :blk 41;
        },
        31 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 42;
        },
        32 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0x44, rt.r[3]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        33 => {
            abi.fetches(12);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 33;
            }
            continue :blk 45;
        },
        34 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08045C84);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x4C, rt.r[0]);
            rt.r[12] = rt.r[6];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 24));
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[8] = rt.r[1];
            rt.r[7] = abi.read32(0x08045C88);
            rt.r[0] = abi.read32(0x08045C8C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            continue :blk 46;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 47;
        },
        36 => {
            abi.fetches(14);
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        37 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        38 => {
            abi.fetches(12);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 38;
            }
            continue :blk 50;
        },
        39 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x08045E2C);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x50, rt.r[1]);
            rt.r[12] = rt.r[6];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 24));
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.r[8] = rt.r[2];
            rt.r[7] = abi.read32(0x08045E30);
            rt.r[3] = abi.read32(0x08045E34);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[10] = rt.r[3];
            continue :blk 51;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 32;
        },
        41 => {
            abi.fetches(14);
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        42 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[3] = abi.read32(rt.r[13] +% 0x48);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 12;
        },
        43 => {
            abi.fetches(3);
            continue :blk 54;
        },
        44 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0xFF);
            rt.r[12] = rt.r[6];
            continue :blk 55;
        },
        45 => {
            abi.fetches(3);
            continue :blk 32;
        },
        46 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08045C90);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        47 => {
            abi.fetches(3);
            continue :blk 32;
        },
        48 => {
            abi.fetches(10);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            continue :blk 49;
        },
        49 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 26;
        },
        50 => {
            abi.fetches(3);
            continue :blk 32;
        },
        51 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08045E38);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[13] +% 0x50);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        52 => {
            abi.fetches(10);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            continue :blk 53;
        },
        53 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 41;
            }
            continue :blk 31;
        },
        54 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(rt.r[13] +% 0x44);
            rt.r[3] = abi.read32(0x08045FE8);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x60;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        55 => {
            abi.fetches(9);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.write32(rt.r[13] +% 0x54, rt.r[5]);
            rt.cpuSub(null, rt.r[3], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        56 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        58 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 59;
        },
        59 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        60 => {
            abi.fetches(3);
            continue :blk 68;
        },
        61 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08045FE0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(0x08045FE4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 69;
        },
        62 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 46;
            }
            continue :blk 35;
        },
        63 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 64;
        },
        64 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        65 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 51;
            }
            continue :blk 40;
        },
        66 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 67;
        },
        67 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        68 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[13] +% 0x54);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 54;
            }
            continue :blk 74;
        },
        69 => {
            abi.fetches(20);
            rt.r[6] = abi.read32(rt.r[13] +% 0x44);
            rt.r[7] = abi.read32(0x08045FE8);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 75;
        },
        70 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        71 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.r[0] +%= rt.r[13];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            continue :blk 62;
        },
        72 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        73 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.r[0] +%= rt.r[13];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            continue :blk 65;
        },
        74 => {
            abi.fetches(3);
            continue :blk 55;
        },
        75 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08045FE0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.r[6] = abi.read8(rt.r[2] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 68;
            }
            continue :blk 80;
        },
        76 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 81;
        },
        77 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        78 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 84;
        },
        79 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 86;
            }
            continue :blk 85;
        },
        80 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            continue :blk 87;
        },
        81 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 88;
        },
        82 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 89;
        },
        83 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 71;
        },
        84 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 90;
        },
        85 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 91;
        },
        86 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 73;
        },
        87 => {
            abi.fetches(7);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[10], true);
            if (rt.CPU_Z) {
                continue :blk 93;
            }
            continue :blk 92;
        },
        88 => {
            abi.fetches(3);
            continue :blk 71;
        },
        89 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 94;
        },
        90 => {
            abi.fetches(3);
            continue :blk 73;
        },
        91 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 95;
        },
        92 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 96;
            }
            continue :blk 93;
        },
        93 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(rt.r[13] +% 0x44);
            rt.r[5] = abi.read32(0x08045FE8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[6] = abi.read32(0x08045FE0);
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[7] = abi.read32(0x08045FE4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 96;
            }
            continue :blk 97;
        },
        94 => {
            abi.fetches(3);
            continue :blk 71;
        },
        95 => {
            abi.fetches(3);
            continue :blk 73;
        },
        96 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 87;
            }
            continue :blk 68;
        },
        97 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08045FE0);
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            rt.r[7] = abi.read8(rt.r[2] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 96;
            }
            continue :blk 98;
        },
        98 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x5C, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            continue :blk 99;
        },
        99 => {
            abi.fetches(8);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x5C);
            rt.cpuSub(null, rt.r[2], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 101;
            }
            continue :blk 100;
        },
        100 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        101 => {
            abi.fetches(15);
            rt.r[7] = abi.read32(rt.r[13] +% 0x44);
            rt.r[6] = abi.read32(0x08045FE8);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = rt.r[12];
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[7]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            continue :blk 102;
        },
        102 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 99;
            }
            continue :blk 96;
        },
        else => unreachable,
    }
}

pub fn uiScreenDivCopyTilemapAnimAbi() callconv(.c) void {
    if (!abi.enter(0x0804625C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x08046284);
            rt.r[0] = rt.r[13] +% 0xC;
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x08046275)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[1] = abi.read32(0x08046288);
            rt.r[5] = rt.r[10];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(20);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x08046314);
            rt.r[0] = abi.read32(0x08046318);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = rt.r[10];
            rt.r[1] = rt.r[8];
            if (!abi.call(uiScreenCursorHelperAAbi, 0x080462BB)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 3;
        },
        8 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[0] = rt.r[10];
            rt.r[1] = rt.r[8];
            if (!abi.call(uiScreenCursorHelperBAbi, 0x080462E9)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08046404);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read32(0x08046408);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 13;
        },
        13 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x7, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[6] +% 0x7);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[7] = abi.read8(rt.r[6] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 3);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(0x080463FC);
            if (!abi.call(map.overlay.mapWritePackedTilemapDefaultAbi, 0x080463B1)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[2] = abi.read32(0x08046344);
            rt.r[3] = abi.read32(0x08046348);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046343)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(26);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 3);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[5]);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read32(0x0804640C);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[0] +%= rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080463FC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080463E1)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[2] = abi.read32(0x0804631C);
            rt.r[3] = abi.read32(0x08046320);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046313)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[2] = abi.read32(0x080463FC);
            rt.r[3] = abi.read32(0x08046400);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046369)) return;
            continue :blk 10;
        },
        19 => {
            abi.fetches(3);
            continue :blk 10;
        },
        20 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            continue :blk 10;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x080463F7)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x1, true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(23);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[0] = abi.read32(0x080464B4);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[8] = rt.r[1];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804643D)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(14);
            rt.r[2] = abi.read8(rt.r[6] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[2] << 25);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 25);
            rt.r[7] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x13);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08046455)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(11);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(0x080464B8);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046467)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(18);
            rt.r[7] = abi.read32(0x080464BC);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x12);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08046487)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(10);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(14);
            rt.r[1] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[3], rt.r[1] << 21);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 28);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080464F9)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(12);
            rt.r[7] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x19);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(0x080464C0);
            if (!sprite_anim.spawnSpriteAnimCall(0x080464B1)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(12);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x19);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(0x080464DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080464D9)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(12);
            rt.r[3] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x19);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(0x0804655C);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804650D)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(3);
            continue :blk 38;
        },
        36 => {
            abi.fetches(3);
            continue :blk 38;
        },
        37 => {
            abi.fetches(17);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0xD);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1B);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804652B)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08046560);
            rt.r[5] = rt.r[10];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn uiScreenInitMinimapAndPanelsAbi() callconv(.c) void {
    if (!abi.enter(0x0804727C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x08047318);
            if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08047287)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(proc.procVramSyncStepAbi, 0x0804728B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(proc.fadeCommitAndStepAbi, 0x0804728F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08047295)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x15);
            if (!abi.call(state.init.stateUploadPaletteAndUpdateSaveAbi, 0x0804729B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(legacy_wrap_2.func_080220F8, 0x0804729F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x080472A5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x080472A9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804731C);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080472B5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x080472B9)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x080472BD)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitCAbi, 0x080472C1)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x080472C5)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08047320);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x08047324);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[7] = abi.read32(0x08047328);
            rt.r[0] = abi.read8(rt.r[7] +% 0x1F);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0804732C);
            rt.r[3] = abi.read32(0x08047330);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x29, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x37, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.r[7] = abi.read8(rt.r[7] +% 0x1E);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 18;
        },
        17 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x29, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x08047508);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[2]));
            continue :blk 18;
        },
        21 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x0804750C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 18;
        },
        24 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x08047510);
            rt.r[5] = abi.read32(0x08047514);
            continue :blk 26;
        },
        25 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08047508);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[3], 0xA0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(legacy_wrap_2.func_08046FBC, 0x080473C3)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(co.coNameCompareAndMeasureAbi, 0x08047397)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047518);
            abi.setRegNz(&rt.r[1], 0x43);
            if (!battle.damage.resolveCombatStateCall(0x080473CB)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08047508);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        29 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0804751C);
            abi.setRegNz(&rt.r[1], 0x87);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[4] = abi.read32(0x08047520);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080473E3)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08047524);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(uiIntelCopyPalSyncRegAbi, 0x080473ED)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC0, true);
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080473FB)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(legacy_wrap_2.func_08046E24, 0x08047405)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08047528);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyPaletteCall(0x08047411)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804741D)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804752C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(uiShopCopyVramCheckedAbi, 0x08047427)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08047530);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x6);
            if (!abi.call(legacy_wrap_2.func_080422EC, 0x08047431)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08047534);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(legacy_wrap_2.func_080498C4, 0x0804743D)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(11);
            rt.r[5] = abi.read32(0x08047538);
            rt.r[1] = abi.read32(0x0804753C);
            rt.r[4] = abi.read32(0x08047540);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804744F)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08047544);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x0804745D)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08047548);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x12);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.copyTileRectCall(0x0804746B)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804754C);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047475)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        44 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08047550);
            rt.r[1] = abi.read32(0x08047554);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.copyAutoAbiCall(0x080474AD)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            continue :blk 46;
        },
        46 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(uiScreenFillRectDirtyAnimAbi, 0x080474A1)) return;
            continue :blk 44;
        },
        47 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08047558);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080474B9)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804755C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x080474C1)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047560);
            if (!abi.call(campaign.minimap.renderMinimapPreviewTiles, 0x080474C7)) return;
            continue :blk 50;
        },
        50 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x080474CB)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08047564);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080474D7)) return;
            continue :blk 52;
        },
        52 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047568);
            rt.r[1] = abi.read32(0x0804756C);
            if (!hw.syncDisplayRegCall(0x080474DF)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047570);
            rt.r[1] = abi.read32(0x08047574);
            if (!hw.syncDisplayRegCall(0x080474E7)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080474EB)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080474EF)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080474F3)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x080474F7)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(4);
            if (!abi.call(uiApplyBlendPreset4218Abi, 0x080474FB)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08047501)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenSetupVramAndPalettesAbi() callconv(.c) void {
    if (!abi.enter(0x08047B64)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08047B73)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047C34);
            if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x08047B79)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047C38);
            if (!abi.call(state.loop.setVBlankCallback, 0x08047B7F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047C3C);
            if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08047B85)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(36);
            rt.r[5] = abi.read32(0x08047C40);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x26, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x28, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x63, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x61, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x62, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x2A, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x08047BC9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x08047BCD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08047C44);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047BD9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(25);
            rt.r[2] = abi.read32(0x08047C48);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08047C4C);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08047C50);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = abi.read32(0x08047C54);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08047C07)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047C58);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08047C5C);
            rt.r[3] = abi.read32(0x08047C60);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08047C64);
            abi.setRegNz(&rt.r[2], 0xEC);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 9;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x08047C81)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08047E24);
            rt.r[3] = abi.read32(0x08047E28);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08047E2C);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08047E30);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08047E34);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08047C8F)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitCAbi, 0x08047C93)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08047C97)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(0x08047E38);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CAF)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(rt.r[6] +% 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CBF)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(rt.r[6] +% 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CCF)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(rt.r[6] +% 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0xC);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CDF)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(rt.r[6] +% 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0xE);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CEF)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08047E3C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[5] = abi.read32(rt.r[0] +% 0x58);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            continue :blk 24;
        },
        23 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x08047E3C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            if (!abi.call(proc.fadeSlotStatusCheckAbi, 0x08047D39)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x41, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(uiScreenTailNoopStubAbi, 0x08047D3D)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08047E3C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(legacy_wrap_2.func_08048084, 0x08047D95)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            continue :blk 31;
        },
        30 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(legacy_wrap_2.func_08046E24, 0x08047D9F)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5F, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047E40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x08047DA7)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 28;
        },
        34 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047E44);
            rt.r[1] = abi.read32(0x08047E48);
            if (!dma.copyVramCheckedCall(0x08047DAF)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047E4C);
            rt.r[1] = abi.read32(0x08047E50);
            if (!dma.copyVramCheckedCall(0x08047DB7)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08047E54);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DC5)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DD1)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08047E58);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DDF)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x88);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DEB)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DF7)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047E03)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047E0F)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047E5C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x08047E60);
            continue :blk 47;
        },
        46 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x08047F54);
            continue :blk 47;
        },
        47 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08047F58);
            rt.r[5] = abi.read32(0x08047F5C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x08047F60);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x08047E83)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x08047F60);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read32(0x08047F64);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x08047EA9)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08047F68);
            rt.r[5] = abi.read32(0x08047F5C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[4] = abi.read32(0x08047F60);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x08047EDB)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 49;
            }
            continue :blk 50;
        },
        52 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08047F6C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0x5);
            if (!hw.copyTileRectCall(0x08047EE9)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08047EED)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08047EF1)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(4);
            if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08047EF5)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x26);
            abi.setRegNz(&rt.r[2], 0x6);
            if (!abi.call(legacy_wrap_2.func_080422EC, 0x08047EFF)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047F70);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x08047F07)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        59 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(legacy_wrap_2.func_08047AB0, 0x08047F21)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x86);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(legacy_wrap_2.func_08047AB0, 0x08047F31)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xA8);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!abi.call(legacy_wrap_2.func_08047AB0, 0x08047F41)) return;
            continue :blk 62;
        },
        62 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08047F47)) return;
            continue :blk 63;
        },
        63 => {
            abi.fetches(8);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiAnimSetCoordXYStubAbi() callconv(.c) void {
    if (!abi.enter(0x080401FE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08040203)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0804020D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiAnimSetCoordYStubAbi() callconv(.c) void {
    if (!abi.enter(0x08040200)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0804020D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawDispatchStubAbi() callconv(.c) void {
    if (!abi.enter(0x08040602)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08040624);
            rt.r[3] = abi.read32(0x08040628);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!hw.drawDispatchCall(0x08040617)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopStateStubAbi() callconv(.c) void {
    if (!abi.enter(0x08041C58)) return;
    abi.fetches(12);
    rt.r[2] = abi.read32(0x08041C6C);
    rt.r[0] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
    abi.setRegNz(&rt.r[1], 0x1C);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn uiIntelSubScreenTailStubAbi() callconv(.c) void {
    if (!abi.enter(0x08044644)) return;
    abi.fetches(11);
    rt.r[1] = abi.read32(0x08044658);
    rt.r[0] = abi.read32(0x0804465C);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], 0x1E);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    rt.recompReturn(rt.r[14]); return;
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

pub fn uiDrawHudPanelClearAAbi() callconv(.c) void {
    if (!abi.enter(0x08040022)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn uiDrawHudPanelClearBAbi() callconv(.c) void {
    if (!abi.enter(0x080400EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn uiRebuildMasksClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x080400F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn uiIntelOpenSummaryPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08040A3E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.r[13] -%= 0x190;
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xF4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040A60);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(uiIntelBgShadowSfxUpdateAbi, 0x08040A69)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(uiIntelDrawArmyHudCardAbi, 0x08040A6D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelKillProcCheckMetaAbi() callconv(.c) void {
    if (!abi.enter(0x08040A74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040A8B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08040A98);
            if (!proc.killProcByCallbackCall(0x08040A81)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiSpawnProc41F20EntryAbi() callconv(.c) void {
    if (!abi.enter(0x08041F1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 6, 14 });
            abi.setRegNz(&rt.r[6], 0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08041F3C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08041F40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08041F3B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08041F50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08041F4D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiSpawnProc41F20BodyAbi() callconv(.c) void {
    if (!abi.enter(0x08041F20)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08041F3C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08041F40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08041F3B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08041F50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08041F4D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopCopyVramCheckedAbi() callconv(.c) void {
    if (!abi.enter(0x08042284)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080422BC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08042298);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            rt.r[2] = abi.read32(0x080422C0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!dma.copyVramCheckedCall(0x080422B5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelRelease4228PanelAbi() callconv(.c) void {
    if (!abi.enter(0x080438B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x080438DC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x080438E0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x080438C9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(uiIntelPanelHelperStubAbi, 0x080438C5)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelKillProcAndRelease4228Abi() callconv(.c) void {
    if (!abi.enter(0x080438E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08043910);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08043914);
            if (!proc.killProcByCallbackCall(0x0804390B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x080438F7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiIntelStateHelperBAbi() callconv(.c) void {
    if (!abi.enter(0x08043E80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043E98);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08043E9C);
            rt.r[0] = abi.read32(0x08043EA0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x08043EB0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043EB4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn uiIntelStateHelperCAbi() callconv(.c) void {
    if (!abi.enter(0x08043EB8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043ED0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08043ED4);
            rt.r[0] = abi.read32(0x08043ED8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x08043EE8);
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043EEC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn uiIntelInitBg1StyleDirtyAbi() callconv(.c) void {
    if (!abi.enter(0x080443AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[5] = abi.read32(0x080443D4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitBAbi, 0x080443C3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080443C7)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiIntelRefreshPortraitWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0804486C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = abi.read32(0x080448A8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x080448AC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x080448A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(uiIntelDrawMaskedParticleAbi, 0x080448A5)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(uiIntelSetupPortraitScreenAbi, 0x0804488B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiIntelClearProcScoreWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08044B6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08044B90);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(uiIntelCopyPalAndScoreDivAbi, 0x08044B85)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044B94);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08044B8D)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiIntelClearProcSlotEndAbi() callconv(.c) void {
    if (!abi.enter(0x08044E34)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[3] = abi.read32(0x08044E60);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08044E64);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044E68);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08044E5D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenFillTileRectDirtyAbi() callconv(.c) void {
    if (!abi.enter(0x080451DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[3] = abi.read32(0x08045214);
            rt.r[2] = abi.read32(0x08045218);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[0] << 13);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x8);
            if (!hw.fillTileRectCall(0x08045209)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804520D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenClearProcScriptLookupAbi() callconv(.c) void {
    if (!abi.enter(0x0804781C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state.init.stateScriptPoolLookupAAbi, 0x08047823)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047834);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08047831)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn uiScreenTailHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x080478EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x08047910);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047914);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 7;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047920);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047934);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08047940);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenTailNoopStubAbi() callconv(.c) void {
    if (!abi.enter(0x08047FCC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x08047FFC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        3 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn uiDrawRankBadgeClearAAbi() callconv(.c) void {
    if (!abi.enter(0x08040008)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(campaign.scoring.campaignScoringRankBadgeGetAbi, 0x08040027)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn uiDrawRankBadgeClearBAbi() callconv(.c) void {
    if (!abi.enter(0x080400FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(campaign.scoring.campaignScoringRankBadgeGetAbi, 0x08040113)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn uiDrawRankBadgeClearCAbi() callconv(.c) void {
    if (!abi.enter(0x08040100)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(campaign.scoring.campaignScoringRankBadgeGetAbi, 0x08040113)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn uiTrigAnimSetCoordsAbi() callconv(.c) void {
    if (!abi.enter(0x08040190)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x080401C0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x080401C4);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x1C);
            rt.r[0] = abi.read32(0x080401C8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[1]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x080401E5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!math.sinDegCall(0x080401E9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 25));
            rt.r[5] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[4], true);
            rt.r[5] = abi.read32(0x08040214);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08040203)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0804020D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelCopyRectAndCommitAbi() callconv(.c) void {
    if (!abi.enter(0x080408F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08040944);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x08040907)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08040948);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x08040915)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0804094C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08040930);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(legacy_wrap_2.func_08040778, 0x0804092D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08040971)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x16);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[5] << 18);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(legacy_wrap_2.func_08040218, 0x08040967)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804097D)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 4;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08040981)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelBgShadowSfxUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08040988)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = abi.read32(0x080409B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080409B8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080409F8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(14);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x080409FC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(legacy_wrap_2.func_0804071C, 0x080409E5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080409E9)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080409ED)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x080409F3)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiIntelTeardownAndPlaySfxAAbi() callconv(.c) void {
    if (!abi.enter(0x08040A00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08040A3C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08040A17)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040A60);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08040A40);
            if (!proc.killProcByCallbackCall(0x08040A1D)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(uiIntelBgShadowSfxUpdateAbi, 0x08040A69)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(uiIntelKillProcCheckMetaAbi, 0x08040A21)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(uiIntelDrawArmyHudCardAbi, 0x08040A6D)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040A44);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08040A29)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08040A48);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn uiIntelTeardownAndPlaySfxBAbi() callconv(.c) void {
    if (!abi.enter(0x08040A06)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08040A17)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040A60);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08040A40);
            if (!proc.killProcByCallbackCall(0x08040A1D)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(uiIntelBgShadowSfxUpdateAbi, 0x08040A69)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(uiIntelKillProcCheckMetaAbi, 0x08040A21)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(uiIntelDrawArmyHudCardAbi, 0x08040A6D)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040A44);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08040A29)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08040A48);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn uiShopDrawItemRowStepAbi() callconv(.c) void {
    if (!abi.enter(0x080419C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08041A48);
            rt.r[4] = abi.read32(0x08041A4C);
            abi.setRegNz(&rt.r[0], 0x6E);
            abi.setRegNz(&rt.r[1], 0x2E);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080419D5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041A50);
            abi.setRegNz(&rt.r[0], 0xAE);
            abi.setRegNz(&rt.r[1], 0x2E);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080419E1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08041A54);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08041A58);
            rt.r[3] = abi.read32(0x08041A5C);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080419FF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(uiShopSpawnParticleAndSfxAbi, 0x080419F1)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08041A60);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08041A0B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041A64);
            rt.r[3] = abi.read32(0x08041A68);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!hw.drawDispatchCall(0x08041A17)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08041A6C);
            rt.r[3] = abi.read32(0x08041A70);
            abi.setRegNz(&rt.r[0], 0x9E);
            abi.setRegNz(&rt.r[1], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08041A25)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08041A74);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[1], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08041A31)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041A78);
            rt.r[3] = abi.read32(0x08041A7C);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x08041A3D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(uiShopDrawDispatchDivAbi, 0x08041A41)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopCopyMaskedPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x08041C70)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x08041C98);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x59, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x37, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x59, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1B, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 5;
        },
        5 => {
            abi.fetches(23);
            rt.r[3] = abi.read32(0x08041CE8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08041CEC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08041CF0);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08041CD1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5A, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x59, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopActionForward41F90Abi() callconv(.c) void {
    if (!abi.enter(0x08042048)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x58);
            abi.setRegNz(&rt.r[1], 0x66);
            abi.setRegNz(&rt.r[2], 0x30);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!abi.call(legacy_wrap_2.func_08041F90, 0x0804207F)) return;
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiShopClearProcAndCoordAAbi() callconv(.c) void {
    if (!abi.enter(0x0804214C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08042198);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x08042159)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x08042187)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc.clearProcSlotCall(0x08042191)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopClearProcAndCoordBAbi() callconv(.c) void {
    if (!abi.enter(0x0804219C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = abi.read32(0x080421E8);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x080421A9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x080421D7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc.clearProcSlotCall(0x080421E1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopCopyCoSubtableAutoAbi() callconv(.c) void {
    if (!abi.enter(0x0804231C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x08042364);
            rt.r[0] = abi.read32(0x08042368);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(co.coSubtableEntryReadAbi, 0x08042333)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0804236C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            if (!dma.copyVramCheckedCall(0x0804233B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[5] << 8);
            rt.r[2] = abi.read32(0x08042370);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.copyAutoAbiCall(0x08042353)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopCopyCoTagOverlayAutoAbi() callconv(.c) void {
    if (!abi.enter(0x08042374)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080423D0);
            rt.r[0] = rt.r[13];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x080423D4);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x080423D8);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x080423DC);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080423E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(co.coTagOverlayPtrAbi, 0x080423A3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.r[4] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 8);
            rt.r[2] = abi.read32(0x080423E4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x080423B3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x78);
            abi.setRegNz(&rt.r[1], 0x88);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(legacy_wrap_2.func_080421EC, 0x080423C7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopUploadCoTagAndPalAAbi() callconv(.c) void {
    if (!abi.enter(0x080423E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[4] = abi.read32(0x0804245C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x43, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            if (!math.modSigned32Call(0x080423FF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08042460);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 20);
            abi.setRegNz(&rt.r[0], 0xA8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coTagTilesUploadAbi, 0x0804242B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coUnitPaletteUploadSlotAbi, 0x08042433)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(uiShopCopyCoTagOverlayAutoAbi, 0x08042457)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopUploadCoTagAndPalBAbi() callconv(.c) void {
    if (!abi.enter(0x08042464)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08042484);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x43, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x43, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!math.modSigned32Call(0x08042497)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x080424C8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 20);
            abi.setRegNz(&rt.r[0], 0xA8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coTagTilesUploadAbi, 0x080424B1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coUnitPaletteUploadSlotAbi, 0x080424B9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080424CC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiShopPanelHelperAbi() callconv(.c) void {
    if (!abi.enter(0x080424D0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x08042524);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x6);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.cpuSub(null, rt.r[3], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.cpuSub(&rt.r[1], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2B, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn uiShopKillProcAndQueueOamAbi() callconv(.c) void {
    if (!abi.enter(0x080427D0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x080427F0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[2] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08042848);
            abi.setRegNz(&rt.r[1], 0x7E);
            if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x08042831)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804284C);
            abi.setRegNz(&rt.r[1], 0x7F);
            if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x08042839)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xC, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[3] +% 0x38, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x3A, @truncate(rt.r[1]));
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xB, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 8;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(uiShopPanelHelperAbi, 0x08042813)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08042840);
            if (!proc.killProcByCallbackCall(0x08042823)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write16(rt.r[0] +% 0x3C, @truncate(rt.r[1]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08042844);
            if (!proc.killProcByCallbackCall(0x08042829)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn uiShopPlaySfxCueAbi() callconv(.c) void {
    if (!abi.enter(0x08042A80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08042AC0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08042B14);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            rt.r[4] = abi.read32(0x08042AC4);
            rt.r[2] = abi.read32(0x08042AC8);
            rt.r[0] = abi.read32(0x08042ACC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(0x08042AD0);
            abi.setRegNz(&rt.r[5], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x71, 0x08042ABD)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x08042B18);
            rt.r[0] = abi.read32(0x08042B1C);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(0x08042B20);
            abi.setRegNz(&rt.r[6], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[6]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x66, 0x08042B07)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08042B24);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[5] +% 0x8, rt.r[4]);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn uiIntelSummaryHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08042E8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08042EC4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x08042F00);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x41);
            abi.write16(rt.r[1] +% 0x28, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08042F04);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.write16(rt.r[1] +% 0x2C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x4B);
            abi.write16(rt.r[1] +% 0x2E, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x43);
            abi.write16(rt.r[1] +% 0x30, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x4F);
            abi.write16(rt.r[1] +% 0x32, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x48);
            abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x36, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 3;
        },
        2 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(0x08042EC8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x29);
            abi.write16(rt.r[1] +% 0x28, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08042ECC);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.write16(rt.r[1] +% 0x2C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write16(rt.r[1] +% 0x2E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write16(rt.r[1] +% 0x30, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x57);
            abi.write16(rt.r[1] +% 0x32, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x30);
            abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2C);
            abi.write16(rt.r[1] +% 0x36, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelPanelHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x08043780)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x080437EC);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.r[0] = abi.read32(0x080437F4);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2E);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[4] = abi.read32(0x080437F0);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x080437F8);
            rt.r[7] = abi.read16(rt.r[3] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read16(rt.r[6] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.r[4] = abi.read32(0x080437F0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.r[0] = abi.read16(rt.r[3] +% 0x30);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080437FC);
            rt.r[3] = abi.read16(rt.r[3] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelCopyPalSyncRegAbi() callconv(.c) void {
    if (!abi.enter(0x08043CC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x08043D1C);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 11);
            rt.r[1] = abi.read32(0x08043D20);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!hw.syncDisplayRegCall(0x08043CE1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x11, true);
            rt.r[7] = abi.read32(0x08043D24);
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x08043D20);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!hw.syncDisplayRegCall(0x08043CFF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x12, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08043D28);
            abi.setRegNz(&rt.r[1], rt.r[6] << 21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08043D15)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn uiIntelStateHelperAAbi() callconv(.c) void {
    if (!abi.enter(0x08043E28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
            rt.r[2] = abi.read32(0x08043E78);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.write16(rt.r[3] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x20, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08043E7C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x26);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            continue :blk 4;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelDrawStatsRowWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08044AE4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(uiIntelDrawDivPanelAbi, 0x08044AEB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044AFC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08044B18);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x34);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08044B1C);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(0x08044B40);
            if (!hw.drawDispatchCall(0x08044B37)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 12;
        },
        9 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08044B38);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x34);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08044B3C);
            rt.r[2] = abi.read32(rt.r[2] +% 0x4);
            continue :blk 4;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08044B60);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x34);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08044B64);
            rt.r[2] = abi.read32(rt.r[2] +% 0x8);
            rt.r[3] = abi.read32(0x08044B68);
            if (!hw.drawDispatchCall(0x08044B5B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiIntelClearProcPlaySfxFlagAbi() callconv(.c) void {
    if (!abi.enter(0x08044B98)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x08044BF8);
            rt.r[5] = abi.read32(0x08044BFC);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMissionFlagSetSlotAbi, 0x08044BBB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x76, 0x08044BC7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(uiIntelPanelHelperStubAbi, 0x08044BCB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0xA3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x08044C00);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044C0C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08044BF3)) return;
            continue :blk 1;
        },
        9 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08044C04);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08044C08);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawHelperStubAbi() callconv(.c) void {
    if (!abi.enter(0x08044EE8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08044F04);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x08044F08);
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08044F28);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x08044F40);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn uiScreenRefreshViewportAndDirtyAbi() callconv(.c) void {
    if (!abi.enter(0x080459C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = abi.read32(0x08045A04);
            abi.setRegNz(&rt.r[3], 0xBA);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.r[2] = abi.read32(0x08045A08);
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080459EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(legacy_wrap_2.func_080198FC, 0x080459F7)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.refreshViewportTerrainTiles, 0x080459FB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.refreshViewportOverlayTiles, 0x080459FF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiSpawnOverlayAndRefreshMapAbi() callconv(.c) void {
    if (!abi.enter(0x08045A28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[3] = abi.read32(0x08045A94);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(0x08045A98);
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08045AA0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x08045A61)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 21);
            rt.r[0] = abi.read32(0x08045A9C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08045AA4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08045A69)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08045AA8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08045A71)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08045AAC);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08045AB0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08045AB4);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08045AC4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenResolveCombatStubAbi() callconv(.c) void {
    if (!abi.enter(0x080465C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.r[1] = abi.read32(0x080465EC);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!battle.damage.resolveCombatStateCall(0x08046615)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(3);
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!battle.damage.resolveCombatStateCall(0x0804660B)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!battle.damage.resolveCombatStateCall(0x0804661F)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!battle.damage.resolveCombatStateCall(0x08046601)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(3);
            continue :blk 6;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!battle.damage.resolveCombatStateCall(0x08046629)) return;
            continue :blk 6;
        },
        14 => {
            abi.fetches(3);
            continue :blk 6;
        },
        15 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn uiScreenCopyMaskedPalDivAbi() callconv(.c) void {
    if (!abi.enter(0x080468CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x26);
            rt.cpuSub(null, rt.r[0], 0x61, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[5] +% 0x26);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[5] +% 0x26, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.r[6] = abi.read16(rt.r[5] +% 0x26);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x62);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            rt.r[3] = abi.read32(0x0804692C);
            rt.r[2] = abi.read32(0x08046930);
            rt.r[0] = abi.read32(0x08046934);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.divUnsigned32Call(0x0804690D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x08046938);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804691F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[5] +% 0x26);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x26, @truncate(rt.r[0]));
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x24, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenCopyPalModDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08046FFC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x08047054);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x08047011)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x0804701F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08047058);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0x9C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08047035)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804705C);
            rt.r[3] = abi.read32(0x08047060);
            if (!hw.drawDispatchCall(0x0804704F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawDivUiTextAbi() callconv(.c) void {
    if (!abi.enter(0x0804711E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            if (!math.divUnsigned32Call(0x0804712D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08047198);
            abi.setRegNz(&rt.r[1], 0x25);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804719C);
            rt.r[3] = abi.read32(0x080471A0);
            if (!hw.drawDispatchCall(0x0804714F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804719C);
            rt.r[3] = abi.read32(0x080471A0);
            abi.setRegNz(&rt.r[0], 0x75);
            if (!hw.drawDispatchCall(0x08047171)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenClearProcDispatchTextAbi() callconv(.c) void {
    if (!abi.enter(0x08047588)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state.init.stateScriptPoolLookupAAbi, 0x0804758F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080475AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            if (!abi.call(uiDispatchTable4720CAbi, 0x080475A9)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            if (!abi.call(uiStore2ADispatch471C4Abi, 0x080475B7)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080475C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080475BF)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn uiScreenInitPreviewAndPanelsBAbi() callconv(.c) void {
    if (!abi.enter(0x08047716)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804775C);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x0804772F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08047733)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x08047739)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047760);
            if (!abi.call(campaign.minimap.renderMinimapPreviewTiles, 0x0804773F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x08047743)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!sound.playSfxCall(0x71, 0x08047753)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08047818);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(uiScreenPlaySfxAndUpdateTextAbi, 0x080477F9)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[3] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(uiScreenCopyPalModDrawAbi, 0x08047811)) return;
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn uiScreenDrawRankAndTitleTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08047838)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[3] = abi.read32(0x08047868);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xAC);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(hw.drawPackedObj5ArgAbi, 0x0804784D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0804786C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(uiScreenDrawDivPanelAbi, 0x08047881)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08047870);
            rt.r[2] = abi.read32(0x08047874);
            rt.r[3] = abi.read32(0x08047878);
            abi.setRegNz(&rt.r[0], 0x23);
            if (!hw.drawDispatchCall(0x08047865)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.r[0] = abi.read32(0x080478B8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x65);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(uiIntelDrawRankBadgeAbi, 0x08047897)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080478BC);
            rt.r[3] = abi.read32(0x080478C0);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!hw.drawDispatchCall(0x080478A3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080478C4);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!abi.call(legacy_wrap_2.func_08049998, 0x080478AB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(state.loop.animateTitleBannerTiles, 0x080478AF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn uiScreenForwardTailHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08047F74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08047FB0);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(uiScreenTailHelperStubAbi, 0x08047FA3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}



fn runScreenTailClearBody(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(4);
        legacy_clusters.pushRegs(&.{ 6, 14 });
        abi.setRegNz(&rt.r[6], 0);
    }
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08041F1C);
    if (!proc.killProcByCallbackCall(0x08041F19)) return;
    abi.fetches(4);
    legacy_clusters.popReturnTo(0);
}


fn runScreenCopyPalSyncBody(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(4);
        legacy_clusters.pushRegs(&.{ 4, 6, 14 });
        abi.setRegNz(&rt.r[6], 0);
    }
    abi.fetches(15);
    legacy_clusters.pushRegs(&.{ 4, 14 });
    abi.copyRegFlags(&rt.r[4], rt.r[0]);
    legacy_clusters.zeroExt16(4);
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
    legacy_clusters.popReturnTo(0);
}




