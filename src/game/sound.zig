//! Lifted m4a (MusicPlayer2000) track parameter handlers and audio driver entry wrappers.

const std = @import("std");
const rt = @import("runtime");
const save_flash = @import("save_flash.zig");
const dispatch = @import("dispatch.zig");
const math = @import("math.zig");
const clusters = @import("clusters.zig");
const bios = @import("bios.zig");
const lz77 = @import("lz77.zig");
const abi = @import("abi.zig");
const campaign = @import("campaign.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const mem = @import("mem.zig");
const proc = @import("proc.zig");
const sprite_anim = @import("sprite_anim.zig");
const types = @import("types.zig");

/// Byte offset of the current bytecode sequence cursor inside `MusicPlayerTrack`.
pub const track_cmd_cursor_off: u32 = hal.audio.track_cmd_cursor_off;

pub const TrackOffset = hal.audio.TrackOffset;

/// Advance `track + 0x40` command pointer by 1 byte, storing the byte at `track + field_off`.
pub inline fn advanceTrackByte(track_addr: u32, comptime field_off: u32) u32 {
    return hal.audio.stepTrackByte(track_addr, field_off).next_ptr;
}

fn readTrackCmdHandler(comptime field_off: u32, comptime fetches_n: u32, comptime r2_is_ptr: bool) void {
    abi.fetches(fetches_n);
    const step = hal.audio.stepTrackByte(rt.r[1], field_off);
    rt.r[2] = if (r2_is_ptr) step.field_addr else step.val;
    abi.setRegNz(&rt.r[0], step.next_ptr);
    abi.retLr();
}

pub fn m4aCmdSetVarAbi() callconv(.c) void {
    if (!abi.enter(0x08079610)) return;
    readTrackCmdHandler(TrackOffset.param_2c, 11, false);
}

pub fn m4aCmdAddVarAbi() callconv(.c) void {
    if (!abi.enter(0x08079624)) return;
    readTrackCmdHandler(TrackOffset.param_2d, 11, true);
}

pub fn m4aCmdSubVarAbi() callconv(.c) void {
    if (!abi.enter(0x08079638)) return;
    readTrackCmdHandler(TrackOffset.param_2e, 11, true);
}

pub fn m4aCmdMemAccEqAbi() callconv(.c) void {
    if (!abi.enter(0x0807964C)) return;
    readTrackCmdHandler(TrackOffset.param_2f, 11, true);
}

pub fn m4aCmdMemAccNeAbi() callconv(.c) void {
    if (!abi.enter(0x08079660)) return;
    readTrackCmdHandler(TrackOffset.mod_type, 8, false);
}

pub fn m4aCmdMemAccGtAbi() callconv(.c) void {
    if (!abi.enter(0x0807966C)) return;
    readTrackCmdHandler(TrackOffset.mod_depth, 8, false);
}

pub fn m4aCmdMemAccGeAbi() callconv(.c) void {
    if (!abi.enter(0x08079678)) return;
    readTrackCmdHandler(TrackOffset.mod_speed, 11, true);
}

pub fn m4aCmdMemAccLtAbi() callconv(.c) void {
    if (!abi.enter(0x0807968C)) return;
    readTrackCmdHandler(TrackOffset.mod_delay, 11, true);
}

/// m4a VSync sound DMA wrapper (`0x0803D79C` -> `0x08077C04`).
pub fn m4aVSyncWrapperAbi() callconv(.c) void {
    if (!abi.enter(0x0803D79C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(m4aSoundVSyncAbi, 0x0803D7A3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// m4a per-frame main mixer wrapper (`0x0803D7AC` -> `0x080782E4`).
pub fn m4aMainWrapperAbi() callconv(.c) void {
    if (!abi.enter(0x0803D7AC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(forwardAudioInitAbi, 0x0803D7B3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// m4a no-op stub (`0x0803D710`).
pub fn m4aNoopAbi() callconv(.c) void {
    if (!abi.enter(0x0803D710)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Write audio status halfword at `0x0300_00E8` (`0x0803D714`).
pub fn writeAudioStatus00E8Abi() callconv(.c) void {
    if (!abi.enter(0x0803D714)) return;
    abi.fetches(5);
    const dst = abi.read32(0x0803D71C);
    abi.write16(dst, @truncate(rt.r[0]));
    rt.r[1] = dst;
    abi.retLr();
}

/// Write audio status halfword at `0x0300_00EA` (`0x0803D720`).
pub fn writeAudioStatus00EAAbi() callconv(.c) void {
    if (!abi.enter(0x0803D720)) return;
    abi.fetches(5);
    const dst = abi.read32(0x0803D728);
    abi.write16(dst, @truncate(rt.r[0]));
    rt.r[1] = dst;
    abi.retLr();
}

/// Reset audio slot halfword `[0x0300_00E6] = 0xFFFF` (`0x0803D954`).
pub fn resetAudioSlotFlagAbi() callconv(.c) void {
    if (!abi.enter(0x0803D954)) return;
    abi.fetches(7);
    const dst = abi.read32(0x0803D960);
    const fill = abi.read32(0x0803D964);
    abi.write16(dst, @truncate(fill));
    rt.r[1] = dst;
    rt.r[2] = fill;
    abi.setRegNz(&rt.r[0], fill);
    abi.retLr();
}

/// Zero 64 bytes (`4 x 16`) at `[r0]` (`0x080779D8`).
pub fn zero64BytesAbi() callconv(.c) void {
    if (!abi.enter(0x080779D8)) return;
    abi.fetches(13);
    const saved_r4 = rt.r[4];
    var dst = rt.r[0];
    var i: u32 = 0;
    while (i < 16) : (i += 1) {
        abi.write32(dst, 0);
        dst +%= 4;
    }
    rt.r[0] = dst;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0;
    rt.r[4] = saved_r4;
    rt.updateNz(0);
    abi.retLr();
}

/// m4a `ply_tune` / track 32-bit LE command fetch into `track + 0x28`, stepping cursor `+0x40` by 4 (`0x080795B4`).
pub fn m4aPlyTuneFetch32Abi() callconv(.c) void {
    if (!abi.enter(0x080795B4)) return;
    abi.fetches(29);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const track = rt.r[1];
    const cmd = abi.read32(track +% track_cmd_cursor_off);
    const fetched = hal.audio.readLe32(cmd);
    abi.write32(track +% 0x28, fetched.word);
    const next_cmd = cmd +% 4;
    abi.write32(track +% track_cmd_cursor_off, next_cmd);

    rt.r[2] = next_cmd;
    rt.r[3] = fetched.b3_shifted;
    rt.updateNz(fetched.word);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn callSoundCue(comptime target: fn () callconv(.c) void, comptime id: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], id);
    if (!abi.call(target, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play sound effect `0x68` via `0x0803D880` (`0x08038028`).
pub fn playSfx68Abi() callconv(.c) void {
    if (!abi.enter(0x08038028)) return;
    callSoundCue(playSignedSfxAbi, 0x68, 0x08038031);
}

/// Play music track `0xD7` via `0x0803D8C8` (`0x08038034`).
pub fn playBgmD7Abi() callconv(.c) void {
    if (!abi.enter(0x08038034)) return;
    callSoundCue(switchBgmAndSyncVolume, 0xD7, 0x0803803D);
}

/// Play music track `0xDC` via `0x0803D8C8` (`0x08038040`).
pub fn playBgmDCAbi() callconv(.c) void {
    if (!abi.enter(0x08038040)) return;
    callSoundCue(switchBgmAndSyncVolume, 0xDC, 0x08038049);
}

/// Play music track `0xDD` via `0x0803D8C8` (`0x0803804C`).
pub fn playBgmDDAbi() callconv(.c) void {
    if (!abi.enter(0x0803804C)) return;
    callSoundCue(switchBgmAndSyncVolume, 0xDD, 0x08038055);
}

/// Play music track `0xDE` via `0x0803D8C8` (`0x08038058`).
pub fn playBgmDEAbi() callconv(.c) void {
    if (!abi.enter(0x08038058)) return;
    callSoundCue(switchBgmAndSyncVolume, 0xDE, 0x08038061);
}

/// Fade out audio volume using rate `0xFE` via `0x080796F0` (`0x080386D8`).
pub fn fadeOutAudioFEAbi() callconv(.c) void {
    if (!abi.enter(0x080386D8)) return;
    callSoundCue(bios.softResetToRomAbi, 0xFE, 0x080386E1);
}

fn callSoundVoid(comptime target: fn () callconv(.c) void, comptime ret_addr: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(target, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Stop/end m4a driver helper proc `0x0803D70C` (`0x0803D700`).
pub fn stopM4aHelperProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803D700)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803D70C);
    if (!proc.killProcByCallbackCall(0x0803D709)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play song table entry `*(0x0803D774 + r0 * 4)` via `0x080787CC` (`0x0803D760`).
pub fn playSongTableEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0803D760)) return;
    abi.fetches(9);
    abi.pushLr();
    const tbl = abi.read32(0x0803D774);
    rt.r[0] = abi.read32(tbl +% (rt.r[0] << 2));
    if (!abi.call(m4aSongNumStartOrChangeAbi, 0x0803D76F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play/configure song header `r0 << 8` via `0x080787CC` (`0x0803D778`).
pub fn playSongHeaderShiftedAbi() callconv(.c) void {
    if (!abi.enter(0x0803D778)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] <<= 8;
    if (!abi.call(m4aSongNumStartOrChangeAbi, 0x0803D781)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Trigger `m4aSongNumStop` helper `0x08078934` (`0x0803D784`).
pub fn triggerSongStopAbi() callconv(.c) void {
    if (!abi.enter(0x0803D784)) return;
    callSoundVoid(m4aSongNumStopAbi, 0x0803D78B);
}

/// Update m4a sound driver frame `0x080788B8` (`0x0803D790`).
pub fn updateM4aFrameAbi() callconv(.c) void {
    if (!abi.enter(0x0803D790)) return;
    callSoundVoid(m4aSoundMainLoopAbi, 0x0803D797);
}

/// Per-frame audio engine hook (currently no-op on this path) (`0x0803D7A8`).
pub fn audioFrameNoopAbi() callconv(.c) void {
    if (!abi.enter(0x0803D7A8)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Trigger BGM track `u16(r0)` or defer to `pending_bgm_id` when BGM is paused (`0x0803D890`).
pub fn triggerOrDeferBgmAbi() callconv(.c) void {
    if (!abi.enter(0x0803D890)) return;
    abi.fetches(9);
    abi.pushLr();
    const track_id: u16 = @truncate(rt.r[0]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[1], track_id);

    const bgm_enabled = hal.audio.readBgmEnabledFlag();
    rt.r[0] = bgm_enabled;
    rt.cpuSub(null, bgm_enabled, 0, true);
    if (bgm_enabled == 0) {
        abi.fetches(8);
        hal.audio.deferPendingBgm(track_id);
        rt.r[1] = types.addr.active_bgm_id;
        rt.r[2] = hal.audio.bgm_none;
        rt.cpuAdd(&rt.r[0], hal.audio.bgm_none, 0, true);
    } else {
        abi.fetches(6);
        const signed_id: i16 = @bitCast(track_id);
        abi.setRegNz(&rt.r[0], @bitCast(@as(i32, signed_id)));
        if (!abi.call(switchBgmAndSyncVolume, 0x0803D8A7)) return;
        abi.fetches(3);
    }

    abi.fetches(4);
    abi.popReturn();
}

/// Advance audio wait timer at `[r0 + 0x1E]` and clear `[r0 + 0x08]` once > 30 frames (`0x0803D93C`).
pub fn stepAudioWaitTimerAbi() callconv(.c) void {
    if (!abi.enter(0x0803D93C)) return;
    abi.fetches(10);
    const slot = rt.r[0];
    rt.cpuAdd(&rt.r[2], slot, 0, true);
    const prev: u16 = abi.read16(slot +% 0x1E);
    rt.cpuAdd(&rt.r[1], prev, 1, true);
    abi.write16(slot +% 0x1E, @truncate(rt.r[1]));
    const prev_s16: i16 = @bitCast(prev);
    abi.setRegNz(&rt.r[0], @bitCast(@as(i32, prev_s16)));
    rt.cpuSub(null, rt.r[0], 0x1E, true);
    if (prev_s16 > 0x1E) {
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 0);
        abi.write32(slot +% 0x8, 0);
    }
    abi.fetches(3);
    abi.retLr();
}

/// Typed cross-module bridge calling `playSignedSfxAbi(sfx_id)` with exact ABI registers.
pub inline fn playSfxCall(sfx_id: u32, comptime ret_addr: u32) bool {
    abi.setRegNz(&rt.r[0], sfx_id);
    return abi.call(playSignedSfxAbi, ret_addr);
}

/// Play signed sound effect `i16(r0)` via `0x0803D830` (`0x0803D880`).
pub fn playSignedSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0803D880)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    if (!abi.call(playBgmOrSpawnWait, 0x0803D88B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set audio config word `0x0803D938` into `[0x0803D934]` and init via `0x08078424` (`0x0803D920`).
pub fn setAudioConfigWordAbi() callconv(.c) void {
    if (!abi.enter(0x0803D920)) return;
    abi.fetches(9);
    abi.pushLr();
    const val = abi.read32(0x0803D938);
    rt.r[1] = abi.read32(0x0803D934);
    rt.r[2] = val;
    rt.cpuAdd(&rt.r[0], val, 0, true);
    abi.write16(rt.r[1], @truncate(rt.r[0]));
    if (!abi.call(m4aMPlayImmInitAbi, 0x0803D92F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play sound effect `0x84` (`0x080492A0`).
pub fn playSfx84Abi() callconv(.c) void {
    if (!abi.enter(0x080492A0)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0x84);
    if (!abi.call(playSignedSfxAbi, 0x080492A9)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Copy `u8([*(0x0804E51C) + 0x4C])` into `r0+0x1E` and play sound effect `0x74` (`0x0804E504`).
pub fn playSfx74WithDelayAbi() callconv(.c) void {
    if (!abi.enter(0x0804E504)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[1] = abi.read8(abi.read32(abi.read32(0x0804E51C)) +% 0x4C);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
    abi.setRegNz(&rt.r[0], 0x74);
    if (!abi.call(playSignedSfxAbi, 0x0804E517)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set audio track/channel parameter `4` on `[0x08050C6C]` via `0x08078488` (`0x08050C5C`).
pub fn setAudioTrackParam4Abi() callconv(.c) void {
    if (!abi.enter(0x08050C5C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08050C6C);
    abi.setRegNz(&rt.r[1], 4);
    if (!abi.call(forwardChannelCountAbi, 0x08050C67)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play sound effect `0xCC` (`0x08051868`).
pub fn playSfxCCAbi() callconv(.c) void {
    if (!abi.enter(0x08051868)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0xCC);
    if (!abi.call(playSignedSfxAbi, 0x08051871)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Forward audio init to `0x080775B0` (`0x080782E4`).
pub fn forwardAudioInitAbi() callconv(.c) void {
    if (!abi.enter(0x080782E4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(lz77.initAudioDmaBufferAbi, 0x080782EB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Look up music track entry `u16(r0)` (`8`-byte header + `12`-byte player slot) and play via `0x080789E8` (`0x080782F0`).
pub fn playTrackEntryAbi() callconv(.c) void {
    if (!abi.enter(0x080782F0)) return;
    abi.fetches(18);
    abi.pushLr();
    const tbl = abi.read32(0x08078314);
    const entry = (rt.r[0] << 16 >> 13) +% abi.read32(0x08078318);
    const player_idx: u32 = abi.read16(entry +% 4);
    const slot_off = ((player_idx << 1) +% player_idx) << 2;
    const player_ptr = abi.read32(slot_off +% tbl);
    rt.r[3] = player_idx;
    rt.r[2] = player_ptr;
    rt.r[1] = abi.read32(entry);
    rt.r[0] = player_ptr;
    if (!abi.call(m4aMPlayTrackStepAbi, 0x08078311)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Forward audio reset/stop to `0x0807821C` (`0x08078450`).
pub fn forwardAudioResetAbi() callconv(.c) void {
    if (!abi.enter(0x08078450)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(m4aMPlayStopAbi, 0x08078457)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Forward masked channel count `u16(r1)` to `0x08078238` (`0x08078488`).
pub fn forwardChannelCountAbi() callconv(.c) void {
    if (!abi.enter(0x08078488)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[1] &= 0xFFFF;
    if (!abi.call(m4aMPlayOpenAbi, 0x08078493)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch audio helper `[0x08078618]` via `0x0807B450` (`0x08078608`).
pub fn dispatchAudioHelper1Abi() callconv(.c) void {
    if (!abi.enter(0x08078608)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[1] = abi.read32(abi.read32(0x08078618));
    if (!abi.call(math.callViaR1, 0x08078613)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch audio helper `[0x0807862C]` via `0x0807B450` (`0x0807861C`).
pub fn dispatchAudioHelper2Abi() callconv(.c) void {
    if (!abi.enter(0x0807861C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[1] = abi.read32(abi.read32(0x0807862C));
    if (!abi.call(math.callViaR1, 0x08078627)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Fetch extended MML track command byte from `r1+0x40` and dispatch table `0x0807959C` via `0x0807B454` (`0x08079580`).
pub fn dispatchMmlExtCmdAbi() callconv(.c) void {
    if (!abi.enter(0x08079580)) return;
    abi.fetches(13);
    abi.pushLr();
    const cur = abi.read32(rt.r[1] +% 0x40);
    const op: u32 = abi.read8(cur);
    rt.r[2] = cur +% 1;
    abi.write32(rt.r[1] +% 0x40, rt.r[2]);
    const slot = (op << 2) +% abi.read32(0x0807959C);
    rt.r[3] = slot;
    rt.r[2] = abi.read32(slot);
    if (!abi.call(math.callViaR2, 0x08079597)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Invoke DMA/PCM callback `[0x080795B0]` via `0x0807B454` (`0x080795A0`).
pub fn invokeDmaPcmCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x080795A0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[2] = abi.read32(abi.read32(0x080795B0));
    if (!abi.call(math.callViaR2, 0x080795AB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset m4a sound driver channels (`0x0803D714`, `0x0803D720`, `0x08078258`) and sound flags `[0x0803D754]`/`[0x0803D75C]` (`0x0803D72C`).
pub fn resetM4aDriverChannelsAbi() callconv(.c) void {
    if (!abi.enter(0x0803D72C)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    abi.setRegNz(&rt.r[4], @as(u32, 0x80) << 1);
    rt.r[0] = rt.r[4];
    if (!abi.call(writeAudioStatus00E8Abi, 0x0803D739)) return;

    abi.fetches(5);
    rt.r[0] = rt.r[4];
    if (!abi.call(writeAudioStatus00EAAbi, 0x0803D73F)) return;

    abi.fetches(4);
    if (!abi.call(m4aMPlayStartAbi, 0x0803D743)) return;

    abi.fetches(11);
    const val: u16 = @truncate(abi.read32(0x0803D758));
    abi.write16(abi.read32(0x0803D754), val);
    abi.write16(abi.read32(0x0803D75C), val);
    rt.r[1] = abi.read32(0x0803D758);
    rt.r[2] = rt.r[1];
    rt.r[0] = abi.read32(0x0803D75C);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Start music player `[0x0803D980]` (`0x08078488(..., 2)`) and spawn War Room proc `[0x0803D984]` (`0x0803D968`).
pub fn startWarRoomMusicProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803D968)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803D980);
    abi.setRegNz(&rt.r[1], 2);
    if (!abi.call(forwardChannelCountAbi, 0x0803D973)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0803D984);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x0803D97B)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Upload audio/menu palette (`0x08011330`), spawn fade overlay `0x080123A8`, and tag byte `+0x3A = 9` (`0x0803DAA0`).
pub fn uploadAudioMenuPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x0803DAA0)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 8;
    rt.r[0] = abi.read32(0x0803DAD4);
    abi.setRegNz(&rt.r[1], @as(u32, 0x80) << 1);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0803DAB1)) return;

    abi.fetches(13);
    abi.write32(rt.r[13], @as(u32, 0x80) << 8);
    abi.write32(rt.r[13] +% 4, 0);
    abi.setRegNz(&rt.r[0], 6);
    abi.setRegNz(&rt.r[1], 2);
    rt.r[2] = abi.read32(0x0803DAD8);
    rt.r[3] = abi.read32(0x0803DADC);
    if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x0803DAC7)) return;

    abi.fetches(8);
    abi.write8(rt.r[0] +% 0x3A, 9);
    rt.r[0] +%= 0x3A;
    abi.setRegNz(&rt.r[1], 9);
    rt.r[13] +%= 8;
    abi.popReturn();
}

/// Query selected slot `0x08015E3C(read8([0x0803DAF8]+1))` and configure sound/preview table `0x0803FB84` (`0x0803DAE0`).
pub fn configureSoundPreviewSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0803DAE0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x0803DAF8) +% 1);
    if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803DAEB)) return;

    abi.fetches(7);
    const val: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], val);
    rt.r[1] = abi.read32(0x0803DAFC);
    if (!abi.call(campaign.world_map.campaignSaveAudioCueAndProcAbi, 0x0803DAF5)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Reset state `[0x0804E674]` (`+0x2A = 0x80`, `+0x31 = 0`), spawn proc `[0x0804E678]`, and play SFX `0x74` (`0x0804E650`).
pub fn resetStateAndPlaySfx74Abi() callconv(.c) void {
    if (!abi.enter(0x0804E650)) return;
    abi.fetches(14);
    abi.pushLr();
    const st = abi.read32(abi.read32(0x0804E674));
    abi.write16(st +% 0x2A, 0x80);
    abi.write8(st +% 0x31, 0);
    rt.r[0] = abi.read32(0x0804E678);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x0804E669)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0x74);
    if (!abi.call(playSignedSfxAbi, 0x0804E66F)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Play SFX `0xDA` via `0x0803D8C8` and spawn proc `[0x08051CA4]` via `0x0801320C` (`0x08051C90`).
pub fn playSfxDAAndSpawnProcAbi() callconv(.c) void {
    if (!abi.enter(0x08051C90)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0xDA);
    if (!abi.call(switchBgmAndSyncVolume, 0x08051C99)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08051CA4);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08051CA1)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Commit display regs `0x080104B0`, configure blend `[0x080521E0..0x080521E8]`, and play SFX `0xCF` (`0x080521A4`).
pub fn commitDisplayAndPlaySfxCFAbi() callconv(.c) void {
    if (!abi.enter(0x080521A4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x080521AB)) return;

    abi.fetches(26);
    const ctrl = abi.read32(0x080521E0);
    abi.write8(ctrl, (abi.read8(ctrl) & 0x3F) | 0x42);
    abi.write8(ctrl +% 1, abi.read8(ctrl +% 1) | 0x18);
    abi.write16(abi.read32(0x080521E4), 0xA);
    abi.write16(abi.read32(0x080521E8), 8);
    abi.setRegNz(&rt.r[0], 0xCF);
    if (!abi.call(switchBgmAndSyncVolume, 0x080521DB)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch 7 BGM/SFX track slot updates via `0x080791DC` from pool `[0x0803D80C..0x0803D82C]` (`0x0803D7B8`).
pub fn dispatchSevenTrackUpdatesAbi() callconv(.c) void {
    if (!abi.enter(0x0803D7B8)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const player_ptr = abi.read32(0x0803D810);
    const param_ptr = abi.read32(0x0803D814);
    rt.r[5] = player_ptr;
    rt.r[4] = param_ptr;

    const entries = [_]struct { pool: u32, ret: u32 }{
        .{ .pool = 0x0803D80C, .ret = 0x0803D7C9 },
        .{ .pool = 0x0803D818, .ret = 0x0803D7D3 },
        .{ .pool = 0x0803D81C, .ret = 0x0803D7DD },
        .{ .pool = 0x0803D820, .ret = 0x0803D7E7 },
        .{ .pool = 0x0803D824, .ret = 0x0803D7F1 },
        .{ .pool = 0x0803D828, .ret = 0x0803D7FB },
        .{ .pool = 0x0803D82C, .ret = 0x0803D805 },
    };
    inline for (entries, 0..) |e, i| {
        if (i != 0) abi.fetches(7);
        rt.r[0] = abi.read32(e.pool);
        rt.r[2] = abi.read16(param_ptr);
        rt.r[1] = player_ptr;
        if (!abi.call(m4aPlyTrackUpdateAbi, e.ret)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Dispatch dual sound setup handles from ROM pools (`0x08052200`).
pub fn dispatchDualSoundSetupAbi() callconv(.c) void {
    if (!abi.enter(0x08052200)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08052214);
    if (!proc.killProcByCallbackCall(0x08052209)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08052218);
    if (!proc.killProcByCallbackCall(0x0805220F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Decode big-endian 24-bit channel offset and merge status from `0x08077A58` (`0x08077A80`).
pub fn decode24BitChannelOffsetAbi() callconv(.c) void {
    if (!abi.enter(0x08077A80)) return;
    abi.fetches(3);
    abi.pushLr();
    abi.fetches(13);
    const ptr = abi.read32(rt.r[1] +% 0x40);
    rt.r[2] = ptr;
    var val: u32 = abi.read8(ptr +% 3);
    val <<= 8;
    const b2: u32 = abi.read8(ptr +% 2);
    val |= b2;
    val <<= 8;
    const b1: u32 = abi.read8(ptr +% 1);
    val |= b1;
    val <<= 8;
    rt.r[3] = b1;
    rt.r[0] = val;
    rt.updateNz(rt.r[0]);
    if (!abi.call(lz77.decodeChannelOffsetAbi, 0x08077A99)) return;
    abi.fetches(6);
    rt.r[0] |= rt.r[3];
    rt.updateNz(rt.r[0]);
    abi.write32(rt.r[1] +% 0x40, rt.r[0]);
    abi.popReturn();
}

test "MusicPlayerTrack offsets stay distinct and ordered" {
    try std.testing.expect(TrackOffset.mod_type < TrackOffset.mod_depth);
    try std.testing.expect(TrackOffset.mod_depth < TrackOffset.mod_speed);
    try std.testing.expect(TrackOffset.mod_speed < TrackOffset.mod_delay);
    try std.testing.expect(TrackOffset.mod_delay < TrackOffset.param_2c);
    try std.testing.expectEqual(@as(u32, 0x40), track_cmd_cursor_off);
    try std.testing.expectEqual(@as(u32, 0x0300_00E4), types.addr.pending_bgm_id);
    try std.testing.expectEqual(@as(u32, 0x0300_00E6), types.addr.active_bgm_id);
    try std.testing.expectEqual(@as(u16, 0xFFFF), types.bgm_none);
}

pub fn fadeOutBgmAndSpawnProcNative() void {
    const active_addr = mem.readU32(0x0803D9A8);
    if (mem.readU16(active_addr) != 0) return;
    const saved_lr = rt.r[14];
    rt.r[0] = mem.readU32(0x0803D9AC);
    rt.r[1] = 2;
    _ = abi.call(forwardChannelCountAbi, 0x0803D99B);
    rt.r[0] = mem.readU32(0x0803D9B0);
    rt.r[1] = 0;
    _ = proc.spawnProcCall(0x0803D9A3);
    rt.r[14] = saved_lr;
}

pub fn fadeOutBgmAndSpawnProc() callconv(.c) void {
    if (!abi.enter(0x0803D988)) return;
    fadeOutBgmAndSpawnProcNative();
    abi.retLr();
}

pub fn isBgmFadeProcActiveNative() u32 {
    const saved_lr = rt.r[14];
    rt.r[0] = mem.readU32(0x0803D9CC);
    _ = proc.allocProcSlotCall(0x0803D9BD);
    rt.r[14] = saved_lr;
    const slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    return if (slot == -1) 0 else 1;
}

pub fn isBgmFadeProcActive() callconv(.c) void {
    if (!abi.enter(0x0803D9B4)) return;
    rt.r[0] = isBgmFadeProcActiveNative();
    abi.retLr();
}

pub fn restartPendingBgmNative() void {
    const cur = mem.readI16(mem.readU32(0x0803D9F0));
    if (cur == @as(i16, @truncate(@as(i32, @bitCast(mem.readU32(0x0803D9F4)))))) return;
    switchBgmAndSyncVolumeNative(cur);
}

pub fn restartPendingBgm() callconv(.c) void {
    if (!abi.enter(0x0803D9D8)) return;
    restartPendingBgmNative();
    abi.retLr();
}

pub fn resumePendingBgmNative() void {
    const cur = mem.readI16(mem.readU32(0x0803DA10));
    if (cur == @as(i16, @truncate(@as(i32, @bitCast(mem.readU32(0x0803DA14)))))) return;
    const saved_lr = rt.r[14];
    rt.r[0] = @bitCast(@as(i32, cur));
    _ = abi.call(triggerOrDeferBgmAbi, 0x0803DA0D);
    rt.r[14] = saved_lr;
}

pub fn resumePendingBgm() callconv(.c) void {
    if (!abi.enter(0x0803D9F8)) return;
    resumePendingBgmNative();
    abi.retLr();
}

pub fn playBgmOrSpawnWaitNative(song_id: u16) void {
    const state_addr = mem.readU32(0x0803D878);
    if (mem.readU16(state_addr) == 0) return;
    const saved_lr = rt.r[14];
    if (song_id != 0) {
        rt.r[0] = song_id;
        _ = abi.call(playTrackEntryAbi, 0x0803D84B);
        rt.r[14] = saved_lr;
    }
    if (mem.readU16(state_addr) == 0x100) return;
    const proc_desc = mem.readU32(0x0803D87C);
    rt.r[0] = proc_desc;
    _ = proc.allocProcSlotCall(0x0803D85D);
    rt.r[14] = saved_lr;
    const slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (slot != -1) return;
    rt.r[0] = proc_desc;
    rt.r[1] = 0;
    _ = proc.spawnProcCall(0x0803D871);
    rt.r[14] = saved_lr;
}

pub fn playBgmOrSpawnWait() callconv(.c) void {
    if (!abi.enter(0x0803D830)) return;
    playBgmOrSpawnWaitNative(@truncate(rt.r[0]));
    abi.retLr();
}

pub fn switchBgmAndSyncVolumeNative(song_id: i16) void {
    const cur_addr = mem.readU32(0x0803D908);
    if (mem.readI16(cur_addr) == song_id) return;
    const saved_lr = rt.r[14];
    rt.r[0] = mem.readU32(0x0803D90C);
    _ = proc.killProcByCallbackCall(0x0803D8E1);
    rt.r[0] = @bitCast(@as(i32, song_id));
    _ = abi.call(playTrackEntryAbi, 0x0803D8E7);
    rt.r[14] = saved_lr;

    const u_song: u16 = @bitCast(song_id);
    mem.writeU16(mem.readU32(0x0803D910), u_song);
    mem.writeU16(cur_addr, u_song);
    const vol_addr = mem.readU32(0x0803D914);
    const vol = mem.readU16(vol_addr);
    if (vol == 0x100) return;
    rt.r[0] = mem.readU32(0x0803D918);
    rt.r[1] = mem.readU32(0x0803D91C);
    rt.r[2] = vol;
    _ = abi.call(m4aPlyTrackUpdateAbi, 0x0803D903);
    rt.r[14] = saved_lr;
}

pub fn switchBgmAndSyncVolume() callconv(.c) void {
    if (!abi.enter(0x0803D8C8)) return;
    switchBgmAndSyncVolumeNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
    abi.retLr();
}

pub fn m4aMPlayFadeOutAllAbi() callconv(.c) void {
    if (!abi.enter(0x080781B4)) return;
    abi.fetches(9);
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[12] = rt.r[0];
    abi.setRegNz(&rt.r[1], rt.r[1] << 24);
    abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
    abi.setRegNz(&rt.r[7], rt.r[2] << 24);
    rt.cpuSub(null, rt.r[6], 0xB2, true);
    clusters.clusterBattleSceneAudioStep(if (!rt.CPU_C or rt.CPU_Z) 3 else 2);
}

pub fn m4aSongNumStartNative(mode: u32) void {
    const max_chn = (mode & 0xF0000) >> 16;
    const sound_info = mem.readU32(mem.readU32(0x080787A8));
    mem.writeU8(sound_info +% 0x8, @truncate(max_chn));
    const freq_table = mem.readU32(0x080787AC);
    const pcm_samples_per_vblank: i32 = @intCast(mem.readU16(freq_table +% ((max_chn -% 1) << 1)));
    mem.writeU32(sound_info +% 0x10, @bitCast(pcm_samples_per_vblank));
    mem.writeU8(sound_info +% 0xB, @truncate(@as(u32, @bitCast(@divTrunc(@as(i32, 0x630), pcm_samples_per_vblank)))));

    const num = @as(i32, @bitCast(mem.readU32(0x080787B0) *% @as(u32, @bitCast(pcm_samples_per_vblank)) +% mem.readU32(0x080787B4)));
    const den: i32 = @bitCast(mem.readU32(0x080787B8));
    const pcm_dma_counter = @divTrunc(num, den);
    mem.writeU32(sound_info +% 0x14, @bitCast(pcm_dma_counter));

    const freq_div = @divTrunc(@as(i32, 0x80 << 17), pcm_dma_counter);
    mem.writeU32(sound_info +% 0x18, @bitCast((freq_div + 1) >> 1));

    const ie_reg = mem.readU32(0x080787BC);
    mem.writeU16(ie_reg, 0);
    const tm0_reload_addr = mem.readU32(0x080787C0);
    const clk_div = @divTrunc(@as(i32, @bitCast(mem.readU32(0x080787C4))), pcm_samples_per_vblank);
    mem.writeU16(tm0_reload_addr, @truncate(@as(u32, @bitCast(-clk_div))));

    m4aSongNumStopNative();

    const vcount_addr = mem.readU32(0x080787C8);
    while (mem.readU8(vcount_addr) == 0x9F) {
        abi.fetches(5);
    }
    while (mem.readU8(vcount_addr) != 0x9F) {
        abi.fetches(5);
    }
    mem.writeU16(ie_reg, 0x80);
}

pub fn m4aSongNumStartAbi() callconv(.c) void {
    if (!abi.enter(0x08078728)) return;
    m4aSongNumStartNative(rt.r[0]);
    abi.retLr();
}

pub fn m4aSoundMainLoopNative() void {
    const sound_info = mem.readU32(mem.readU32(0x08078918));
    const ident = mem.readU32(sound_info);
    if ((ident +% mem.readU32(0x0807891C)) > 1) return;

    mem.writeU32(sound_info, ident +% 0xA);
    const dma_active_mask: u32 = 0x80 << 18;
    const dma_reset_val = mem.readU32(0x08078924);
    const dma1_cnt = mem.readU32(0x08078920);
    if ((mem.readU32(dma1_cnt) & dma_active_mask) != 0) mem.writeU32(dma1_cnt, dma_reset_val);
    const dma2_cnt = mem.readU32(0x08078928);
    if ((mem.readU32(dma2_cnt) & dma_active_mask) != 0) mem.writeU32(dma2_cnt, dma_reset_val);

    const tm0_cnt = mem.readU32(0x0807892C);
    mem.writeU16(tm0_cnt, 0x400);
    mem.writeU16(tm0_cnt +% 0xC, 0x400);

    rt.r[13] -%= 4;
    mem.writeU32(rt.r[13], 0);
    rt.r[0] = rt.r[13];
    rt.r[1] = sound_info +% (0xD4 << 2);
    rt.r[2] = mem.readU32(0x08078930);
    const saved_lr = rt.r[14];
    _ = abi.call(bios.cpuSetAbi, 0x08078911);
    rt.r[14] = saved_lr;
    rt.r[13] +%= 4;
}

pub fn m4aSoundMainLoopAbi() callconv(.c) void {
    if (!abi.enter(0x080788B8)) return;
    m4aSoundMainLoopNative();
    abi.retLr();
}

pub fn m4aSongNumStopNative() void {
    const sound_info = mem.readU32(mem.readU32(0x08078964));
    const ident = mem.readU32(sound_info);
    if (ident != mem.readU32(0x08078968)) {
        const tm0_cnt = mem.readU32(0x0807896C);
        mem.writeU16(tm0_cnt, 0xB600);
        mem.writeU16(tm0_cnt +% 0xC, 0xB600);
        mem.writeU8(sound_info +% 0x4, 0);
        mem.writeU32(sound_info, ident -% 0xA);
    }
}

pub fn m4aSongNumStopAbi() callconv(.c) void {
    if (!abi.enter(0x08078934)) return;
    m4aSongNumStopNative();
    abi.retLr();
}

pub fn m4aSongNumContinueNative(player: u32, tracks: u32, track_count: u8) void {
    if (track_count == 0) return;
    const clamped_count: u8 = if (track_count > 0x10) 0x10 else track_count;
    const sound_info = mem.readU32(mem.readU32(0x080789DC));
    const ident = mem.readU32(sound_info);
    const magic = mem.readU32(0x080789E0);
    if (ident != magic) return;

    mem.writeU32(sound_info, ident +% 1);
    rt.r[0] = player;
    const saved_lr = rt.r[14];
    _ = abi.call(dispatchAudioHelper2Abi, 0x0807899B);
    rt.r[14] = saved_lr;

    mem.writeU32(player +% 0x2C, tracks);
    mem.writeU8(player +% 0x8, clamped_count);
    mem.writeU32(player +% 0x4, 0x80000000);
    var t_ptr = tracks;
    var i: u8 = clamped_count;
    while (i != 0) : (i -= 1) {
        mem.writeU8(t_ptr, 0);
        t_ptr +%= 0x50;
    }

    const old_head = mem.readU32(sound_info +% 0x20);
    if (old_head != 0) {
        mem.writeU32(player +% 0x38, old_head);
        mem.writeU32(player +% 0x3C, mem.readU32(sound_info +% 0x24));
    }
    mem.writeU32(sound_info +% 0x24, player);
    mem.writeU32(sound_info +% 0x20, mem.readU32(0x080789E4));
    mem.writeU32(sound_info, magic);
    mem.writeU32(player +% 0x34, magic);
}

pub fn m4aSongNumContinueAbi() callconv(.c) void {
    if (!abi.enter(0x08078970)) return;
    m4aSongNumContinueNative(rt.r[0], rt.r[1], @truncate(rt.r[2]));
    abi.retLr();
}

pub fn m4aSoundClearAbi() callconv(.c) void {
    if (!abi.enter(0x08077EB0)) return;
    abi.fetches(8);
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
    rt.r[1] = abi.read8(rt.r[5] +% 0x0);
    abi.setRegNz(&rt.r[0], 0x80);
    rt.updateNz(rt.r[0] & rt.r[1]);
    if (rt.CPU_Z) {
        clusters.clusterHwBgSync(11);
        return;
    }
    clusters.clusterHwBgSync(10);
    return;
}

pub fn m4aMPlayImmInitAbi() callconv(.c) void {
    if (!abi.enter(0x08078424)) return;
    abi.fetches(8);
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[0] = abi.read32(0x08078448);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (rt.CPU_Z) {
        clusters.clusterProcOverlayStep(6);
        return;
    }
    clusters.clusterProcOverlayStep(3);
    return;
}

pub fn m4aMPlayTrackStartAbi() callconv(.c) void {
    if (!abi.enter(0x08078A9C)) return;
    abi.fetches(8);
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
    rt.r[1] = abi.read32(rt.r[6] +% 0x34);
    rt.r[0] = abi.read32(0x08078AD8);
    rt.cpuSub(null, rt.r[1], rt.r[0], true);
    if (!rt.CPU_Z) {
        clusters.clusterProcFadeStep(9);
        return;
    }
    clusters.clusterProcFadeStep(8);
    return;
}

pub fn m4aMPlayStartAbi() callconv(.c) void {
    if (!abi.enter(0x08078258)) return;
    clusters.clusterM4aMPlayStartStep(0);
}

pub fn m4aMPlayPitchControlAbi() callconv(.c) void {
    if (!abi.enter(0x080784E0)) return;
    clusters.clusterM4aPitchStep(0);
}

pub fn m4aMPlayTempoControlAbi() callconv(.c) void {
    if (!abi.enter(0x08078630)) return;
    clusters.clusterM4aTempoStep(0);
}

pub fn m4aSongNumStartOrChangeAbi() callconv(.c) void {
    if (!abi.enter(0x080787CC)) return;
    abi.fetches(10);
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
    rt.r[0] = abi.read32(0x08078858);
    rt.r[5] = abi.read32(rt.r[0] +% 0x0);
    rt.r[1] = abi.read32(rt.r[5] +% 0x0);
    rt.r[0] = abi.read32(0x0807885C);
    rt.cpuSub(null, rt.r[1], rt.r[0], true);
    if (!rt.CPU_Z) {
        clusters.clusterM4aMPlayStartStep(6);
        return;
    }
    clusters.clusterM4aMPlayStartStep(5);
    return;
}

pub fn m4aMPlayTrackStepAbi() callconv(.c) void {
    if (!abi.enter(0x080789E8)) return;
    const player = rt.r[0];
    const song_hdr = rt.r[1];
    const magic = mem.readU32(0x08078A98);
    if (mem.readU32(player +% 0x34) != magic) {
        abi.retLr();
        return;
    }
    mem.writeU32(player +% 0x34, magic +% 1);
    mem.writeU32(player +% 0x4, 0);
    mem.writeU32(player +% 0x0, song_hdr);
    mem.writeU32(player +% 0x30, mem.readU32(song_hdr +% 0x4));
    mem.writeU8(player +% 0x9, mem.readU8(song_hdr +% 0x2));
    mem.writeU32(player +% 0xC, 0);
    mem.writeU16(player +% 0x1C, 0x96);
    mem.writeU16(player +% 0x20, 0x96);
    mem.writeU16(player +% 0x1E, 0x100);
    mem.writeU16(player +% 0x22, 0);
    mem.writeU16(player +% 0x24, 0);

    const song_tracks: u32 = mem.readU8(song_hdr);
    const player_tracks: u32 = mem.readU8(player +% 0x8);
    var track = mem.readU32(player +% 0x2C);
    const saved_lr = rt.r[14];
    var i: u32 = 0;
    while (i < song_tracks and i < player_tracks) : ({
        i += 1;
        track +%= 0x50;
    }) {
        rt.r[0] = player;
        rt.r[1] = track;
        _ = abi.call(m4aSoundClearAbi, 0x08078A37);
        rt.r[14] = saved_lr;
        mem.writeU8(track, 0xC0);
        mem.writeU32(track +% 0x20, i);
        mem.writeU32(track +% 0x40, mem.readU32(song_hdr +% 0x8 +% (i << 2)));
    }
    while (i < player_tracks) : ({
        i += 1;
        track +%= 0x50;
    }) {
        rt.r[0] = player;
        rt.r[1] = track;
        _ = abi.call(m4aSoundClearAbi, 0x08078A6D);
        rt.r[14] = saved_lr;
        mem.writeU8(track, 0);
    }

    const rev = mem.readU8(song_hdr +% 0x3);
    if ((rev & 0x80) != 0) {
        rt.r[0] = rev;
        _ = abi.call(m4aSongNumStartOrChangeAbi, 0x08078A8B);
        rt.r[14] = saved_lr;
    }
    mem.writeU32(player +% 0x34, magic);
    abi.retLr();
}

pub fn m4aTrackStopAbi() callconv(.c) void {
    if (!abi.enter(0x08078ADC)) return;
    const player = rt.r[0];
    const fade_speed = mem.readU16(player +% 0x24);
    if (fade_speed == 0) {
        abi.retLr();
        return;
    }
    const cnt = mem.readU16(player +% 0x26) -% 1;
    mem.writeU16(player +% 0x26, cnt);
    if (cnt != 0) {
        abi.retLr();
        return;
    }

    const vol_next = mem.readU16(player +% 0x28) -% 0x10;
    mem.writeU16(player +% 0x28, vol_next);
    const mask: u16 = @truncate(mem.readU32(0x08078B24));
    const masked_vol: i16 = @bitCast(vol_next & mask);
    const count: i32 = @intCast(mem.readU8(player +% 0x8));
    var track = mem.readU32(player +% 0x2C);
    const saved_lr = rt.r[14];

    if (masked_vol > 0) {
        mem.writeU16(player +% 0x26, fade_speed);
        var rem = count;
        while (rem > 0) : ({
            rem -= 1;
            track +%= 0x50;
        }) {
            const st = mem.readU8(track);
            if ((st & 0x80) != 0) {
                mem.writeU8(track +% 0x13, @truncate(mem.readU16(player +% 0x28) >> 2));
                mem.writeU8(track, st | 0x3);
            }
        }
    } else {
        var rem = count;
        while (rem > 0) : ({
            rem -= 1;
            track +%= 0x50;
        }) {
            rt.r[0] = player;
            rt.r[1] = track;
            _ = abi.call(m4aSoundClearAbi, 0x08078B17);
            rt.r[14] = saved_lr;
            mem.writeU8(track, 0);
        }
    }
    abi.retLr();
}

pub fn m4aChnKillAbi() callconv(.c) void {
    if (!abi.enter(0x08078B5C)) return;
    const track = rt.r[1];
    var flags = mem.readU8(track);
    if ((flags & 1) != 0) {
        var vol: u32 = (@as(u32, mem.readU8(track +% 0x13)) *% @as(u32, mem.readU8(track +% 0x12))) >> 5;
        if (mem.readU8(track +% 0x18) == 1) {
            const cgb_pan: i32 = @as(i32, mem.readI8(track +% 0x16)) + 0x80;
            vol = (@as(u32, @bitCast(cgb_pan)) *% vol) >> 7;
        }
        var pan: i32 = (@as(i32, mem.readI8(track +% 0x14)) << 1) + @as(i32, mem.readI8(track +% 0x15));
        if (mem.readU8(track +% 0x18) == 2) {
            pan += @as(i32, mem.readI8(track +% 0x16));
        }
        pan = std.math.clamp(pan, -0x80, 0x7F);
        mem.writeU8(track +% 0x10, @truncate((@as(u32, @bitCast(pan + 0x80)) *% vol) >> 8));
        mem.writeU8(track +% 0x11, @truncate((@as(u32, @bitCast(0x7F - pan)) *% vol) >> 8));
    }
    flags = mem.readU8(track);
    if ((flags & 4) != 0) {
        var pitch: i32 = @as(i32, mem.readI8(track +% 0xC)) + @as(i32, mem.readI8(track +% 0xE)) * @as(i32, mem.readU8(track +% 0xF));
        pitch = (pitch << 2) + (@as(i32, mem.readI8(track +% 0xA)) << 8) + (@as(i32, mem.readI8(track +% 0xB)) << 8) + @as(i32, mem.readU8(track +% 0xD));
        if (mem.readU8(track +% 0x18) == 0) {
            pitch += @as(i32, mem.readI8(track +% 0x16)) << 4;
        }
        mem.writeU8(track +% 0x8, @truncate(@as(u32, @bitCast(pitch >> 8))));
        mem.writeU8(track +% 0x9, @truncate(@as(u32, @bitCast(pitch))));
    }
    mem.writeU8(track, flags & 0xFA);
    abi.retLr();
}

pub fn m4aPlySetBufNative(ch_type: u8, key_in: u8, fine_in: u8) u32 {
    var key: u8 = key_in;
    var fine: u8 = fine_in;
    if (ch_type == 4) {
        if (key <= 0x14) {
            key = 0;
        } else {
            key -%= 0x15;
            if (key > 0x3B) key = 0x3B;
        }
        return mem.readU8(mem.readU32(0x08078C44) +% key);
    }

    if (key <= 0x23) {
        key = 0;
        fine = 0;
    } else {
        key -%= 0x24;
        if (key > 0x82) {
            key = 0x82;
            fine = 0xFF;
        }
    }
    const key_tbl = mem.readU32(0x08078CB0);
    const scale_tbl = mem.readU32(0x08078CB4);
    const n0 = mem.readU8(key_tbl +% key);
    const n1 = mem.readU8(key_tbl +% key +% 1);
    const base0: i32 = @as(i32, mem.readI16(scale_tbl +% (@as(u32, n0 & 0xF) << 1))) >> @truncate(n0 >> 4);
    const base1: i32 = @as(i32, mem.readI16(scale_tbl +% (@as(u32, n1 & 0xF) << 1))) >> @truncate(n1 >> 4);
    const diff = base1 - base0;
    const freq: i32 = base0 + ((@as(i32, fine) * diff) >> 8) + 0x800;
    return @bitCast(freq);
}

pub fn m4aPlySetBufAbi() callconv(.c) void {
    if (!abi.enter(0x08078C10)) return;
    rt.r[0] = m4aPlySetBufNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
    abi.retLr();
}

fn updateMaskedTrackByteAndZeroIf0(player: u32, track_mask: u16, val: u8, magic: u32, comptime field_off: u32) void {
    if (mem.readU32(player +% 0x34) != magic) return;
    mem.writeU32(player +% 0x34, magic +% 1);

    const count: i32 = @intCast(mem.readU8(player +% 0x8));
    var track = mem.readU32(player +% 0x2C);
    var bit: u16 = 1;
    var rem = count;
    while (rem > 0) : ({
        rem -= 1;
        track +%= 0x50;
        bit <<= 1;
    }) {
        if ((track_mask & bit) != 0 and (mem.readU8(track) & 0x80) != 0) {
            mem.writeU8(track +% field_off, val);
            if (val == 0) zeroTrackOscHelper(track);
        }
    }
    mem.writeU32(player +% 0x34, magic);
}

pub fn m4aPlyFineAbi() callconv(.c) void {
    if (!abi.enter(0x08079340)) return;
    updateMaskedTrackByteAndZeroIf0(rt.r[0], @truncate(rt.r[1]), @truncate(rt.r[2]), mem.readU32(0x080793B0), 0x17);
    abi.retLr();
}

pub fn m4aPlyGotoAbi() callconv(.c) void {
    if (!abi.enter(0x080793B4)) return;
    updateMaskedTrackByteAndZeroIf0(rt.r[0], @truncate(rt.r[1]), @truncate(rt.r[2]), mem.readU32(0x08079424), 0x19);
    abi.retLr();
}

fn evalM4aMemaccCond(cmp_kind: u8, lhs: u8, rhs: u8) bool {
    return switch (cmp_kind) {
        0 => lhs == rhs,
        1 => lhs != rhs,
        2 => lhs > rhs,
        3 => lhs >= rhs,
        4 => lhs <= rhs,
        5 => lhs < rhs,
        else => unreachable,
    };
}

pub fn m4aPlyPattNative(player: u32, track: u32) void {
    const cur = mem.readU32(track +% 0x40);
    const op = mem.readU8(cur);
    const mem_base = mem.readU32(player +% 0x18);
    const var_addr = mem_base +% mem.readU8(cur +% 1);
    const val = mem.readU8(cur +% 2);
    const next_cur = cur +% 3;
    mem.writeU32(track +% 0x40, next_cur);
    if (op > 0x11) return;

    if (op <= 5) {
        const rhs = if (op >= 3) mem.readU8(mem_base +% val) else val;
        const result: u8 = switch (op % 3) {
            0 => rhs,
            1 => mem.readU8(var_addr) +% rhs,
            2 => mem.readU8(var_addr) -% rhs,
            else => unreachable,
        };
        mem.writeU8(var_addr, result);
        return;
    }

    const lhs = mem.readU8(var_addr);
    const rhs = if (op >= 12) mem.readU8(mem_base +% val) else val;
    const cmp_kind: u8 = @intCast(if (op >= 12) op - 12 else op - 6);
    if (evalM4aMemaccCond(cmp_kind, lhs, rhs)) {
        const goto_ptr = mem.readU32(0x08079570);
        rt.r[0] = player;
        rt.r[1] = track;
        rt.r[2] = mem.readU32(goto_ptr);
        const saved_lr = rt.r[14];
        _ = abi.call(math.callViaR2, 0x0807956D);
        rt.r[14] = saved_lr;
    } else {
        mem.writeU32(track +% 0x40, next_cur +% 4);
    }
}

pub fn m4aPlyPattAbi() callconv(.c) void {
    if (!abi.enter(0x08079428)) return;
    m4aPlyPattNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

pub fn m4aSoundMixChannelsAbi() callconv(.c) void {
    if (!abi.enter(0x08077D4A)) return;
    @panic("mid-function entry m4aSoundMixChannelsAbi (0x08077D4A) called directly");
}

pub fn m4aSoundInitNative(cmd: u32, player: u32, track: u32) void {
    const sound_info = mem.readU32(mem.readU32(0x0807811C));
    const tie_table = mem.readU32(0x08078120);
    mem.writeU8(track +% 0x4, mem.readU8(cmd +% tie_table));

    var cur = mem.readU32(track +% 0x40);
    const b0 = mem.readU8(cur);
    if (b0 < 0x80) {
        mem.writeU8(track +% 0x5, b0);
        cur +%= 1;
        const b1 = mem.readU8(cur);
        if (b1 < 0x80) {
            mem.writeU8(track +% 0x6, b1);
            cur +%= 1;
            const b2 = mem.readU8(cur);
            if (b2 < 0x80) {
                mem.writeU8(track +% 0x4, mem.readU8(track +% 0x4) +% b2);
                cur +%= 1;
            }
        }
        mem.writeU32(track +% 0x40, cur);
    }

    var drum_pan: u32 = 0;
    var tone: u32 = track +% 0x24;
    const tone_flags = mem.readU8(tone);
    var key: u8 = mem.readU8(track +% 0x5);

    if ((tone_flags & 0xC0) != 0) {
        const key_idx: u32 = if ((tone_flags & 0x40) != 0)
            mem.readU8(mem.readU32(track +% 0x2C) +% key)
        else
            key;
        tone = mem.readU32(track +% 0x28) +% (key_idx * 12);
        const sub_flags = mem.readU8(tone);
        if ((sub_flags & 0xC0) != 0) return;
        if ((tone_flags & 0x80) != 0) {
            const pan_sweep = mem.readU8(tone +% 0x3);
            if ((pan_sweep & 0x80) != 0) {
                drum_pan = (pan_sweep -% 0xC0) << 1;
            }
            key = mem.readU8(tone +% 0x1);
        }
    }

    const prio_sum: u32 = @as(u32, mem.readU8(track +% 0x1D)) +% @as(u32, mem.readU8(player +% 0x9));
    const prio: u32 = if (prio_sum > 0xFF) 0xFF else prio_sum;
    const cgb_type: u32 = mem.readU8(tone) & 0x7;

    var ch: u32 = 0;
    if (cgb_type != 0) {
        const cgb_base = mem.readU32(sound_info +% 0x1C);
        if (cgb_base == 0) return;
        ch = cgb_base +% ((cgb_type -% 1) << 6);
        const status = mem.readU8(ch);
        if ((status & 0xC7) != 0 and (status & 0x40) == 0) {
            const ch_prio = mem.readU8(ch +% 0x13);
            if (ch_prio < prio) return;
            if (ch_prio == prio and mem.readU32(ch +% 0x2C) < track) return;
        }
    } else {
        var remaining: i32 = @intCast(mem.readU8(sound_info +% 0x6));
        var cur_ch = sound_info +% 0x50;
        var found_releasing = false;
        var best_prio = prio;
        var best_track: u32 = track;
        var best_ch: u32 = 0;

        while (true) {
            const status = mem.readU8(cur_ch);
            if ((status & 0xC7) == 0) {
                best_ch = cur_ch;
                break;
            }
            const is_releasing = (status & 0x40) != 0;
            if (is_releasing and !found_releasing) {
                found_releasing = true;
                best_prio = mem.readU8(cur_ch +% 0x13);
                best_track = mem.readU32(cur_ch +% 0x2C);
                best_ch = cur_ch;
            } else if (is_releasing or !found_releasing) {
                const ch_prio = mem.readU8(cur_ch +% 0x13);
                if (ch_prio < best_prio) {
                    best_prio = ch_prio;
                    best_track = mem.readU32(cur_ch +% 0x2C);
                    best_ch = cur_ch;
                } else if (ch_prio == best_prio) {
                    const ch_track = mem.readU32(cur_ch +% 0x2C);
                    if (ch_track > best_track) {
                        best_track = ch_track;
                        best_ch = cur_ch;
                    } else if (ch_track == best_track) {
                        best_ch = cur_ch;
                    }
                }
            }
            cur_ch +%= 0x40;
            remaining -= 1;
            if (remaining <= 0) break;
        }
        if (best_ch == 0) return;
        ch = best_ch;
    }

    const saved_lr = rt.r[14];
    rt.r[0] = ch;
    _ = abi.call(dispatchAudioHelper1Abi, 0x0807806B);

    mem.writeU32(ch +% 0x30, 0);
    const old_head = mem.readU32(track +% 0x20);
    mem.writeU32(ch +% 0x34, old_head);
    if (old_head != 0) mem.writeU32(old_head +% 0x30, ch);
    mem.writeU32(track +% 0x20, ch);
    mem.writeU32(ch +% 0x2C, track);

    const mod = mem.readU8(track +% 0x1B);
    mem.writeU8(track +% 0x1C, mod);
    if (mod != 0) {
        rt.r[0] = mod;
        rt.r[1] = track;
        _ = abi.call(m4aCgbOscZeroAbi, 0x0807808B);
    }

    rt.r[0] = player;
    rt.r[1] = track;
    _ = abi.call(m4aChnKillAbi, 0x08078093);

    mem.writeU32(ch +% 0x10, mem.readU32(track +% 0x4));
    mem.writeU8(ch +% 0x13, @truncate(prio));
    mem.writeU8(ch +% 0x8, key);
    mem.writeU8(ch +% 0x14, @truncate(drum_pan));
    mem.writeU8(ch +% 0x1, mem.readU8(tone +% 0x0));
    const wav = mem.readU32(tone +% 0x4);
    mem.writeU32(ch +% 0x24, wav);
    mem.writeU32(ch +% 0x4, mem.readU32(tone +% 0x8));
    mem.writeU16(ch +% 0xC, mem.readU16(track +% 0x1E));
    calcChnVolume(ch, track);

    var adj_key: i32 = @as(i32, @intCast(mem.readU8(ch +% 0x8))) + @as(i32, mem.readI8(track +% 0x8));
    if (adj_key < 0) adj_key = 0;

    if (cgb_type == 0) {
        rt.r[0] = wav;
        rt.r[1] = @bitCast(adj_key);
        rt.r[2] = mem.readU8(track +% 0x9);
        _ = abi.call(m4aMPlayFadeOutAllAbi, 0x080780FD);
        mem.writeU32(ch +% 0x20, rt.r[0]);
    } else {
        mem.writeU8(ch +% 0x1E, mem.readU8(tone +% 0x2));
        const pan_sw = mem.readU8(tone +% 0x3);
        const cgb_len: u8 = if ((pan_sw & 0x80) == 0 and (pan_sw & 0x70) != 0) pan_sw else 8;
        mem.writeU8(ch +% 0x1F, cgb_len);
        rt.r[0] = cgb_type;
        rt.r[1] = @bitCast(adj_key);
        rt.r[2] = mem.readU8(track +% 0x9);
        rt.r[3] = mem.readU32(sound_info +% 0x30);
        _ = abi.call(m4aSoundClearStepAbi, 0x080780F1);
        mem.writeU32(ch +% 0x20, rt.r[0]);
    }

    rt.r[14] = saved_lr;
    mem.writeU8(ch +% 0x0, 0x80);
    mem.writeU8(track +% 0x0, mem.readU8(track +% 0x0) & 0xF0);
}

pub fn m4aSoundInitAbi() callconv(.c) void {
    if (!abi.enter(0x08077F24)) return;
    m4aSoundInitNative(rt.r[0], rt.r[1], rt.r[2]);
    abi.retLr();
}

pub fn m4aSoundMainNative(player: u32) void {
    const saved_lr = rt.r[14];
    const next_fn = mem.readU32(player +% 0x38);
    if (next_fn != 0) {
        rt.r[0] = mem.readU32(player +% 0x3C);
        rt.r[3] = next_fn;
        _ = abi.call(m4aSoundClearStepAbi, 0x08077C6D);
    }

    if (@as(i32, @bitCast(mem.readU32(player +% 0x4))) < 0) {
        rt.r[14] = saved_lr;
        mem.writeU32(player +% 0x34, mem.readU32(0x08077EAC));
        return;
    }

    const sound_info = mem.readU32(mem.readU32(0x08077EA8));
    rt.r[0] = player;
    _ = abi.call(m4aTrackStopAbi, 0x08077C91);

    var tempo_c: u32 = @as(u32, mem.readU16(player +% 0x22)) +% @as(u32, mem.readU16(player +% 0x20));
    while (true) {
        mem.writeU16(player +% 0x22, @truncate(tempo_c));
        if (tempo_c < 0x96) break;

        var track_count: i32 = @intCast(mem.readU8(player +% 0x8));
        var track = mem.readU32(player +% 0x2C);
        var bit: u32 = 1;
        var active_bits: u32 = 0;

        while (track_count > 0) : ({
            track_count -= 1;
            track +%= 0x50;
            bit <<= 1;
        }) {
            const t_status = mem.readU8(track);
            if ((t_status & 0x80) == 0) continue;
            active_bits |= bit;

            var ch = mem.readU32(track +% 0x20);
            while (ch != 0) {
                const ch_status = mem.readU8(ch);
                if ((ch_status & 0xC7) == 0) {
                    rt.r[0] = ch;
                    _ = abi.call(dispatchAudioHelper1Abi, 0x08077CD9);
                } else {
                    const gate = mem.readU8(ch +% 0x10);
                    if (gate != 0) {
                        const new_gate = gate - 1;
                        mem.writeU8(ch +% 0x10, new_gate);
                        if (new_gate == 0) mem.writeU8(ch, ch_status | 0x40);
                    }
                }
                ch = mem.readU32(ch +% 0x34);
            }

            if ((t_status & 0x40) != 0) {
                rt.r[0] = track;
                _ = abi.call(dispatchAudioHelper2Abi, 0x08077CED);
                mem.writeU8(track +% 0x0, 0x80);
                mem.writeU8(track +% 0xF, 0x2);
                mem.writeU8(track +% 0x13, 0x40);
                mem.writeU8(track +% 0x19, 0x16);
                mem.writeU8(track +% 0x24, 0x1);
            }

            while (true) {
                const wait = mem.readU8(track +% 0x1);
                if (wait != 0) {
                    mem.writeU8(track +% 0x1, wait - 1);
                    const mod = mem.readU8(track +% 0x19);
                    if (mod != 0 and mem.readU8(track +% 0x17) != 0) {
                        const mod_del = mem.readU8(track +% 0x1C);
                        if (mod_del != 0) {
                            mem.writeU8(track +% 0x1C, mod_del - 1);
                        } else {
                            const lfo_phase: u8 = mem.readU8(track +% 0x1A) +% mod;
                            mem.writeU8(track +% 0x1A, lfo_phase);
                            const lfo_signed: i32 = if (@as(i8, @bitCast(lfo_phase -% 0x40)) >= 0)
                                @as(i32, 0x80) - @as(i32, lfo_phase)
                            else
                                @as(i32, @as(i8, @bitCast(lfo_phase)));
                            const mod_val = (@as(i32, mem.readU8(track +% 0x17)) * lfo_signed) >> 6;
                            const mod_byte: u8 = @truncate(@as(u32, @bitCast(mod_val)));
                            if (mod_byte != mem.readU8(track +% 0x16)) {
                                mem.writeU8(track +% 0x16, mod_byte);
                                const mod_t = mem.readU8(track +% 0x18);
                                mem.writeU8(track, mem.readU8(track) | (if (mod_t == 0) @as(u8, 0xC) else @as(u8, 0x3)));
                            }
                        }
                    }
                    break;
                }

                var cur = mem.readU32(track +% 0x40);
                var cmd = mem.readU8(cur);
                if (cmd >= 0x80) {
                    cur +%= 1;
                    mem.writeU32(track +% 0x40, cur);
                    if (cmd >= 0xBD) mem.writeU8(track +% 0x7, cmd);
                } else {
                    cmd = mem.readU8(track +% 0x7);
                }

                if (cmd >= 0xCF) {
                    rt.r[0] = cmd - 0xCF;
                    rt.r[1] = player;
                    rt.r[2] = track;
                    rt.r[3] = mem.readU32(sound_info +% 0x38);
                    _ = abi.call(m4aSoundClearStepAbi, 0x08077D2F);
                } else if (cmd > 0xB0) {
                    const cmd_idx: u32 = cmd - 0xB1;
                    mem.writeU8(player +% 0xA, @truncate(cmd_idx));
                    const mml_tbl = mem.readU32(sound_info +% 0x34);
                    rt.r[0] = player;
                    rt.r[1] = track;
                    rt.r[3] = mem.readU32(mml_tbl +% (cmd_idx << 2));
                    _ = abi.call(m4aSoundClearStepAbi, 0x08077D4B);
                    if (mem.readU8(track) == 0) break;
                } else {
                    const wait_tbl = mem.readU32(0x08077EA4);
                    mem.writeU8(track +% 0x1, mem.readU8(wait_tbl +% (cmd - 0x80)));
                }
            }
        }

        mem.writeU32(player +% 0xC, mem.readU32(player +% 0xC) +% 1);
        if (active_bits == 0) {
            rt.r[14] = saved_lr;
            mem.writeU32(player +% 0x4, 0x80000000);
            mem.writeU32(player +% 0x34, mem.readU32(0x08077EAC));
            return;
        }
        mem.writeU32(player +% 0x4, active_bits);
        tempo_c -%= 0x96;
    }

    var track_count: i32 = @intCast(mem.readU8(player +% 0x8));
    var track = mem.readU32(player +% 0x2C);
    while (track_count > 0) : ({
        track_count -= 1;
        track +%= 0x50;
    }) {
        const t_status = mem.readU8(track);
        if ((t_status & 0x80) == 0 or (t_status & 0x0F) == 0) continue;

        rt.r[0] = player;
        rt.r[1] = track;
        _ = abi.call(m4aChnKillAbi, 0x08077E05);

        var ch = mem.readU32(track +% 0x20);
        while (ch != 0) {
            const ch_status = mem.readU8(ch);
            if ((ch_status & 0xC7) == 0) {
                rt.r[0] = ch;
                _ = abi.call(dispatchAudioHelper1Abi, 0x08077E19);
            } else {
                const cgb_type: u32 = mem.readU8(ch +% 0x1) & 0x7;
                if ((t_status & 0x3) != 0) {
                    calcChnVolume(ch, track);
                    if (cgb_type != 0) {
                        mem.writeU8(ch +% 0x1D, mem.readU8(ch +% 0x1D) | 1);
                    }
                }
                if ((t_status & 0xC) != 0) {
                    var adj_key: i32 = @as(i32, @intCast(mem.readU8(ch +% 0x8))) + @as(i32, mem.readI8(track +% 0x8));
                    if (adj_key < 0) adj_key = 0;
                    if (cgb_type != 0) {
                        rt.r[0] = cgb_type;
                        rt.r[1] = @bitCast(adj_key);
                        rt.r[2] = mem.readU8(track +% 0x9);
                        rt.r[3] = mem.readU32(sound_info +% 0x30);
                        _ = abi.call(m4aSoundClearStepAbi, 0x08077E5F);
                        mem.writeU32(ch +% 0x20, rt.r[0]);
                        mem.writeU8(ch +% 0x1D, mem.readU8(ch +% 0x1D) | 2);
                    } else {
                        rt.r[0] = mem.readU32(ch +% 0x24);
                        rt.r[1] = @bitCast(adj_key);
                        rt.r[2] = mem.readU8(track +% 0x9);
                        _ = abi.call(m4aMPlayFadeOutAllAbi, 0x08077E75);
                        mem.writeU32(ch +% 0x20, rt.r[0]);
                    }
                }
            }
            ch = mem.readU32(ch +% 0x34);
        }
        mem.writeU8(track, t_status & 0xF0);
    }

    rt.r[14] = saved_lr;
    mem.writeU32(player +% 0x34, mem.readU32(0x08077EAC));
}

pub fn m4aSoundMainAbi() callconv(.c) void {
    if (!abi.enter(0x08077C5E)) return;
    m4aSoundMainNative(rt.r[0]);
    abi.retLr();
}

pub fn m4aPlyStepTracksNative() void {
    const sound_info = mem.readU32(mem.readU32(0x08078D90));
    var ch3_reset: u8 = mem.readU8(sound_info +% 0xA);
    if (ch3_reset == 0) {
        ch3_reset = 0xE;
    } else {
        ch3_reset -%= 1;
    }
    mem.writeU8(sound_info +% 0xA, ch3_reset);

    var ch = mem.readU32(sound_info +% 0x1C);
    var ch_idx: u32 = 1;
    const saved_lr = rt.r[14];

    while (ch_idx <= 4) : ({
        ch_idx += 1;
        ch +%= 0x40;
    }) {
        const status = mem.readU8(ch);
        if ((status & 0xC7) == 0) continue;

        var sp_08: u32 = undefined;
        var reg_h: u32 = undefined;
        var reg_x: u32 = undefined;
        var sp_0C: u32 = undefined;
        var sp_10: u32 = undefined;
        var sp_14: u32 = undefined;
        switch (ch_idx) {
            1 => {
                sp_08 = mem.readU32(0x08078DDC);
                reg_h = mem.readU32(0x08078DE0);
                reg_x = mem.readU32(0x08078DE4);
                sp_0C = reg_x;
                sp_10 = sp_08 +% 4;
                sp_14 = reg_x +% 2;
            },
            2 => {
                sp_08 = mem.readU32(0x08078DF4);
                reg_h = mem.readU32(0x08078DF8);
                reg_x = mem.readU32(0x08078DFC);
                sp_0C = reg_x;
                sp_10 = sp_08 +% 0xB;
                sp_14 = reg_x +% 4;
            },
            3 => {
                sp_08 = mem.readU32(0x08078E14);
                reg_h = mem.readU32(0x08078E18);
                reg_x = mem.readU32(0x08078E1C);
                sp_0C = reg_x;
                sp_10 = sp_08 +% 4;
                sp_14 = reg_x +% 2;
            },
            4 => {
                sp_08 = mem.readU32(0x08078E7C);
                reg_h = mem.readU32(0x08078E80);
                reg_x = mem.readU32(0x08078E84);
                sp_0C = reg_x;
                sp_10 = sp_08 +% 0xB;
                sp_14 = reg_x +% 4;
            },
            else => unreachable,
        }

        var sp_00: u32 = mem.readU8(sound_info +% 0xA);
        var sp_18: u32 = 0;

        var goto_35 = false;
        var goto_38 = false;
        var goto_45 = false;
        var goto_64 = false;
        var goto_82 = false;
        var goto_84 = false;
        var goto_91 = false;
        var goto_92 = false;
        var stop_ch = false;

        if ((status & 0x80) != 0) {
            if ((status & 0x40) != 0) {
                stop_ch = true;
            } else {
                mem.writeU8(ch +% 0x0, 3);
                mem.writeU8(ch +% 0x1D, 3);
                rt.r[0] = ch;
                _ = abi.call(m4aPlyLfodlSetAbi, 0x08078E6B);

                if (ch_idx == 2) {
                    mem.writeU8(reg_h, mem.readU8(ch +% 0x1E) +% @as(u8, @truncate(mem.readU32(ch +% 0x24) << 6)));
                    sp_18 = (mem.readU8(ch +% 0x4) +% 8) & 0xFF;
                    mem.writeU8(ch +% 0x1A, if (mem.readU8(ch +% 0x1E) == 0) 0 else 0x40);
                } else if (ch_idx == 1) {
                    mem.writeU8(sp_08, mem.readU8(ch +% 0x1F));
                    mem.writeU8(reg_h, mem.readU8(ch +% 0x1E) +% @as(u8, @truncate(mem.readU32(ch +% 0x24) << 6)));
                    sp_18 = (mem.readU8(ch +% 0x4) +% 8) & 0xFF;
                    mem.writeU8(ch +% 0x1A, if (mem.readU8(ch +% 0x1E) == 0) 0 else 0x40);
                } else if (ch_idx == 3) {
                    const wav = mem.readU32(ch +% 0x24);
                    if (wav != mem.readU32(ch +% 0x28)) {
                        mem.writeU8(sp_08, 0x40);
                        const wave_ram = mem.readU32(0x08078EE0);
                        mem.writeU32(wave_ram +% 0x0, mem.readU32(wav +% 0x0));
                        mem.writeU32(wave_ram +% 0x4, mem.readU32(wav +% 0x4));
                        mem.writeU32(wave_ram +% 0x8, mem.readU32(wav +% 0x8));
                        mem.writeU32(wave_ram +% 0xC, mem.readU32(wav +% 0xC));
                        mem.writeU32(ch +% 0x28, wav);
                    }
                    mem.writeU8(sp_08, 0);
                    const ch_1e = mem.readU8(ch +% 0x1E);
                    mem.writeU8(reg_h, ch_1e);
                    mem.writeU8(ch +% 0x1A, if (ch_1e == 0) 0x80 else 0xC0);
                } else {
                    mem.writeU8(reg_h, mem.readU8(ch +% 0x1E));
                    mem.writeU8(sp_10, @truncate(mem.readU32(ch +% 0x24) << 3));
                    sp_18 = (mem.readU8(ch +% 0x4) +% 8) & 0xFF;
                    mem.writeU8(ch +% 0x1A, if (mem.readU8(ch +% 0x1E) == 0) 0 else 0x40);
                }
                goto_64 = true;
            }
        } else if ((status & 0x4) != 0) {
            const rel = mem.readU8(ch +% 0xD) -% 1;
            mem.writeU8(ch +% 0xD, rel);
            if (@as(i8, @bitCast(rel)) <= 0) {
                stop_ch = true;
            } else {
                goto_35 = true;
            }
        } else if ((status & 0x40) != 0 and (status & 0x3) != 0) {
            mem.writeU8(ch +% 0x0, status & 0xFC);
            const rel_len = mem.readU8(ch +% 0x7);
            mem.writeU8(ch +% 0xB, rel_len);
            if (rel_len == 0) {
                goto_45 = true;
            } else {
                mem.writeU8(ch +% 0x1D, mem.readU8(ch +% 0x1D) | 1);
                if (ch_idx != 3) sp_18 = rel_len;
                goto_38 = true;
            }
        } else {
            const env_cnt = mem.readU8(ch +% 0xB);
            if (env_cnt != 0) {
                goto_38 = true;
            } else {
                if (ch_idx == 3) mem.writeU8(ch +% 0x1D, mem.readU8(ch +% 0x1D) | 1);
                rt.r[0] = ch;
                _ = abi.call(m4aPlyLfodlSetAbi, 0x08078FB5);
                const cur_env = mem.readU8(ch +% 0x0) & 0x3;
                if (cur_env == 0) {
                    const v = mem.readU8(ch +% 0x9) -% 1;
                    mem.writeU8(ch +% 0x9, v);
                    if (@as(i8, @bitCast(v)) > 0) {
                        mem.writeU8(ch +% 0xB, mem.readU8(ch +% 0x7));
                        goto_38 = true;
                    } else {
                        goto_45 = true;
                    }
                } else if (cur_env == 1) {
                    goto_82 = true;
                } else if (cur_env == 2) {
                    const v = mem.readU8(ch +% 0x9) -% 1;
                    mem.writeU8(ch +% 0x9, v);
                    if (@as(i8, @bitCast(v)) > @as(i8, @bitCast(mem.readU8(ch +% 0x19)))) {
                        mem.writeU8(ch +% 0xB, mem.readU8(ch +% 0x5));
                        goto_38 = true;
                    } else {
                        goto_91 = true;
                    }
                } else {
                    const v = mem.readU8(ch +% 0x9) +% 1;
                    mem.writeU8(ch +% 0x9, v);
                    if (v < mem.readU8(ch +% 0xA)) {
                        mem.writeU8(ch +% 0xB, mem.readU8(ch +% 0x4));
                        goto_38 = true;
                    } else {
                        goto_84 = true;
                    }
                }
            }
        }

        if (goto_64) {
            const atk = mem.readU8(ch +% 0x4);
            mem.writeU8(ch +% 0xB, atk);
            if (atk != 0) {
                mem.writeU8(ch +% 0x9, 0);
                goto_38 = true;
            } else {
                goto_84 = true;
            }
        }

        if (goto_84) {
            mem.writeU8(ch +% 0x0, mem.readU8(ch +% 0x0) -% 1);
            const dec = mem.readU8(ch +% 0x5);
            mem.writeU8(ch +% 0xB, dec);
            if (dec == 0) {
                goto_91 = true;
            } else {
                goto_92 = true;
            }
        }

        if (goto_91) {
            if (mem.readU8(ch +% 0x6) == 0) {
                mem.writeU8(ch +% 0x0, mem.readU8(ch +% 0x0) & 0xFC);
                goto_45 = true;
            } else {
                mem.writeU8(ch +% 0x0, mem.readU8(ch +% 0x0) -% 1);
                mem.writeU8(ch +% 0x1D, mem.readU8(ch +% 0x1D) | 1);
                if (ch_idx != 3) sp_18 = 8;
                goto_82 = true;
            }
        }

        if (goto_82) {
            mem.writeU8(ch +% 0x9, mem.readU8(ch +% 0x19));
            mem.writeU8(ch +% 0xB, 7);
            goto_38 = true;
        }

        if (goto_92) {
            mem.writeU8(ch +% 0x1D, mem.readU8(ch +% 0x1D) | 1);
            mem.writeU8(ch +% 0x9, mem.readU8(ch +% 0xA));
            if (ch_idx != 3) sp_18 = mem.readU8(ch +% 0x5);
            goto_38 = true;
        }

        if (goto_45) {
            const v: i32 = (@as(i32, mem.readU8(ch +% 0xC)) * @as(i32, mem.readU8(ch +% 0xA)) + 0xFF) >> 8;
            mem.writeU8(ch +% 0x9, @truncate(@as(u32, @bitCast(v))));
            if (@as(u8, @truncate(@as(u32, @bitCast(v)))) == 0) {
                stop_ch = true;
            } else {
                mem.writeU8(ch +% 0x0, mem.readU8(ch +% 0x0) | 4);
                mem.writeU8(ch +% 0x1D, mem.readU8(ch +% 0x1D) | 1);
                goto_35 = true;
            }
        }

        if (goto_38) {
            while (true) {
                const c = mem.readU8(ch +% 0xB);
                if (c != 0) {
                    mem.writeU8(ch +% 0xB, c - 1);
                }
                if (sp_00 != 0) break;
                sp_00 -%= 1;
                if (mem.readU8(ch +% 0xB) == 0) break;
            }
            goto_35 = true;
        }

        if (stop_ch) {
            rt.r[0] = ch_idx;
            _ = abi.call(m4aPlyModSetAbi, 0x08078F57);
            mem.writeU8(ch +% 0x0, 0);
            mem.writeU8(ch +% 0x1D, 0);
            continue;
        }

        if (goto_35) {
            const dirty = mem.readU8(ch +% 0x1D);
            if ((dirty & 0x2) != 0) {
                if (ch_idx > 3 and (mem.readU8(ch +% 0x1) & 0x8) != 0) {
                    const r_val = mem.readU8(mem.readU32(0x080790C4));
                    if (r_val <= 0x3F) {
                        mem.writeU32(ch +% 0x20, (mem.readU32(ch +% 0x20) +% 2) & mem.readU32(0x080790C8));
                    } else if (r_val <= 0x7F) {
                        mem.writeU32(ch +% 0x20, (mem.readU32(ch +% 0x20) +% 1) & mem.readU32(0x080790E8));
                    }
                }
                if (ch_idx == 4) {
                    mem.writeU8(sp_10, (mem.readU8(sp_10) & 8) | @as(u8, @truncate(mem.readU32(ch +% 0x20))));
                } else {
                    mem.writeU8(sp_10, @truncate(mem.readU32(ch +% 0x20)));
                }
                const trig = (mem.readU8(ch +% 0x1A) & 0xC0) +% mem.readU8(ch +% 0x21);
                mem.writeU8(ch +% 0x1A, trig);
                mem.writeU8(sp_14, trig);
            }
            if ((dirty & 0x1) != 0) {
                const pan_reg = mem.readU32(0x0807915C);
                mem.writeU8(pan_reg, (mem.readU8(pan_reg) & ~mem.readU8(ch +% 0x1C)) | mem.readU8(ch +% 0x1B));
                if (ch_idx == 3) {
                    const vol_tbl = mem.readU32(0x08079160);
                    mem.writeU8(sp_0C, mem.readU8(vol_tbl +% mem.readU8(ch +% 0x9)));
                    if ((mem.readU8(ch +% 0x1A) & 0x80) != 0) {
                        mem.writeU8(sp_08, 0x80);
                        mem.writeU8(sp_14, mem.readU8(ch +% 0x1A));
                        mem.writeU8(ch +% 0x1A, mem.readU8(ch +% 0x1A) & 0x7F);
                    }
                } else {
                    mem.writeU8(sp_0C, (@as(u8, @truncate(sp_18)) & 0xF) +% (mem.readU8(ch +% 0x9) << 4));
                    mem.writeU8(sp_14, mem.readU8(ch +% 0x1A) | 0x80);
                }
            }
            mem.writeU8(ch +% 0x1D, 0);
        }
    }
    rt.r[14] = saved_lr;
}

pub fn m4aPlyStepTracksAbi() callconv(.c) void {
    if (!abi.enter(0x08078D70)) return;
    m4aPlyStepTracksNative();
    abi.retLr();
}

fn zeroTrackOscHelper(track_ptr: u32) void {
    mem.writeU8(track_ptr +% 0x16, 0);
    mem.writeU8(track_ptr +% 0x1A, 0);
    const mask: u8 = if (mem.readU8(track_ptr +% 0x18) == 0) 0xC else 0x3;
    mem.writeU8(track_ptr, mem.readU8(track_ptr) | mask);
}

pub fn m4aSoundVSyncOnAbi() callconv(.c) void {
    if (!abi.enter(0x08077C50)) return;
    const magic = mem.readU32(0x08077EAC);
    const cur = mem.readU32(rt.r[0] +% 0x34);
    if (cur == magic) {
        mem.writeU32(rt.r[0] +% 0x34, cur +% 1);
        m4aSoundMainAbi();
        return;
    }
    abi.retLr();
}

pub fn m4aCgbOscZeroAbi() callconv(.c) void {
    if (!abi.enter(0x08078164)) return;
    zeroTrackOscHelper(rt.r[1]);
    abi.retLr();
}

pub fn m4aMPlayAllStopAbi() callconv(.c) void {
    if (!abi.enter(0x08078180)) return;
    const p = mem.readU32(rt.r[1] +% 0x40);
    mem.writeU32(rt.r[1] +% 0x40, p +% 1);
    rt.r[3] = mem.readU8(p);
    abi.retLr();
}

pub fn m4aMPlayAllContinueAbi() callconv(.c) void {
    if (!abi.enter(0x0807818C)) return;
    rt.r[12] = rt.r[14];
    if (!abi.call(m4aMPlayAllStopAbi, 0x08078193)) return;
    const val: u8 = @truncate(rt.r[3]);
    mem.writeU8(rt.r[1] +% 0x19, val);
    if (val == 0) zeroTrackOscHelper(rt.r[1]);
    dispatch.awre_cpu_bx(rt.r[12]);
}

pub fn m4aSoundVSyncCheckAbi() callconv(.c) void {
    if (!abi.enter(0x080781A0)) return;
    rt.r[12] = rt.r[14];
    if (!abi.call(m4aMPlayAllStopAbi, 0x080781A7)) return;
    const val: u8 = @truncate(rt.r[3]);
    mem.writeU8(rt.r[1] +% 0x17, val);
    if (val == 0) zeroTrackOscHelper(rt.r[1]);
    dispatch.awre_cpu_bx(rt.r[12]);
}

pub fn m4aMPlayStopAbi() callconv(.c) void {
    if (!abi.enter(0x0807821C)) return;
    if (mem.readU32(rt.r[0] +% 0x34) == mem.readU32(0x08078230)) {
        mem.writeU32(rt.r[0] +% 0x4, mem.readU32(rt.r[0] +% 0x4) & mem.readU32(0x08078234));
    }
    abi.retLr();
}

pub fn m4aMPlayOpenAbi() callconv(.c) void {
    if (!abi.enter(0x08078238)) return;
    if (mem.readU32(rt.r[0] +% 0x34) == mem.readU32(0x08078254)) {
        const vol: u16 = @truncate(rt.r[1]);
        mem.writeU16(rt.r[0] +% 0x26, vol);
        mem.writeU16(rt.r[0] +% 0x24, vol);
        mem.writeU16(rt.r[0] +% 0x28, 0x100);
    }
    abi.retLr();
}

pub fn m4aPlyEndAbi() callconv(.c) void {
    if (!abi.enter(0x08079320)) return;
    zeroTrackOscHelper(rt.r[0]);
    abi.retLr();
}

pub fn m4aPlyPendAbi() callconv(.c) void {
    if (!abi.enter(0x080794A4)) return;
    mem.writeU8(rt.r[3], @truncate(rt.r[2]));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    const ret = abi.popReg();
    rt.r[15] = ret;
    rt.recompReturn(ret);
}

pub fn calcChnVolume(ch: u32, info: u32) void {
    const vel: i32 = @intCast(mem.readU8(ch +% 0x12));
    const pan: i32 = mem.readI8(ch +% 0x14);
    const l_vol: i32 = @as(i32, mem.readU8(info +% 0x10)) * ((0x80 + pan) * vel);
    const r_vol: i32 = @as(i32, mem.readU8(info +% 0x11)) * ((0x7F - pan) * vel);
    mem.writeU8(ch +% 0x2, @truncate(@as(u32, @bitCast(@min(l_vol >> 14, 0xFF)))));
    mem.writeU8(ch +% 0x3, @truncate(@as(u32, @bitCast(@min(r_vol >> 14, 0xFF)))));
}

pub fn m4aSoundModeAbi() callconv(.c) void {
    if (!abi.enter(0x08077EF4)) return;
    calcChnVolume(rt.r[4], rt.r[5]);
    abi.retLr();
}

fn dispatchSongPlayerAction(song_idx: u16, tbl_addr_ptr: u32, players_addr_ptr: u32, func: *const fn () callconv(.c) void, comptime ret_addr: u32) void {
    const players = mem.readU32(tbl_addr_ptr);
    const songs = mem.readU32(players_addr_ptr);
    const song_entry = songs +% (@as(u32, song_idx) << 3);
    const player_idx: u32 = mem.readU16(song_entry +% 4);
    const player_ptr = mem.readU32(players +% (player_idx *% 12));
    if (mem.readU32(player_ptr) == mem.readU32(song_entry)) {
        const saved_lr = rt.r[14];
        rt.r[0] = player_ptr;
        _ = abi.call(func, ret_addr);
        rt.r[14] = saved_lr;
    }
}

pub fn m4aMPlayFadeOutTemporarilyAbi() callconv(.c) void {
    if (!abi.enter(0x080783BC)) return;
    dispatchSongPlayerAction(@truncate(rt.r[0]), 0x080783E8, 0x080783EC, m4aMPlayTrackStartAbi, 0x080783E3);
    abi.retLr();
}

pub fn m4aMPlayFadeInAbi() callconv(.c) void {
    if (!abi.enter(0x080783F0)) return;
    dispatchSongPlayerAction(@truncate(rt.r[0]), 0x0807841C, 0x08078420, m4aMPlayStopAbi, 0x08078417);
    abi.retLr();
}

pub fn m4aMPlayVolumeControlAbi() callconv(.c) void {
    if (!abi.enter(0x0807845C)) return;
    const count: u16 = @truncate(mem.readU32(0x08078480));
    if (count != 0) {
        const saved_lr = rt.r[14];
        var table = mem.readU32(0x08078484);
        var rem = count;
        while (rem != 0) : (rem -%= 1) {
            rt.r[0] = mem.readU32(table);
            _ = abi.call(m4aMPlayStopAbi, 0x08078473);
            rt.r[14] = saved_lr;
            table +%= 12;
        }
    }
    abi.retLr();
}

pub fn m4aPlyNoteStopAbi() callconv(.c) void {
    if (!abi.enter(0x080791B4)) return;
    const player = rt.r[0];
    if (mem.readU32(player +% 0x34) == mem.readU32(0x080791D8)) {
        const val: u16 = @truncate(rt.r[1]);
        mem.writeU16(player +% 0x1E, val);
        const tempo: i32 = mem.readU16(player +% 0x1C);
        const scaled: i32 = (@as(i32, val) * tempo) >> 8;
        mem.writeU16(player +% 0x20, @truncate(@as(u32, @bitCast(scaled))));
    }
    abi.retLr();
}

pub fn m4aSoundVSyncAbi() callconv(.c) void {
    if (!abi.enter(0x08077C04)) return;
    const info = mem.readU32(mem.readU32(0x08077EA8));
    const magic = mem.readU32(0x08077EAC);
    if (mem.readU32(info) -% magic > 1) return;

    const cnt: i8 = @bitCast(mem.readU8(info +% 4) -% 1);
    mem.writeU8(info +% 4, @bitCast(cnt));
    if (cnt > 0) return;

    mem.writeU8(info +% 4, mem.readU8(info +% 0xB));
    const dma_base = mem.readU32(0x08077C48);
    const reset_val = mem.readU32(0x08077C4C);
    if ((mem.readU32(dma_base +% 0x8) & 0x0200_0000) != 0) {
        mem.writeU32(dma_base +% 0x8, reset_val);
    }
    if ((mem.readU32(dma_base +% 0x14) & 0x0200_0000) != 0) {
        mem.writeU32(dma_base +% 0x14, reset_val);
    }
    mem.writeU16(dma_base +% 0xA, 0x0400);
    mem.writeU16(dma_base +% 0x16, 0x0400);
    mem.writeU16(dma_base +% 0xA, 0xB600);
    mem.writeU16(dma_base +% 0x16, 0xB600);
}

pub fn m4aCgbSoundAbi() callconv(.c) void {
    if (!abi.enter(0x08078124)) return;
    const track = rt.r[1];
    const cur = mem.readU32(track +% 0x40);
    var note = mem.readU8(cur);
    if (note >= 0x80) {
        note = mem.readU8(track +% 0x5);
    } else {
        mem.writeU8(track +% 0x5, note);
        mem.writeU32(track +% 0x40, cur +% 1);
    }
    var ch = mem.readU32(track +% 0x20);
    while (ch != 0) : (ch = mem.readU32(ch +% 0x34)) {
        const st = mem.readU8(ch);
        if ((st & 0x83) == 0 or (st & 0x40) != 0) continue;
        if (mem.readU8(ch +% 0x11) == note) {
            mem.writeU8(ch, st | 0x40);
            break;
        }
    }
    abi.retLr();
}

pub fn m4aMPlayContinueAbi() callconv(.c) void {
    if (!abi.enter(0x0807831C)) return;
    const song_idx: u16 = @truncate(rt.r[0]);
    const players = mem.readU32(0x08078348);
    const song_entry = mem.readU32(0x0807834C) +% (@as(u32, song_idx) << 3);
    const player_ptr = mem.readU32(players +% (@as(u32, mem.readU16(song_entry +% 4)) *% 12));
    const song_hdr = mem.readU32(song_entry);
    const saved_lr = rt.r[14];
    if (mem.readU32(player_ptr) != song_hdr) {
        rt.r[0] = player_ptr;
        rt.r[1] = song_hdr;
        _ = abi.call(m4aMPlayTrackStepAbi, 0x08078345);
    } else {
        const st: i32 = @bitCast(mem.readU32(player_ptr +% 4));
        if (mem.readU16(player_ptr +% 4) == 0 or st < 0) {
            rt.r[0] = player_ptr;
            rt.r[1] = mem.readU32(player_ptr);
            _ = abi.call(m4aMPlayTrackStepAbi, 0x08078365);
        }
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn m4aMPlayFadeOutAbi() callconv(.c) void {
    if (!abi.enter(0x08078368)) return;
    const song_idx: u16 = @truncate(rt.r[0]);
    const players = mem.readU32(0x08078394);
    const song_entry = mem.readU32(0x08078398) +% (@as(u32, song_idx) << 3);
    const player_ptr = mem.readU32(players +% (@as(u32, mem.readU16(song_entry +% 4)) *% 12));
    const song_hdr = mem.readU32(song_entry);
    const saved_lr = rt.r[14];
    if (mem.readU32(player_ptr) != song_hdr) {
        rt.r[0] = player_ptr;
        rt.r[1] = song_hdr;
        _ = abi.call(m4aMPlayTrackStepAbi, 0x08078391);
    } else if (mem.readU16(player_ptr +% 4) == 0) {
        rt.r[0] = player_ptr;
        rt.r[1] = mem.readU32(player_ptr);
        _ = abi.call(m4aMPlayTrackStepAbi, 0x080783AD);
    } else if (@as(i32, @bitCast(mem.readU32(player_ptr +% 4))) < 0) {
        rt.r[0] = player_ptr;
        _ = abi.call(m4aMPlayStopAbi, 0x080783B9);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn m4aMPlayPanpotControlAbi() callconv(.c) void {
    if (!abi.enter(0x08078498)) return;
    const player = rt.r[0];
    const count: i32 = @intCast(mem.readU8(player +% 0x8));
    if (count > 0) {
        const saved_lr = rt.r[14];
        var track = mem.readU32(player +% 0x2C);
        var rem = count;
        while (rem > 0) : ({
            rem -= 1;
            track +%= 0x50;
        }) {
            const st = mem.readU8(track);
            if ((st & 0x80) == 0 or (st & 0x40) == 0) continue;
            rt.r[0] = track;
            _ = abi.call(dispatchAudioHelper2Abi, 0x080784BF);
            rt.r[14] = saved_lr;
            mem.writeU8(track, 0x80);
            mem.writeU8(track +% 0xF, 2);
            mem.writeU8(track +% 0x13, 0x40);
            mem.writeU8(track +% 0x19, 0x16);
            mem.writeU8(track +% 0x24, 1);
        }
    }
    abi.retLr();
}

pub fn m4aSongNumStartOrContinueAbi() callconv(.c) void {
    if (!abi.enter(0x08078864)) return;
    const info = mem.readU32(mem.readU32(0x080788B0));
    const magic = mem.readU32(0x080788B4);
    if (mem.readU32(info) == magic) {
        mem.writeU32(info, magic +% 1);
        var ch = info +% 0x50;
        for (0..12) |_| {
            mem.writeU8(ch, 0);
            ch +%= 0x40;
        }
        var cgb_ch = mem.readU32(info +% 0x1C);
        if (cgb_ch != 0) {
            const saved_lr = rt.r[14];
            const cgb_fn = mem.readU32(info +% 0x2C);
            for (1..5) |idx| {
                rt.r[0] = @intCast(idx);
                rt.r[1] = cgb_fn;
                _ = abi.call(math.callViaR1, 0x0807889D);
                rt.r[14] = saved_lr;
                mem.writeU8(cgb_ch, 0);
                cgb_ch +%= 0x40;
            }
        }
        mem.writeU32(info, magic);
    }
    abi.retLr();
}

pub fn m4aPlyModSetAbi() callconv(.c) void {
    if (!abi.enter(0x08078CB8)) return;
    const mode: u8 = @truncate(rt.r[0]);
    if (mode == 3) {
        mem.writeU8(mem.readU32(0x08078CF0), 0);
    } else if (mode == 1) {
        const reg = mem.readU32(0x08078CDC);
        mem.writeU8(reg, 8);
        mem.writeU8(reg +% 2, 0x80);
    } else if (mode == 2) {
        const reg = mem.readU32(0x08078CE4);
        mem.writeU8(reg, 8);
        mem.writeU8(reg +% 4, 0x80);
    } else {
        const reg = mem.readU32(0x08078D04);
        mem.writeU8(reg, 8);
        mem.writeU8(reg +% 4, 0x80);
    }
    abi.retLr();
}

pub fn m4aPlyLfodlSetAbi() callconv(.c) void {
    if (!abi.enter(0x08078D08)) return;
    const ch = rt.r[0];
    const lv = mem.readU8(ch +% 2);
    const rv = mem.readU8(ch +% 3);
    if (lv >= rv) {
        mem.writeU8(ch +% 0x1B, if ((lv >> 1) >= rv) 0xF0 else 0xFF);
    } else {
        mem.writeU8(ch +% 0x1B, if ((rv >> 1) >= lv) 0x0F else 0xFF);
    }
    const sum = @as(u32, rv) +% @as(u32, lv);
    const vol: u8 = @truncate(@min(sum >> 4, 0xF));
    mem.writeU8(ch +% 0xA, vol);
    const env: i32 = (@as(i32, mem.readU8(ch +% 6)) * @as(i32, vol) + 0xF) >> 4;
    mem.writeU8(ch +% 0x19, @truncate(@as(u32, @bitCast(env))));
    mem.writeU8(ch +% 0x1B, mem.readU8(ch +% 0x1B) & mem.readU8(ch +% 0x1C));
    abi.retLr();
}

pub fn m4aPlyTrackUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x080791DC)) return;
    const player = rt.r[0];
    const track_mask: u16 = @truncate(rt.r[1]);
    const vol: u16 = @truncate(rt.r[2]);
    const magic = mem.readU32(0x08079240);
    if (mem.readU32(player +% 0x34) != magic) {
        abi.retLr();
        return;
    }
    mem.writeU32(player +% 0x34, magic +% 1);

    const count: i32 = @intCast(mem.readU8(player +% 0x8));
    var track = mem.readU32(player +% 0x2C);
    var bit: u16 = 1;
    var rem = count;
    while (rem > 0) : ({
        rem -= 1;
        track +%= 0x50;
        bit <<= 1;
    }) {
        if ((track_mask & bit) != 0) {
            const st = mem.readU8(track);
            if ((st & 0x80) != 0) {
                mem.writeU8(track +% 0x13, @truncate(vol >> 2));
                mem.writeU8(track, st | 0x3);
            }
        }
    }
    mem.writeU32(player +% 0x34, magic);
    abi.retLr();
}

pub fn m4aPlyFadeStepAbi() callconv(.c) void {
    if (!abi.enter(0x08079244)) return;
    const player = rt.r[0];
    const track_mask: u16 = @truncate(rt.r[1]);
    const pitch: i16 = @bitCast(@as(u16, @truncate(rt.r[2])));
    const magic = mem.readU32(0x080792B4);
    if (mem.readU32(player +% 0x34) != magic) {
        abi.retLr();
        return;
    }
    mem.writeU32(player +% 0x34, magic +% 1);

    const count: i32 = @intCast(mem.readU8(player +% 0x8));
    var track = mem.readU32(player +% 0x2C);
    var bit: u16 = 1;
    var rem = count;
    while (rem > 0) : ({
        rem -= 1;
        track +%= 0x50;
        bit <<= 1;
    }) {
        if ((track_mask & bit) != 0) {
            const st = mem.readU8(track);
            if ((st & 0x80) != 0) {
                mem.writeU8(track +% 0xB, @truncate(@as(u32, @bitCast(@as(i32, pitch) >> 8))));
                mem.writeU8(track +% 0xD, @truncate(@as(u16, @bitCast(pitch))));
                mem.writeU8(track, st | 0xC);
            }
        }
    }
    mem.writeU32(player +% 0x34, magic);
    abi.retLr();
}

pub fn m4aPlyVolPanUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x080792B8)) return;
    const player = rt.r[0];
    const track_mask: u16 = @truncate(rt.r[1]);
    const pan: u8 = @truncate(rt.r[2]);
    const magic = mem.readU32(0x0807931C);
    if (mem.readU32(player +% 0x34) != magic) {
        abi.retLr();
        return;
    }
    mem.writeU32(player +% 0x34, magic +% 1);

    const count: i32 = @intCast(mem.readU8(player +% 0x8));
    var track = mem.readU32(player +% 0x2C);
    var bit: u16 = 1;
    var rem = count;
    while (rem > 0) : ({
        rem -= 1;
        track +%= 0x50;
        bit <<= 1;
    }) {
        if ((track_mask & bit) != 0) {
            const st = mem.readU8(track);
            if ((st & 0x80) != 0) {
                mem.writeU8(track +% 0x15, pan);
                mem.writeU8(track, st | 0x3);
            }
        }
    }
    mem.writeU32(player +% 0x34, magic);
    abi.retLr();
}

pub fn m4aSoundClearStepAbi() callconv(.c) void {
    abi.bxRegLegacy(0x08077EA0, 3);
}

pub fn m4aSoundVSyncOffAbi() callconv(.c) void {
    if (!abi.enter(0x08077BEC)) return;
    abi.fetches(10);
    rt.r[12] = rt.r[14];
    var p = abi.read32(rt.r[1] +% 0x40);
    const idx: u32 = abi.read8(p);
    rt.r[3] = idx;
    rt.cpuAdd(&p, p, 1, true);
    rt.r[2] = p;
    abi.write32(rt.r[1] +% 0x40, p);
    rt.cpuAdd(&rt.r[0], abi.read32(0x08077C00), idx, true);
    if (!abi.call(lz77.unpackChannelStepAbi, 0x08077BFD)) return;
    abi.fetches(4);
    abi.write8(rt.r[0], @truncate(rt.r[3]));
    dispatch.awre_cpu_bx(rt.r[12]);
}
