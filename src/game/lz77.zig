//! Lifted LZ77 / VRAM / channel decompression helpers (`0x08077000..0x08077BEB`).

const rt = @import("runtime");
const dispatch = @import("dispatch.zig");
const math = @import("math.zig");
const proc = @import("proc.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const abi = @import("abi.zig");
const bios = @import("bios.zig");
const hw = @import("hw.zig");
const clusters = @import("clusters.zig");
const mem = @import("mem.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");

inline fn callAbi(func: *const fn () callconv(.c) void, ret_addr: u32) void {
    const saved_lr = rt.r[14];
    _ = abi.call(func, ret_addr);
    rt.r[14] = saved_lr;
}

pub fn unpackTileStreamNative(state_ptr: u32) void {
    const cur = mem.readU8(state_ptr +% 0x48);
    mem.writeU8(state_ptr +% 0x49, cur);
    const wrap_flag = mem.readU8(state_ptr +% 0x47);
    const key_ptr_addr = mem.readU32(if (wrap_flag != 0) @as(u32, 0x080771F8) else @as(u32, 0x080771B4));
    const key_bits = mem.readU16(mem.readU32(key_ptr_addr) +% 2);
    const max_items = mem.readU8(state_ptr +% 0x4B);

    if (wrap_flag != 0) {
        if ((key_bits & 0x40) != 0) {
            const base = if (cur != 0) cur else max_items;
            mem.writeU8(state_ptr +% 0x48, base -% 1);
        } else if ((key_bits & 0x80) != 0) {
            const max_m1 = max_items -% 1;
            mem.writeU8(state_ptr +% 0x48, if (cur == max_m1) 0 else cur +% 1);
        }
    } else {
        if ((key_bits & 0x40) != 0) {
            if (cur != 0) mem.writeU8(state_ptr +% 0x48, cur -% 1);
        } else if ((key_bits & 0x80) != 0) {
            const max_m1 = max_items -% 1;
            if (@as(i32, cur) < @as(i32, max_m1)) {
                mem.writeU8(state_ptr +% 0x48, cur +% 1);
            }
        }
    }

    if (mem.readU8(state_ptr +% 0x49) != mem.readU8(state_ptr +% 0x48)) {
        const saved_lr = rt.r[14];
        _ = sound.playSfxCall(0x64, 0x08077213);
        rt.r[14] = saved_lr;
    }
}

pub fn unpackTileStreamAbi() callconv(.c) void {
    if (!abi.enter(0x08077160)) return;
    unpackTileStreamNative(rt.r[0]);
    abi.retLr();
}

pub fn unpackBgTilemapNative() void {
    const state_ptr_addr = mem.readU32(0x0807733C);
    const state = mem.readU32(state_ptr_addr);
    mem.writeU16(state +% 0x2A, mem.readU16(state +% 0x2A) +% 1);
    callAbi(unpackTileBlockAbi, 0x08077273);

    if (mem.readU8(mem.readU32(0x08077340)) == 0) {
        const cur_state = mem.readU32(state_ptr_addr);
        const slot: i8 = mem.readI8(cur_state +% 0x37);
        const slot_off: u32 = @bitCast(@as(i32, slot) << 2);
        unpackTileStreamNative(mem.readU32(cur_state +% 0x58 +% slot_off));
        rt.r[0] = @bitCast(@as(i32, mem.readI8(mem.readU32(state_ptr_addr) +% 0x37)));
        callAbi(unpackTileSliceAbi, 0x080772A1);
    }
    callAbi(unpackTileHeaderAbi, 0x080772A5);

    const frame: i32 = @as(i32, mem.readI16(mem.readU32(state_ptr_addr) +% 0x2A)) << 4;
    const angle = math.modSigned32(frame, 360);
    const callTrig = struct {
        fn sin(deg: i32, comptime ret_addr: u32) i32 {
            const saved_lr = rt.r[14];
            rt.r[0] = @bitCast(deg);
            _ = math.sinDegCall(ret_addr);
            rt.r[14] = saved_lr;
            return @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
        }
        fn cos(deg: i32, comptime ret_addr: u32) i32 {
            const saved_lr = rt.r[14];
            rt.r[0] = @bitCast(deg);
            _ = math.cosDegCall(ret_addr);
            rt.r[14] = saved_lr;
            return @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
        }
    };

    const sin_a = callTrig.sin(angle, 0x080772B9);
    const denom: i32 = (sin_a >> 9) + 256;

    const c0 = callTrig.cos(0, 0x080772CB);
    const s0 = callTrig.sin(0, 0x080772E5);
    const m00: i16 = @truncate(math.divSigned32(c0 << 2, denom));
    const m01: i16 = @truncate(math.divSigned32(-(s0 << 2), denom));
    const s1 = callTrig.sin(0, 0x080772FD);
    const c1 = callTrig.cos(0, 0x08077313);
    const m10: i16 = @truncate(math.divSigned32(s1 << 2, denom));
    const m11: i16 = @truncate(math.divSigned32(c1 << 2, denom));

    rt.r[13] -%= 4;
    mem.writeU32(rt.r[13], @bitCast(@as(i32, m11)));
    rt.r[0] = 0;
    rt.r[1] = @bitCast(@as(i32, m00));
    rt.r[2] = @bitCast(@as(i32, m01));
    rt.r[3] = @bitCast(@as(i32, m10));
    const saved_lr = rt.r[14];
    _ = sprite_anim.stepSpriteAnimCall(0x0807732F);
    rt.r[14] = saved_lr;
    rt.r[13] +%= 4;
}

pub fn unpackBgTilemapAbi() callconv(.c) void {
    if (!abi.enter(0x0807725C)) return;
    unpackBgTilemapNative();
    abi.retLr();
}

pub fn unpackVramSectionNative() void {
    const state_ptr_addr = mem.readU32(0x080773A8);
    const state = mem.readU32(state_ptr_addr);
    const val: u32 = if (mem.readU8(state +% 0x34) != 0)
        mem.readU32(0x08077410)
    else blk: {
        const slot = mem.readI8(state +% 0x37);
        if (slot == 6) {
            const tbl = mem.readU32(0x080773BC);
            const idx = mem.readU8(state +% 2);
            break :blk mem.readU32(tbl +% (@as(u32, idx) << 2));
        } else {
            const tbl = mem.readU32(0x080773AC);
            const off: u32 = @bitCast(@as(i32, slot) << 2);
            break :blk mem.readU32(tbl +% off);
        }
    };

    if (val == mem.readU32(mem.readU32(state_ptr_addr) +% 0x30)) return;

    callAbi(sprite_anim.winOverlayProcsKillAllAbi, 0x080773CF);
    const dst = mem.readU32(0x08077414);
    rt.r[13] -%= 8;
    mem.writeU32(rt.r[13], 2);
    mem.writeU32(rt.r[13] +% 4, 0x174);
    rt.r[0] = dst;
    rt.r[1] = 3;
    rt.r[2] = 0x11;
    rt.r[3] = 0x1A;
    {
        const saved_lr = rt.r[14];
        _ = hw.fillTileRectCall(0x080773E7);
        rt.r[14] = saved_lr;
    }

    mem.writeU32(rt.r[13], 0x3000);
    mem.writeU32(rt.r[13] +% 4, 0x100);
    rt.r[0] = 3;
    rt.r[1] = 0x11;
    rt.r[2] = dst;
    rt.r[3] = val;
    callAbi(sprite_anim.winOverlayProcAllocAbi, 0x080773FF);
    mem.writeU8(rt.r[0] +% 0x3A, 2);
    mem.writeU32(mem.readU32(state_ptr_addr) +% 0x30, val);
    rt.r[13] +%= 8;
}

pub fn unpackVramSectionAbi() callconv(.c) void {
    if (!abi.enter(0x0807737C)) return;
    unpackVramSectionNative();
    abi.retLr();
}

pub fn unpackVramStepNative(flag_addr: u32, key_ptr_addr: u32) void {
    const key_state = mem.readU32(key_ptr_addr);
    if ((mem.readU16(key_state +% 0) & 0x2) != 0) {
        mem.writeU8(flag_addr, 1);
        rt.r[0] = mem.readU8(mem.readU32(0x08077468));
        const saved_lr = rt.r[14];
        _ = proc.clearProcSlotCall(0x0807745B);
        rt.r[14] = saved_lr;
        return;
    }

    const state_ptr_addr = mem.readU32(0x080774B0);
    const state = mem.readU32(state_ptr_addr);
    const mode_flag = mem.readU8(state +% 0x34);
    const pressed = mem.readU16(key_state +% 4);

    if (mode_flag == 0 and (pressed & 0x200) != 0) {
        const saved_lr = rt.r[14];
        _ = sound.playSfxCall(0x73, 0x0807748D);
        rt.r[14] = saved_lr;
        callAbi(ui.screens.uiEndProc6A8F0Abi, 0x08077491);
        rt.r[0] = 8;
        rt.r[1] = 0x1E0;
        rt.r[2] = 0xF;
        callAbi(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x0807749D);
        callAbi(ui.credits.uiDlgCreditsGalleryStep91Abi, 0x080774A1);
        callAbi(ui.credits.uiDlgCreditsGalleryStep95Abi, 0x080774A5);
        mem.writeU8(mem.readU32(state_ptr_addr) +% 0x34, 1);
        return;
    }

    if (mem.readU8(mem.readU32(state_ptr_addr) +% 0x34) == 1 and (pressed & 0x100) != 0) {
        const saved_lr = rt.r[14];
        _ = sound.playSfxCall(0x73, 0x080774D3);
        rt.r[14] = saved_lr;
        callAbi(ui.screens.uiEndProc6A8F0Abi, 0x080774D7);
        rt.r[0] = 7;
        rt.r[1] = 0x1E0;
        rt.r[2] = 0xF;
        callAbi(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x080774E3);
        callAbi(ui.credits.uiDlgCreditsGalleryStep96Abi, 0x080774E7);
        callAbi(ui.credits.uiDlgCreditsGalleryStep90Abi, 0x080774EB);
        mem.writeU8(mem.readU32(state_ptr_addr) +% 0x34, 0);
        return;
    }

    if (mem.readU8(mem.readU32(state_ptr_addr) +% 0x34) == 0) {
        unpackBgTilemapNative();
    }
    unpackVramSectionNative();
}

pub fn unpackVramBlockNative() void {
    flushUnpackedPaletteNative();
    if (mem.readU8(mem.readU32(mem.readU32(0x0807745C)) +% 0x2D) != 0) return;

    const flag_addr = mem.readU32(0x08077460);
    const key_ptr_addr = mem.readU32(0x08077464);
    if (mem.readU8(flag_addr) == 0) {
        const key_state = mem.readU32(key_ptr_addr);
        if ((mem.readU16(key_state +% 4) & 0x8) != 0) {
            rt.r[0] = mem.readU8(mem.readU32(0x08077468));
            const saved_lr = rt.r[14];
            _ = proc.clearProcSlotCall(0x0807745B);
            rt.r[14] = saved_lr;
            return;
        }
    }
    unpackVramStepNative(flag_addr, key_ptr_addr);
}

pub fn unpackVramBlockAbi() callconv(.c) void {
    if (!abi.enter(0x08077418)) return;
    unpackVramBlockNative();
    abi.retLr();
}

pub fn unpackVramStepAbi() callconv(.c) void {
    if (!abi.enter(0x08077442)) return;
    unpackVramStepNative(mem.readU32(0x08077460), mem.readU32(0x08077464));
    abi.retLr();
}

pub fn initAudioDmaBufferAbi() callconv(.c) void {
    if (!abi.enter(0x080775B0)) return;
    const ptr = mem.readU32(mem.readU32(0x0807761C));
    const expected = mem.readU32(0x08077620);
    const cur = mem.readU32(ptr);
    if (cur == expected) {
        mem.writeU32(ptr, cur +% 1);
        unpackCompressedChunkAbi();
        return;
    }
    abi.retLr();
}

pub fn decodeChannelOffsetAbi() callconv(.c) void {
    if (!abi.enter(0x08077A58)) return;
    rt.r[3] = mem.readU8(rt.r[2]);
    decodeChannelOffsetBodyAbi();
}

pub fn unpackChannelStepReturnAbi() callconv(.c) void {
    if (!abi.enter(0x08077A74)) return;
    const cur = mem.readU32(rt.r[1] +% 0x40);
    mem.writeU32(rt.r[1] +% 0x40, cur +% 1);
    rt.r[2] = cur;
    rt.r[3] = mem.readU8(cur);
    decodeChannelOffsetBodyAbi();
}

pub fn unpackChannelStepAbi() callconv(.c) void {
    if (!abi.enter(0x08077A76)) return;
    mem.writeU32(rt.r[1] +% 0x40, rt.r[2] +% 1);
    rt.r[3] = mem.readU8(rt.r[2]);
    decodeChannelOffsetBodyAbi();
}

pub fn unpackChannel24BitAbi() callconv(.c) void {
    if (!abi.enter(0x08077AA0)) return;
    const depth = mem.readU8(rt.r[1] +% 0x2);
    if (depth >= 3) {
        unpackChannelSliceAbi();
        return;
    }
    const cur = mem.readU32(rt.r[1] +% 0x40);
    mem.writeU32(rt.r[1] +% (@as(u32, depth) << 2) +% 0x44, cur +% 4);
    mem.writeU8(rt.r[1] +% 0x2, depth +% 1);
    sound.decode24BitChannelOffsetAbi();
}

pub fn unpackChannelTailAbi() callconv(.c) void {
    if (!abi.enter(0x08077ABC)) return;
    const depth = mem.readU8(rt.r[1] +% 0x2);
    if (depth != 0) {
        const next_depth = depth -% 1;
        mem.writeU8(rt.r[1] +% 0x2, next_depth);
        mem.writeU32(rt.r[1] +% 0x40, mem.readU32(rt.r[1] +% (@as(u32, next_depth) << 2) +% 0x44));
    }
    abi.retLr();
}

pub fn unpackBgPaletteRowNative() void {
    const state = mem.readU32(mem.readU32(0x0807704C));
    const slot: i8 = mem.readI8(state +% 0x36);
    if (slot > 3) {
        callAbi(ui.credits.uiDlgCreditsGalleryStep106Abi, 0x08077055);
    } else {
        callAbi(ui.credits.uiDlgCreditsGalleryStep105Abi, 0x0807704B);
    }
}

pub fn unpackBgPaletteRowAbi() callconv(.c) void {
    if (!abi.enter(0x08077034)) return;
    unpackBgPaletteRowNative();
    abi.retLr();
}

pub fn unpackObjPaletteRowNative() void {
    const state = mem.readU32(mem.readU32(0x0807707C));
    if (mem.readI8(state +% 0x36) < 0) return;
    callAbi(ui.credits.uiDlgCreditsGalleryStep103Abi, 0x0807706F);
    unpackBgPaletteRowNative();
    callAbi(ui.credits.uiDlgCreditsGalleryStep104Abi, 0x08077077);
}

pub fn unpackObjPaletteRowAbi() callconv(.c) void {
    if (!abi.enter(0x08077058)) return;
    unpackObjPaletteRowNative();
    abi.retLr();
}

pub fn flushUnpackedPaletteNative() void {
    const raw = mem.readU32(mem.readU32(0x08077374)) & 0x1F;
    const c: u32 = if (@as(i32, @bitCast(raw)) <= 0xF) raw else (0x1F -% raw);
    const rgb = ((c +% 0xA) << 10) +% ((c +% 0xA) << 5) +% (c +% 0xA);
    mem.writeU16(mem.readU32(0x08077378) +% (0xA4 << 2), @truncate(rgb));
    callAbi(hw.flushShadowPalette, 0x08077371);
}

pub fn flushUnpackedPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x08077344)) return;
    flushUnpackedPaletteNative();
    abi.retLr();
}

pub fn unpackSpriteTilesNative() void {
    const sfx: u32 = if (mem.readU8(mem.readU32(0x08077520)) == 0) 0x71 else 0x66;
    const saved_lr = rt.r[14];
    _ = sound.playSfxCall(sfx, 0x0807752B);
    rt.r[14] = saved_lr;
    callAbi(ui.credits.uiDlgCreditsGalleryStep91Abi, 0x0807752F);
    callAbi(ui.credits.uiDlgCreditsGalleryStep96Abi, 0x08077533);
    callAbi(ui.world_map.uiDlgDispatchStep10Abi, 0x08077537);
}

pub fn unpackSpriteTilesAbi() callconv(.c) void {
    if (!abi.enter(0x0807750C)) return;
    unpackSpriteTilesNative();
    abi.retLr();
}

pub fn unpackChannelHeaderNative(ch_ptr: u32) void {
    const parent = mem.readU32(ch_ptr +% 0x2C);
    if (parent == 0) return;
    const next = mem.readU32(ch_ptr +% 0x34);
    const prev = mem.readU32(ch_ptr +% 0x30);
    if (prev != 0) {
        mem.writeU32(prev +% 0x34, next);
    } else {
        mem.writeU32(parent +% 0x20, next);
    }
    if (next != 0) mem.writeU32(next +% 0x30, prev);
    mem.writeU32(ch_ptr +% 0x2C, 0);
}

pub fn unpackChannelHeaderAbi() callconv(.c) void {
    if (!abi.enter(0x080779F0)) return;
    unpackChannelHeaderNative(rt.r[0]);
    abi.retLr();
}

pub fn unpackChannelSliceNative(track_ptr: u32) void {
    var ch = mem.readU32(track_ptr +% 0x20);
    while (ch != 0) {
        const st = mem.readU8(ch);
        if ((st & 0xC7) != 0) mem.writeU8(ch, st | 0x40);
        unpackChannelHeaderNative(ch);
        ch = mem.readU32(ch +% 0x34);
    }
    mem.writeU8(track_ptr, 0);
}

pub fn unpackChannelSliceAbi() callconv(.c) void {
    if (!abi.enter(0x08077A10)) return;
    unpackChannelSliceNative(rt.r[1]);
    abi.retLr();
}

pub fn writeUnpackFieldResetAbi() callconv(.c) void {
    if (!abi.enter(0x08077BC0)) return;
    rt.r[12] = rt.r[14];
    if (!abi.call(unpackChannelStepReturnAbi, 0x08077BC7)) return;
    const v: u8 = @truncate(rt.r[3]);
    if (mem.readU8(rt.r[1] +% 0x18) != v) {
        mem.writeU8(rt.r[1] +% 0x18, v);
        mem.writeU8(rt.r[1], mem.readU8(rt.r[1]) | 0xF);
    }
    dispatch.awre_cpu_bx(rt.r[12]);
}

pub fn unpackTileSliceNative(slot: i32) void {
    const state = mem.readU32(mem.readU32(0x080770E4));
    const sub = mem.readU32(state +% 0x58 +% @as(u32, @bitCast(slot << 2)));
    const wrap = mem.readU8(sub +% 0x47);
    const sel = mem.readU8(sub +% 0x48);
    if (wrap == 1 or sel != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(sub +% 0x28)) + 9);
        rt.r[1] = @bitCast(@as(i32, mem.readI16(sub +% 0x2A)) - 0x10);
        callAbi(ui.credits.uiDlgCreditsGalleryStep85Abi, 0x080770B3);
    }
    if (wrap == 1 or @as(i32, sel) < @as(i32, mem.readU8(sub +% 0x4B)) - 1) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(sub +% 0x28)) + 9);
        rt.r[1] = @bitCast(@as(i32, mem.readI16(sub +% 0x2A)) + 0x1F);
        callAbi(ui.credits.uiDlgCreditsGalleryStep86Abi, 0x080770DF);
    }
}

pub fn unpackTileSliceAbi() callconv(.c) void {
    if (!abi.enter(0x08077080)) return;
    unpackTileSliceNative(@bitCast(rt.r[0]));
    abi.retLr();
}

pub fn unpackTileBlockNative() void {
    const state_ptr_addr = mem.readU32(0x08077114);
    const key_ptr_addr = mem.readU32(0x08077118);
    var slot: i32 = mem.readI8(mem.readU32(state_ptr_addr) +% 0x37);

    const key_state0 = mem.readU32(key_ptr_addr);
    const rep0 = mem.readU16(key_state0 +% 2);
    const held0 = mem.readU16(key_state0 +% 4);
    if ((rep0 & 0x20) != 0) {
        if (slot != 0) slot -= 1 else if (rep0 == held0) slot = 6;
    }

    const key_state1 = mem.readU32(key_ptr_addr);
    const rep1 = mem.readU16(key_state1 +% 2);
    const held1 = mem.readU16(key_state1 +% 4);
    if ((rep1 & 0x10) != 0) {
        if (slot != 6) slot += 1 else if (rep1 == held1) slot = 0;
    }

    const state = mem.readU32(state_ptr_addr);
    if (slot != mem.readI8(state +% 0x37)) {
        mem.writeU16(state +% 0x2A, 0);
        const saved_lr = rt.r[14];
        _ = sound.playSfxCall(0x64, 0x08077155);
        rt.r[14] = saved_lr;
    }
    mem.writeU8(mem.readU32(state_ptr_addr) +% 0x37, @truncate(@as(u32, @bitCast(slot))));
}

pub fn unpackTileBlockAbi() callconv(.c) void {
    if (!abi.enter(0x080770E8)) return;
    unpackTileBlockNative();
    abi.retLr();
}

pub fn unpackTileHeaderNative() void {
    const state = mem.readU32(mem.readU32(0x08077258));
    for (0..7) |i| {
        const sub = mem.readU32(state +% 0x58 +% (@as(u32, @intCast(i)) << 2));
        mem.writeU8(sub +% 0x46, 0);
    }
    const slot: i32 = mem.readI8(state +% 0x37);
    const sel_sub = mem.readU32(state +% 0x58 +% @as(u32, @bitCast(slot << 2)));
    mem.writeU8(sel_sub +% 0x46, 1);
}

pub fn unpackTileHeaderAbi() callconv(.c) void {
    if (!abi.enter(0x08077218)) return;
    unpackTileHeaderNative();
    abi.retLr();
}

pub fn unpackCompressedChunkAbi() callconv(.c) void {
    if (!abi.enter(0x080775C2)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[1] = rt.r[8];
    rt.r[2] = rt.r[9];
    rt.r[3] = rt.r[10];
    rt.r[4] = rt.r[11];
    abi.pushRegs(&.{ 0, 1, 2, 3, 4 });
    rt.r[13] -%= 0x18;

    const sound_info = rt.r[0];
    var pcm_samples = mem.readU8(sound_info +% 0xC);
    if (pcm_samples != 0) {
        var vcount = mem.readU8(mem.readU32(0x08077628));
        if (vcount < 0xA0) vcount +%= 0xE4;
        pcm_samples +%= vcount;
    }
    mem.writeU32(rt.r[13] +% 0x14, pcm_samples);

    if (mem.readU32(sound_info +% 0x20) != 0) {
        rt.r[0] = mem.readU32(sound_info +% 0x24);
        _ = abi.call(zeroUnpackCursorAbi, 0x080775F1);
    }
    const cur_info = mem.readU32(rt.r[13] +% 0x18);
    rt.r[3] = mem.readU32(cur_info +% 0x28);
    _ = abi.call(zeroUnpackCursorAbi, 0x080775F9);

    const info = mem.readU32(rt.r[13] +% 0x18);
    const pcm_dma_len = mem.readU32(info +% 0x10);
    rt.r[8] = pcm_dma_len;
    var dma_dst = mem.readU32(0x0807762C) +% info;
    const ch_idx = mem.readU8(info +% 0x4);
    if (ch_idx > 1) {
        const rem = mem.readU8(info +% 0xB) -% (ch_idx -% 1);
        dma_dst +%= pcm_dma_len *% rem;
    }
    mem.writeU32(rt.r[13] +% 0x8, dma_dst);
    rt.r[5] = dma_dst;
    rt.r[6] = mem.readU32(0x08077630);
    rt.r[3] = mem.readU32(0x08077624);
    dispatch.awre_cpu_bx(rt.r[3]);
}

pub fn unpackChannelFinishAbi() callconv(.c) void {
    if (!abi.enter(0x08077AD0)) return;
    const cur = mem.readU32(rt.r[1] +% 0x40);
    if (mem.readU8(cur) == 0) {
        mem.writeU32(rt.r[1] +% 0x40, cur +% 1);
    } else {
        const cnt = mem.readU8(rt.r[1] +% 3) +% 1;
        mem.writeU8(rt.r[1] +% 3, cnt);
        callAbi(unpackChannelStepReturnAbi, 0x08077AED);
        if (cnt >= @as(u8, @truncate(rt.r[3]))) {
            mem.writeU8(rt.r[1] +% 3, 0);
            mem.writeU32(rt.r[1] +% 0x40, cur +% 5);
            abi.retLr();
            return;
        }
    }
    const p = mem.readU32(rt.r[1] +% 0x40);
    const hi: u32 = ((@as(u32, mem.readU8(p +% 3)) << 24) |
        (@as(u32, mem.readU8(p +% 2)) << 16) |
        (@as(u32, mem.readU8(p +% 1)) << 8));
    rt.r[2] = p;
    callAbi(decodeChannelOffsetAbi, 0x08077A99);
    mem.writeU32(rt.r[1] +% 0x40, hi | rt.r[3]);
    abi.retLr();
}

pub fn zeroUnpackCursorAbi() callconv(.c) void { abi.bxRegLegacy(0x080779D2, 3); }

pub fn clearUnpackBufferAbi() callconv(.c) void {
    if (!abi.enter(0x080775A0)) return;
    abi.fetches(4);
    rt.r[2] = 0x080775A4;
    dispatch.awre_cpu_bx(0x080775A4);
}

pub fn writeUnpackField1DAbi() callconv(.c) void { writeUnpackFieldByte(0x08077B00, 0x08077B07, 0x1D); }

pub fn writeUnpackField1BAbi() callconv(.c) void { writeUnpackFieldByte(0x08077BB4, 0x08077BBB, 0x1B); }

pub fn writeUnpackFlags0AAbi() callconv(.c) void { writeUnpackFlagsByte(0x08077B20, 0x08077B27, false, 0xA, 0xC); }

pub fn writeUnpackFlags12AltAbi() callconv(.c) void { writeUnpackFlagsByte(0x08077B64, 0x08077B6B, false, 0x12, 0x3); }

pub fn writeUnpackFlags0FAbi() callconv(.c) void { writeUnpackFlagsByte(0x08077BA0, 0x08077BA7, false, 0xF, 0xC); }

pub fn writeUnpackFlags14Abi() callconv(.c) void { writeUnpackFlagsByte(0x08077B78, 0x08077B7F, true, 0x14, 0x3); }

pub fn writeUnpackFlags0EAbi() callconv(.c) void { writeUnpackFlagsByte(0x08077B8C, 0x08077B93, true, 0xE, 0xC); }

pub fn writeUnpackFlags0CAbi() callconv(.c) void { writeUnpackFlagsByte(0x08077BD8, 0x08077BDF, true, 0xC, 0xC); }

pub fn writeUnpackFieldStepAbi() callconv(.c) void {
    if (!abi.enter(0x08077B0C)) return;
    abi.fetches(5);
    rt.r[12] = rt.r[14];
    if (!abi.call(unpackChannelStepReturnAbi, 0x08077B13)) return;
    abi.fetches(9);
    const val = rt.r[3] << 1;
    abi.write16(rt.r[0] +% 0x1C, @truncate(val));
    rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
    var prod = val *% rt.r[2];
    rt.updateNz(prod);
    prod >>= 8;
    abi.setRegNz(&rt.r[3], prod);
    abi.write16(rt.r[0] +% 0x20, @truncate(prod));
    dispatch.awre_cpu_bx(rt.r[12]);
}

pub fn readUnpackChannelByteAbi() callconv(.c) void {
    if (!abi.enter(0x08077A40)) return;
    abi.fetches(5);
    rt.r[12] = rt.r[14];
    abi.setRegNz(&rt.r[1], 0x24);
    rt.r[2] = abi.read32(0x08077A70);
    while (true) {
        abi.fetches(5);
        rt.r[3] = abi.read32(rt.r[2]);
        if (!abi.call(decodeChannelOffsetBodyAbi, 0x08077A4D)) return;
        abi.fetches(6);
        abi.write32(rt.r[0], rt.r[3]);
        rt.r[0] +%= 4;
        rt.cpuAdd(&rt.r[2], rt.r[2], 4, true);
        rt.cpuSub(&rt.r[1], rt.r[1], 1, true);
        if (!(!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) break;
    }
    abi.fetches(3);
    dispatch.awre_cpu_bx(rt.r[12]);
}

pub fn decodeChannelOffsetBodyAbi() callconv(.c) void {
    if (!abi.enter(0x08077A5A)) return;
    abi.fetches(5);
    abi.pushRegs(&.{0});
    abi.setRegNz(&rt.r[0], rt.r[2] >> 25);
    if (rt.CPU_Z) {
        abi.fetches(5);
        rt.r[0] = abi.read32(0x08077A70);
        rt.cpuSub(null, rt.r[2], rt.r[0], true);
        if (!rt.CPU_C) {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0);
        } else {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 14);
            if (!rt.CPU_Z) {
                abi.fetches(3);
                abi.setRegNz(&rt.r[3], 0);
            }
        }
    }
    abi.fetches(4);
    rt.r[0] = abi.popReg();
    rt.recompReturn(rt.r[14]);
}

pub fn writeUnpackFlags12Abi() callconv(.c) void {
    if (!abi.enter(0x08077B34)) return;
    abi.fetches(15);
    rt.r[12] = rt.r[14];
    var cur = abi.read32(rt.r[1] +% 0x40);
    const idx: u32 = abi.read8(cur);
    rt.cpuAdd(&cur, cur, 1, true);
    abi.write32(rt.r[1] +% 0x40, cur);
    var off = (idx << 1) +% idx;
    rt.updateNz(idx << 1);
    off <<= 2;
    const base = abi.read32(rt.r[0] +% 0x30);
    rt.cpuAdd(&rt.r[2], off, base, true);

    inline for (.{
        .{ 0x0, 0x24, @as(u32, 0x08077B4F) },
        .{ 0x4, 0x28, @as(u32, 0x08077B57) },
        .{ 0x8, 0x2C, @as(u32, 0x08077B5F) },
    }) |step| {
        rt.r[3] = abi.read32(rt.r[2] +% step[0]);
        if (!abi.call(decodeChannelOffsetBodyAbi, step[2])) return;
        abi.fetches(if (step[0] == 0x8) @as(u32, 4) else 6);
        abi.write32(rt.r[1] +% step[1], rt.r[3]);
    }
    dispatch.awre_cpu_bx(rt.r[12]);
}

fn writeUnpackFieldByte(addr: u32, lr: u32, comptime field_off: u32) void {
    if (!abi.enter(addr)) return;
    abi.fetches(5);
    rt.r[12] = rt.r[14];
    if (!abi.call(unpackChannelStepReturnAbi, lr)) return;
    abi.fetches(4);
    abi.write8(rt.r[1] +% field_off, @truncate(rt.r[3]));
    dispatch.awre_cpu_bx(rt.r[12]);
}

fn writeUnpackFlagsByte(
    addr: u32,
    lr: u32,
    comptime sub40: bool,
    comptime field_off: u32,
    comptime flag_mask: u32,
) void {
    if (!abi.enter(addr)) return;
    abi.fetches(5);
    rt.r[12] = rt.r[14];
    if (!abi.call(unpackChannelStepReturnAbi, lr)) return;
    abi.fetches(if (sub40) @as(u32, 9) else 8);
    if (sub40) rt.cpuSub(&rt.r[3], rt.r[3], 0x40, true);
    abi.write8(rt.r[1] +% field_off, @truncate(rt.r[3]));
    const cur = abi.read8(rt.r[1]);
    abi.setRegNz(&rt.r[2], flag_mask);
    abi.setRegNz(&rt.r[3], cur | flag_mask);
    abi.write8(rt.r[1], @truncate(rt.r[3]));
    dispatch.awre_cpu_bx(rt.r[12]);
}

